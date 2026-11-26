import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../data/auth_api.dart';
import '../data/auth_repository.dart';

final authApiProvider = Provider((ref) => AuthApi(ref.watch(dioProvider)));

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(authApiProvider)),
);
