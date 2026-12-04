import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/user_role.dart';
import '../../../../design_system/components/app_card.dart';
import '../../../../design_system/components/app_dropdown.dart';
import '../../../../design_system/components/app_text_field.dart';
import '../../../../design_system/components/outline_button.dart';
import '../../../../design_system/components/primary_button.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/otp_purpose.dart';
import '../../domain/usecases/password_login_usecase.dart';
import '../../domain/usecases/register_user_usecase.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Sign-in screen: password login, OTP login and account registration.
///
/// Talks only to [AuthBloc]. Successful authentication flips [AuthGate], which
/// makes the router redirect away from this page; failures surface as a
/// SnackBar.
class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  static const String _phonePattern = r'^[6-9]\d{9}$';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Welcome',
          style: AppTypography.headingLarge.copyWith(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is AuthError) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(state.message)));
                  }
                },
                builder: (context, state) {
                  if (state is AuthLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    color: Colors.white,
                    hasShadow: true,
                    borderColor: const Color(0xFFE2E8F0),
                    child: _AuthForms(phonePattern: _phonePattern),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hosts the mode switch (Login / Register) and the active form.
class _AuthForms extends StatefulWidget {
  const _AuthForms({required this.phonePattern});

  final String phonePattern;

  @override
  State<_AuthForms> createState() => _AuthFormsState();
}

class _AuthFormsState extends State<_AuthForms> {
  bool _isRegister = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Brand Header with icon
        Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: Color(0xFF1A73E8),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'MedNexus',
              style: AppTypography.headingMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _isRegister
              ? 'Create your account to get started.'
              : 'Sign in to continue.',
          style: AppTypography.bodyMedium.copyWith(
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Modern Pill Segmented Switcher (Matches UI Screenshot)
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isRegister = false),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: !_isRegister
                          ? const Color(0xFFE8F0FE)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: !_isRegister
                          ? Border.all(color: const Color(0xFFD0E2FF))
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_isRegister) ...[
                          const Icon(
                            Icons.check,
                            size: 16,
                            color: Color(0xFF1A73E8),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          'Login',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: !_isRegister
                                ? const Color(0xFF1A73E8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isRegister = true),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _isRegister
                          ? const Color(0xFFE8F0FE)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: _isRegister
                          ? Border.all(color: const Color(0xFFD0E2FF))
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isRegister) ...[
                          const Icon(
                            Icons.check,
                            size: 16,
                            color: Color(0xFF1A73E8),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          'Register',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _isRegister
                                ? const Color(0xFF1A73E8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        if (_isRegister)
          _RegisterForm(
            phonePattern: widget.phonePattern,
            onSwitchToLogin: () => setState(() => _isRegister = false),
          )
        else
          _LoginForm(phonePattern: widget.phonePattern),
      ],
    );
  }
}

/// Phone + password sign-in with an optional OTP flow.
class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.phonePattern});

  final String phonePattern;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpPhoneController = TextEditingController();
  final _otpController = TextEditingController();
  UserRole _userType = UserRole.doctor;
  bool _signingIn = false;
  bool _otpMode = false;
  bool _sendingOtp = false;
  bool _verifyingOtp = false;
  bool _obscurePassword = true;
  String? _devOtp;
  String? _otpPhoneError;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneChanged);
  }

  void _onPhoneChanged() {
    final phone = _phoneController.text.trim();
    if (phone.startsWith('8') && _userType != UserRole.hospital) {
      setState(() => _userType = UserRole.hospital);
    } else if (phone.startsWith('9') && _userType != UserRole.doctor) {
      setState(() => _userType = UserRole.doctor);
    }
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    _passwordController.dispose();
    _otpPhoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Enter your phone number';
    if (!RegExp(widget.phonePattern).hasMatch(value)) {
      return 'Enter a valid 10-digit phone number';
    }
    return null;
  }

  void _signIn() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _signingIn = true);
    context.read<AuthBloc>().add(
      PasswordLoginSubmitted(
        PasswordLoginParams(
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          userType: _userType,
        ),
      ),
    );
  }

  void _sendOtp() {
    final phone = _otpPhoneController.text.trim();
    if (!RegExp(widget.phonePattern).hasMatch(phone)) {
      setState(() => _otpPhoneError = 'Enter a valid 10-digit phone number');
      return;
    }
    setState(() {
      _sendingOtp = true;
      _devOtp = null;
      _otpPhoneError = null;
    });
    context.read<AuthBloc>().add(
      OtpRequested(SendOtpParams(phone: phone, purpose: OtpPurpose.login)),
    );
  }

  void _verifyOtp() {
    final otp = _otpController.text.trim();
    if (otp.length != 6) return;
    setState(() => _verifyingOtp = true);
    context.read<AuthBloc>().add(
      OtpVerificationSubmitted(
        VerifyOtpParams(phone: _otpPhoneController.text.trim(), otp: otp),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) {
          setState(() {
            _sendingOtp = false;
            _otpMode = true;
            _devOtp = state.result.otp;
          });
        }
        if (state is AuthAuthenticated || state is AuthError) {
          setState(() {
            _signingIn = false;
            _sendingOtp = false;
            _verifyingOtp = false;
          });
        }
      },
      child: Form(
        key: _formKey,
        child: _otpMode ? _buildOtpStep() : _buildPasswordStep(),
      ),
    );
  }

  Widget _buildPasswordStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Role Selector: Doctor vs Hospital Admin
        Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _userType = UserRole.doctor),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _userType == UserRole.doctor
                          ? const Color(0xFF1A73E8)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.medical_services_outlined,
                              size: 16,
                              color: _userType == UserRole.doctor
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Doctor',
                              style: AppTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: _userType == UserRole.doctor
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _userType = UserRole.hospital),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _userType == UserRole.hospital
                          ? const Color(0xFF1A73E8)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.local_hospital_outlined,
                              size: 16,
                              color: _userType == UserRole.hospital
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Hospital Admin',
                              style: AppTypography.labelMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: _userType == UserRole.hospital
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        AppTextField(
          label: 'Phone number',
          hint: '10-digit mobile number',
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          validator: _validatePhone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Password',
          controller: _passwordController,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
              color: const Color(0xFF94A3B8),
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Enter your password';
            if (value.length < 4) {
              return 'Password must be at least 4 characters';
            }
            return null;
          },
          onSubmitted: (_) => _signIn(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppDropdown<UserRole>(
          items: const [UserRole.doctor, UserRole.hospital],
          initialValue: _userType,
          label: 'Account type',
          labelBuilder: (role) => role.displayName,
          onChanged: (role) {
            if (role != null) setState(() => _userType = role);
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Sign in',
          fullWidth: true,
          isLoading: _signingIn,
          onPressed: _signIn,
        ),
        const SizedBox(height: AppSpacing.md),
        OutlineButton(
          label: 'Continue with OTP',
          fullWidth: true,
          onPressed: () => setState(() => _otpMode = true),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Use "Continue with OTP" or contact your administrator.',
                    ),
                  ),
                );
            },
            child: Text(
              'Forgot Password?',
              style: AppTypography.bodySmall.copyWith(
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    final devHint = _devOtp;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Phone number',
          hint: '10-digit mobile number',
          controller: _otpPhoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          error: _otpPhoneError,
          onChanged: (_) {
            if (_otpPhoneError != null) {
              setState(() => _otpPhoneError = null);
            }
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (devHint != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'Development build — your OTP is: $devHint',
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        AppTextField(
          label: 'One-time password',
          hint: '6-digit code',
          controller: _otpController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          validator: (value) {
            final otp = value?.trim() ?? '';
            return otp.length == 6 ? null : 'Enter the 6-digit code';
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          onSubmitted: (_) => _verifyOtp(),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Verify & sign in',
          fullWidth: true,
          isLoading: _verifyingOtp,
          onPressed: _verifyOtp,
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlineButton(
          label: _devOtp == null ? 'Send OTP' : 'Resend OTP',
          fullWidth: true,
          isLoading: _sendingOtp,
          onPressed: _sendOtp,
        ),
        TextButton(
          onPressed: () => setState(() {
            _otpMode = false;
            _devOtp = null;
          }),
          child: const Text('Back to password login'),
        ),
      ],
    );
  }
}

/// Registration form (doctor / hospital account).
class _RegisterForm extends StatefulWidget {
  const _RegisterForm({
    required this.phonePattern,
    required this.onSwitchToLogin,
  });

  final String phonePattern;
  final VoidCallback onSwitchToLogin;

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _userType = UserRole.doctor;
  bool _submitting = false;
  bool _obscurePassword = true;
  bool _agreedToTerms = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Please accept the Terms of Service and Privacy Policy to continue.',
            ),
          ),
        );
      return;
    }
    setState(() => _submitting = true);
    context.read<AuthBloc>().add(
      RegisterSubmitted(
        RegisterParams(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          userType: _userType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated || state is AuthError) {
          setState(() => _submitting = false);
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Step Indicator (Matches UI Screenshot)
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A73E8),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '1',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'STEP 1 OF 2: BASIC INFO',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A73E8),
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'Verification next',
                  style: AppTypography.bodySmall.copyWith(
                    color: const Color(0xFF94A3B8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'First name',
                    controller: _firstNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Enter your first name'
                            : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    label: 'Last name',
                    controller: _lastNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Enter your last name'
                            : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Phone number',
              hint: '10-digit mobile number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter your phone number';
                }
                if (!RegExp(widget.phonePattern).hasMatch(value)) {
                  return 'Enter a valid 10-digit phone number';
                }
                return null;
              },
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Email (optional)',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final email = value.trim();
                final emailRegex = RegExp(
                  r'^[a-zA-Z0-9.!#$%&'
                  "'"
                  r'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$',
                );
                if (!emailRegex.hasMatch(email)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Password',
              helper: 'Minimum 8 characters',
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: const Color(0xFF94A3B8),
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (value) => (value == null || value.length < 8)
                  ? 'Password must be at least 8 characters'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppDropdown<UserRole>(
              items: const [UserRole.doctor, UserRole.hospital],
              initialValue: _userType,
              label: 'Account type',
              labelBuilder: (role) => role.displayName,
              onChanged: (role) {
                if (role != null) setState(() => _userType = role);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Terms of Service Checkbox (Matches UI Screenshot)
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _agreedToTerms,
                    activeColor: const Color(0xFF1A73E8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) =>
                        setState(() => _agreedToTerms = val ?? true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTypography.bodySmall.copyWith(
                        color: const Color(0xFF475569),
                      ),
                      children: const [
                        TextSpan(text: 'I agree to the '),
                        TextSpan(
                          text: 'Terms of Service',
                          style: TextStyle(
                            color: Color(0xFF1A73E8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            color: Color(0xFF1A73E8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            PrimaryButton(
              label: 'Create account',
              fullWidth: true,
              isLoading: _submitting,
              onPressed: _register,
            ),
            const SizedBox(height: AppSpacing.md),

            // Link to Switch to Sign In (Matches UI Screenshot)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: AppTypography.bodySmall.copyWith(
                    color: const Color(0xFF64748B),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onSwitchToLogin,
                  child: Text(
                    'Sign in',
                    style: AppTypography.bodySmall.copyWith(
                      color: const Color(0xFF1A73E8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
