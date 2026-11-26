import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/gen/app_localizations.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';

/// The `.auth-nav` brand bar ported from SNS.Web: a leading slot on the
/// physical left, the gradient site name centered, a GitHub mark on the
/// physical right — forced into that exact left-to-right order regardless
/// of the app's own text direction, so Arabic (RTL) renders identically to
/// the live reference screenshots (the reference itself doesn't mirror
/// this particular bar under RTL, unlike the rest of the layout).
///
/// [leading] varies per screen in the reference (hamburger on the main
/// settings shell, an `X` on the drawer, a `Logout` link on the demo role
/// switcher) — pass `null` for a plain 48px spacer.
class BrandTopBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandTopBar({super.key, this.leading});

  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = isDark ? AppColors.dark : AppColors.light;

    return Container(
      decoration: BoxDecoration(
        color: scheme.bgMain,
        border: Border(bottom: BorderSide(color: scheme.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                const SizedBox(width: 4),
                SizedBox(
                  height: 48,
                  child: Center(child: leading ?? const SizedBox(width: 48)),
                ),
                Expanded(
                  child: Center(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => context.go(AppRoutes.home),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.accent],
                          ).createShader(bounds),
                          child: Text(
                            l10n.appName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Image.asset(
                    'assets/icon/app_logo_launcher.png',
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  // Matches the reference's own top bar: the GitHub mark
                  // opens the role switcher ("اختر الدور"), not a repo
                  // link. Pushed (not `.go`) so back returns to whatever
                  // screen this was tapped from, including while already
                  // authenticated — `roleSelection` is in
                  // `_publicAnywhereRoutes` precisely so this doesn't get
                  // redirected straight back to `/account`.
                  onPressed: () => context.push(AppRoutes.roleSelection),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
