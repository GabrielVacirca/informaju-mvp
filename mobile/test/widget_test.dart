import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/main.dart';

void main() {
  testWidgets('InformAju basic app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const InformAjuApp());
    expect(find.text('InformAju'), findsWidgets);
    expect(find.text('Guia de Serviços Públicos'), findsOneWidget);
  });
}
