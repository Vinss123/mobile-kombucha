import 'package:flutter_test/flutter_test.dart';
import 'package:kombucha_app/main.dart';

void main() {
  testWidgets('KombuchaApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KombuchaApp());
  });
}