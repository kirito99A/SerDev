import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account_settings/presentation/screens/account_archive_screen.dart';
import '../../features/account_settings/presentation/screens/account_history_detail_screen.dart';
import '../../features/account_settings/presentation/screens/identity_history_detail_screen.dart';
import '../../features/account_settings/presentation/screens/password_history_detail_screen.dart';
import '../../features/account_settings/presentation/screens/account_home_screen.dart';
import '../../features/account_settings/presentation/screens/password_management_screen.dart';
import '../../features/account_settings/presentation/screens/personal_information_screen.dart';
import '../../features/account_settings/presentation/screens/security_settings_screen.dart';
import '../../features/auth/presentation/screens/authenticator_login_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/passkey_login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/tfa_challenge_screen.dart';
import '../../features/auth/presentation/screens/verify_email_screen.dart';
import '../../features/connections/presentation/screens/connections_screen.dart';
import '../../features/demo/presentation/screens/demo_dashboard_screen.dart';
import '../../features/demo/presentation/screens/role_selection_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/application/profile_providers.dart';
import '../../features/profile/presentation/screens/create_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/posts/presentation/screens/posts_screen.dart';
import '../../features/posts/presentation/pages/post_details_screen.dart';
import '../../features/posts/data/post.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/projects/presentation/pages/projects_screen.dart';
import '../../features/session/application/session_controller.dart';
import '../../features/session/application/session_state.dart';
import '../../features/session/presentation/screens/active_sessions_screen.dart';
import '../../features/session/presentation/splash_screen.dart';
import '../../features/shell/presentation/main_shell.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const verifyEmail = '/verify-email';
  static const tfaChallenge = '/tfa-challenge';
  static const createProfile = '/profile/create';
  static const home = '/';
  static const posts = '/posts';
  static const search = '/search';
  static const projects = '/projects';
  static const postDetails = '/posts/details';
  static const searchResults = '/search/results';
  static const connections = '/connections';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const sessions = '/sessions';
  static const passkeyLogin = '/passkey-login';
  static const authenticatorLogin = '/authenticator-login';
  static const account = '/account';
  static const personalInformation = '/account/personal-information';
  static const securitySettings = '/account/security-settings';
  static const passwordManagement = '/account/password-management';
  static const accountArchive = '/account/archive';
  static const accountArchiveHistory = '/account/archive/history';
  static const identityArchiveHistory = '/account/archive/identity-history';
  static const passwordArchiveHistory = '/account/archive/password-history';
  static const roleSelection = '/role-select';
  static const demoDashboard = '/demo-dashboard';

  /// A read-only view of someone else's profile — pushed on top of the
  /// shell (keeps its own back button) rather than nested inside it.
  static String viewProfile(String profileId) => '/profile/$profileId';
}

final _authRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.verifyEmail,
  AppRoutes.tfaChallenge,
  AppRoutes.passkeyLogin,
  AppRoutes.authenticatorLogin,
};

