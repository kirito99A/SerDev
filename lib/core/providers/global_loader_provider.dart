import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ported from SNS.Web's `GlobalLoaderService`: a simple show/hide flag any
/// screen can flip to put the app-wide [AppCustomLoader.overlay] up, e.g.
/// during a language switch. `null` = hidden; otherwise holds the message
/// (if any) to show under the loader.
final globalLoaderProvider = NotifierProvider<GlobalLoaderController, String?>(
  GlobalLoaderController.new,
);

class GlobalLoaderController extends Notifier<String?> {
  @override
  String? build() => null;

  void show([String? message]) => state = message ?? '';

  void hide() => state = null;

  /// Wraps [task] with `show(message)`/`hide()`, hiding even if it throws.
  Future<T> wrap<T>(Future<T> Function() task, {String? message}) async {
    show(message);
    try {
      return await task();
    } finally {
      hide();
    }
  }
}
