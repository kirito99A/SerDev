import 'dart:async';

/// Decouples the network layer (which detects a 401) from the session
/// feature (which owns what "log the user out" means). The interceptor
/// only announces the event; `SessionController` in
/// `features/session` is the one listening and reacting.
class AuthEventBus {
  final _unauthorizedController = StreamController<void>.broadcast();

  Stream<void> get onUnauthorized => _unauthorizedController.stream;

  void notifyUnauthorized() => _unauthorizedController.add(null);

  void dispose() => _unauthorizedController.close();
}
