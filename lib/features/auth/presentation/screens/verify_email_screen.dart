import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../application/auth_providers.dart';
import '../auth_navigation.dart';

class VerifyEmailArgs {
  const VerifyEmailArgs({
    required this.email,
    required this.userId,
    this.token,
  });

  final String email;
  final String userId;
  final String? token;
}

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, required this.args});
  final VerifyEmailArgs args;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;
  bool _isResending = false;

  // The verify-user challenge token is single-use — verified live: a
  // failed verify attempt invalidates it server-side, so resending swaps
  // this in for a fresh one rather than the (now-dead) value from
  // widget.args.
  late String? _token = widget.args.token;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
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
        .verifyUser(
          userId: widget.args.userId,
          code: code,
          token: _token ?? code,
        );
    if (!mounted) return;
    setState(() => _isVerifying = false);

    switch (result) {
      case ApiSuccess(data: final registration):
        _showMessage(l10n.verifySuccess);
        if (registration.accessToken != null &&
            registration.accessToken!.isNotEmpty) {
          await completeAuthAndNavigate(
            context,
            ref,
            accessToken: registration.accessToken!,
            userId: registration.userId,
          );
        } else if (mounted) {
          context.go(AppRoutes.login);
        }
      case ApiError(:final failure):
        _showMessage(_verifyErrorMessage(l10n, failure), isError: true);
    }
  }

  /// Two failure modes on this endpoint are now well understood live:
  /// - 404 ("Verification 404"): the code/token pair wasn't found — either
  ///   it expired, or (per the single-use-token behavior verified earlier)
  ///   a prior attempt already burned it.
  /// - 500: the backend's Redis-backed session creation blew up mid
  ///   verification (root-caused separately; a fix has been handed off).
  ///   Verified live that this *also* burns the challenge token even
  ///   though it failed, so the fix is the same either way: get a fresh
  ///   code via Resend rather than retrying the same one.
  /// Both point the user at the same recovery action instead of a raw
  /// status code. Anything else still shows the real debug detail, since
  /// that's not a case we have a canned explanation for yet.
  String _verifyErrorMessage(AppLocalizations l10n, ApiFailure failure) {
    return switch (failure.kind) {
      ApiFailureKind.notFound => l10n.verifyCodeExpiredOrInvalid,
      ApiFailureKind.tooManyRequests => l10n.verifyTooManyRequests,
      ApiFailureKind.server => l10n.verifyServerIssueRetry,
      _ => failure.debugMessage,
    };
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    // Clear immediately on tap, not just on success — the old code is a
    // dead value the moment resend is requested (a fresh one invalidates
    // it server-side either way), so leaving it in the field just invites
    // the user to resubmit a code that can no longer work.
    _codeController.clear();
    setState(() => _isResending = true);
    final result = await ref
        .read(authRepositoryProvider)
        .resendVerifyCode(userId: widget.args.userId);
    if (!mounted) return;
    setState(() => _isResending = false);

    switch (result) {
      case ApiSuccess(data: final registration):
        if (registration.token != null && registration.token!.isNotEmpty) {
          _token = registration.token;
        }
        _showMessage(l10n.verifyResendCode);
      case ApiError(:final failure):
        _showMessage(
          failure.kind == ApiFailureKind.tooManyRequests
              ? l10n.verifyTooManyRequests
              : failure.debugMessage,
          isError: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.verifyTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.mark_email_read_outlined, size: 56),
                  const SizedBox(height: 16),
                  Text(l10n.verifySubtitle, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(
                    widget.args.email,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _codeController,
                    hint: l10n.verifyCodeHint,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: l10n.verifyConfirm,
                    isLoading: _isVerifying,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: l10n.verifyResendCode,
                    isLoading: _isResending,
                    variant: AppButtonVariant.ghost,
                    onPressed: _resend,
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
