import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../application/auth_providers.dart';
import '../auth_navigation.dart';
import 'authenticator_login_screen.dart';
import 'tfa_challenge_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _showPassword = false;
  bool _rememberMe = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final l10n = AppLocalizations.of(context);
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text.trim();

    if (identifier.isEmpty || password.isEmpty) {
      _showMessage(l10n.commonRequiredField, isError: true);
      return;
    }

    setState(() => _isLoading = true);
    final result = await ref
        .read(authRepositoryProvider)
        .login(
          identifier: identifier,
          password: password,
          rememberMe: _rememberMe,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case ApiSuccess(data: final login):
        if (login.isSuspended) {
          _showMessage(
            l10n.accountSuspendedMessage(login.suspensionReason ?? ''),
            isError: true,
          );
          return;
        }
        if (login.needsTfaChallenge) {
          if (!mounted) return;
          // `with-authenticator-app` is a separate endpoint from the
          // email/recovery-email OTP challenge — it re-verifies by
          // identifier + TOTP code directly rather than a challenge
          // token, so it needs its own screen/args shape.
          if (login.mfaProviderType == 'AuthenticatorApp') {
            context.push(
              AppRoutes.authenticatorLogin,
              extra: AuthenticatorLoginArgs(userIdentifier: identifier),
            );
            return;
          }
          if (login.userId == null || login.challengeToken == null) {
            _showMessage(l10n.commonSomethingWentWrong, isError: true);
            return;
          }
          context.push(
            AppRoutes.tfaChallenge,
            extra: TfaChallengeArgs(
              userId: login.userId!,
              challengeToken: login.challengeToken!,
              mfaProviderType: login.mfaProviderType,
              identifierHint: identifier,
            ),
          );
          return;
        }
        if (login.accessToken == null || login.userId == null) {
          _showMessage(l10n.commonSomethingWentWrong, isError: true);
          return;
        }
        await completeAuthAndNavigate(
          context,
          ref,
          accessToken: login.accessToken!,
          userId: login.userId!,
        );
      case ApiError(:final failure):
        _showMessage(_loginErrorMessage(l10n, failure), isError: true);
    }
  }

  String _loginErrorMessage(AppLocalizations l10n, ApiFailure failure) =>
      switch (failure.kind) {
        ApiFailureKind.unauthorized ||
        ApiFailureKind.validation => 'اسم المستخدم أو كلمة المرور غير صحيحة',
        ApiFailureKind.network ||
        ApiFailureKind.server ||
        ApiFailureKind.methodNotAllowed =>
          'تعذر الاتصال بالخادم، يرجى المحاولة لاحقاً',
        _ => l10n.commonSomethingWentWrong,
      };

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TextButton.icon(
                    onPressed: () => context.push(AppRoutes.roleSelection),
                    icon: const Icon(Icons.dashboard_outlined, size: 18),
                    label: Text(l10n.authDemoEntry),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: const LanguageToggleButton(),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.appName,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.authWelcomeBack,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 28),
                            AppTextField(
                              controller: _identifierController,
                              label: l10n.authIdentifierLabel,
                              hint: l10n.authIdentifierHint,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.username],
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              controller: _passwordController,
                              label: l10n.authPasswordLabel,
                              hint: l10n.authPasswordHint,
                              obscureText: !_showPassword,
                              autofillHints: const [AutofillHints.password],
                            ),
                            const SizedBox(height: 8),
                            AppCheckboxRow(
                              label: l10n.authShowPassword,
                              value: _showPassword,
                              onChanged: (v) =>
                                  setState(() => _showPassword = v),
                            ),
                            AppCheckboxRow(
                              label: l10n.authRememberMe,
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v),
                            ),
                            const SizedBox(height: 16),
                            AppButton(
                              label: l10n.authSignIn,
                              isLoading: _isLoading,
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                _handleLogin();
                              },
                            ),
                            const SizedBox(height: 12),
                            AppButton(
                              label: l10n.passkeyLoginTitle,
                              variant: AppButtonVariant.outlined,
                              onPressed: () =>
                                  context.push(AppRoutes.passkeyLogin),
                            ),
                            const SizedBox(height: 20),
                            Row(children: const [Expanded(child: Divider())]),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _SocialLoginButton(
                                  icon: Icons.g_mobiledata,
                                  label: 'Google',
                                  onTap: () => _showMessage(
                                    l10n.authSocialLoginComingSoon,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _SocialLoginButton(
                                  icon: Icons.code,
                                  label: 'GitHub',
                                  onTap: () => _showMessage(
                                    l10n.authSocialLoginComingSoon,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                _SocialLoginButton(
                                  icon: Icons.facebook,
                                  label: 'Facebook',
                                  onTap: () => _showMessage(
                                    l10n.authSocialLoginComingSoon,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.authNoAccount,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.push(AppRoutes.register),
                                  child: Text(l10n.authRegisterNow),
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
            ),
          ],
        ),
      ),
    );
  }
}

/// No OAuth/social-login endpoint exists in the backend yet — this stays
/// a disabled "coming soon" affordance rather than a button that silently
/// does nothing or pretends to authenticate.
class _SocialLoginButton extends StatelessWidget {
  const _SocialLoginButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: IconButton.outlined(onPressed: onTap, icon: Icon(icon)),
    );
  }
}
