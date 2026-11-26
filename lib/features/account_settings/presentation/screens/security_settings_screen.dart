import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../application/account_settings_providers.dart';
import '../../data/account_settings_models.dart';
import '../widgets/account_settings_scaffold.dart';

const _mfaProviders = ['Email', 'RecoveryEmail', 'AuthenticatorApp', 'Passkey'];

String _providerLabel(AppLocalizations l10n, String provider) =>
    switch (provider) {
      'Email' => l10n.securityProviderEmail,
      'RecoveryEmail' => l10n.securityProviderRecoveryEmail,
      'AuthenticatorApp' => l10n.securityAuthenticatorApp,
      'Passkey' => l10n.securityPasskeys,
      _ => provider,
    };

IconData _providerIcon(String provider) => switch (provider) {
  'Email' => Icons.mail_outline,
  'RecoveryEmail' => Icons.gpp_good_outlined,
  'AuthenticatorApp' => Icons.qr_code_scanner_outlined,
  'Passkey' => Icons.key_outlined,
  _ => Icons.circle_outlined,
};

/// Ported line-by-line from SNS.Web's `user-security-settings.html`/`.css`:
/// four `.security-card`s (MFA, Account Access, Communication Preferences,
/// Status Details), each with its own header icon and either bordered
/// "settings-block" rows (MFA) or divided "settings-row" rows (the rest).
class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState
    extends ConsumerState<SecuritySettingsScreen> {
  UserSecurityDetails? _details;
  ApiFailure? _failure;
  bool _isBusy = false;

  // Controlled locally (rather than driven straight off `_details`) so a
  // failed provider change can snap the dropdown back to the last known-
  // good value instead of leaving it on whatever the user just picked.
  String? _selectedProvider;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// A provider can only be selected/enabled once the user has actually
  /// set it up — matches what `UserSecurityDetailsResult` reports, so this
  /// never has to guess ahead of a request that would otherwise 400/500
  /// server-side for an unconfigured provider.
  bool _isProviderAvailable(String provider, UserSecurityDetails details) =>
      switch (provider) {
        'Email' => true, // every account has a primary email
        'RecoveryEmail' => details.recoveryEmail?.isNotEmpty ?? false,
        'AuthenticatorApp' => details.isAuthenticatorAppLinked,
        'Passkey' => details.passkeysCount > 0,
        _ => false,
      };

  Future<void> _load() async {
    setState(() => _failure = null);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .getUserSecurityDetails();
    if (!mounted) return;
    switch (result) {
      case ApiSuccess(:final data):
        setState(() {
          _details = data;
          _selectedProvider = _mfaProviders.contains(data.mfaProvider)
              ? data.mfaProvider
              : null;
        });
      case ApiError(:final failure):
        setState(() => _failure = failure);
    }
  }

  Future<void> _changeProvider(String provider) async {
    final l10n = AppLocalizations.of(context);
    final details = _details;
    if (details == null) return;

    if (!_isProviderAvailable(provider, details)) {
      _showWarning(
        l10n.securityProviderNotSetUp(_providerLabel(l10n, provider)),
      );
      return; // dropdown keeps its previous (controlled) value
    }

    final previous = _selectedProvider;
    setState(() {
      _selectedProvider = provider; // optimistic
      _isBusy = true;
    });

    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .changeMfaProvider(provider);
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      setState(() => _selectedProvider = previous); // revert
      _showFriendlyError(failure);
    }
  }

  // Was a `DropdownButton` living in `ListTile.trailing`, which reliably
  // triggered a Flutter engine assertion — `!_debugDoingThisLayout` — on
  // this specific device (verified via `flutter attach` live logs), inside
  // a Card's clip/shadow render chain under the Impeller backend. A tap-to-
  // open picker sheet (the same pattern already used for enable/disable
  // elsewhere on this screen) avoids the buggy widget entirely.
  Future<void> _onChangeProviderTap() async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => _OptionPickerSheet(
        title: l10n.securityChooseProviderTitle,
        options: _mfaProviders
            .map((p) => (_providerIcon(p), _providerLabel(l10n, p), p))
            .toList(),
      ),
    );
    if (chosen == null || !mounted) return;
    _changeProvider(chosen);
  }

  Future<void> _onEnableTap() async {
    final l10n = AppLocalizations.of(context);
    final details = _details;
    if (details == null) return;
    final available = _mfaProviders
        .where((p) => _isProviderAvailable(p, details))
        .toList();
    if (available.isEmpty) {
      _showWarning(l10n.securityEnableMfaNeedsProvider);
      return;
    }
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => _OptionPickerSheet(
        title: l10n.securityChooseProviderTitle,
        options: available
            .map((p) => (_providerIcon(p), _providerLabel(l10n, p), p))
            .toList(),
      ),
    );
    if (chosen == null || !mounted) return;

    setState(() => _isBusy = true);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .enableMfa(chosen);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      _showFriendlyError(failure);
    }
  }

  Future<void> _onDisableTap() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.securityDisableMfaConfirmTitle,
      message: l10n.securityDisableMfaConfirmMessage,
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .disableMfa();
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      _showFriendlyError(failure);
    }
  }

  Future<void> _setUpAuthenticator() async {
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .initiateAuthenticatorRegistration();
    if (!mounted) return;
    switch (result) {
      case ApiSuccess(:final data):
        await _showAuthenticatorSetupDialog(data);
      case ApiError(:final failure):
        _showFriendlyError(failure);
    }
  }

  Future<void> _showAuthenticatorSetupDialog(AuthenticatorSetup setup) async {
    final l10n = AppLocalizations.of(context);
    final codeController = TextEditingController();
    final verified = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.securityAuthenticatorSetupTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.securityAuthenticatorSetupInstructions),
            const SizedBox(height: 8),
            SelectableText(
              setup.secretKey,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: codeController,
              hint: l10n.tfaCodeHint,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.tfaVerify),
          ),
        ],
      ),
    );
    if (verified != true || !mounted) return;
    final code = codeController.text.trim();
    if (code.isEmpty) return;
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .completeAuthenticatorRegistration(code);
    if (!mounted) return;
    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      _showFriendlyError(failure);
    }
  }

  Future<void> _removeAuthenticator() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.securityRemoveAuthenticator,
      message: l10n.securityRemoveAuthenticatorConfirm,
    );
    if (!confirmed || !mounted) return;
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .removeAuthenticatorApp();
    if (!mounted) return;
    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      _showFriendlyError(failure);
    }
  }

  Future<void> _onAuthenticatorRowTap() {
    final linked = _details?.isAuthenticatorAppLinked ?? false;
    return linked ? _removeAuthenticator() : _setUpAuthenticator();
  }

  Future<void> _editRecoveryEmail() async {
    final info = _details;
    if (info == null) return;
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _RecoveryEmailChangeSheet(currentEmail: info.recoveryEmail),
    );
    if (changed ?? false) _load();
  }

  Future<void> _changeCommunicationMethod() async {
    final l10n = AppLocalizations.of(context);
    final details = _details;
    if (details == null) return;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => _OptionPickerSheet(
        title: l10n.securityChooseMethodTitle,
        options: [
          (Icons.mail_outline, l10n.securityProviderEmail, 'Email'),
          (
            Icons.gpp_good_outlined,
            l10n.securityProviderRecoveryEmail,
            'RecoveryEmail',
          ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    if (chosen == 'RecoveryEmail' &&
        (details.recoveryEmail == null || details.recoveryEmail!.isEmpty)) {
      _showWarning(l10n.securityRecoveryEmailRequiredWarning);
      return;
    }
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .changeDefaultCommunicationMethod(chosen);
    if (!mounted) return;
    if (result is ApiSuccess) {
      _showSnack(l10n.securityCommunicationChangeSuccess);
      _load();
    } else if (result case ApiError(:final failure)) {
      _showFriendlyError(failure);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showWarning(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.warning),
    );
  }

  /// Never surfaces a raw status code / debug string here — a 409/500 (or
  /// anything else) from an MFA-management call always gets a plain-
  /// language explanation instead.
  void _showFriendlyError(ApiFailure failure) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (failure.kind) {
      ApiFailureKind.validation ||
      ApiFailureKind.forbidden => l10n.securityUpdateRejected,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSettingsScaffold(
      section: AccountSettingsSection.securitySettings,
      title: l10n.securitySettingsTitle,
      subtitle: l10n.securitySettingsPageSubtitle,
      // No longer wrapped in `ExcludeSemantics`: that was a workaround for
      // a Samsung accessibility-service crash (`!semantics.parentDataDirty`)
      // that's now fixed at the OS level (the offending services are
      // disabled). Verified live via `flutter attach`: `ExcludeSemantics`
      // had itself become the trigger for a *different* engine assertion
      // (`!_debugDoingThisLayout`) in this Card/ScrollView/Impeller render
      // chain, silently leaving the whole body unlaid-out (blank, no
      // visible error). Removing it restores normal rendering.
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(child: _buildBody(l10n)),
      ),
    );
  }

  // A safe, empty-state stand-in so the full card layout renders
  // immediately on first build instead of gating everything behind a bare
  // spinner while `_load()`'s request is still in flight.
  static const _fallbackDetails = UserSecurityDetails(
    isMfaEnabled: false,
    mfaProvider: 'None',
    isAuthenticatorAppLinked: false,
    defaultCommunicationMethod: 'Email',
    passkeysCount: 0,
    totalDevicesCount: 0,
    usedRecoveryCodesCount: 0,
    unusedRecoveryCodesCount: 0,
  );

  Widget _buildBody(AppLocalizations l10n) {
    final details = _details ?? _fallbackDetails;

    // Deliberately simple: plain Card/ListTile/Column primitives only — no
    // custom layout widgets — inside a SingleChildScrollView, so the
    // section is guaranteed to render regardless of API/loading state.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_details == null && _failure == null)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.s4),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          if (_failure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s4),
              child: _InlineErrorBanner(failure: _failure!, onRetry: _load),
            ),

          // Card 1 — المصادقة الثنائية (MFA)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardHeader(
                    icon: Icons.gpp_good_outlined,
                    title: l10n.securityMfaHeader,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityMfaStatus),
                    subtitle: Text(l10n.securityMfaStatusDesc),
                    trailing: AppButton(
                      label: details.isMfaEnabled
                          ? l10n.securityActionDisable
                          : l10n.securityActionEnable,
                      variant: details.isMfaEnabled
                          ? AppButtonVariant.delete
                          : AppButtonVariant.primary,
                      expand: false,
                      isLoading: _isBusy,
                      onPressed: details.isMfaEnabled
                          ? _onDisableTap
                          : _onEnableTap,
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityCurrentProvider),
                    subtitle: Text(l10n.securityCurrentProviderDesc),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: Text(
                            _selectedProvider != null
                                ? _providerLabel(l10n, _selectedProvider!)
                                : l10n.securityProviderNone,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(color: Theme.of(context).hintColor),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_left, size: 20),
                      ],
                    ),
                    onTap: _isBusy ? null : _onChangeProviderTap,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(
                        Icons.qr_code_scanner_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(l10n.securityAuthenticatorApp),
                    subtitle: Text(
                      details.isAuthenticatorAppLinked
                          ? l10n.securityAuthenticatorAppDesc
                          : l10n.securityAuthenticatorNotLinked,
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: _onAuthenticatorRowTap,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.s4),

          // Card 2 — الوصول إلى الحساب
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardHeader(
                    icon: Icons.key_outlined,
                    title: l10n.securityAccountAccessHeader,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityPasskeysRowTitle),
                    subtitle: Text(
                      l10n.securityPasskeysLinkedCount(details.passkeysCount),
                    ),
                    trailing: const Icon(Icons.chevron_left),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityRecoveryEmailRowTitle),
                    subtitle: Text(
                      (details.recoveryEmail?.isNotEmpty ?? false)
                          ? details.recoveryEmail!
                          : l10n.securityRecoveryEmailNotSet,
                    ),
                    trailing: const Icon(Icons.edit_outlined, size: 18),
                    onTap: _editRecoveryEmail,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityRecoveryCodesRowTitle),
                    subtitle: Text(
                      l10n.securityRecoveryCodesStatus(
                        details.usedRecoveryCodesCount,
                        details.unusedRecoveryCodesCount,
                      ),
                      style:
                          details.unusedRecoveryCodesCount <= 2 ||
                              details.usedRecoveryCodesCount > 0
                          ? const TextStyle(color: AppColors.error)
                          : null,
                    ),
                    trailing: const Icon(Icons.chevron_left),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.s4),

          // Card 3 — تفضيلات الاتصال
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardHeader(
                    icon: Icons.mail_outline,
                    title: l10n.securityCommunicationHeader,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityDefaultMethodTitle),
                    subtitle: Text(
                      _providerLabel(l10n, details.defaultCommunicationMethod),
                    ),
                    trailing: AppButton(
                      label: l10n.personalInformationChange,
                      variant: AppButtonVariant.outlined,
                      expand: false,
                      onPressed: _changeCommunicationMethod,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.s4),

          // Card 4 — تفاصيل الحالة
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardHeader(
                    icon: Icons.info_outline,
                    title: l10n.securityStatusHeader,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityLastPasswordChangeLabel),
                    subtitle: Text(
                      details.lastPasswordChange == null
                          ? '—'
                          : DateFormat(
                              'y/M/d',
                            ).format(details.lastPasswordChange!),
                    ),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => context.push(AppRoutes.passwordManagement),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.securityRegisteredDevicesLabel),
                    subtitle: Text(
                      l10n.securityActiveDevicesCount(
                        details.totalDevicesCount,
                      ),
                    ),
                    trailing: const Icon(Icons.open_in_new, size: 18),
                    onTap: () => context.push(AppRoutes.sessions),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple icon + title row shared by all four cards.
