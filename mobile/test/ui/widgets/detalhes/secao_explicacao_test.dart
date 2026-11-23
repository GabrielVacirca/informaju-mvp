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

  testWidgets('SecaoExplicacao deve omitir Para quem e quando descricao for vazia e suportar 320dp em 200%', (tester) async {
    const detalhe = DetalheServico(
      servicoId: 'srv-02',
      versaoPublicadaId: 'ver-02',
      nome: 'Cadastro Único para Programas Sociais em Aracaju',
      explicacao: 'Serviço essencial de acesso a benefícios.',
      orgao: OrgaoResumo(orgaoId: 'org-01', nome: 'SEMFAS', esfera: 'MUNICIPAL'),
      aplicabilidade: Aplicabilidade(
        municipio: 'Aracaju (Região Metropolitana)',
        uf: 'SE',
        descricao: '   ',
      ),
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Limites legais',
      referencias: [],
      blocos: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: SecaoExplicacao(detalhe: detalhe),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Para quem é?'), findsNothing);
    expect(find.text('Aracaju (Região Metropolitana) / SE'), findsOneWidget);
  });

  testWidgets('SecaoExplicacao deve exibir BadgeDataAtualizacao logo abaixo do órgão responsável (MVP-09)', (tester) async {
    const detalhe = DetalheServico(
      servicoId: 'srv-03',
      versaoPublicadaId: 'ver-03',
      nome: 'Farmácia Básica',
      explicacao: 'Dispensação gratuita de remédios essenciais.',
      orgao: OrgaoResumo(orgaoId: 'org-sms', nome: 'SMS', esfera: 'MUNICIPAL'),
      aplicabilidade: Aplicabilidade(
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Residentes de Aracaju.',
      ),
      publicadaEm: '2026-10-20T14:00:00Z',
      dataAtualizacaoFormatada: '20 de outubro de 2026',
      diasDesdeAtualizacao: 28,
      rotuloAtualizacao: 'Atualizado recentemente',
      limitesOrientacao: 'Limites legais',
      referencias: [],
      blocos: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: SecaoExplicacao(detalhe: detalhe),
          ),
        ),
      ),
    );

    expect(
      find.text('Informação verificada em 20 de outubro de 2026'),
      findsOneWidget,
    );
    expect(find.text('Atualizado recentemente'), findsOneWidget);
  });
}
