import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/auth_providers.dart';
import '../auth_navigation.dart';

class TfaChallengeArgs {
  const TfaChallengeArgs({
    required this.userId,
    required this.challengeToken,
    this.mfaProviderType,
    this.identifierHint,
  });

  final String userId;
  final String challengeToken;
  final String? mfaProviderType;
  final String? identifierHint;
}

const _resendCooldownSeconds = 56;

/// The email / recovery-email OTP challenge — the authenticator-app path
/// has its own dedicated screen (`AuthenticatorLoginScreen`) since it's a
/// genuinely different backend endpoint, not just a copy variant of this
/// one.
class TfaChallengeScreen extends ConsumerStatefulWidget {
  const TfaChallengeScreen({super.key, required this.args});
  final TfaChallengeArgs args;

  @override
  ConsumerState<TfaChallengeScreen> createState() => _TfaChallengeScreenState();
}

class _TfaChallengeScreenState extends ConsumerState<TfaChallengeScreen> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;
  bool _isResending = false;
  int _cooldown = _resendCooldownSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = _resendCooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _showMessage(l10n.commonRequiredField, isError: true);
      return;
    }

    setState(() => _isVerifying = true);
    final result = await ref
        .read(authRepositoryProvider)
        .validateTfaCode(
          userId: widget.args.userId,
          code: code,
          challengeToken: widget.args.challengeToken,
        );
    if (!mounted) return;
    setState(() => _isVerifying = false);

    switch (result) {
      case ApiSuccess(data: final token) when token.isNotEmpty:
        await completeAuthAndNavigate(
          context,
          ref,
          accessToken: token,
          userId: widget.args.userId,
        );
      case ApiSuccess():
        _showMessage(l10n.commonSomethingWentWrong, isError: true);
      case ApiError(:final failure):
        _showMessage(failure.debugMessage, isError: true);
    }
  }

  Future<void> _resend() async {
    if (_cooldown > 0) return;
    setState(() => _isResending = true);
    await ref
        .read(authRepositoryProvider)
        .resendTfaCode(
          userId: widget.args.userId,
          resendMethod: widget.args.mfaProviderType ?? 'Email',
        );
    if (!mounted) return;
    setState(() => _isResending = false);
    _showMessage(AppLocalizations.of(context).verifyResendCode);
    _startCooldown();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tfaTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.mark_email_read_outlined, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tfaSubtitleEmail,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (widget.args.identifierHint?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 4),
                    Text(
                      widget.args.identifierHint!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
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
                    label: _cooldown > 0
                        ? l10n.tfaResendCodeCooldown(_cooldown)
                        : l10n.tfaResendCode,
                    isLoading: _isResending,
                    variant: AppButtonVariant.ghost,
                    onPressed: _cooldown > 0 ? null : _resend,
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
