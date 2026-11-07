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
}
