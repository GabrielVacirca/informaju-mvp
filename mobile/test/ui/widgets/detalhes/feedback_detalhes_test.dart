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

  testWidgets('FeedbackDetalhes nao deve cortar texto de botoes em 320dp com fonte em 200%', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: FeedbackDetalhes.erro(
                mensagem: 'Foram feitas muitas consultas em pouco tempo.',
                onTentarNovamente: () {},
                onVoltar: () {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.text('Voltar aos resultados'), findsOneWidget);
  });
}
