import 'package:flutter_test/flutter_test.dart';
import 'package:terlinet_controle_de_gastos/main.dart';

void main() {
  testWidgets('TerlineTApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TerlineTApp());

    // Verify that splash screen loads
    expect(find.text('TerlineT'), findsOneWidget);
  });
}
