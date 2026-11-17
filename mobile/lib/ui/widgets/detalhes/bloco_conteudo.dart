import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../data/models/bloco_publicado.dart';
import '../../../data/models/referencia_publica.dart';
import 'card_canal_atendimento.dart';

/// Componente que renderiza os blocos temáticos de conteúdo (Documentos, Etapas e Atendimento)
/// com suporte completo à acessibilidade 50+, badges de natureza, confirmação oficial,
/// procedência de fonte por item e estado explícito de ausência conhecida (RN-05).
class BlocoConteudo extends StatelessWidget {
  final BlocoPublicado bloco;
  final List<ReferenciaPublica> referencias;
  final void Function(String url)? onAbrirLink;

  const BlocoConteudo({
    super.key,
    required this.bloco,
    this.referencias = const [],
    this.onAbrirLink,
  });

  String _tituloBloco(TipoBlocoPublicado tipo) {
    switch (tipo) {
      case TipoBlocoPublicado.documentosRequisitos:
        return 'O que levar (Documentos necessários)';
      case TipoBlocoPublicado.etapas:
        return 'Como buscar atendimento (Passo a passo)';
      case TipoBlocoPublicado.atendimento:
        return 'Onde buscar atendimento';
    }
  }

  IconData _iconeBloco(TipoBlocoPublicado tipo) {
    switch (tipo) {
      case TipoBlocoPublicado.documentosRequisitos:
        return Icons.folder_open;
      case TipoBlocoPublicado.etapas:
        return Icons.format_list_numbered;
      case TipoBlocoPublicado.atendimento:
        return Icons.store_mall_directory_outlined;
    }
  }

  bool _ehUrlValida(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    if (uri.host.isEmpty) return false;
    if (uri.userInfo.isNotEmpty) return false;
    return true;
  }

