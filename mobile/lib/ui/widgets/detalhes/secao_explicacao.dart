import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../data/models/detalhe_servico.dart';
import '../common/badge_data_atualizacao.dart';

/// Seção com o cabeçalho descritivo, aplicabilidade e explicações centrais do serviço
class SecaoExplicacao extends StatelessWidget {
  final DetalheServico detalhe;

  const SecaoExplicacao({super.key, required this.detalhe});

  @override
  Widget build(BuildContext context) {
    final orgaoTexto = detalhe.orgao.nome.isNotEmpty
        ? (detalhe.orgao.esfera.isNotEmpty
              ? '${detalhe.orgao.nome} • Esfera ${detalhe.orgao.esfera.toLowerCase()}'
              : detalhe.orgao.nome)
        : 'Órgão público responsável';

    final temDescricaoPublico = detalhe.aplicabilidade.descricao
        .trim()
        .isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Título Principal com Semantics Header
        Semantics(
          header: true,
          child: Text(
            detalhe.nome,
            style: const TextStyle(
              fontSize: 28.0,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
              height: 1.25,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        // Órgão e Esfera
        Text(
          orgaoTexto,
          style: const TextStyle(
            fontSize: 16.0,
            color: AppTheme.textSecondary,
            height: 1.4,
          ),
        ),
        if ((detalhe.dataAtualizacaoFormatada?.trim().isNotEmpty ?? false) ||
            (detalhe.rotuloAtualizacao?.trim().isNotEmpty ?? false) ||
            detalhe.publicadaEm.trim().isNotEmpty) ...[
          const SizedBox(height: 10.0),
          BadgeDataAtualizacao(
            dataAtualizacaoFormatada: detalhe.dataAtualizacaoFormatada,
            rotuloAtualizacao: detalhe.rotuloAtualizacao,
            publicadaEm: detalhe.publicadaEm,
          ),
        ],
        const SizedBox(height: 18.0),

        // Selo de Aplicabilidade Geográfica
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 8.0,
            ),
            decoration: BoxDecoration(
              color: AppTheme.badgeBackground,
              borderRadius: BorderRadius.circular(6.0),
              border: Border.all(
                color: AppTheme.primaryTeal.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  color: AppTheme.primaryTeal,
                  size: 20.0,
                ),
                const SizedBox(width: 8.0),
                Flexible(
                  child: Text(
                    '${detalhe.aplicabilidade.municipio} / ${detalhe.aplicabilidade.uf}',
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24.0),

        _buildCardTexto(
          titulo: 'O que é este serviço?',
          conteudo: detalhe.explicacao,
        ),

        if (temDescricaoPublico) ...[
          const SizedBox(height: 16.0),
          _buildCardTexto(
            titulo: 'Para quem é?',
            conteudo: detalhe.aplicabilidade.descricao,
          ),
        ],
      ],
    );
  }

  Widget _buildCardTexto({required String titulo, required String conteudo}) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppTheme.divider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 22.0,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          Text(
            conteudo,
            style: const TextStyle(
              fontSize: 18.0,
              color: AppTheme.textDark,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
