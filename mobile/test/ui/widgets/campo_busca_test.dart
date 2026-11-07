import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/campo_busca.dart';

void main() {
  testWidgets('CampoBusca deve validar campo vazio e disparar onBuscar quando preenchido', (tester) async {
    String? termoBuscado;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: CampoBusca(
              onBuscar: (termo) => termoBuscado = termo,
            ),
          ),
        ),
      ),
    );

    expect(find.text('O que você está procurando?'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);

    // Clica em Buscar com campo vazio -> deve exibir mensagem de validação sem chamar callback
    await tester.tap(find.text('Buscar'));
    await tester.pump();
    expect(termoBuscado, isNull);
    expect(find.text('Por favor, digite o que você procura.'), findsOneWidget);

    // Digita "idoso" e clica em Buscar -> deve chamar callback
    await tester.enterText(find.byType(TextField), 'idoso');
    await tester.tap(find.text('Buscar'));
    await tester.pump();
    expect(termoBuscado, 'idoso');
  });
}
