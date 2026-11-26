import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/connections_api.dart';
import '../data/connections_repository.dart';

final connectionsApiProvider = Provider(
  (ref) => ConnectionsApi(ref.watch(dioProvider)),
);

final connectionsRepositoryProvider = Provider(
  (ref) => ConnectionsRepository(ref.watch(connectionsApiProvider)),
);
