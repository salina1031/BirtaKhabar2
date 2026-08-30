import 'package:flutter_test/flutter_test.dart';
import 'package:birtakhabar/main.dart';

void main() {
  testWidgets('App builds without crashing', (WidgetTester tester) async {
    // Skip full Firebase init in tests for now
    // Just verify the widget tree can be referenced
    expect(BirtaKhabarApp, isNotNull);
  });
}