  String _resolverTextoFonte(List<String> referenciaIds) {
    if (referenciaIds.isEmpty || referencias.isEmpty) {
      return 'Fonte: consulte as fontes oficiais do serviço abaixo';
    }

    final nomesEncontrados = <String>{};
    for (final refId in referenciaIds) {
      for (final ref in referencias) {
        if (ref.referenciaId == refId && ref.nome.trim().isNotEmpty) {
          nomesEncontrados.add(ref.nome.trim());
          break;
        }
      }
    }

    if (nomesEncontrados.isEmpty) {
      return 'Fonte: consulte as fontes oficiais do serviço abaixo';
    }

    return 'Fonte: ${nomesEncontrados.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final titulo = _tituloBloco(bloco.tipo);
    final icone = _iconeBloco(bloco.tipo);

    // Se documentos, etapas ou atendimento estiverem vazios ou sem dados confirmados (RN-05)
    final temItens =
        bloco.situacao == SituacaoBlocoPublicado.comItens &&
        bloco.itens.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.paper,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppTheme.divider, width: 1.0),
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: AppTheme.primaryTeal, size: 26.0),
              const SizedBox(width: 10.0),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 22.0,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          if (!temItens)
            _renderCartaoAusencia(bloco.tipo)
          else
            ...bloco.itens.map(_renderItem),
        ],
      ),
    );
  }

  /// Cartão neutro de ausência conhecida (RN-05) com barra lateral decorativa sem IntrinsicHeight
  Widget _renderCartaoAusencia(TipoBlocoPublicado tipo) {
    final String tituloAusencia;
    final String mensagemAusencia;

    if (tipo == TipoBlocoPublicado.documentosRequisitos) {
      tituloAusencia = 'Documentos e requisitos não confirmados pela fonte';
      mensagemAusencia = 'A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento. Confirme no canal oficial do órgão antes de se deslocar.';
    } else if (tipo == TipoBlocoPublicado.etapas) {
      tituloAusencia = 'Passo a passo não detalhado pela fonte';
      mensagemAusencia = 'A fonte oficial não detalhou etapas passo a passo para este serviço. Consulte os canais oficiais abaixo para receber orientação antes de ir.';
    } else {
      tituloAusencia = 'Canais de atendimento não detalhados pela fonte';
      mensagemAusencia = 'A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço. Recomendamos consultar as fontes oficiais abaixo ou os canais centrais do órgão antes de se deslocar.';
    }

    return Semantics(
      liveRegion: false,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.neutralSurface,
            border: Border.all(color: AppTheme.fieldBorder, width: 1.0),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4.0,
                child: Container(color: AppTheme.fieldBorder),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18.0, 14.0, 14.0, 14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.primaryDark,
                          size: 24.0,
                        ),
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: Text(
                            tituloAusencia,
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      mensagemAusencia,
                      style: const TextStyle(
                        fontSize: 16.0,
                        color: AppTheme.textDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderItem(ItemPublicado item) {
    if (bloco.tipo == TipoBlocoPublicado.atendimento) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: CardCanalAtendimento(
          item: item,
          referencias: referencias,
          onAbrirLink: onAbrirLink,
        ),
      );
    }
    if (bloco.tipo == TipoBlocoPublicado.etapas) {
      return _renderItemEtapa(item);
    }
    return _renderItemDocumentoOuAtendimento(item);
  }

  Widget _renderItemDocumentoOuAtendimento(ItemPublicado item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (item.natureza != null) ...[
            _renderBadgeNatureza(item.natureza!),
            const SizedBox(height: 8.0),
          ],
          Text(
            item.texto,
            style: const TextStyle(
              fontSize: 18.0,
              color: AppTheme.textDark,
              height: 1.5,
            ),
          ),
          if (item.requerConfirmacaoOficial) ...[
            const SizedBox(height: 10.0),
            _renderCaixaConfirmacaoOficial(),
          ],
          const SizedBox(height: 8.0),
          Text(
            _resolverTextoFonte(item.referenciaIds),
            style: const TextStyle(
              fontSize: 16.0,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          if (_ehUrlValida(item.urlOficial)) ...[
            const SizedBox(height: 10.0),
            _renderBotaoLinkItem(item.urlOficial!),
          ],
        ],
      ),
    );
  }

  Widget _renderItemEtapa(ItemPublicado item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Marcador em pílula BorderRadius.circular(999) - resiliente a 2 dígitos em 200%
          Container(
            constraints: const BoxConstraints(minWidth: 32.0, minHeight: 32.0),
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal,
              borderRadius: BorderRadius.circular(999.0),
            ),
            child: Text(
              '${item.ordem}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
              ),
            ),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (item.natureza != null) ...[
                  _renderBadgeNatureza(item.natureza!),
                  const SizedBox(height: 8.0),
                ],
                Text(
                  item.texto,
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: AppTheme.textDark,
                    height: 1.5,
                  ),
                ),
                if (item.requerConfirmacaoOficial) ...[
                  const SizedBox(height: 10.0),
                  _renderCaixaConfirmacaoOficial(),
                ],
                const SizedBox(height: 8.0),
                Text(
                  _resolverTextoFonte(item.referenciaIds),
                  style: const TextStyle(
                    fontSize: 16.0,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (_ehUrlValida(item.urlOficial)) ...[
                  const SizedBox(height: 10.0),
                  _renderBotaoLinkItem(item.urlOficial!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Badge de natureza exibido acima do texto com contraste acessível 50+
  Widget _renderBadgeNatureza(NaturezaItemPublicado natureza) {
    final Color fundo;
    final Color borda;
    final Color textoCor;
    final IconData icone;
    final String rotulo;

    switch (natureza) {
      case NaturezaItemPublicado.obrigatorio:
        fundo = AppTheme.alertBackground;
        borda = AppTheme.alertOutline;
        textoCor = AppTheme.alertForeground;
        icone = Icons.assignment_late_outlined;
        rotulo = 'Obrigatório';
        break;
      case NaturezaItemPublicado.recomendacao:
        fundo = AppTheme.badgeBackground;
        borda = AppTheme.primaryTeal;
        textoCor = AppTheme.primaryDark;
        icone = Icons.lightbulb_outline;
        rotulo = 'Recomendação';
        break;
      case NaturezaItemPublicado.observacao:
        fundo = AppTheme.neutralSurface;
        borda = AppTheme.fieldBorder;
        textoCor = AppTheme.textDark;
        icone = Icons.info_outline;
        rotulo = 'Observação';
        break;
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(6.0),
          border: Border.all(color: borda, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, color: textoCor, size: 18.0),
            const SizedBox(width: 6.0),
            Flexible(
              child: Text(
                rotulo,
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.bold,
                  color: textoCor,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Caixa informativa calma de confirmação oficial (requerConfirmacaoOficial: true)
  Widget _renderCaixaConfirmacaoOficial() {
    return Semantics(
      liveRegion: false,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.badgeBackground,
            border: Border.all(color: AppTheme.primaryTeal, width: 1.0),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4.0,
                child: Container(color: AppTheme.primaryDark),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16.0, 12.0, 12.0, 12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      color: AppTheme.primaryDark,
                      size: 22.0,
                    ),
                    SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        'Confirme antes de seguir: esta orientação depende de confirmação direta no canal oficial do órgão (ex.: disponibilidade, horário ou agendamento).',
                        style: TextStyle(
                          fontSize: 16.0,
                          color: AppTheme.textDark,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Botão de link acessível fora de MergeSemantics com alvo mínimo de 48dp
  Widget _renderBotaoLinkItem(String url) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48.0),
        child: OutlinedButton.icon(
          onPressed: () => onAbrirLink?.call(url),
          icon: const Icon(Icons.open_in_new, size: 18.0),
          label: const Text('Consultar fonte deste item'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.primaryDark,
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 12.0,
            ),
            side: const BorderSide(color: AppTheme.primaryTeal, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.0),
            ),
            textStyle: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
