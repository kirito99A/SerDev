import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/account_settings_api.dart';
import '../data/account_settings_repository.dart';

final accountSettingsApiProvider = Provider(
  (ref) => AccountSettingsApi(ref.watch(dioProvider)),
);

final accountSettingsRepositoryProvider = Provider(
  (ref) => AccountSettingsRepository(ref.watch(accountSettingsApiProvider)),
);