/// Reachable regardless of session state — a QA/navigation hub, not part
/// of the auth flow, so it neither forces a login nor gets kicked away
/// once one exists. `roleSelection` is here for two separate reasons: it's
/// still the app's unauthenticated front door (reached that way via the
/// redirect block below, same as before), *and* — matching the reference
/// site's own top bar, whose GitHub mark opens this same role switcher
/// while logged in — `BrandTopBar`'s GitHub icon pushes it directly, which
/// would otherwise immediately get bounced back to `/account` by the
/// authenticated-session redirect further down.
final _publicAnywhereRoutes = {
  AppRoutes.demoDashboard,
  AppRoutes.roleSelection,
};

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _SessionRefreshListenable(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.posts,
    refreshListenable: notifier,
    redirect: (context, state) async {
      final session = ref.read(sessionControllerProvider);
      final path = state.matchedLocation;

      if (_publicAnywhereRoutes.contains(path)) return null;

      if (session is SessionBootstrapping) {
        return path == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (session is SessionUnauthenticated) {
        // The demo role picker is this app's front door — the real
        // email/password login (`/login`) stays fully wired and
        // deep-linkable, it's just no longer where an unauthenticated
        // launch lands by default. (`roleSelection` itself is already
        // handled by the `_publicAnywhereRoutes` check above.)
        return _authRoutes.contains(path) ? null : AppRoutes.roleSelection;
      }
      // Authenticated: keep users out of splash/auth screens. (Not
      // `roleSelection` — that's in `_publicAnywhereRoutes` above, since
      // `BrandTopBar`'s GitHub icon pushes it while logged in too, matching
      // the reference site's own top bar.)
      if (path == AppRoutes.splash || _authRoutes.contains(path)) {
        return AppRoutes.posts;
      }

      // Authenticated but no profile yet. `completeAuthAndNavigate`
      // already checks this right after an interactive login, but that
      // doesn't cover relaunching the app with an already-stored token
      // from a previous, still-incomplete signup — verified live: that
      // path skipped the check entirely and landed on the Feed/shell,
      // which then failed outright (the feed endpoint 401s without a
      // completed profile). Gate every protected route here instead so
      // both paths agree.
      if (path != AppRoutes.createProfile) {
        bool hasProfile;
        try {
          hasProfile = await ref.read(myProfileProvider.future) != null;
        } catch (_) {
          hasProfile = true; // fail open on a transient/unrelated error
        }
        if (!hasProfile) return AppRoutes.createProfile;
      }

      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.postDetails,
        builder: (_, state) => PostDetailsScreen(post: state.extra as Post),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, state) =>
            VerifyEmailScreen(args: state.extra as VerifyEmailArgs),
      ),
      GoRoute(
        path: AppRoutes.tfaChallenge,
        builder: (_, state) =>
            TfaChallengeScreen(args: state.extra as TfaChallengeArgs),
      ),
      GoRoute(
        path: AppRoutes.passkeyLogin,
        builder: (_, _) => const PasskeyLoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.authenticatorLogin,
        builder: (_, state) => AuthenticatorLoginScreen(
          args: state.extra as AuthenticatorLoginArgs,
        ),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (_, _) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.demoDashboard,
        builder: (_, _) => const DemoDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.createProfile,
        builder: (_, _) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: '/profile/:id',
        builder: (_, state) =>
            ProfileScreen(profileId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.sessions,
        builder: (_, _) => const ActiveSessionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (_, _) => const AccountHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.personalInformation,
        builder: (_, _) => const PersonalInformationScreen(),
      ),
      GoRoute(
        path: AppRoutes.securitySettings,
        builder: (_, _) => const SecuritySettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.passwordManagement,
        builder: (_, _) => const PasswordManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountArchive,
        builder: (_, _) => const AccountArchiveScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountArchiveHistory,
        builder: (_, _) => const AccountHistoryDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.identityArchiveHistory,
        builder: (_, _) => const IdentityHistoryDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.passwordArchiveHistory,
        builder: (_, _) => const PasswordHistoryDetailScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, _) => const PostsScreen()),
          GoRoute(
            path: AppRoutes.posts,
            builder: (_, _) => const PostsScreen(),
          ),
          GoRoute(
            path: AppRoutes.projects,
            builder: (_, _) => const ProjectsScreen(),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (_, _) => const SearchScreen(),
          ),
          GoRoute(
            path: AppRoutes.searchResults,
            builder: (_, state) =>
                SearchResultsScreen(query: state.extra as String? ?? ''),
          ),
          GoRoute(
            path: AppRoutes.connections,
            builder: (_, _) => const ConnectionsScreen(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});

/// Bridges Riverpod state changes into the [Listenable] go_router expects
/// for `refreshListenable`.
class _SessionRefreshListenable extends ChangeNotifier {
  _SessionRefreshListenable(Ref ref) {
    _sub = ref.listen<SessionState>(
      sessionControllerProvider,
      (_, _) => notifyListeners(),
    );
  }

  late final ProviderSubscription<SessionState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
