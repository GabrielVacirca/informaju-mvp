import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/feedback_busca.dart';

void main() {
  testWidgets('FeedbackBusca deve renderizar estado de carregando', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: FeedbackBusca.carregando()),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Buscando serviços, por favor aguarde...'), findsOneWidget);
  });

  testWidgets('FeedbackBusca deve renderizar estado sem correspondência', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: FeedbackBusca.semResultados(termo: 'inexistente')),
      ),
    );

    expect(find.textContaining('Não encontramos nenhum serviço com esse nome'), findsOneWidget);
    expect(find.textContaining('inexistente'), findsOneWidget);
  });

  testWidgets('FeedbackBusca deve renderizar estado de erro com botao de tentar novamente', (tester) async {
    bool tentouNovamente = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: FeedbackBusca.erro(
            onTentarNovamente: () => tentouNovamente = true,
          ),
        ),
      ),
    );

    expect(find.text('Tentar novamente'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    expect(tentouNovamente, isTrue);
  });
}
