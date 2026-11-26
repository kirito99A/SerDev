import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/providers/global_loader_provider.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_custom_loader.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../session/application/session_controller.dart';
import '../../../session/application/session_state.dart';
import '../../application/account_settings_providers.dart';
import '../../data/account_settings_models.dart';
import '../widgets/account_settings_scaffold.dart';

/// Ported line-by-line from SNS.Web's `personal-information.html`/`.css`:
/// a left "General Information" card of bordered field boxes (each with an
/// inline "Change" action) and a right "Account Overview" card of stacked
/// label/icon-value pairs — both single-column on mobile, matching the
/// reference's own `@media (max-width: 768px)` collapse.
class PersonalInformationScreen extends ConsumerStatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  ConsumerState<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends ConsumerState<PersonalInformationScreen> {
  UserInformation? _info;
  ApiFailure? _failure;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failure = null);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .getUserInformation();
    if (!mounted) return;
    switch (result) {
      case ApiSuccess(:final data):
        setState(() => _info = data);
      case ApiError(:final failure):
        setState(() => _failure = failure);
    }
  }

  Future<void> _editUsername() async {
    final l10n = AppLocalizations.of(context);
    final info = _info;
    if (info == null) return;
    final controller = TextEditingController(text: info.userName);
    final newValue = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.personalInformationUsername),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (newValue == null || newValue.isEmpty || newValue == info.userName) {
      return;
    }
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .updateUsername(newValue);
    if (!mounted) return;
    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      _showError(failure);
    }
  }

  Future<void> _editEmail() async {
    final info = _info;
    if (info == null) return;
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EmailChangeSheet(currentEmail: info.email),
    );
    if (changed ?? false) _load();
  }

  Future<void> _editLanguage() async {
    final l10n = AppLocalizations.of(context);
    final info = _info;
    if (info == null) return;
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.personalInformationLanguage),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('Arabic'),
            child: Text(l10n.commonLanguageArabic),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('English'),
            child: Text(l10n.commonLanguageEnglish),
          ),
        ],
      ),
    );
    if (selected == null || selected == info.preferredLanguage) return;

    // The global `AppCustomLoader` overlay covers both the API round-trip
    // and the locale switch below — a language change touches every screen
    // at once, so this is exactly the "page transition"-scale loading state
    // it's meant for, not a small inline spinner.
    final result = await ref
        .read(globalLoaderProvider.notifier)
        .wrap(
          message: l10n.personalInformationLanguageLoading,
          () => ref
              .read(accountSettingsRepositoryProvider)
              .updatePreferredLanguage(selected),
        );
    if (!mounted) return;
    if (result is ApiSuccess) {
      // Switches the app's own locale (RTL/LTR + every ARB string) to match
      // — not just this screen's display — and persists it via
      // `LocaleController.setLocale`, independent of the device's system
      // locale. `MaterialApp.router` watches `localeControllerProvider` at
      // the root, so this rebuilds the whole app immediately.
      await ref
          .read(localeControllerProvider.notifier)
          .setLocale(Locale(selected == 'Arabic' ? 'ar' : 'en'));
      _load();
    } else if (result case ApiError(:final failure)) {
      _showError(failure);
    }
  }

  void _showError(ApiFailure failure) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(failure.debugMessage)));
  }

  String _roleLabel(AppLocalizations l10n, String roleName) {
    final normalized = roleName.toLowerCase();
    if (normalized.contains('admin')) return l10n.roleAdministrator;
    if (normalized.contains('moderat')) return l10n.roleModerator;
    if (normalized.contains('support')) return l10n.roleSupportStaff;
    if (normalized.contains('ghost') || normalized.contains('delet')) {
      return l10n.roleGhostMode;
    }
    if (normalized.contains('user')) return l10n.roleStandardUser;
    return roleName;
  }

  String _languageLabel(AppLocalizations l10n, String languageName) {
    final normalized = languageName.toLowerCase();
    if (normalized.startsWith('ar')) return l10n.commonLanguageArabic;
    if (normalized.startsWith('en')) return l10n.commonLanguageEnglish;
    return languageName;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AccountSettingsScaffold(
      section: AccountSettingsSection.personalInformation,
      title: l10n.personalInformationTitle,
      subtitle: l10n.personalInformationPageSubtitle,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final info = _info;
    if (info == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return const Center(child: AppCustomLoader(size: 72));
    }

    // `.content-grid`: single column under 768px — this screen only ever
    // renders at phone width, so the two cards simply stack.
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s4),
      children: [
        _InfoCard(
          title: l10n.personalInformationGeneralInfo,
          children: [
            _FieldGroup(
              label: l10n.personalInformationUsername,
              value: info.userName,
              onChange: _editUsername,
            ),
            _FieldGroup(
              label: l10n.personalInformationEmail,
              value: info.email,
              onChange: _editEmail,
            ),
            _FieldGroup(
              label: l10n.personalInformationLanguage,
              value: _languageLabel(l10n, info.preferredLanguage),
              onChange: _editLanguage,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s6),
        _InfoCard(
          title: l10n.personalInformationAccountOverview,
          showTitleDivider: true,
          children: [
            _OverviewItem(
              label: l10n.personalInformationRole,
              value: _roleLabel(l10n, info.roleName),
              icon: Icons.badge_outlined,
            ),
            _OverviewItem(
              label: l10n.personalInformationLastPasswordChange,
              value: info.lastPasswordChange == null
                  ? '—'
                  : DateFormat('y/M/d').format(info.lastPasswordChange!),
              icon: Icons.history,
            ),
            _OverviewItem(
              label: l10n.personalInformationPrimaryLocation,
              value: info.location ?? '—',
              icon: Icons.place_outlined,
            ),
            _OverviewItem(
              label: l10n.personalInformationLastActiveLocation,
              value: info.lastActiveLocation ?? '—',
              icon: Icons.my_location_outlined,
            ),
            _PrivacyStatusItem(
              label: l10n.personalInformationDataPrivacyStatus,
              value: info.hasActiveDataDownloadRequest
                  ? l10n.personalInformationExportPending
                  : l10n.personalInformationExportIdle,
            ),
          ],
        ),
      ],
    );
  }
}

