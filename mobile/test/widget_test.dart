import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme/escala_texto_notifier.dart';
import 'package:informaju_mobile/main.dart';
import 'package:informaju_mobile/ui/screens/busca_servicos_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('InformAju basic app smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const InformAjuApp());
    expect(find.text('Encontre serviços públicos em Aracaju'), findsOneWidget);
    expect(find.text('Aracaju / SE'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);
  });

  testWidgets('InformAjuApp deve aplicar TextScaler dinamicamente ao clicar em A+ e A (CT-O4-09)', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final notifier = EscalaTextoNotifier();

    await tester.pumpWidget(InformAjuApp(escalaNotifier: notifier));

    BuildContext ctx = tester.element(find.byType(BuscaServicosScreen));
    expect(MediaQuery.textScalerOf(ctx).scale(16.0), closeTo(16.0, 0.01));

    await tester.tap(find.text('A+'));
    await tester.pumpAndSettle();
    ctx = tester.element(find.byType(BuscaServicosScreen));
    expect(MediaQuery.textScalerOf(ctx).scale(16.0), closeTo(18.4, 0.01));

    await tester.tap(find.text('A+'));
    await tester.pumpAndSettle();
    ctx = tester.element(find.byType(BuscaServicosScreen));
    expect(MediaQuery.textScalerOf(ctx).scale(16.0), closeTo(20.8, 0.01));

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    ctx = tester.element(find.byType(BuscaServicosScreen));
    expect(MediaQuery.textScalerOf(ctx).scale(16.0), closeTo(16.0, 0.01));
  });
}
