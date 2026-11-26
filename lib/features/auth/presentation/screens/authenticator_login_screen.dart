import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/auth_providers.dart';
import '../auth_navigation.dart';

class AuthenticatorLoginArgs {
  const AuthenticatorLoginArgs({required this.userIdentifier});
  final String userIdentifier;
}

/// `POST Login/with-authenticator-app` — a distinct endpoint from the
/// generic email/recovery-email OTP challenge (`validate-tfa-code`): it
/// takes the original identifier + TOTP code directly rather than a
/// challenge token from the password-login step.
class AuthenticatorLoginScreen extends ConsumerStatefulWidget {
  const AuthenticatorLoginScreen({super.key, required this.args});
  final AuthenticatorLoginArgs args;

  @override
  ConsumerState<AuthenticatorLoginScreen> createState() =>
      _AuthenticatorLoginScreenState();
}

class _AuthenticatorLoginScreenState
    extends ConsumerState<AuthenticatorLoginScreen> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _showMessage(l10n.commonRequiredField);
      return;
    }

    setState(() => _isVerifying = true);
    final result = await ref
        .read(authRepositoryProvider)
        .loginWithAuthenticatorApp(
          userIdentifier: widget.args.userIdentifier,
          code: code,
        );
    if (!mounted) return;
    setState(() => _isVerifying = false);

    switch (result) {
      case ApiSuccess(data: final login)
          when login.accessToken != null && login.userId != null:
        await completeAuthAndNavigate(
          context,
          ref,
          accessToken: login.accessToken!,
          userId: login.userId!,
        );
      case ApiSuccess():
        _showMessage(l10n.commonSomethingWentWrong);
      case ApiError(:final failure):
        _showMessage(
          failure.kind == ApiFailureKind.validation
              ? l10n.authenticatorInvalidCode
              : failure.debugMessage,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authenticatorLoginTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.pin_outlined, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    l10n.authenticatorLoginSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _codeController,
                    hint: l10n.tfaCodeHint,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: l10n.tfaVerify,
                    isLoading: _isVerifying,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: l10n.authBackToLogin,
                    variant: AppButtonVariant.ghost,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
