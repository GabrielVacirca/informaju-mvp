import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/secao_fontes_oficiais.dart';

void main() {
  final refs = [
    const ReferenciaPublica(
      referenciaId: 'ref-1',
      fonteId: 'fonte-1',
      nome: 'Portal Oficial SEMFAS',
      orgaoNome: 'Prefeitura de Aracaju',
      url: 'https://aracaju.se.gov.br/cras',
      dataNaFonte: '2026-10-01',
      verificacao: VerificacaoFonte(estado: EstadoVerificacaoFonte.ultimaTentativaSucesso),
    ),
    const ReferenciaPublica(
      referenciaId: 'ref-2',
      fonteId: 'fonte-2',
      nome: 'Guia Físico Municipal',
      orgaoNome: 'Prefeitura de Aracaju',
      url: null,
      verificacao: VerificacaoFonte(estado: EstadoVerificacaoFonte.semTentativa),
    ),
  ];

  testWidgets('SecaoFontesOficiais deve distinguir botoes, exibir SEM_TENTATIVA neutro e dataNaFonte', (tester) async {
    String? urlClicada;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SecaoFontesOficiais(
              referencias: refs,
              limitesOrientacao: 'Estas informações ajudam você a se orientar.',
              publicadaEm: '2026-10-14T15:00:00Z',
              onAbrirLink: (url) => urlClicada = url,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Fontes oficiais consultadas'), findsOneWidget);
    expect(find.text('Portal Oficial SEMFAS'), findsOneWidget);
    expect(find.text('Data na fonte: 01/10/2026'), findsOneWidget);
    expect(find.text('Consultar Portal Oficial SEMFAS'), findsOneWidget);
    expect(find.text('Abre no navegador do aparelho.'), findsOneWidget);
    expect(find.text('Ainda não há consulta registrada a esta fonte.'), findsOneWidget);
    expect(find.textContaining('não possui link direto na internet'), findsOneWidget);
    expect(find.textContaining('14/10/2026'), findsOneWidget);
    expect(find.textContaining('Estas informações ajudam você a se orientar.'), findsOneWidget);

    await tester.tap(find.text('Consultar Portal Oficial SEMFAS'));
    await tester.pump();
    expect(urlClicada, 'https://aracaju.se.gov.br/cras');
  });

  testWidgets('SecaoFontesOficiais nao deve cortar botoes nem causar overflow em 320dp com fonte em 200%', (tester) async {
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
              child: SecaoFontesOficiais(
                referencias: refs,
                limitesOrientacao: 'Estas informações ajudam você a se orientar.',
                publicadaEm: '2026-10-14T15:00:00Z',
                onAbrirLink: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Consultar Portal Oficial SEMFAS'), findsOneWidget);
  });
}
