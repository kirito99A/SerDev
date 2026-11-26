/// Top-level auth state the router and shell key off of.
sealed class SessionState {
  const SessionState();
}

/// Still checking secure storage for a stored token — shown as a splash.
class SessionBootstrapping extends SessionState {
  const SessionBootstrapping();
}

class SessionAuthenticated extends SessionState {
  const SessionAuthenticated(this.userId);
  final String userId;
}

class SessionUnauthenticated extends SessionState {
  const SessionUnauthenticated();
}
