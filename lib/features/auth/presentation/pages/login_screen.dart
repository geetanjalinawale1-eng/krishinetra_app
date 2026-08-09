import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:krishinetra/core/services/auth_service.dart';
import 'package:krishinetra/core/theme/app_theme.dart';
import 'package:krishinetra/core/widgets/app_common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.onAuthenticated, super.key});

  final ValueChanged<AuthUser> onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const int _resendHoldSeconds = 30;

  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  AuthState _state = const AuthUnauthenticated();
  String? _errorMessage;
  int _resendSecondsRemaining = 0;
  Timer? _resendTimer;

  bool get _isPhoneValid => _phoneController.text.trim().length == 10;
  String get _fullPhoneNumber => '+91${_phoneController.text.trim()}';
  String get _enteredOtp => _otpControllers.map((c) => c.text).join();
  bool get _isBusy => _state is AuthAuthenticating;

  @override
  void dispose() {
    _phoneController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final n in _otpFocusNodes) {
      n.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsRemaining = _resendHoldSeconds);

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSecondsRemaining <= 1) {
        timer.cancel();
        setState(() => _resendSecondsRemaining = 0);
      } else {
        setState(() => _resendSecondsRemaining -= 1);
      }
    });
  }

  Future<void> _submitPhoneNumber() async {
    if (!_isPhoneValid || _isBusy) return;

    setState(() {
      _state = const AuthAuthenticating();
      _errorMessage = null;
    });

    final AuthState result = await authService.signInWithPhone(_fullPhoneNumber);
    if (!mounted) return;

    setState(() => _state = result);

    if (result is AuthPhoneOtpSent) {
      _startResendCountdown();
    } else if (result is AuthFailure) {
      setState(() => _errorMessage = result.message);
    }
  }

  Future<void> _verifyOtp() async {
    if (_enteredOtp.length != 6 || _isBusy) return;

    setState(() {
      _state = const AuthAuthenticating();
      _errorMessage = null;
    });

    final AuthState result = await authService.verifyOTP(
      phoneNumber: _fullPhoneNumber,
      smsCode: _enteredOtp,
    );

    if (!mounted) return;

    if (result is AuthAuthenticated) {
      widget.onAuthenticated(result.user);
      return;
    }

    setState(() {
      _state = result;
      if (result is AuthFailure) _errorMessage = result.message;
    });
  }

  Future<void> _signInWithGoogle() async {
    if (_isBusy) return;

    setState(() {
      _state = const AuthAuthenticating();
      _errorMessage = null;
    });

    final AuthState result = await authService.signInWithGoogle();
    if (!mounted) return;

    if (result is AuthAuthenticated) {
      widget.onAuthenticated(result.user);
      return;
    }

    setState(() {
      _state = result;
      if (result is AuthFailure) _errorMessage = result.message;
    });
  }

  void _continueAsGuest() {
    final AuthState result = authService.continueAsGuest();
    if (result is AuthAuthenticated) {
      widget.onAuthenticated(result.user);
    }
  }

  void _editPhoneNumber() {
    _resendTimer?.cancel();
    for (final c in _otpControllers) {
      c.clear();
    }
    setState(() {
      _state = const AuthUnauthenticated();
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isOtpStage = _state is AuthPhoneOtpSent;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _LoginHeader(colorScheme: colorScheme, textTheme: textTheme),
              const SizedBox(height: AppSpacing.xl),
              if (_errorMessage != null) ...[
                AppErrorBanner(message: _errorMessage!),
                const SizedBox(height: AppSpacing.md),
              ],
              if (!isOtpStage) ...[
                Text('Phone Number', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                _PhoneInputField(controller: _phoneController, onChanged: (_) => setState(() {})),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: _isPhoneValid && !_isBusy ? _submitPhoneNumber : null,
                  child: _isBusy ? const AppButtonSpinner() : const Text('Get OTP / OTP प्राप्त करें'),
                ),
              ] else ...[
                _OtpSentBanner(phoneNumber: _fullPhoneNumber, onEdit: _isBusy ? null : _editPhoneNumber),
                const SizedBox(height: AppSpacing.md),
                Text('Enter OTP', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                _OtpInputRow(
                  controllers: _otpControllers,
                  focusNodes: _otpFocusNodes,
                  enabled: !_isBusy,
                  onCompleted: _verifyOtp,
                  onChanged: () => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                ElevatedButton(
                  onPressed: _enteredOtp.length == 6 && !_isBusy ? _verifyOtp : null,
                  child: _isBusy ? const AppButtonSpinner() : const Text('Verify & Proceed'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: _resendSecondsRemaining > 0
                      ? Text(
                          'Resend OTP in 0:${_resendSecondsRemaining.toString().padLeft(2, '0')}',
                          style: textTheme.bodyMedium,
                        )
                      : TextButton(
                          onPressed: _isBusy ? null : _submitPhoneNumber,
                          child: const Text('Resend OTP'),
                        ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.outline)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text('OR', style: textTheme.bodySmall),
                  ),
                  const Expanded(child: Divider(color: AppColors.outline)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: _isBusy ? null : _signInWithGoogle,
                icon: const _GoogleGlyph(),
                label: const Text('Sign in with Google'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.outline),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: TextButton(
                  onPressed: _isBusy ? null : _continueAsGuest,
                  child: Text(
                    'Skip for Now (Offline Guest Mode)',
                    style: textTheme.bodyMedium?.copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.colorScheme, required this.textTheme});

  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(shape: BoxShape.circle, color: colorScheme.primary.withOpacity(0.12)),
          child: Icon(Icons.eco_rounded, color: colorScheme.primary, size: 32),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('KrishiNetra', style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Welcome Farmer / किसान आपका स्वागत है',
          style: textTheme.titleMedium?.copyWith(color: colorScheme.primary),
        ),
      ],
    );
  }
}

class _PhoneInputField extends StatelessWidget {
  const _PhoneInputField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.buttonRadius,
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🇮🇳', style: TextStyle(fontSize: 18)),
                SizedBox(width: 6),
                Text('+91', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ],
            ),
          ),
          Container(width: 1, height: 28, color: AppColors.outline),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
                hintText: '98765 43210',
              ),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpSentBanner extends StatelessWidget {
  const _OtpSentBanner({required this.phoneNumber, required this.onEdit});

  final String phoneNumber;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: colorScheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(AppRadii.chip)),
      child: Row(
        children: [
          Icon(Icons.sms_rounded, color: colorScheme.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text('Code sent to $phoneNumber', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          if (onEdit != null) TextButton(onPressed: onEdit, child: const Text('Edit')),
        ],
      ),
    );
  }
}

class _OtpInputRow extends StatelessWidget {
  const _OtpInputRow({
    required this.controllers,
    required this.focusNodes,
    required this.enabled,
    required this.onCompleted,
    required this.onChanged,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final bool enabled;
  final VoidCallback onCompleted;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(controllers.length, (index) {
        return SizedBox(
          width: 44,
          height: 52,
          child: TextField(
            controller: controllers[index],
            focusNode: focusNodes[index],
            enabled: enabled,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.chip), borderSide: const BorderSide(color: AppColors.outline)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.chip), borderSide: const BorderSide(color: AppColors.outline)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.chip), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            ),
            onChanged: (value) {
              onChanged();
              if (value.isNotEmpty && index < controllers.length - 1) {
                focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                focusNodes[index - 1].requestFocus();
              }

              final bool allFilled = controllers.every((c) => c.text.isNotEmpty);
              if (allFilled) {
                FocusScope.of(context).unfocus();
                onCompleted();
              }
            },
          ),
        );
      }),
    );
  }
}

class _GoogleGlyph extends StatelessWidget {
  const _GoogleGlyph();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.outline)),
      child: const Text('G', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF4285F4))),
    );
  }
}
