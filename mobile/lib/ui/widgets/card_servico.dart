import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/models/servico_resumo.dart';
import 'common/badge_data_atualizacao.dart';

/// Card acessível de exibição de serviço público na lista de resultados da busca
class CardServico extends StatefulWidget {
  final ServicoResumo servico;
  final VoidCallback onVerDetalhes;

  const CardServico({
    super.key,
    required this.servico,
    required this.onVerDetalhes,
  });

  @override
  State<CardServico> createState() => _CardServicoState();
}

class _CardServicoState extends State<CardServico> {
  final FocusNode _botaoFocusNode = FocusNode();

  @override
  void dispose() {
    _botaoFocusNode.dispose();
    super.dispose();
  }

  void _acionarDetalhes() {
    _botaoFocusNode.requestFocus();
    widget.onVerDetalhes();
  }

  @override
  Widget build(BuildContext context) {
    final servico = widget.servico;
    final orgaoTexto = servico.orgao.nome.isNotEmpty
        ? (servico.orgao.esfera.isNotEmpty
            ? '${servico.orgao.nome} • Esfera ${servico.orgao.esfera.toLowerCase()}'
            : servico.orgao.nome)
        : 'Órgão público responsável';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: AppTheme.divider,
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            servico.nome,
            style: const TextStyle(
              fontSize: 22.0,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            orgaoTexto,
            style: const TextStyle(
              fontSize: 16.0,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            servico.explicacaoBreve,
            style: const TextStyle(
              fontSize: 18.0,
              color: AppTheme.textDark,
              height: 1.5,
            ),
          ),
          if ((servico.dataAtualizacaoFormatada?.trim().isNotEmpty ?? false) ||
              (servico.rotuloAtualizacao?.trim().isNotEmpty ?? false) ||
              servico.publicadaEm != null) ...[
            const SizedBox(height: 12.0),
            BadgeDataAtualizacao(
              dataAtualizacaoFormatada: servico.dataAtualizacaoFormatada,
              rotuloAtualizacao: servico.rotuloAtualizacao,
              publicadaEm: servico.publicadaEm?.toIso8601String(),
            ),
          ],
          const SizedBox(height: 18.0),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48.0),
            child: TextButton(
              focusNode: _botaoFocusNode,
              onPressed: _acionarDetalhes,
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.primarySoft,
                foregroundColor: AppTheme.primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                textStyle: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ),
              child: Text(
                'Ver detalhes do serviço',
                semanticsLabel: 'Ver detalhes do serviço: ${servico.nome}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
