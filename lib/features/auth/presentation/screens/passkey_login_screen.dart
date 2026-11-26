import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/auth_providers.dart';

enum _PasskeyStatus { idle, requesting, unavailable, failed }

/// `POST Login/initiate-passkey-login` returns a real WebAuthn
/// `AssertionOptions` challenge, but completing it (`complete-passkey-
/// login`) requires signing that challenge with a platform passkey via a
/// FIDO2/WebAuthn plugin — this app has none wired in yet, so the flow
/// stops after a successful initiate with an honest "not available on
/// this device yet" state rather than faking a sign-in.
class PasskeyLoginScreen extends ConsumerStatefulWidget {
  const PasskeyLoginScreen({super.key});

  @override
  ConsumerState<PasskeyLoginScreen> createState() => _PasskeyLoginScreenState();
}

class _PasskeyLoginScreenState extends ConsumerState<PasskeyLoginScreen> {
  final _identifierController = TextEditingController();
  _PasskeyStatus _status = _PasskeyStatus.idle;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _requestPasskey() async {
    final l10n = AppLocalizations.of(context);
    final identifier = _identifierController.text.trim();
    if (identifier.isEmpty) {
      setState(() {
        _status = _PasskeyStatus.failed;
        _errorMessage = l10n.commonRequiredField;
      });
      return;
    }

    setState(() {
      _status = _PasskeyStatus.requesting;
      _errorMessage = null;
    });
    final result = await ref
        .read(authRepositoryProvider)
        .initiatePasskeyLogin(identifier: identifier);
    if (!mounted) return;

    switch (result) {
      case ApiSuccess():
        // Challenge received — this is as far as sign-in can go without a
        // native passkey plugin to actually sign it.
        setState(() => _status = _PasskeyStatus.unavailable);
      case ApiError(:final failure):
        setState(() {
          _status = _PasskeyStatus.failed;
          _errorMessage = failure.debugMessage;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.passkeyLoginTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Icon(
                      Icons.fingerprint,
                      size: 88,
                      color: _status == _PasskeyStatus.requesting
                          ? AppColors.primary
                          : Theme.of(context).iconTheme.color,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.passkeyLoginSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    controller: _identifierController,
                    label: l10n.authIdentifierLabel,
                    hint: l10n.authIdentifierHint,
                    enabled: _status != _PasskeyStatus.requesting,
                  ),
                  if (_status == _PasskeyStatus.unavailable) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.passkeyLoginUnavailable,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                  if (_status == _PasskeyStatus.failed &&
                      _errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  AppButton(
                    label: l10n.passkeyLoginRetry,
                    isLoading: _status == _PasskeyStatus.requesting,
                    onPressed: _requestPasskey,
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
