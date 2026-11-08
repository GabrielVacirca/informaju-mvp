import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/cabecalho_acesso.dart';

void main() {
  testWidgets('CabecalhoAcesso deve exibir a logo institucional e o contexto Aracaju / SE', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: CabecalhoAcesso()),
      ),
    );

    expect(find.byType(CabecalhoAcesso), findsOneWidget);
    expect(find.text('Aracaju / SE'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
