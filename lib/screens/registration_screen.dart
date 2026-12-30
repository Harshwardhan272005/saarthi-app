
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() =>
      _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  static const String baseUrl = 'http://192.168.1.7:3000';

  static const int resendDuration = 30;
  static const int otpValidityDuration = 300;

  Timer? otpTimer;

  int resendSeconds = 0;
  int otpValiditySeconds = 0;

  bool isOtpExpired = false;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool agreeTerms = false;

  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  bool isRegistering = false;
  bool isEmailVerified = false;
  bool otpSent = false;

  String verifiedEmail = '';
  String verificationToken = '';
  String otpEmail = '';

  double passwordStrength = 0;

  final Color primaryColor = const Color(0xFF008C83);
  final Color lightTeal = const Color(0xFFE4F5F2);

  @override
  void dispose() {
    otpTimer?.cancel();

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    otpController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void startOtpTimers() {
    otpTimer?.cancel();

    setState(() {
      resendSeconds = resendDuration;
      otpValiditySeconds = otpValidityDuration;
      isOtpExpired = false;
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
            isOtpExpired = true;
            timer.cancel();
          }
        });
      },
    );
  }

  void stopOtpTimers() {
    otpTimer?.cancel();

    resendSeconds = 0;
    otpValiditySeconds = 0;
    isOtpExpired = false;
  }

  void calculatePasswordStrength(String password) {
    double strength = 0;

    if (password.length >= 8) strength += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(password)) {
      strength += 0.25;
    }
    if (RegExp(r'[0-9]').hasMatch(password)) {
      strength += 0.25;
    }
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      strength += 0.25;
    }

    setState(() {
      passwordStrength = strength;
    });
  }

  String get passwordStrengthText {
    if (passwordStrength == 0) return '';
    if (passwordStrength <= 0.25) return 'Weak';
    if (passwordStrength <= 0.75) return 'Medium';
    return 'Strong';
  }

  Color get passwordStrengthColor {
    if (passwordStrength <= 0.25) return Colors.red;
    if (passwordStrength <= 0.75) return Colors.orange;
    return Colors.green;
  }

  Future<Map<String, dynamic>> postRequest(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/auth/$endpoint'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    final decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw Exception('Invalid server response');
    }

    final data = Map<String, dynamic>.from(decoded);

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        data['message'] ?? 'Something went wrong',
      );
    }

    return data;
  }

  void showMessage(
    String message, {
    bool success = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              success ? Colors.green : Colors.red,
        ),
      );
  }

  String cleanError(Object error) {
    if (error is TimeoutException) {
      return 'Server is taking too long. Try again.';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  bool isValidEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
        .hasMatch(email);
  }

  void resetEmailVerification() {
    if (otpSent ||
        isEmailVerified ||
        verificationToken.isNotEmpty) {
      setState(() {
        stopOtpTimers();

        isEmailVerified = false;
        verifiedEmail = '';
        verificationToken = '';
        otpSent = false;
        otpEmail = '';
        otpController.clear();
      });
    }
  }

  // STEP 1: Send or resend OTP
  Future<void> sendOtp() async {
    if (isSendingOtp || isRegistering) return;

    if (otpSent && resendSeconds > 0) {
      return;
    }

    final email = emailController.text.trim().toLowerCase();

    if (!isValidEmail(email)) {
      showMessage(
        'Invalid email. Please check your email.',
      );
      return;
    }

    setState(() {
      isSendingOtp = true;
    });

    try {
      final data = await postRequest(
        'send-otp',
        {'email': email},
      );

      if (!mounted) return;

      if (emailController.text.trim().toLowerCase() !=
          email) {
        showMessage('Email changed. Request a new OTP.');
        return;
      }

      setState(() {
        otpSent = true;
        otpEmail = email;
        isEmailVerified = false;
        verifiedEmail = '';
        verificationToken = '';
        otpController.clear();
      });

      startOtpTimers();

      showMessage(
        data['message'] ?? 'OTP sent successfully',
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

  // STEP 2: Verify OTP
  Future<void> verifyOtp() async {
    if (isVerifyingOtp || isRegistering) return;

    final email = emailController.text.trim().toLowerCase();
    final otp = otpController.text.trim();

    if (!otpSent || otpEmail != email) {
      showMessage('Please send OTP first');
      return;
    }

    if (isOtpExpired || otpValiditySeconds <= 0) {
      showMessage('OTP has expired. Please request a new OTP.');
      return;
    }

    if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
      showMessage('Enter a valid 6-digit OTP');
      return;
    }

    setState(() {
      isVerifyingOtp = true;
    });

    try {
      final data = await postRequest(
        'verify-otp',
        {
          'email': email,
          'otp': otp,
        },
      );

      if (!mounted) return;

      if (emailController.text.trim().toLowerCase() !=
          email) {
        showMessage('Email changed. Verify again.');
        return;
      }

      final token = data['verificationToken'];

      if (token is! String || token.isEmpty) {
        showMessage('Verification token not received');
        return;
      }

      otpTimer?.cancel();

      setState(() {
        isEmailVerified = true;
        verifiedEmail = email;
        verificationToken = token;
        resendSeconds = 0;
        otpValiditySeconds = 0;
      });

      showMessage(
        data['message'] ?? 'Email verified successfully',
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

  // STEP 3: Register user
  Future<void> registerUser() async {
    if (isRegistering) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = emailController.text.trim().toLowerCase();

    if (!isEmailVerified ||
        verifiedEmail != email ||
        verificationToken.isEmpty) {
      showMessage('Please verify your email first');
      return;
    }

    if (!agreeTerms) {
      showMessage('Please accept Terms and Conditions');
      return;
    }

    setState(() {
      isRegistering = true;
    });

    try {
      final data = await postRequest(
        'register',
        {
          'fullName': nameController.text.trim(),
          'email': email,
          'phone': phoneController.text.trim(),
          'password': passwordController.text,
          'verificationToken': verificationToken,
        },
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Registration Successful'),
            content: Text(
              data['message'] ??
                  'Your account has been created successfully.',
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
          isRegistering = false;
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
      prefixIcon: Icon(
        icon,
        color: primaryColor,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.black12,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.black12,
        ),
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
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Register to get started with Saarthi',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 30),

                // Full Name
                TextFormField(
                  controller: nameController,
                  enabled: !isRegistering,
                  decoration: fieldDecoration(
                    'Full Name',
                    Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your full name';
                    }

                    if (value.trim().length > 100) {
                      return 'Name must be under 100 characters';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // Email Address
                TextFormField(
                  controller: emailController,
                  enabled: !isRegistering,
                  keyboardType: TextInputType.emailAddress,
                  decoration: fieldDecoration(
                    'Email Address',
                    Icons.email_outlined,
                  ),
                  onChanged: (_) {
                    resetEmailVerification();
                  },
                  validator: (value) {
                    if (value == null ||
                        !isValidEmail(value.trim())) {
                      return 'Invalid email. Please check your email.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 5),

                // Verify Email / Resend OTP
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed:
                        isSendingOtp ||
                                isRegistering ||
                                isEmailVerified ||
                                (otpSent && resendSeconds > 0)
                            ? null
                            : sendOtp,
                    child: Text(
                      isSendingOtp
                          ? 'Sending OTP...'
                          : isEmailVerified
                              ? 'Email Verified'
                              : otpSent && resendSeconds > 0
                                  ? 'Resend OTP in ${formatTime(resendSeconds)}'
                                  : otpSent
                                      ? 'Resend OTP'
                                      : 'Verify your email',
                      style: TextStyle(
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Email Verification Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: lightTeal,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isEmailVerified
                                ? Icons.verified
                                : Icons.mark_email_unread_outlined,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Email Verification',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Enter the 6-digit OTP sent to your email.',
                        style: TextStyle(fontSize: 13),
                      ),

                      if (otpSent && !isEmailVerified) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isOtpExpired
                                    ? 'OTP expired. Request a new OTP.'
                                    : 'OTP valid for ${formatTime(otpValiditySeconds)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isOtpExpired
                                      ? Colors.red
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 15),

                      TextFormField(
                        controller: otpController,
                        enabled: !isEmailVerified &&
                            !isRegistering &&
                            otpSent &&
                            !isOtpExpired,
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
                                  isEmailVerified ||
                                  isRegistering ||
                                  !otpSent ||
                                  isOtpExpired
                              ? null
                              : verifyOtp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                Colors.grey.shade300,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          child: Text(
                            isEmailVerified
                                ? 'Email Verified ✓'
                                : isVerifyingOtp
                                    ? 'Verifying...'
                                    : isOtpExpired
                                        ? 'OTP Expired'
                                        : 'Verify OTP',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Mobile Number
                TextFormField(
                  controller: phoneController,
                  enabled: !isRegistering,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  decoration: fieldDecoration(
                    'Mobile Number',
                    Icons.phone_outlined,
                  ).copyWith(counterText: ''),
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^\d{10}$').hasMatch(value.trim())) {
                      return 'Enter a valid 10-digit mobile number';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // Password
                TextFormField(
                  controller: passwordController,
                  enabled: !isRegistering,
                  obscureText: obscurePassword,
                  onChanged: calculatePasswordStrength,
                  decoration: fieldDecoration(
                    'Password',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 8) {
                      return 'Password must be at least 8 characters';
                    }

                    if (utf8.encode(value).length > 72) {
                      return 'Password must be at most 72 bytes';
                    }

                    if (!RegExp(r'[A-Z]').hasMatch(value) ||
                        !RegExp(r'[0-9]').hasMatch(value) ||
                        !RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
                      return 'Use uppercase, number and special character';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 8),

                // Password Strength Bar
                LinearProgressIndicator(
                  value: passwordStrength,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    passwordStrengthColor,
                  ),
                ),

                const SizedBox(height: 5),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    passwordStrengthText,
                    style: TextStyle(
                      color: passwordStrengthColor,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Confirm Password
                TextFormField(
                  controller: confirmPasswordController,
                  enabled: !isRegistering,
                  obscureText: obscureConfirmPassword,
                  decoration: fieldDecoration(
                    'Confirm Password',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          obscureConfirmPassword =
                              !obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirm your password';
                    }

                    if (value != passwordController.text) {
                      return 'Passwords do not match';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Terms and Conditions
                CheckboxListTile(
                  value: agreeTerms,
                  onChanged: isRegistering
                      ? null
                      : (value) {
                          setState(() {
                            agreeTerms = value ?? false;
                          });
                        },
                  activeColor: primaryColor,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'I agree to the Terms and Conditions',
                    style: TextStyle(fontSize: 14),
                  ),
                ),

                const SizedBox(height: 20),

                // Register Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        isRegistering ? null : registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 17,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isRegistering
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Register',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: TextButton(
                    onPressed: isRegistering
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    child: Text(
                      'Already have an account? Login',
                      style: TextStyle(
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
