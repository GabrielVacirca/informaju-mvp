import 'package:flutter/material.dart';
import '../../../core/theme.dart';

enum _TipoFeedbackDetalhes { carregando, naoEncontrado, erro }

/// Estados visuais de espera, erro e serviço não disponível na tela de detalhes
class FeedbackDetalhes extends StatelessWidget {
  final _TipoFeedbackDetalhes _tipo;
  final String? mensagem;
  final VoidCallback? onTentarNovamente;
  final VoidCallback? onVoltar;

  const FeedbackDetalhes.carregando({super.key})
      : _tipo = _TipoFeedbackDetalhes.carregando,
        mensagem = null,
        onTentarNovamente = null,
        onVoltar = null;

  const FeedbackDetalhes.naoEncontrado({
    super.key,
    required this.onVoltar,
  })  : _tipo = _TipoFeedbackDetalhes.naoEncontrado,
        mensagem = null,
        onTentarNovamente = null;

  const FeedbackDetalhes.erro({
    super.key,
    required this.mensagem,
    required this.onTentarNovamente,
    required this.onVoltar,
  }) : _tipo = _TipoFeedbackDetalhes.erro;

  @override
  Widget build(BuildContext context) {
    if (_tipo == _TipoFeedbackDetalhes.carregando) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 20.0),
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 44.0,
              height: 44.0,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryTeal),
              ),
            ),
            SizedBox(height: 18.0),
            Text(
              'Carregando informações do serviço...',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.0,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    if (_tipo == _TipoFeedbackDetalhes.naoEncontrado) {
      return Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: AppTheme.paper,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: AppTheme.divider, width: 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.info_outline, color: AppTheme.primaryTeal, size: 48.0),
            const SizedBox(height: 16.0),
            const Text(
              'Serviço não disponível para consulta',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22.0,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 10.0),
            const Text(
              'As informações deste serviço não estão disponíveis para consulta no momento. Você pode voltar aos resultados e consultar outro serviço.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16.0, color: AppTheme.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 24.0),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56.0),
              child: ElevatedButton(
                onPressed: onVoltar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                  textStyle: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
                ),
                child: const Text(
                  'Voltar aos resultados da busca',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Erro
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppTheme.alertBackground,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppTheme.alertBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.error_outline, color: AppTheme.coral, size: 48.0),
          const SizedBox(height: 14.0),
          Text(
            mensagem ?? 'Ocorreu um erro ao carregar as informações.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18.0,
              color: AppTheme.textDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20.0),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56.0),
            child: ElevatedButton.icon(
              onPressed: onTentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryTeal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                textStyle: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
              ),
            ),
          ),
          const SizedBox(height: 12.0),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48.0),
            child: OutlinedButton(
              onPressed: onVoltar,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                side: const BorderSide(color: AppTheme.divider),
                textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
              ),
              child: const Text(
                'Voltar aos resultados',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
