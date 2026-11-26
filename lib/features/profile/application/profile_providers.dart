import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/providers/core_providers.dart';
import '../data/profile_api.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

final profileApiProvider = Provider(
  (ref) => ProfileApi(ref.watch(dioProvider)),
);

final profileRepositoryProvider = Provider(
  (ref) => ProfileRepository(ref.watch(profileApiProvider)),
);

/// The current user's own profile summary. `null` means "no profile yet" —
/// used to decide whether to route through the create-profile onboarding
/// step. Verified live: `Profiles/base` for a user with no profile yet
/// doesn't return 404, it returns **403** with
/// `{isSuccess:false, statusCode:{category:"User", code:4034}}` — this API
/// consistently overloads 403 for "doesn't exist for you yet" business
/// states (same pattern seen on Registeration), so both kinds count as
/// "no profile" here, not just the RFC-7807-flavored 404.
final myProfileProvider = FutureProvider<ProfileBase?>((ref) async {
  final result = await ref.watch(profileRepositoryProvider).getMyProfileBase();
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiError(
      failure: ApiFailure(
        kind: ApiFailureKind.notFound || ApiFailureKind.forbidden,
      ),
    ) =>
      null,
    ApiError(:final failure) => throw failure,
  };
});
