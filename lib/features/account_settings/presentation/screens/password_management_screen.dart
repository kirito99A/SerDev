import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_checkbox.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';
import '../../application/account_settings_providers.dart';
import '../widgets/account_settings_scaffold.dart';

/// Mirrors SNS.Web's `ChangePassword` component: current/new/confirm
/// password fields, a single show-password checkbox for all three, a
/// client-side match check, and — on success — navigates to Security
/// Settings rather than staying on this screen.
class PasswordManagementScreen extends ConsumerStatefulWidget {
  const PasswordManagementScreen({super.key});

  @override
  ConsumerState<PasswordManagementScreen> createState() =>
      _PasswordManagementScreenState();
}

class _PasswordManagementScreenState
    extends ConsumerState<PasswordManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _showPassword = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.authPasswordsDontMatch)));
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    switch (result) {
      case ApiSuccess(:final data):
        // The backend re-issues tokens on a password change — keep the
        // session current with the fresh one instead of leaving a
        // now-stale token in storage.
        final token = data['token']?.toString();
        final session = ref.read(sessionControllerProvider);
        if (token != null &&
            token.isNotEmpty &&
            session is SessionAuthenticated) {
          await ref
              .read(sessionControllerProvider.notifier)
              .setAuthenticated(accessToken: token, userId: session.userId);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.passwordManagementSuccess)));
        context.go(AppRoutes.securitySettings);
      case ApiError(:final failure):
        final message = switch (failure.kind) {
          ApiFailureKind.unauthorized ||
          ApiFailureKind.validation => l10n.passwordManagementIncorrectCurrent,
          ApiFailureKind.server => l10n.securityUpdateFailedServer,
          ApiFailureKind.network => l10n.commonNoInternet,
          _ => l10n.commonSomethingWentWrong,
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSettingsScaffold(
      section: AccountSettingsSection.passwordManagement,
      title: l10n.passwordManagementTitle,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.passwordManagementSubtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      AppTextField(
                        controller: _currentPasswordController,
                        label: l10n.passwordManagementCurrentPassword,
                        obscureText: !_showPassword,
                        validator: (v) => (v == null || v.isEmpty)
                            ? l10n.commonRequiredField
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _newPasswordController,
                        label: l10n.passwordManagementNewPassword,
                        obscureText: !_showPassword,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return l10n.commonRequiredField;
                          }
                          if (v.length < 8) {
                            return l10n.passwordManagementMinLength;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _confirmPasswordController,
                        label: l10n.passwordManagementConfirmPassword,
                        obscureText: !_showPassword,
                        validator: (v) => (v == null || v.isEmpty)
                            ? l10n.commonRequiredField
                            : null,
                      ),
                      const SizedBox(height: 8),
                      AppCheckboxRow(
                        label: l10n.authShowPassword,
                        value: _showPassword,
                        onChanged: (v) => setState(() => _showPassword = v),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: l10n.passwordManagementSubmit,
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
