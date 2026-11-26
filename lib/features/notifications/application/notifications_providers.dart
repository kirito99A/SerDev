import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/notifications_api.dart';
import '../data/notifications_repository.dart';

final notificationsApiProvider = Provider(
  (ref) => NotificationsApi(ref.watch(dioProvider)),
);

final notificationsRepositoryProvider = Provider(
  (ref) => NotificationsRepository(ref.watch(notificationsApiProvider)),
);
