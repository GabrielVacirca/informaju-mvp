import 'package:flutter/material.dart';
import '../../core/theme.dart';

enum _TipoFeedback { carregando, semResultados, erro }

/// Exibe estados visuais acolhedores para a busca (Carregando, Vazio e Erro)
class FeedbackBusca extends StatelessWidget {
  final _TipoFeedback _tipo;
  final String? termo;
  final String? mensagem;
  final VoidCallback? onTentarNovamente;

  const FeedbackBusca.carregando({super.key})
      : _tipo = _TipoFeedback.carregando,
        termo = null,
        mensagem = null,
        onTentarNovamente = null;

  const FeedbackBusca.semResultados({super.key, required this.termo})
      : _tipo = _TipoFeedback.semResultados,
        mensagem = null,
        onTentarNovamente = null;

  const FeedbackBusca.erro({
    super.key,
    required this.onTentarNovamente,
    this.mensagem,
  })  : _tipo = _TipoFeedback.erro,
        termo = null;

  @override
  Widget build(BuildContext context) {
    switch (_tipo) {
      case _TipoFeedback.carregando:
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 36.0, horizontal: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: AppTheme.primaryTeal,
                  strokeWidth: 3.5,
                ),
                SizedBox(height: 18.0),
                Text(
                  'Buscando serviços, por favor aguarde...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
        );

      case _TipoFeedback.semResultados:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: AppTheme.neutralSurface,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppTheme.divider, width: 1.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 44.0,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(height: 14.0),
              Text(
                'Não encontramos nenhum serviço com esse nome para "$termo". Tente pesquisar por palavras mais simples, como "saúde", "idoso" ou "cras".',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18.0,
                  color: AppTheme.textDark,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );

      case _TipoFeedback.erro:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: AppTheme.sourceWarningSurface,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppTheme.coral, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 44.0,
                color: AppTheme.coral,
              ),
              const SizedBox(height: 14.0),
              Text(
                mensagem ??
                    'Não foi possível carregar as informações no momento. Verifique sua conexão com a internet e tente novamente.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18.0,
                  color: AppTheme.textDark,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20.0),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48.0),
                child: ElevatedButton.icon(
                  onPressed: onTentarNovamente,
                  icon: const Icon(Icons.refresh_rounded, size: 22),
                  label: const Text('Tentar novamente'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryTeal,
                    foregroundColor: AppTheme.paper,
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
                    textStyle: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.0),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}
