import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_assets.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';

/// Écran de connexion SafeChild.
///
/// Respecte le `.cursorrules` du projet :
/// - i18n via `AppLocalizations` (jamais de string hardcodée)
/// - `Form` + validators l10n + password >= 8
/// - `if (!mounted) return;` après chaque await Firebase
/// - dispose() complet
/// - `FirebaseService` injecté pour permettre le mock en test
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onSignIn,
    required this.onSignUpAndSetupDevice,
    required this.onSetupDevice,
    FirebaseService? service,
  }) : _service = service;

  /// Appele apres connexion reussie. [paired] vaut `true` si le compte a deja
  /// un device lie (`users/{uid}.linkedDeviceId` non vide) — l'app peut alors
  /// aller directement au dashboard. Sinon, l'app doit rediriger vers le
  /// pairing BLE (chaque compte = un nouveau pairing pour scoper les donnees).
  final void Function(bool paired) onSignIn;

  /// Create account then setup device (combined flow).
  final VoidCallback onSignUpAndSetupDevice;

  /// Add another device (already have an account).
  final VoidCallback onSetupDevice;

  /// Service Firebase injecté (mockable en test). Si `null`, on retombe sur
  /// le singleton `FirebaseService.instance` au runtime.
  final FirebaseService? _service;

  FirebaseService get service => _service ?? FirebaseService.instance;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _signingIn = false;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static const int _minPasswordLength = 8;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Mapping erreurs Firebase → clés l10n
  // ---------------------------------------------------------------------------

  String _mapSignInError(AppLocalizations l10n, Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return l10n.errorAuthWrongCredentials;
        case 'invalid-email':
          return l10n.errorInvalidEmail;
        case 'user-disabled':
          return l10n.errorAuthUserDisabled;
        case 'operation-not-allowed':
          return l10n.errorAuthOpNotAllowed;
        case 'network-request-failed':
          return l10n.errorNetwork;
      }
    }
    if (error is FirebaseException && error.code == 'no-app') {
      return l10n.errorFirebaseNotConfigured;
    }
    final raw = error.toString().toLowerCase();
    if (raw.contains('core/no-app')) {
      return l10n.errorFirebaseNotConfigured;
    }
    return l10n.errorSignInGeneric;
  }

  String _mapResetPasswordError(AppLocalizations l10n, Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return l10n.errorInvalidEmail;
        case 'user-not-found':
          return l10n.errorResetUserNotFound;
        case 'operation-not-allowed':
          return l10n.errorResetOpNotAllowed;
        case 'network-request-failed':
          return l10n.errorNetwork;
      }
    }
    if (error is FirebaseException && error.code == 'no-app') {
      return l10n.errorFirebaseNotConfigured;
    }
    return l10n.errorResetGeneric;
  }

  // ---------------------------------------------------------------------------
  // Validators
  // ---------------------------------------------------------------------------

  String? _validateEmail(AppLocalizations l10n, String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return l10n.errorRequired;
    if (!_emailRegex.hasMatch(value)) return l10n.errorInvalidEmail;
    return null;
  }

  String? _validatePassword(AppLocalizations l10n, String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return l10n.errorRequired;
    if (value.length < _minPasswordLength) return l10n.errorPasswordTooShort;
    return null;
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _handleSignIn() async {
    if (_signingIn) return;
    final l10n = AppLocalizations.of(context);
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _signingIn = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final welcomeMsg = l10n.loginWelcomeBackSnack;
    try {
      await widget.service.signInWithEmailPassword(email, password);
      if (!mounted) return;
      // Decide route selon que le compte a deja un device lie : sinon, on
      // force l'utilisateur a faire le pairing BLE (un compte = un device).
      final paired = await widget.service.isPaired();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(welcomeMsg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onSignIn(paired);
      });
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_mapSignInError(l10n, e)),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: _emailController.text.trim());
    final dialogFormKey = GlobalKey<FormState>();
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogCtx) {
          return _ForgotPasswordDialog(
            formKey: dialogFormKey,
            controller: controller,
            validateEmail: (v) => _validateEmail(l10n, v),
            sendResetEmail: (email) => widget.service.sendPasswordResetEmail(email),
            mapResetError: (e) => _mapResetPasswordError(l10n, e),
          );
        },
      );
    } finally {
      controller.dispose();
    }
  }

  // ---------------------------------------------------------------------------
  // UI helpers
  // ---------------------------------------------------------------------------

  Widget _divider(BuildContext context, AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(child: Divider(color: AppColors.muted.withValues(alpha: 0.6))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.loginOr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedForeground,
                ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.muted.withValues(alpha: 0.6))),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
          child: SafeArea(
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    _Header(),
                    const SizedBox(height: 24),
                    _SignInCard(
                      l10n: l10n,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      obscurePassword: _obscurePassword,
                      signingIn: _signingIn,
                      onToggleObscure: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      onSubmit: _handleSignIn,
                      validateEmail: (v) => _validateEmail(l10n, v),
                      validatePassword: (v) => _validatePassword(l10n, v),
                    ),
                    const SizedBox(height: 28),
                    _divider(context, l10n),
                    const SizedBox(height: 22),
                    _NewUserCard(
                      l10n: l10n,
                      onCreate: widget.onSignUpAndSetupDevice,
                    ),
                    const SizedBox(height: 22),
                    _divider(context, l10n),
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: _signingIn ? null : _showForgotPasswordDialog,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          l10n.loginForgotPassword,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

// =============================================================================
// Sub-widgets — extraits pour lisibilité
// =============================================================================

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Image.asset(
              AppAssets.logo,
              height: 70,
              width: 70,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Text('🧸', style: TextStyle(fontSize: 44)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Safe',
                style: GoogleFonts.nunito(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Child',
                style: GoogleFonts.nunito(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SignInCard extends StatelessWidget {
  const _SignInCard({
    required this.l10n,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.signingIn,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.validateEmail,
    required this.validatePassword,
  });

  final AppLocalizations l10n;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool signingIn;
  final VoidCallback onToggleObscure;
  final Future<void> Function() onSubmit;
  final FormFieldValidator<String> validateEmail;
  final FormFieldValidator<String> validatePassword;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
        boxShadow: AppDecorations.cardShadow,
        border: Border.all(
          color: AppColors.muted.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.loginTitle,
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.foreground,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.loginSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedForeground,
                  height: 1.35,
                ),
          ),
          const SizedBox(height: 22),
          Text(
            l10n.loginEmail,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: validateEmail,
            decoration: AppDecorations.input(
              hintText: l10n.loginEmailHint,
              prefixIcon: const Icon(
                Icons.email_outlined,
                color: AppColors.mutedForeground,
                size: 22,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.loginPassword,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => onSubmit(),
            validator: validatePassword,
            decoration: AppDecorations.input(
              hintText: l10n.loginPasswordHint,
              prefixIcon: const Icon(
                Icons.lock_outline,
                color: AppColors.mutedForeground,
                size: 22,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: AppColors.mutedForeground,
                  size: 22,
                ),
                onPressed: onToggleObscure,
              ),
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: signingIn ? null : () => onSubmit(),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppDecorations.buttonRadius),
                ),
              ),
              child: signingIn
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.loginSignIn),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewUserCard extends StatelessWidget {
  const _NewUserCard({required this.l10n, required this.onCreate});

  final AppLocalizations l10n;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.muted.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.loginNewUser,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.loginCreateSetupHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedForeground,
                  height: 1.3,
                ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.person_add_rounded, size: 20),
              label: Text(l10n.loginCreateSetup),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppDecorations.buttonRadius),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Forgot password dialog — stateful to manage local loading + l10n + mounted
// =============================================================================

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.formKey,
    required this.controller,
    required this.validateEmail,
    required this.sendResetEmail,
    required this.mapResetError,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController controller;
  final FormFieldValidator<String> validateEmail;
  final Future<void> Function(String email) sendResetEmail;
  final String Function(Object error) mapResetError;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  bool _loading = false;

  Future<void> _handleSend() async {
    if (_loading) return;
    final form = widget.formKey.currentState;
    if (form == null || !form.validate()) return;

    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final successMsg = l10n.loginForgotDialogSuccess;
    final email = widget.controller.text.trim();

    setState(() => _loading = true);
    try {
      await widget.sendResetEmail(email);
      if (!mounted) return;
      FocusManager.instance.primaryFocus?.unfocus();
      navigator.pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(successMsg),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    } on Exception catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.mapResetError(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(l10n.loginForgotDialogTitle),
      content: Form(
        key: widget.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: TextFormField(
          controller: widget.controller,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(labelText: l10n.loginEmail),
          validator: widget.validateEmail,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _loading ? null : _handleSend,
          child: _loading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.loginForgotDialogSend),
        ),
      ],
    );
  }
}
