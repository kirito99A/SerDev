// Smoke test: the app boots without throwing and lands on a splash/login
// screen when there's no stored session.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:syrian_devs_app/app.dart';

void main() {
  testWidgets('App boots and renders a scaffold', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: SyrianDevsApp()),
    );
    await tester.pump();

    expect(find.byType(Scaffold), findsWidgets);
  });
}
