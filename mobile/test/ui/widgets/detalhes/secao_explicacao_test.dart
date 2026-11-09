import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/aplicabilidade.dart';
import 'package:informaju_mobile/data/models/detalhe_servico.dart';
import 'package:informaju_mobile/data/models/orgao_resumo.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/secao_explicacao.dart';

void main() {
  testWidgets('SecaoExplicacao deve exibir título, órgão, O que é e Para quem é', (tester) async {
    const detalhe = DetalheServico(
      servicoId: 'srv-01',
      versaoPublicadaId: 'ver-01',
      nome: 'Atendimento Social no CRAS',
      explicacao: 'O CRAS é a porta de entrada para benefícios sociais.',
      orgao: OrgaoResumo(orgaoId: 'org-01', nome: 'SEMFAS', esfera: 'MUNICIPAL'),
      aplicabilidade: Aplicabilidade(
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Disponível para residentes de Aracaju.',
      ),
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Limites legais',
      referencias: [],
      blocos: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SecaoExplicacao(detalhe: detalhe),
          ),
        ),
      ),
    );

    expect(find.text('Atendimento Social no CRAS'), findsOneWidget);
    expect(find.textContaining('SEMFAS • Esfera municipal'), findsOneWidget);
    expect(find.text('O que é este serviço?'), findsOneWidget);
    expect(find.text('O CRAS é a porta de entrada para benefícios sociais.'), findsOneWidget);
    expect(find.text('Para quem é?'), findsOneWidget);
    expect(find.text('Disponível para residentes de Aracaju.'), findsOneWidget);
    expect(find.text('Aracaju / SE'), findsOneWidget);
  });
}
