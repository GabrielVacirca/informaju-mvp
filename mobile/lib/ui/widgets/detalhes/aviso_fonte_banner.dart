import 'package:flutter/material.dart';
import '../../../core/formatters/data_formatter.dart';
import '../../../core/theme.dart';
import '../../../data/models/referencia_publica.dart';

/// Banner de alerta acessível para fontes oficiais com falha de verificação (ADR-017)
class AvisoFonteBanner extends StatelessWidget {
  final List<ReferenciaPublica> referenciasAfetadas;
  final String dataPublicadaEm;

  const AvisoFonteBanner({
    super.key,
    required this.referenciasAfetadas,
    required this.dataPublicadaEm,
  });

  @override
  Widget build(BuildContext context) {
    if (referenciasAfetadas.isEmpty) {
      return const SizedBox.shrink();
    }

    final dataFormatada = DataFormatter.formatarDataCurta(dataPublicadaEm);
    final nomesFontes = referenciasAfetadas
        .map((r) => r.nome.trim())
        .where((n) => n.isNotEmpty)
        .join(', ');

    final tituloAviso = referenciasAfetadas.length == 1
        ? 'Aviso sobre a fonte oficial'
        : 'Aviso sobre fontes oficiais';

    return Semantics(
      liveRegion: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.alertBackground,
            border: Border.all(color: AppTheme.divider, width: 1.0),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4.0,
                  color: AppTheme.alertBorder,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppTheme.coral,
                              size: 28.0,
                            ),
                            const SizedBox(width: 10.0),
                            Expanded(
                              child: Text(
                                tituloAviso,
                                style: const TextStyle(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (nomesFontes.isNotEmpty) ...[
                          const SizedBox(height: 6.0),
                          Text(
                            'Fonte afetada: $nomesFontes',
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10.0),
                        Text(
                          'Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em $dataFormatada. Confirme as informações no canal oficial antes de seguir.',
                          style: const TextStyle(
                            fontSize: 16.0,
                            color: AppTheme.textDark,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
