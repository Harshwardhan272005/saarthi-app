import 'dart:async';

import 'package:flutter/material.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final otpController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;
  bool acceptedTerms = false;

  bool showOtpSection = false;
  bool isEmailVerified = false;
  bool isSendingOtp = false;
  bool isVerifyingOtp = false;

  int resendSeconds = 0;
  Timer? resendTimer;

  String? validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) return 'Please enter your full name';
    if (name.length < 3) return 'Name must contain at least 3 characters';
    if (name.length > 50) return 'Name cannot exceed 50 characters';

    final nameRegex = RegExp(r"^[a-zA-Z]+(?:[ '-][a-zA-Z]+)*$");

    if (!nameRegex.hasMatch(name)) {
      return 'Only letters, spaces, hyphens and apostrophes are allowed';
    }

    return null;
  }

  String? validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) return 'Please enter your email address';

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) return 'Please enter your mobile number';

    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      return 'Mobile number must contain exactly 10 digits';
    }

    return null;
  }

  String? validatePassword(String? value) {
    final password = value ?? '';

    if (password.isEmpty) return 'Please create a password';
    if (password.length < 8) {
      return 'Password must contain at least 8 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Include at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Include at least one number';
    }
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      return 'Include at least one special character';
    }

    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != passwordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  int get passwordStrength {
    final password = passwordController.text;
    int score = 0;

    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;

    return score;
  }

  void startResendTimer() {
    resendTimer?.cancel();

    setState(() {
      resendSeconds = 30;
    });

    resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          resendSeconds = 0;
        });
      } else {
        setState(() {
          resendSeconds--;
        });
      }
    });
  }

  void sendOtp() {
    if (isSendingOtp || isEmailVerified) return;

    final emailError = validateEmail(emailController.text);

    if (emailError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(emailError)));
      return;
    }

    setState(() {
      isSendingOtp = true;
      showOtpSection = true;
      otpController.clear();
    });

    startResendTimer();

    setState(() {
      isSendingOtp = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'OTP UI preview opened. Actual email sending is pending backend integration.',
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  void resendOtp() {
    if (resendSeconds > 0 || isSendingOtp || isEmailVerified) return;

    setState(() {
      isSendingOtp = true;
      otpController.clear();
    });

    startResendTimer();

    setState(() {
      isSendingOtp = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Resend UI preview completed. Actual OTP sending needs backend integration.',
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  void verifyOtp() {
    if (isVerifyingOtp || isEmailVerified) return;

    if (!RegExp(r'^[0-9]{6}$').hasMatch(otpController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 6-digit OTP.')),
      );
      return;
    }

    setState(() {
      isVerifyingOtp = true;
    });

    setState(() {
      isVerifyingOtp = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'OTP verification is pending backend integration. Email is not verified yet.',
        ),
        duration: Duration(seconds: 4),
      ),
    );
  }

  Future<void> createAccount() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please accept the Terms & Conditions and Privacy Policy',
          ),
        ),
      );
      return;
    }

    if (!isEmailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please verify your email before registering.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Registration API is pending backend integration.'),
      ),
    );
  }

  void resetEmailVerification() {
    resendTimer?.cancel();

    setState(() {
      isEmailVerified = false;
      showOtpSection = false;
      resendSeconds = 0;
      otpController.clear();
    });
  }

  @override
  void dispose() {
    resendTimer?.cancel();

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    otpController.dispose();

    super.dispose();
  }

  Widget buildInput({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    int? maxLength,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF17324D),
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          maxLength: maxLength,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF087E8B)),
            suffixIcon: suffixIcon,
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }

  Widget buildPasswordStrength() {
    final strength = passwordStrength;

    final labels = [
      'Very weak',
      'Weak',
      'Fair',
      'Good',
      'Strong',
      'Very strong',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (index) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 5),
                height: 5,
                decoration: BoxDecoration(
                  color: index < strength
                      ? const Color(0xFF087E8B)
                      : const Color(0xFFDCE4EC),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Text(
          labels[strength],
          style: const TextStyle(fontSize: 12, color: Color(0xFF8291A3)),
        ),
      ],
    );
  }

  Widget buildOtpSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5F6),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFD3E9EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.mark_email_read_outlined,
                color: Color(0xFF087E8B),
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Email Verification',
                  style: TextStyle(
                    color: Color(0xFF17324D),
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Enter the 6-digit OTP sent to your email address.',
            style: TextStyle(
              color: Color(0xFF8291A3),
              fontSize: 12,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          TextFormField(
            controller: otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              hintText: 'Enter 6-digit OTP',
              counterText: '',
              prefixIcon: const Icon(
                Icons.lock_clock_outlined,
                color: Color(0xFF087E8B),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 13),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isVerifyingOtp ? null : verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF087E8B),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF8BB9BD),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isVerifyingOtp
                  ? const SizedBox(
                      height: 21,
                      width: 21,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Verify OTP',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Didn't receive OTP? ",
                style: TextStyle(fontSize: 12, color: Color(0xFF8291A3)),
              ),
              if (resendSeconds > 0)
                Text(
                  'Resend in ${resendSeconds}s',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8291A3),
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                TextButton(
                  onPressed: isSendingOtp ? null : resendOtp,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  child: isSendingOtp
                      ? const SizedBox(
                          height: 15,
                          width: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Resend OTP',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF087E8B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            "If you haven't received the OTP, please check whether your email address is correct.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF087E8B),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'OTP sending and verification will become active after backend integration.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF8291A3),
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFF087E8B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Center(
                  child: Text(
                    'SAARTHI',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: Color(0xFF17324D),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17324D),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Register to get started with your healthcare journey.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF8291A3)),
                ),

                const SizedBox(height: 28),

                buildInput(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_outline,
                  controller: nameController,
                  validator: validateName,
                  maxLength: 50,
                ),

                const SizedBox(height: 19),

                buildInput(
                  label: 'Email Address',
                  hint: 'Enter your email',
                  icon: Icons.email_outlined,
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  onChanged: (_) {
                    if (showOtpSection || isEmailVerified) {
                      resetEmailVerification();
                    }
                  },
                  suffixIcon: isEmailVerified
                      ? const Icon(Icons.verified, color: Colors.green)
                      : null,
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isEmailVerified ? null : sendOtp,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 5,
                      ),
                    ),
                    child: Text(
                      isEmailVerified ? 'Email Verified' : 'Verify your email',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isEmailVerified
                            ? Colors.green
                            : const Color(0xFF087E8B),
                      ),
                    ),
                  ),
                ),

                if (showOtpSection && !isEmailVerified) buildOtpSection(),

                if (isEmailVerified)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 17),
                        SizedBox(width: 6),
                        Text(
                          'Email successfully verified',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                buildInput(
                  label: 'Mobile Number',
                  hint: 'Enter your 10-digit mobile number',
                  icon: Icons.phone_outlined,
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: validatePhone,
                  maxLength: 10,
                ),

                const SizedBox(height: 19),

                buildInput(
                  label: 'Password',
                  hint: 'Create a password',
                  icon: Icons.lock_outline,
                  controller: passwordController,
                  obscureText: obscurePassword,
                  validator: validatePassword,
                  onChanged: (_) {
                    setState(() {});
                  },
                  suffixIcon: IconButton(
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

                const SizedBox(height: 10),

                buildPasswordStrength(),

                const SizedBox(height: 19),

                buildInput(
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  icon: Icons.lock_outline,
                  controller: confirmPasswordController,
                  obscureText: obscureConfirmPassword,
                  validator: validateConfirmPassword,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                FormField<bool>(
                  initialValue: acceptedTerms,
                  validator: (value) {
                    if (value != true) {
                      return 'Please accept the Terms & Conditions and Privacy Policy';
                    }
                    return null;
                  },
                  builder: (field) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CheckboxListTile(
                          value: acceptedTerms,
                          onChanged: (value) {
                            setState(() {
                              acceptedTerms = value ?? false;
                            });
                            field.didChange(acceptedTerms);
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          activeColor: const Color(0xFF087E8B),
                          title: const Text(
                            'I agree to the Terms & Conditions and Privacy Policy.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF17324D),
                            ),
                          ),
                        ),
                        if (field.hasError)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(
                              field.errorText!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : createAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF087E8B),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF8BB9BD),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 22),

                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(color: Color(0xFF8291A3)),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            color: Color(0xFF087E8B),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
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
