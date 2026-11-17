import 'package:flutter/material.dart';

import '../../../core/services/telefone_validador.dart';
import '../../../core/services/url_validador.dart';
import '../../../core/theme.dart';
import '../../../data/models/bloco_publicado.dart';
import '../../../data/models/referencia_publica.dart';

/// Card acessível e acolhedor para exibição de canal de atendimento (F09/F10).
/// Respeita alvos de toque >= 56dp, contraste WCAG AA e não usa MergeSemantics em torno de botões.
class CardCanalAtendimento extends StatelessWidget {
  final ItemPublicado item;
  final List<ReferenciaPublica> referencias;
  final void Function(String url)? onAbrirLink;

  const CardCanalAtendimento({
    super.key,
    required this.item,
    this.referencias = const [],
    this.onAbrirLink,
  });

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
    final isTelefone = item.canalTipo == CanalTipo.telefonico;
    final isTelefoneValido = isTelefone && TelefoneValidador.ehValido(item.contato);
    final uriTel = isTelefoneValido ? TelefoneValidador.gerarUriTel(item.contato) : null;
    final telefoneFormatado = isTelefoneValido ? TelefoneValidador.formatar(item.contato) : item.contato;

    final urlValida = UrlValidador.validarHttpHttps(item.urlOficial);
    final textoFonte = _resolverTextoFonte(item.referenciaIds);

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
          // Badges de Modalidade e Agendamento em Wrap para resiliência a zoom
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildBadgeModalidade(item.canalTipo),
              if (item.exigeAgendamento != null)
                _buildBadgeAgendamento(item.exigeAgendamento!),
            ],
          ),
          const SizedBox(height: 12.0),

          // Título do Canal com Semantics header
          Semantics(
            header: true,
            child: Text(
              item.texto,
              style: const TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
                height: 1.3,
              ),
            ),
          ),

          // Contato / Endereço / Telefone Formatado
          if (item.contato != null && item.contato!.trim().isNotEmpty) ...[
            const SizedBox(height: 10.0),
            if (isTelefoneValido)
              Text(
                telefoneFormatado!,
                style: const TextStyle(
                  fontSize: 22.0,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryDark,
                  height: 1.3,
                  letterSpacing: 0.5,
                ),
              )
            else
              Text(
                item.contato!,
                style: const TextStyle(
                  fontSize: 18.0,
                  color: AppTheme.textDark,
                  height: 1.5,
                ),
              ),
          ],

          // Horário de Funcionamento
          if (item.horario != null && item.horario!.trim().isNotEmpty) ...[
            const SizedBox(height: 10.0),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.access_time,
                  size: 20.0,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Horário: ${item.horario}',
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Alerta de Confirmação Oficial Prévia
          if (item.requerConfirmacaoOficial) ...[
            const SizedBox(height: 14.0),
            _buildCaixaConfirmacaoOficial(),
          ],

          // Botão Discador Nativo (tel:)
          if (uriTel != null) ...[
            const SizedBox(height: 14.0),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56.0),
                child: ElevatedButton.icon(
                  onPressed: () => onAbrirLink?.call(uriTel),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 14.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  icon: const Icon(Icons.phone, size: 22.0, color: Colors.white),
                  label: Text(
                    'Ligar para o atendimento',
                    semanticsLabel: 'Ligar para o atendimento: $telefoneFormatado',
                    style: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],

          // Botão Link Digital Oficial
          if (urlValida != null) ...[
            const SizedBox(height: 14.0),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56.0),
                child: ElevatedButton.icon(
                  onPressed: () => onAbrirLink?.call(urlValida.toString()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 14.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new, size: 22.0, color: Colors.white),
                  label: const Text(
                    'Consultar portal oficial',
                    semanticsLabel: 'Consultar portal oficial (abre no navegador)',
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],

          // Fonte do Item
          const SizedBox(height: 14.0),
          Text(
            textoFonte,
            style: const TextStyle(
              fontSize: 16.0,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeModalidade(CanalTipo? canalTipo) {
    final Color fundo;
    final Color borda;
    final Color textoCor;
    final IconData icone;
    final String rotulo;

    switch (canalTipo) {
      case CanalTipo.presencial:
        fundo = AppTheme.badgeBackground;
        borda = AppTheme.primaryTeal;
        textoCor = AppTheme.primaryDark;
        icone = Icons.store_mall_directory_outlined;
        rotulo = 'Atendimento Presencial';
        break;
      case CanalTipo.telefonico:
        fundo = AppTheme.badgeBackground;
        borda = AppTheme.primaryTeal;
        textoCor = AppTheme.primaryDark;
        icone = Icons.phone;
        rotulo = 'Atendimento por Telefone';
        break;
      case CanalTipo.digital:
        fundo = AppTheme.badgeBackground;
        borda = AppTheme.primaryTeal;
        textoCor = AppTheme.primaryDark;
        icone = Icons.language;
        rotulo = 'Atendimento pela Internet';
        break;
      case null:
        fundo = AppTheme.neutralSurface;
        borda = AppTheme.fieldBorder;
        textoCor = AppTheme.textDark;
        icone = Icons.info_outline;
        rotulo = 'Canal de Atendimento';
        break;
    }

    return Container(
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
    );
  }

  Widget _buildBadgeAgendamento(bool exigeAgendamento) {
    final Color fundo;
    final Color borda;
    final Color textoCor;
    final IconData icone;
    final String rotulo;

    if (exigeAgendamento) {
      fundo = AppTheme.alertBackground;
      borda = AppTheme.alertOutline;
      textoCor = AppTheme.alertForeground;
      icone = Icons.calendar_today_outlined;
      rotulo = 'Exige agendamento prévio';
    } else {
      fundo = AppTheme.badgeBackground;
      borda = AppTheme.primaryTeal;
      textoCor = AppTheme.primaryDark;
      icone = Icons.check_circle_outline;
      rotulo = 'Ordem de chegada (sem agendamento)';
    }

    return Container(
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
    );
  }

  Widget _buildCaixaConfirmacaoOficial() {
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
}