class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown above the (still fully rendered) cards when the initial load — or
/// a retry — failed, instead of replacing the whole screen with a dead end.
class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.failure, required this.onRetry});
  final ApiFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              l10n.commonSomethingWentWrong,
              textAlign: TextAlign.right,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }
}

/// Ported from SNS.Web's `.provider-option` list used by both the "enable
/// MFA" and "change communication method" modals: a bottom sheet of
/// icon-circle + name + chevron rows, one per available option.
class _OptionPickerSheet extends StatelessWidget {
  const _OptionPickerSheet({required this.title, required this.options});
  final String title;
  final List<(IconData, String, String)> options;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s2,
                  vertical: AppSpacing.s3,
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final (icon, label, value) in options)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => Navigator.of(context).pop(value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                        vertical: AppSpacing.s3,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Text(
                              label,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(Icons.chevron_left),
                        ],
                      ),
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

/// Two-step modal bottom sheet mirroring SNS.Web's
/// `InitialRecoverEmailChange`/`VerifyRecoveryEmailChange`: set/change the
/// recovery email, then confirm the OTP sent to it. Unlike the primary
/// email flow, verifying a recovery email doesn't re-issue session tokens.
class _RecoveryEmailChangeSheet extends ConsumerStatefulWidget {
  const _RecoveryEmailChangeSheet({this.currentEmail});
  final String? currentEmail;

