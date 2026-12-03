import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../viewmodel/auth_view_model.dart';
import '../../../core/widgets/logo.dart';
import '../../../core/widgets/google_logo.dart';

class RegisterScreen extends StatefulWidget {
  final bool isGoogleOnboarding;

  const RegisterScreen({
    super.key,
    this.isGoogleOnboarding = false,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();
  DateTime? _selectedDob;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(2005, 3, 2),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _handleGoogleSignUp() async {
    final authVm = context.read<AuthViewModel>();
    final success = await authVm.signInWithGoogle();
    if (!mounted) return;
    if (success) {
      context.go(RouteNames.map);
    } else if (authVm.needsGoogleOnboarding) {
      context.pushReplacement(RouteNames.register, extra: true);
    } else if (authVm.errorMessage != null) {
      _showSnack(authVm.errorMessage!, isError: true);
    }
  }

  Future<void> _handleStep1Submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedDob == null) {
      _showSnack('Please select your date of birth.', isError: true);
      return;
    }

    final authVm = context.read<AuthViewModel>();
    final dobString = DateFormat('yyyy-MM-dd').format(_selectedDob!);

    if (widget.isGoogleOnboarding) {
      final success = await authVm.completeGoogleOnboarding(
        username: _usernameController.text,
        dateOfBirth: dobString,
      );
      if (!mounted) return;
      if (success) {
        context.go(RouteNames.map);
      } else if (authVm.errorMessage != null) {
        _showSnack(authVm.errorMessage!, isError: true);
      }
      return;
    }

    final sent = await authVm.requestRegisterOtp(
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      dateOfBirth: dobString,
    );

    if (!mounted) return;
    if (sent) {
      if (authVm.devOtpHint != null && authVm.devOtpHint!.isNotEmpty) {
        _otpController.text = authVm.devOtpHint!;
      }
      _showSnack('We sent a 6-digit verification code to your email.');
    } else if (authVm.errorMessage != null) {
      _showSnack(authVm.errorMessage!, isError: true);
    }
  }

  Future<void> _handleVerifyOtp() async {
    final code = _otpController.text.trim();
    if (code.length != 6) {
      _showSnack('Please enter the 6-digit code.', isError: true);
      return;
    }

    final authVm = context.read<AuthViewModel>();
    final success = await authVm.verifyRegisterOtp(code);

    if (!mounted) return;
    if (success) {
      context.go(RouteNames.map);
    } else if (authVm.errorMessage != null) {
      _showSnack(authVm.errorMessage!, isError: true);
    }
  }

  Future<void> _handleResendOtp() async {
    final authVm = context.read<AuthViewModel>();
    final resent = await authVm.resendRegisterOtp();
    if (!mounted) return;
    if (resent) {
      _showSnack('A new verification code has been sent.');
    } else if (authVm.errorMessage != null) {
      _showSnack(authVm.errorMessage!, isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  InputDecoration _mockupInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: AppColors.textHint, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final isOtpStep =
        !widget.isGoogleOnboarding && authVm.pendingVerificationEmail != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: isOtpStep ? _buildOtpStep(authVm) : _buildFormStep(authVm),
        ),
      ),
    );
  }

  Widget _buildFormStep(AuthViewModel authVm) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const Center(child: ZenzyLogoBadge(size: 56)),
          const SizedBox(height: 18),
          Text(
            widget.isGoogleOnboarding
                ? 'Complete your profile'
                : 'Create your account',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Connect with your local world in real time.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (!widget.isGoogleOnboarding) ...[
            const SizedBox(height: 22),
            OutlinedButton(
              onPressed: authVm.isLoading ? null : _handleGoogleSignUp,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.textPrimary,
                minimumSize: const Size(double.infinity, 48),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GoogleLogo(size: 15),
                  SizedBox(width: 10),
                  Text(
                    'Continue with Google',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Expanded(child: Divider(color: Color(0xFFE5E7EB))),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'or',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textHint),
                  ),
                ),
                Expanded(child: Divider(color: Color(0xFFE5E7EB))),
              ],
            ),
          ],
          const SizedBox(height: 18),
          TextFormField(
            controller: _usernameController,
            validator: Validators.username,
            textInputAction: TextInputAction.next,
            decoration: _mockupInputDecoration(
              hintText: 'Username (e.g. minh_20)',
              prefixIcon: Icons.person_outline,
            ),
          ),
          if (!widget.isGoogleOnboarding) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Invalid email address';
                }
                return null;
              },
              decoration: _mockupInputDecoration(
                hintText: 'Email',
                prefixIcon: Icons.mail_outline,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              validator: Validators.password,
              obscureText: _obscurePassword,
              decoration: _mockupInputDecoration(
                hintText: 'Password',
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.textHint,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Use at least 8 characters.',
              style: TextStyle(fontSize: 12, color: AppColors.textHint),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Date of birth',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.textHint,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _selectedDob == null
                        ? 'DD / MM / YYYY'
                        : DateFormat('dd / MM / yyyy').format(_selectedDob!),
                    style: TextStyle(
                      fontSize: 14,
                      color: _selectedDob == null
                          ? AppColors.textHint
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: authVm.isLoading ? null : _handleStep1Submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: authVm.isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Text(
                      widget.isGoogleOnboarding ? 'Continue' : 'Register',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Already have an account? ',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              GestureDetector(
                onTap: () => context.pushReplacement(RouteNames.login),
                child: const Text(
                  'Log In',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.textHint,
                height: 1.4,
              ),
              children: [
                TextSpan(text: "By continuing, you agree to Zenzy's "),
                TextSpan(
                  text: 'Terms of Service',
                  style: TextStyle(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
                TextSpan(text: ' and\n'),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep(AuthViewModel authVm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Center(child: ZenzyLogoBadge(size: 56)),
        const SizedBox(height: 20),
        const Text(
          'Verify your email',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'We sent a 6-digit code to\n${authVm.pendingVerificationEmail}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 28),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 8,
          ),
          decoration: _mockupInputDecoration(
            hintText: '000000',
            prefixIcon: Icons.lock_clock_outlined,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: authVm.isLoading ? null : _handleVerifyOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: authVm.isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    'Create account',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: authVm.isLoading ? null : authVm.resetRegistrationStep,
              child: const Text('Wrong email? Go back'),
            ),
            TextButton(
              onPressed: authVm.isLoading ? null : _handleResendOtp,
              child: const Text('Send again'),
            ),
          ],
        ),
      ],
    );
  }
}