// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:car_diagnostics_app/main.dart';
import 'package:car_diagnostics_app/core/i18n/app_strings.dart';

void main() {
  testWidgets('Get started screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const CarDiagnosticsApp());

    expect(find.text(AppStrings.getStarted), findsOneWidget);
    expect(find.text(AppStrings.signIn), findsOneWidget);
    expect(find.text(AppStrings.signUp), findsOneWidget);
  });
}
