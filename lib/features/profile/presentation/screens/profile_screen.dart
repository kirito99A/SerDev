import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/providers/theme_mode_provider.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_custom_loader.dart';
import '../../../../core/widgets/app_refresh_indicator.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../connections/application/connections_providers.dart';
import '../../../session/application/session_controller.dart';
import '../../application/profile_providers.dart';
import '../../data/profile_models.dart';
import 'edit_basic_info_sheet.dart';
import 'edit_social_links_sheet.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  /// [profileId] is null for the "my profile" tab (own profile, editable).
  /// A non-null value renders a read-only public view of that profile —
  /// used when navigating here from Connections, Feed, or Notifications.
  const ProfileScreen({super.key, this.profileId});
  final String? profileId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  ProfileDetail? _detail;
  ApiFailure? _failure;
  bool _isLoading = true;
  bool _isUploadingAvatar = false;
  bool _isFollowPending = false;
  String? _localAvatarPath;

  bool get _isOwnProfile => widget.profileId == null;

  @override
  void initState() {
    super.initState();
    _restoreLocalAvatar();
    _load();
  }

  Future<void> _restoreLocalAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_avatarCacheKey);
    if (!mounted || path == null || path.isEmpty) return;
    setState(() => _localAvatarPath = path);
  }

  String get _avatarCacheKey {
    final profileId = widget.profileId ?? 'me';
    return 'profile_avatar_path_$profileId';
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _failure = null;
    });

    String targetId;
    ProfileBase? ownBase;
    if (_isOwnProfile) {
      // Await the future rather than reading `.value` synchronously — the
      // provider may not have resolved yet the moment this screen first
      // builds (e.g. Profile is the very first tab visited after login),
      // and a synchronous read would race ahead of it, silently treating
      // "not resolved yet" the same as "no profile" and rendering nothing.
      try {
        ownBase = await ref.read(myProfileProvider.future);
      } catch (_) {
        ownBase = null;
      }
      if (!mounted) return;
      final base = ownBase;
      if (base == null) {
        setState(() => _isLoading = false);
        return;
      }
      targetId = base.id;
    } else {
      targetId = widget.profileId!;
    }

    final result = await ref
        .read(profileRepositoryProvider)
        .getProfileById(targetId);
    if (!mounted) return;
    final base = ownBase;
    setState(() {
      _isLoading = false;
      switch (result) {
        case ApiSuccess(:final data):
          _detail = data;
        case ApiError(:final failure):
          // Own-profile detail lookup degrades to a minimal record built
          // from whatever `Profiles/base` already gave us (name/avatar/
          // specialization) instead of a hard error screen — bio, follower
          // counts, and social links just won't show. A public profile has
          // no such fallback data to degrade to, so it stays a hard error.
          if (base != null) {
            _detail = ProfileDetail(
              id: base.id,
              fullName: base.fullName,
              profilePictureUrl: base.profilePictureUrl,
              specialization: base.specialization,
              isViewerOwner: true,
            );
          }
          _failure = failure;
      }
    });
  }

  Future<void> _toggleFollow() async {
    final detail = _detail;
    if (detail == null || _isFollowPending) return;

    setState(() => _isFollowPending = true);
    final repo = ref.read(connectionsRepositoryProvider);
    final result = detail.isFollowedByViewer
        ? await repo.unfollow(detail.id)
        : await repo.follow(detail.id);
    if (!mounted) return;

    setState(() {
      _isFollowPending = false;
      if (result is ApiSuccess) {
        _detail = detail.copyWith(
          isFollowedByViewer: !detail.isFollowedByViewer,
        );
      }
    });
    if (result case ApiError(:final failure)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failure.detail ??
                AppLocalizations.of(context).commonSomethingWentWrong,
          ),
        ),
      );
    }
  }

  Future<void> _toggleBlock() async {
    final detail = _detail;
    if (detail == null) return;
    final l10n = AppLocalizations.of(context);

    final confirmed = await showAppConfirmDialog(
      context,
      title: detail.isBlockedByViewer
          ? l10n.profileUnblockUser
          : l10n.profileBlockUser,
      message: detail.isBlockedByViewer
          ? l10n.profileUnblockConfirm
          : l10n.profileBlockConfirm,
    );
    if (!confirmed || !mounted) return;

    final repo = ref.read(connectionsRepositoryProvider);
    final result = detail.isBlockedByViewer
        ? await repo.unblock(detail.id)
        : await repo.block(detail.id);
    if (!mounted) return;

    if (result is ApiSuccess) {
      setState(() {
        _detail = detail.copyWith(
          isBlockedByViewer: !detail.isBlockedByViewer,
          isFollowedByViewer: false,
        );
      });
    } else if (result case ApiError(:final failure)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.detail ?? l10n.commonSomethingWentWrong),
        ),
      );
    }
  }

  Future<void> _removeSkill(ProfileSkill skill) async {
    final result = await ref
        .read(profileRepositoryProvider)
        .removeSkill(skill.id);
    if (!mounted) return;
    if (result is ApiSuccess) {
      _load();
    } else if (result case ApiError(:final failure)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failure.detail ??
                AppLocalizations.of(context).commonSomethingWentWrong,
          ),
        ),
      );
    }
  }

  Future<void> _changeAvatar() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    final file = File(picked.path);
    setState(() {
      _localAvatarPath = file.path;
      _isUploadingAvatar = true;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_avatarCacheKey, file.path);

    final result = await ref
        .read(profileRepositoryProvider)
        .updateProfilePicture(file);
    if (!mounted) return;
    setState(() => _isUploadingAvatar = false);

    if (result is ApiSuccess) {
      ref.invalidate(myProfileProvider);
      _load();
    } else if (result case ApiError(:final failure)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failure.detail ??
                AppLocalizations.of(context).commonSomethingWentWrong,
          ),
        ),
      );
    }
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.profileLogout,
      message: l10n.profileLogoutConfirm,
    );
    if (confirmed) {
      await ref.read(sessionControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isOwnProfile ? l10n.navProfile : (_detail?.fullName ?? ''),
        ),
        actions: _isOwnProfile
            ? [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)]
            : (_detail == null
                  ? null
                  : [
                      PopupMenuButton<int>(
                        onSelected: (_) => _toggleBlock(),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 0,
                            child: Text(
                              _detail!.isBlockedByViewer
                                  ? l10n.profileUnblockUser
                                  : l10n.profileBlockUser,
                            ),
                          ),
                        ],
                      ),
                    ]),
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) return const Center(child: AppCustomLoader(size: 72));
    final detail = _detail;
    // Only show a hard error when we have nothing at all to render —
    // when the detail lookup fails but Profiles/base already gave us the
    // basics, _load() synthesizes a minimal ProfileDetail so the screen
    // stays useful instead of blocking entirely.
    if (detail == null) {
      if (_failure != null) {
        return ErrorView(failure: _failure!, onRetry: _load);
      }
      return const SizedBox.shrink();
    }

    return AppRefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_failure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.profileDetailUnavailable,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Center(
            child: GestureDetector(
              onTap: (_isOwnProfile && !_isUploadingAvatar)
                  ? _changeAvatar
                  : null,
              child: Stack(
                children: [
                  AppAvatar(
                    imageUrl: _localAvatarPath == null
                        ? detail.profilePictureUrl
                        : null,
                    fallbackText: detail.fullName,
                    radius: 44,
                  ),
                  if (_localAvatarPath != null)
                    CircleAvatar(
                      radius: 44,
                      backgroundImage: FileImage(File(_localAvatarPath!)),
                      onBackgroundImageError: (_, _) {},
                    ),
                  if (_isUploadingAvatar)
                    const Positioned.fill(
                      child: CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else if (_isOwnProfile)
                    PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.primary,
                        child: const Icon(
                          Icons.camera_alt,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            detail.fullName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (detail.specialization?.isNotEmpty ?? false)
            Text(
              detail.specialization!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary),
            ),
          if (detail.location?.isNotEmpty ?? false) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                const SizedBox(width: 4),
                Text(
                  detail.location!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatColumn(
                count: detail.followersCount,
                label: l10n.connectionsFollowersTab,
              ),
              _StatColumn(
                count: detail.followingsCount,
                label: l10n.connectionsFollowingTab,
              ),
            ],
          ),
          if (!_isOwnProfile) ...[
            const SizedBox(height: 16),
            if (detail.isBlockedByViewer)
              Text(
                l10n.profileYouBlockedThisUser,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.error),
              )
            else
              SizedBox(
                width: 160,
                child: OutlinedButton.icon(
                  onPressed: _isFollowPending ? null : _toggleFollow,
                  icon: _isFollowPending
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          detail.isFollowedByViewer
                              ? Icons.check
                              : Icons.person_add_alt_outlined,
                        ),
                  label: Text(
                    detail.isFollowedByViewer
                        ? l10n.connectionsFollowing
                        : l10n.connectionsFollow,
                  ),
                ),
              ),
          ],
          if (detail.bio?.isNotEmpty ?? false) ...[
            const SizedBox(height: 20),
            Text(detail.bio!, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 20),
          _SocialLinksRow(links: detail.socialLinks),
          if (detail.skills.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionLabel(text: l10n.profileSkillsTitle),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: detail.skills
                  .map(
                    (s) => Chip(
                      label: Text(
                        s.proficiencyLevel.isNotEmpty
                            ? '${s.skillName} · ${s.proficiencyLevel}'
                            : s.skillName,
                      ),
                      visualDensity: VisualDensity.compact,
                      onDeleted: _isOwnProfile ? () => _removeSkill(s) : null,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (detail.academicRecords.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionLabel(text: l10n.profileEducationTitle),
            const SizedBox(height: 8),
            ...detail.academicRecords.map(
              (r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  r.fieldOfStudy?.isNotEmpty ?? false
                      ? '${r.universityName} · ${r.fieldOfStudy}'
                      : r.universityName,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
          if (_isOwnProfile) ...[
            const SizedBox(height: 20),
            IntrinsicHeight(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => EditBasicInfoSheet(detail: detail),
                        );
                        _load();
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        l10n.profileEditTitle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) =>
                              EditSocialLinksSheet(links: detail.socialLinks),
                        );
                        _load();
                      },
                      icon: const Icon(Icons.link),
                      label: Text(
                        l10n.profileSocialLinksTitle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Divider(),
            const SizedBox(height: 8),
            const _SettingsSection(),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.count, required this.label});
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$count', style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SocialLinksRow extends StatelessWidget {
  const _SocialLinksRow({required this.links});
  final SocialLinks links;

  Future<void> _open(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url.startsWith('http') ? url : 'https://$url');
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final entries = <(IconData, String?)>[
      (Icons.code, links.gitHubUrl),
      (Icons.business_center_outlined, links.linkedInUrl),
      (Icons.alternate_email, links.xUrl),
      (Icons.facebook_outlined, links.facebookUrl),
      (Icons.link, links.website),
    ].where((e) => e.$2?.isNotEmpty ?? false).toList();

    if (entries.isEmpty) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      children: entries
          .map(
            (e) => IconButton(
              onPressed: () => _open(e.$2),
              icon: Icon(e.$1, color: AppColors.primary),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SettingsSection extends ConsumerWidget {
  const _SettingsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.language_outlined),
          title: Text(l10n.settingsLanguage),
          trailing: TextButton(
            onPressed: () =>
                ref.read(localeControllerProvider.notifier).toggle(),
            child: Text(l10n.languageSwitch),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.dark_mode_outlined),
          title: Text(l10n.settingsTheme),
          trailing: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_outlined),
              ),
            ],
            selected: {themeMode},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => ref
                .read(themeModeControllerProvider.notifier)
                .setThemeMode(selection.first),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.manage_accounts_outlined),
          title: Text(l10n.accountHomeTitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.account),
        ),
      ],
    );
  }
}
