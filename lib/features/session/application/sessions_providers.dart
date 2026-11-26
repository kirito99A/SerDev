import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sessions_repository.dart';
import 'session_controller.dart';

final sessionsRepositoryProvider = Provider(
  (ref) => SessionsRepository(ref.watch(sessionApiProvider)),
);
