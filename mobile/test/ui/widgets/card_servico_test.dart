import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/models/orgao_resumo.dart';
import 'package:informaju_mobile/data/models/servico_resumo.dart';
import 'package:informaju_mobile/ui/widgets/card_servico.dart';

void main() {
  testWidgets('CardServico deve exibir nome, orgao, explicacao e botao de acao', (tester) async {
    bool clicouDetalhes = false;
    final servico = ServicoResumo(
      servicoId: 'srv-01',
      versaoPublicadaId: 'ver-01',
      nome: 'Carteira da Pessoa Idosa',
      explicacaoBreve: 'Documento que garante gratuidade ou desconto em passagens.',
      orgao: const OrgaoResumo(orgaoId: 'semfas', nome: 'SEMFAS', esfera: 'MUNICIPAL'),
      publicadaEm: DateTime.parse('2026-10-14T10:00:00Z'),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: CardServico(
              servico: servico,
              onVerDetalhes: () => clicouDetalhes = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Carteira da Pessoa Idosa'), findsOneWidget);
    expect(find.textContaining('SEMFAS'), findsOneWidget);
    expect(find.text('Documento que garante gratuidade ou desconto em passagens.'), findsOneWidget);
    expect(find.text('Ver detalhes do serviço'), findsOneWidget);

    await tester.tap(find.text('Ver detalhes do serviço'));
    expect(clicouDetalhes, isTrue);
  });

  testWidgets('CardServico deve exibir BadgeDataAtualizacao com data formatada e rótulo de frescor (MVP-09)', (tester) async {
    final servico = ServicoResumo(
      servicoId: 'srv-02',
      versaoPublicadaId: 'ver-02',
      nome: 'Farmácia Básica',
      explicacaoBreve: 'Medicamentos gratuitos nas UBS.',
      orgao: const OrgaoResumo(orgaoId: 'sms', nome: 'SMS', esfera: 'MUNICIPAL'),
      publicadaEm: DateTime.parse('2026-10-20T14:00:00Z'),
      dataAtualizacaoFormatada: '20 de outubro de 2026',
      diasDesdeAtualizacao: 28,
      rotuloAtualizacao: 'Atualizado recentemente',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: CardServico(
              servico: servico,
              onVerDetalhes: () {},
            ),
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
