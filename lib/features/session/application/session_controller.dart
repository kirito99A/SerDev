import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/session_api.dart';
import 'session_state.dart';

final sessionApiProvider = Provider(
  (ref) => SessionApi(ref.watch(dioProvider)),
);

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Owns whether the app currently has a valid session. Bootstraps from
/// secure storage on startup (so a relaunch with a stored token skips the
/// login screen), and reacts to a 401 from anywhere in the app via
/// [authEventBusProvider] by logging the user out.
class SessionController extends Notifier<SessionState> {
  StreamSubscription<void>? _unauthorizedSub;

  @override
  SessionState build() {
    _unauthorizedSub = ref
        .watch(authEventBusProvider)
        .onUnauthorized
        .listen((_) => _forceLogout());
    ref.onDispose(() => _unauthorizedSub?.cancel());

    unawaited(_bootstrap());
    return const SessionBootstrapping();
  }

  Future<void> _bootstrap() async {
    final storage = ref.read(secureStorageServiceProvider);
    final token = await storage.readAccessToken();
    final userId = await storage.readUserId();
    if (token != null && token.isNotEmpty && userId != null) {
      state = SessionAuthenticated(userId);
    } else {
      state = const SessionUnauthenticated();
    }
  }

  Future<void> setAuthenticated({
    required String accessToken,
    required String userId,
  }) async {
    final storage = ref.read(secureStorageServiceProvider);
    await storage.saveAccessToken(accessToken);
    await storage.saveUserId(userId);
    state = SessionAuthenticated(userId);
  }

  Future<void> logout() async {
    try {
      await ref.read(sessionApiProvider).logout();
    } catch (_) {
      // Best-effort server-side revoke; local session is cleared regardless.
    }
    await _forceLogout();
  }

  Future<void> _forceLogout() async {
    await ref.read(secureStorageServiceProvider).clear();
    state = const SessionUnauthenticated();
  }
}
