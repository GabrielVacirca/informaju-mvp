import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/bloco_publicado.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/bloco_conteudo.dart';

void main() {
  testWidgets('BlocoConteudo deve renderizar documentos com marcadores legíveis', (tester) async {
    const bloco = BlocoPublicado(
      tipo: TipoBlocoPublicado.documentosRequisitos,
      itens: [
        ItemPublicado(itemId: '1', ordem: 1, texto: 'Documento de identidade com foto.'),
        ItemPublicado(itemId: '2', ordem: 2, texto: 'Comprovante de residência.'),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocoConteudo(bloco: bloco),
          ),
        ),
      ),
    );

    expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
    expect(find.text('Documento de identidade com foto.'), findsOneWidget);
    expect(find.text('Comprovante de residência.'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNWidgets(2));
  });

  testWidgets('BlocoConteudo deve renderizar etapas com numeração ordenada', (tester) async {
    const bloco = BlocoPublicado(
      tipo: TipoBlocoPublicado.etapas,
      itens: [
        ItemPublicado(itemId: '1', ordem: 1, texto: 'Passo 1: Vá ao CRAS.'),
        ItemPublicado(itemId: '2', ordem: 2, texto: 'Passo 2: Entrevista social.'),
      ],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocoConteudo(bloco: bloco),
          ),
        ),
      ),
    );

    expect(find.text('Como buscar atendimento (Passo a passo)'), findsOneWidget);
    expect(find.text('Passo 1: Vá ao CRAS.'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('BlocoConteudo deve retornar SizedBox vazio quando não houver itens', (tester) async {
    const bloco = BlocoPublicado(
      tipo: TipoBlocoPublicado.atendimento,
      itens: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BlocoConteudo(bloco: bloco),
        ),
      ),
    );

    expect(find.text('Onde buscar atendimento'), findsNothing);
  });
}
