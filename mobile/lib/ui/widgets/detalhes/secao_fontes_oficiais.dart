import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../data/models/referencia_publica.dart';

/// Seção que exibe as fontes oficiais consultadas, links externos e nota de limites da orientação
class SecaoFontesOficiais extends StatelessWidget {
  final List<ReferenciaPublica> referencias;
  final String limitesOrientacao;
  final String publicadaEm;
  final void Function(String url)? onAbrirLink;

  const SecaoFontesOficiais({
    super.key,
    required this.referencias,
    required this.limitesOrientacao,
    required this.publicadaEm,
    this.onAbrirLink,
  });

  String _formatarData(String iso) {
    try {
      final date = DateTime.parse(iso).toLocal();
      final dia = date.day.toString().padLeft(2, '0');
      final mes = date.month.toString().padLeft(2, '0');
      final ano = date.year.toString();
      return '$dia/$mes/$ano';
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataFormatada = _formatarData(publicadaEm);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card de Fontes Oficiais
        Container(
          decoration: BoxDecoration(
            color: AppTheme.paper,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppTheme.divider, width: 1.0),
          ),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.verified_outlined, color: AppTheme.primaryTeal, size: 24.0),
                  SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      'Fontes oficiais consultadas',
                      style: TextStyle(
                        fontSize: 22.0,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              const Text(
                'Todas as informações são baseadas em fontes e documentos oficiais dos órgãos públicos de Aracaju.',
                style: TextStyle(
                  fontSize: 16.0,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16.0),
              if (referencias.isEmpty)
                const Text(
                  'Nenhuma fonte externa informada para esta versão.',
                  style: TextStyle(fontSize: 16.0, color: AppTheme.textSecondary),
                )
              else
                ...referencias.map((ref) => _renderCardReferencia(context, ref)),
            ],
          ),
        ),
        const SizedBox(height: 20.0),

        // Limites da Orientação & Salvaguarda
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppTheme.neutralSurface,
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: AppTheme.divider, width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                limitesOrientacao.isNotEmpty
                    ? limitesOrientacao
                    : 'Estas informações ajudam você a se orientar. O órgão responsável confirma as condições de atendimento. O InformAju não substitui os canais oficiais nem garante o direito a benefícios.',
                style: const TextStyle(
                  fontSize: 16.0,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                'Orientação publicada no InformAju em $dataFormatada.',
                style: const TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _renderCardReferencia(BuildContext context, ReferenciaPublica ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(6.0),
        border: Border.all(color: AppTheme.divider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ref.nome,
            style: const TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            ref.orgaoNome,
            style: const TextStyle(
              fontSize: 15.0,
              color: AppTheme.textSecondary,
            ),
          ),
          if (ref.trechoOuSecao != null && ref.trechoOuSecao!.isNotEmpty) ...[
            const SizedBox(height: 4.0),
            Text(
              'Seção: ${ref.trechoOuSecao}',
              style: const TextStyle(fontSize: 14.0, color: AppTheme.textSecondary),
            ),
          ],
          const SizedBox(height: 12.0),
          if (ref.url != null && ref.url!.isNotEmpty)
            SizedBox(
              height: 48.0,
              child: OutlinedButton.icon(
                onPressed: () => onAbrirLink?.call(ref.url!),
                icon: const Icon(Icons.open_in_new, size: 18.0),
                label: const Text('Consultar site oficial'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryDark,
                  side: const BorderSide(color: AppTheme.primaryTeal, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.0)),
                  textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
                ),
              ),
            )
          else
            const Text(
              'Esta fonte oficial não possui link direto na internet.',
              style: TextStyle(
                fontSize: 15.0,
                fontStyle: FontStyle.italic,
                color: AppTheme.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
