import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../profile/data/profile_models.dart';
import '../../../session/application/session_controller.dart';

class PostsDrawer extends ConsumerWidget {
  const PostsDrawer({super.key, this.profile});

  final ProfileBase? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = profile?.fullName.isNotEmpty == true
        ? profile!.fullName
        : 'John Doe';
    final jobTitle = profile?.specialization?.isNotEmpty == true
        ? profile!.specialization!
        : 'Software Engineer';

    return Drawer(
      child: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  jobTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          AppAvatar(
                            radius: 24,
                            imageUrl: profile?.profilePictureUrl,
                            fallbackText: name,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              const SizedBox(height: 12),
              _DrawerItem(
                icon: Icons.person_outline,
                label: 'الملف الشخصي',
                onTap: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.profile);
                },
              ),
              _DrawerItem(
                icon: Icons.settings_outlined,
                label: 'إعدادات الحساب',
                onTap: () {
                  Navigator.pop(context);
                  context.push(AppRoutes.account);
                },
              ),
              _DrawerItem(
                icon: Icons.logout,
                label: 'تسجيل الخروج',
                onTap: () async {
                  Navigator.pop(context);
                  await ref.read(sessionControllerProvider.notifier).logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    leading: Icon(icon, color: AppColors.light.textPrimary),
    title: Text(label, textAlign: TextAlign.right),
    onTap: onTap,
  );
}
