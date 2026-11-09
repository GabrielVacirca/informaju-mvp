import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/feedback_detalhes.dart';

void main() {
  testWidgets('FeedbackDetalhes.naoEncontrado deve renderizar mensagem de serviço indisponível e botão voltar', (tester) async {
    bool voltou = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedbackDetalhes.naoEncontrado(onVoltar: () => voltou = true),
        ),
      ),
    );

    expect(find.text('Serviço não disponível para consulta'), findsOneWidget);
    expect(find.textContaining('As informações deste serviço não estão disponíveis para consulta no momento.'), findsOneWidget);
    expect(find.text('Voltar aos resultados da busca'), findsOneWidget);

    await tester.tap(find.text('Voltar aos resultados da busca'));
    expect(voltou, isTrue);
  });

  testWidgets('FeedbackDetalhes.erro deve renderizar botão de tentar novamente', (tester) async {
    bool tentou = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FeedbackDetalhes.erro(
            mensagem: 'Erro de conexão.',
            onTentarNovamente: () => tentou = true,
            onVoltar: () {},
          ),
        ),
      ),
    );

    expect(find.text('Erro de conexão.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    expect(tentou, isTrue);
  });
}
