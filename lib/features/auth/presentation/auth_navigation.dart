import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../profile/application/profile_providers.dart';
import '../../session/application/session_controller.dart';

/// Persists the token/userId and routes to profile-creation or the shell
/// depending on whether the account already has a profile. Shared by
/// login, TFA-challenge, and email-verification success paths.
Future<void> completeAuthAndNavigate(
  BuildContext context,
  WidgetRef ref, {
  required String accessToken,
  required String userId,
}) async {
  await ref
      .read(sessionControllerProvider.notifier)
      .setAuthenticated(accessToken: accessToken, userId: userId);

  if (!context.mounted) return;

  var hasProfile = false;
  try {
    hasProfile = await ref.refresh(myProfileProvider.future) != null;
  } catch (_) {
    // Profile lookup failed for a reason other than "doesn't exist yet" —
    // fail open into the shell; ProfileScreen will surface the error.
    hasProfile = true;
  }

  if (!context.mounted) return;
  context.go(hasProfile ? AppRoutes.home : AppRoutes.createProfile);
}
