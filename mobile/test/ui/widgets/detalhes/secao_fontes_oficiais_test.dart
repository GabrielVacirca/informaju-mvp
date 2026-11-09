import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/secao_fontes_oficiais.dart';

void main() {
  testWidgets('SecaoFontesOficiais deve renderizar botão quando houver URL e texto neutro quando url for nula', (tester) async {
    String? urlClicada;
    final refs = [
      const ReferenciaPublica(
        referenciaId: 'ref-1',
        fonteId: 'fonte-1',
        nome: 'Portal Oficial SEMFAS',
        orgaoNome: 'Prefeitura de Aracaju',
        url: 'https://aracaju.se.gov.br/cras',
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

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SecaoFontesOficiais(
              referencias: refs,
              limitesOrientacao: 'Estas informações ajudam você a se orientar.',
              publicadaEm: '2026-10-14T10:00:00Z',
              onAbrirLink: (url) => urlClicada = url,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Fontes oficiais consultadas'), findsOneWidget);
    expect(find.text('Portal Oficial SEMFAS'), findsOneWidget);
    expect(find.text('Consultar site oficial'), findsOneWidget);
    expect(find.text('Esta fonte oficial não possui link direto na internet.'), findsOneWidget);
    expect(find.textContaining('Estas informações ajudam você a se orientar.'), findsOneWidget);

    await tester.tap(find.text('Consultar site oficial'));
    await tester.pump();
    expect(urlClicada, 'https://aracaju.se.gov.br/cras');
  });
}