  @override
  ConsumerState<_RecoveryEmailChangeSheet> createState() =>
      _RecoveryEmailChangeSheetState();
}

class _RecoveryEmailChangeSheetState
    extends ConsumerState<_RecoveryEmailChangeSheet> {
  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  int _step = 0;
  bool _isSubmitting = false;
  bool _canResend = true;
  String? _pendingUserId;
  String? _pendingToken;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitEmail() async {
    final l10n = AppLocalizations.of(context);
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .initialRecoveryEmailChange(_emailController.text.trim());
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    switch (result) {
      case ApiSuccess(:final data):
        setState(() {
          _pendingUserId = data['userId']?.toString();
          _pendingToken = data['token']?.toString();
          _step = 1;
        });
      case ApiError(:final failure):
        _showSnack(
          failure.statusCode == 409
              ? l10n.securityRecoveryEmailInUse
              : failure.debugMessage,
        );
    }
  }

  Future<void> _submitCode() async {
    final l10n = AppLocalizations.of(context);
    if (!(_codeFormKey.currentState?.validate() ?? false)) return;
    final userId = _pendingUserId;
    final token = _pendingToken;
    if (userId == null || token == null) return;

    setState(() => _isSubmitting = true);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .verifyRecoveryEmailChange(
          userId: userId,
          token: token,
          code: _codeController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    switch (result) {
      case ApiSuccess():
        _showSnack(l10n.securityRecoveryEmailChangeSuccess);
        Navigator.of(context).pop(true);
      case ApiError(:final failure):
        _showSnack(failure.debugMessage);
    }
  }

  Future<void> _resend() async {
    final token = _pendingToken;
    if (!_canResend || token == null) return;
    setState(() => _canResend = false);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .resendRecoveryEmailChangeCode(token);
    if (!mounted) return;
    if (result is ApiSuccess) {
      _showSnack(
        AppLocalizations.of(context).personalInformationResendCodeSent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _step == 0 ? _buildEmailStep(l10n) : _buildCodeStep(l10n),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailStep(AppLocalizations l10n) {
    return Form(
      key: _emailFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.securityRecoveryEmailChangeTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            controller: _emailController,
            label: l10n.securityNewRecoveryEmailLabel,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              final value = v?.trim() ?? '';
              if (value.isEmpty) return l10n.commonRequiredField;
              if (!_emailRegex.hasMatch(value)) return l10n.commonInvalidEmail;
              if (value.toLowerCase() == widget.currentEmail?.toLowerCase()) {
                return l10n.commonInvalidEmail;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.s5),
          AppButton(
            label: l10n.personalInformationChangeEmailSubmit,
            isLoading: _isSubmitting,
            onPressed: _submitEmail,
          ),
        ],
      ),
    );
  }

  Widget _buildCodeStep(AppLocalizations l10n) {
    return Form(
      key: _codeFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.personalInformationVerifyEmailTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            l10n.personalInformationVerifyEmailSubtitle(
              _emailController.text.trim(),
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            controller: _codeController,
            label: l10n.personalInformationCodeLabel,
            keyboardType: TextInputType.number,
            validator: (v) => (v == null || v.trim().length != 6)
                ? l10n.commonRequiredField
                : null,
          ),
          const SizedBox(height: AppSpacing.s3),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _canResend ? _resend : null,
              child: Text(l10n.personalInformationResendCode),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: l10n.commonSave,
            isLoading: _isSubmitting,
            onPressed: _submitCode,
          ),
        ],
      ),
    );
  }
}
