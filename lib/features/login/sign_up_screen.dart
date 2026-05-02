import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/services/firebase_service.dart';
import '../../l10n/app_localizations.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    required this.onSignUpSuccess,
    required this.onBackToLogin,
  });

  final VoidCallback onSignUpSuccess;
  final VoidCallback onBackToLogin;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _babyNameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _babyNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final _phoneRegex = RegExp(
    r'^[0-9+()\s-]{6,}$',
  );

  String _mapSignUpError(BuildContext context, Object error) {
    final l10n = AppLocalizations.of(context);
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return l10n.signupErrorEmailAlreadyInUse;
        case 'weak-password':
          return l10n.errorPasswordTooShort;
        case 'invalid-email':
          return l10n.errorInvalidEmail;
        case 'network-request-failed':
          return l10n.errorNetwork;
        case 'operation-not-allowed':
          return l10n.errorAuthOpNotAllowed;
        default:
          final msg = error.message?.trim();
          if (msg != null && msg.isNotEmpty) return msg;
      }
    }

    if (error is FirebaseException) {
      if (error.code == 'no-app') {
        return l10n.errorFirebaseNotConfigured;
      }
      final msg = error.message?.trim();
      if (msg != null && msg.isNotEmpty) return msg;
    }

    final raw = error.toString().toLowerCase();
    if (raw.contains('core/no-app')) {
      return l10n.errorFirebaseNotConfigured;
    }
    if (raw.contains('operation-not-allowed')) {
      return l10n.errorAuthOpNotAllowed;
    }
    if (raw.contains('network-request-failed')) {
      return l10n.errorNetwork;
    }
    return l10n.signupErrorFailed;
  }

  /// Step indicator: "Step 1 of 6" — 6 circles connected by lines (same as pairing flow).
  Widget _stepIndicator(BuildContext context) {
    const currentStep = 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 6; i++) ...[
              if (i > 0)
                Container(
                  width: 12,
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i < currentStep ? AppColors.calmGreen : AppColors.textMuted.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              _stepCircle(i + 1, i + 1 == currentStep, i + 1 < currentStep),
            ],
          ],
        ),
      ],
    );
  }

  Widget _stepCircle(int step, bool active, bool done) {
    const size = 24.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: done
            ? AppColors.calmGreen
            : (active ? AppColors.blue : AppColors.textMuted.withValues(alpha: 0.2)),
        shape: BoxShape.circle,
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.35),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: done
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 12)
          : Text(
              '$step',
              style: GoogleFonts.nunito(
                color: active ? Colors.white : AppColors.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
    );
  }

  Future<void> _handleSignUp(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final accountCreatedMsg = l10n.signupAccountCreated;
    try {
      await FirebaseService.instance.signUpWithEmailPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
        babyName: _babyNameController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(accountCreatedMsg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onSignUpSuccess();
      });
    } on Exception catch (e) {
      if (!context.mounted) return;
      final msg = _mapSignUpError(context, e);
      messenger.showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
          child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: widget.onBackToLogin,
                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.foreground,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.signupTitle,
                        style: AppTokens.titleStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.blueLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        l10n.signupStep,
                        style: GoogleFonts.nunito(
                          color: AppColors.blue,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _stepIndicator(context),
                  const SizedBox(height: 24),
                  Text(
                    l10n.signupSectionAccount,
                    style: AppTokens.cardTitleStyle,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppTokens.mainCardRadius),
                      boxShadow: AppTokens.cardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                  // Full name
                  Text(l10n.signupFullName, style: AppTokens.sectionLabelStyle.copyWith(fontSize: 12, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _fullNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: AppDecorations.input(hintText: l10n.signupHintFullName),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.signupValidationEnterFullName;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Email
                  Text(l10n.loginEmail, style: AppTokens.sectionLabelStyle.copyWith(fontSize: 12, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: AppDecorations.input(hintText: l10n.signupHintEmail),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.signupValidationEnterEmail;
                      }
                      if (!_emailRegex.hasMatch(v.trim())) {
                        return l10n.signupValidationEmailInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Password
                  Text(l10n.loginPassword, style: AppTokens.sectionLabelStyle.copyWith(fontSize: 12, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: AppDecorations.input(
                      hintText: l10n.signupHintPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: AppColors.mutedForeground,
                          size: 22,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return l10n.signupValidationEnterPassword;
                      }
                      if (v.length < 8) {
                        return l10n.errorPasswordTooShort;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Confirm password
                  Text(
                    l10n.signupConfirmPassword,
                    style: AppTokens.sectionLabelStyle.copyWith(fontSize: 12, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.next,
                    decoration: AppDecorations.input(
                      hintText: l10n.signupHintConfirmPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: AppColors.mutedForeground,
                          size: 22,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return l10n.signupValidationConfirmPassword;
                      }
                      if (v != _passwordController.text) {
                        return l10n.signupValidationPasswordsMismatch;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  
                  // Baby name
                  Text(
                    l10n.signupBabyName,
                    style: AppTokens.sectionLabelStyle.copyWith(fontSize: 12, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _babyNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: AppDecorations.input(hintText: l10n.signupHintBabyName),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.signupValidationEnterBabyName;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Phone
                  Text(l10n.signupPhone, style: AppTokens.sectionLabelStyle.copyWith(fontSize: 12, color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    decoration: AppDecorations.input(hintText: l10n.signupHintPhone),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) {
                        return l10n.signupValidationEnterPhone;
                      }
                      if (!_phoneRegex.hasMatch(value)) {
                        return l10n.signupValidationPhoneInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: _isLoading
                        ? null
                        : () => _handleSignUp(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDecorations.buttonRadius),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l10n.signupCreate,
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                  ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${l10n.signupHaveAccount} ',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: widget.onBackToLogin,
                        child: Text(
                          l10n.loginSignIn,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
