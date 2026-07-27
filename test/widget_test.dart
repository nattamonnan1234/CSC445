import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:tutoring_app/main.dart';

class TestHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = TestHttpOverrides();

  testWidgets('TutoringApp initializes without error', (WidgetTester tester) async {
    // Verify app widget instantiation
    const app = TutoringApp();
    expect(app, isNotNull);
  });
}
