// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_cancionero/app_dependencies.dart';
import 'package:flutter_cancionero/main.dart';

void main() {
  testWidgets('App renders main navigation', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MiCancioneroApp(dependencies: AppDependencies.fake()),
    );

    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Misas'), findsOneWidget);
    expect(find.text('Canciones'), findsOneWidget);
    expect(find.text('Cuenta'), findsOneWidget);
  });
}