/// `.info-card`: bordered card, radius-lg, shadow-sm, padding spacing-6,
/// column with spacing-6 between the title and its content.
class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.children,
    this.showTitleDivider = false,
  });

  final String title;
  final List<Widget> children;
  final bool showTitleDivider;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Container(
      decoration: BoxDecoration(
        color: scheme.bgCard,
        border: Border.all(color: scheme.border),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          if (showTitleDivider) ...[
            const SizedBox(height: AppSpacing.s4),
            Divider(height: 1, color: scheme.border),
          ],
          const SizedBox(height: AppSpacing.s6),
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s5),
            child,
          ],
        ],
      ),
    );
  }
}

/// `.field-group` + `.field-control`: a small label above a bordered,
/// space-between row holding the value and a "‹ Change" action.
class _FieldGroup extends StatelessWidget {
  const _FieldGroup({required this.label, required this.value, this.onChange});
  final String label;
  final String value;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 13, color: scheme.textSecondary),
        ),
        const SizedBox(height: AppSpacing.s3),
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: scheme.bgMain,
            border: Border.all(color: scheme.border),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: scheme.textPrimary,
                  ),
                ),
              ),
              if (onChange != null)
                TextButton(
                  onPressed: onChange,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.personalInformationChange,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(Icons.chevron_left, size: 16),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// `.overview-item`: a small uppercase label above an icon + value row.
class _OverviewItem extends StatelessWidget {
  const _OverviewItem({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: scheme.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, color: scheme.textPrimary),
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Icon(icon, size: 20, color: scheme.textSecondary),
          ],
        ),
      ],
    );
  }
}

/// `.privacy-status-badge`: a soft primary-tinted pill row.
class _PrivacyStatusItem extends StatelessWidget {
  const _PrivacyStatusItem({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label.toUpperCase(),
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: scheme.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(fontSize: 13, color: scheme.textSecondary),
              ),
              const SizedBox(width: AppSpacing.s3),
              const Icon(
                Icons.gpp_good_outlined,
                size: 20,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Two-step modal bottom sheet mirroring SNS.Web's separate
/// `InitialEmailChange`/`VerifyEmailChange` pages: enter + validate the new
/// address, then confirm the OTP sent to it. Pops `true` once the change is
/// confirmed so the caller knows to reload.
class _EmailChangeSheet extends ConsumerStatefulWidget {
  const _EmailChangeSheet({required this.currentEmail});
  final String currentEmail;

  @override
  ConsumerState<_EmailChangeSheet> createState() => _EmailChangeSheetState();
}

class _EmailChangeSheetState extends ConsumerState<_EmailChangeSheet> {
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
        .initiateEmailChange(_emailController.text.trim());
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
              ? l10n.personalInformationEmailInUse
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
        .verifyEmailChange(
          userId: userId,
          token: token,
          code: _codeController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    switch (result) {
      case ApiSuccess(:final data):
        // The backend re-issues tokens once the email changes — keep the
        // session current instead of leaving a stale one in storage.
        final newToken = data['token']?.toString();
        final session = ref.read(sessionControllerProvider);
        if (newToken != null &&
            newToken.isNotEmpty &&
            session is SessionAuthenticated) {
          await ref
              .read(sessionControllerProvider.notifier)
              .setAuthenticated(accessToken: newToken, userId: session.userId);
        }
        if (!mounted) return;
        _showSnack(l10n.personalInformationEmailChangeSuccess);
        Navigator.of(context).pop(true);
      case ApiError(:final failure):
        _showSnack(failure.debugMessage);
    }
  }

  Future<void> _resend() async {
    if (!_canResend) return;
    setState(() => _canResend = false);
    final result = await ref
        .read(accountSettingsRepositoryProvider)
        .resendEmailChangeCode();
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
            l10n.personalInformationChangeEmailTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.s4),
          AppTextField(
            controller: _emailController,
            label: l10n.personalInformationNewEmailLabel,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              final value = v?.trim() ?? '';
              if (value.isEmpty) return l10n.commonRequiredField;
              if (!_emailRegex.hasMatch(value)) return l10n.commonInvalidEmail;
              if (value.toLowerCase() == widget.currentEmail.toLowerCase()) {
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
