
import 'dart:async';

import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  static const int resendDuration = 30;
  static const int otpValidityDuration = 300;

  Timer? otpTimer;

  int resendSeconds = 0;
  int otpValiditySeconds = 0;

  bool otpSent = false;
  bool otpVerified = false;
  bool otpExpired = false;

  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  bool isResettingPassword = false;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  String resetToken = '';
  String otpEmail = '';

  final Color primaryColor = const Color(0xFF087E8B);

  @override
  void dispose() {
    otpTimer?.cancel();
    emailController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remaining.toString().padLeft(2, '0')}';
  }

  bool isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
        .hasMatch(email);
  }

  void showMessage(String message, {bool success = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
  }

  String cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  void startTimers() {
    otpTimer?.cancel();

    setState(() {
      resendSeconds = resendDuration;
      otpValiditySeconds = otpValidityDuration;
      otpExpired = false;
    });

    otpTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          if (resendSeconds > 0) {
            resendSeconds--;
          }

          if (otpValiditySeconds > 0) {
            otpValiditySeconds--;
          }

          if (otpValiditySeconds <= 0) {
            otpExpired = true;
            timer.cancel();
          }
        });
      },
    );
  }

  void resetOtpState() {
    otpTimer?.cancel();

    setState(() {
      otpSent = false;
      otpVerified = false;
      otpExpired = false;
      resendSeconds = 0;
      otpValiditySeconds = 0;
      resetToken = '';
      otpEmail = '';
      otpController.clear();
    });
  }

  Future<void> sendOtp() async {
    if (isSendingOtp || isResettingPassword) return;

    final email = emailController.text.trim().toLowerCase();

    if (!isValidEmail(email)) {
      showMessage(
        'Invalid email. Please check your email.',
      );
      return;
    }

    if (otpSent && resendSeconds > 0) return;

    setState(() {
      isSendingOtp = true;
    });

    try {
      final data = await AuthService.post(
        'forgot-password',
        {'email': email},
      );

      if (!mounted) return;

      if (data['success'] != true) {
        showMessage(
          data['message'] ?? 'Unable to send OTP.',
        );
        return;
      }

      if (emailController.text.trim().toLowerCase() != email) {
        showMessage('Email changed. Request a new OTP.');
        return;
      }

      setState(() {
        otpSent = true;
        otpVerified = false;
        resetToken = '';
        otpEmail = email;
        otpController.clear();
      });

      startTimers();

      showMessage(
        data['message'] ?? 'OTP sent successfully.',
        success: true,
      );
    } catch (error) {
      showMessage(cleanError(error));
    } finally {
      if (mounted) {
        setState(() {
          isSendingOtp = false;
        });
      }
    }
  }

  Future<void> verifyOtp() async {
    if (isVerifyingOtp || isResettingPassword) return;

    final email = emailController.text.trim().toLowerCase();
    final otp = otpController.text.trim();

    if (!otpSent || email != otpEmail) {
      showMessage('Please request an OTP first.');
      return;
    }

    if (otpExpired || otpValiditySeconds <= 0) {
      showMessage('OTP expired. Please request a new OTP.');
      return;
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      showMessage('Enter a valid 6-digit OTP.');
      return;
    }

    setState(() {
      isVerifyingOtp = true;
    });

    try {
      final data = await AuthService.post(
        'verify-reset-otp',
        {
          'email': email,
          'otp': otp,
        },
      );

      if (!mounted) return;

      if (data['success'] != true) {
        showMessage(data['message'] ?? 'OTP verification failed.');
        return;
      }

      final token = data['resetToken'];

      if (token is! String || token.isEmpty) {
        showMessage('Reset token was not received from server.');
        return;
      }

      if (emailController.text.trim().toLowerCase() != email) {
        showMessage('Email changed. Please verify again.');
        return;
      }

      otpTimer?.cancel();

      setState(() {
        otpVerified = true;
        resetToken = token;
        resendSeconds = 0;
        otpValiditySeconds = 0;
      });

      showMessage(
        data['message'] ?? 'OTP verified successfully.',
        success: true,
      );
    } catch (error) {
      showMessage(cleanError(error));
    } finally {
      if (mounted) {
        setState(() {
          isVerifyingOtp = false;
        });
      }
    }
  }

  Future<void> resetPassword() async {
    if (isResettingPassword) return;

    if (!_formKey.currentState!.validate()) return;

    if (!otpVerified || resetToken.isEmpty) {
      showMessage('Please verify your OTP first.');
      return;
    }

    final email = emailController.text.trim().toLowerCase();

    if (email != otpEmail) {
      showMessage('Email changed. Please verify again.');
      return;
    }

    setState(() {
      isResettingPassword = true;
    });

    try {
      final data = await AuthService.post(
        'reset-password',
        {
          'email': email,
          'resetToken': resetToken,
          'newPassword': passwordController.text,
        },
      );

      if (!mounted) return;

      if (data['success'] != true) {
        showMessage(data['message'] ?? 'Password reset failed.');
        return;
      }

      otpTimer?.cancel();

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Password Reset Successful'),
            content: Text(
              data['message'] ??
                  'Your password has been changed successfully.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Login'),
              ),
            ],
          );
        },
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      showMessage(cleanError(error));
    } finally {
      if (mounted) {
        setState(() {
          isResettingPassword = false;
        });
      }
    }
  }

  InputDecoration fieldDecoration(
    String label,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primaryColor),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8FC),
        elevation: 0,
        foregroundColor: const Color(0xFF17324D),
        title: const Text(
          'Forgot Password',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 75,
                    width: 75,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.lock_reset,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Reset Your Password',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17324D),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Enter your registered email address. '
                  'We will send you an OTP to reset your password.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF8291A3),
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 30),

                TextFormField(
                  controller: emailController,
                  enabled: !otpVerified && !isSendingOtp &&
                      !isVerifyingOtp && !isResettingPassword,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (otpSent || otpVerified) {
                      resetOtpState();
                    }
                  },
                  decoration: fieldDecoration(
                    'Email Address',
                    Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || !isValidEmail(value.trim())) {
                      return 'Invalid email. Please check your email.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isSendingOtp ||
                            isVerifyingOtp ||
                            isResettingPassword ||
                            otpVerified ||
                            (otpSent && resendSeconds > 0)
                        ? null
                        : sendOtp,
                    child: Text(
                      isSendingOtp
                          ? 'Sending OTP...'
                          : otpSent && resendSeconds > 0
                              ? 'Resend OTP in ${formatTime(resendSeconds)}'
                              : otpSent
                                  ? 'Resend OTP'
                                  : 'Send OTP',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),

                if (otpSent && !otpVerified) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4F5F2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Email OTP Verification',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          otpExpired
                              ? 'OTP expired. Please request a new OTP.'
                              : 'OTP valid for ${formatTime(otpValiditySeconds)}',
                          style: TextStyle(
                            color: otpExpired ? Colors.red : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: otpController,
                          enabled: !otpExpired &&
                              !isVerifyingOtp &&
                              !isResettingPassword,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            hintText: 'Enter 6-digit OTP',
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isVerifyingOtp ||
                                    isResettingPassword ||
                                    otpExpired
                                ? null
                                : verifyOtp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                            ),
                            child: Text(
                              isVerifyingOtp
                                  ? 'Verifying...'
                                  : 'Verify OTP',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (otpVerified) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified, color: Colors.green),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Email verified. You can set a new password.',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextFormField(
                    controller: passwordController,
                    enabled: !isResettingPassword,
                    obscureText: obscurePassword,
                    decoration: fieldDecoration(
                      'New Password',
                      Icons.lock_outline,
                      suffix: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (!otpVerified) return null;

                      if (value == null || value.length < 8) {
                        return 'Password must be at least 8 characters.';
                      }

                      if (RegExp(r'[A-Z]').hasMatch(value) == false ||
                          RegExp(r'[0-9]').hasMatch(value) == false ||
                          RegExp(r'[^A-Za-z0-9]').hasMatch(value) == false) {
                        return 'Use uppercase, number and special character.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    controller: confirmPasswordController,
                    enabled: !isResettingPassword,
                    obscureText: obscureConfirmPassword,
                    decoration: fieldDecoration(
                      'Confirm New Password',
                      Icons.lock_outline,
                      suffix: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureConfirmPassword =
                                !obscureConfirmPassword;
                          });
                        },
                        icon: Icon(
                          obscureConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (!otpVerified) return null;

                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password.';
                      }

                      if (value != passwordController.text) {
                        return 'Passwords do not match.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed:
                          isResettingPassword ? null : resetPassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isResettingPassword
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Reset Password',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],

                const SizedBox(height: 25),

                Center(
                  child: TextButton(
                    onPressed: isResettingPassword
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    child: Text(
                      'Back to Login',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
