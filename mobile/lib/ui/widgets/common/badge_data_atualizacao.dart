import 'package:flutter/material.dart';
import '../../../core/formatters/data_formatter.dart';
import '../../../core/theme.dart';

/// Exibe a data da última verificação oficial e o rótulo calmo de frescor (MVP-09).
/// Prioriza [dataAtualizacaoFormatada] do backend com fallback defensivo em [publicadaEm].
class BadgeDataAtualizacao extends StatelessWidget {
  final String? dataAtualizacaoFormatada;
  final String? rotuloAtualizacao;
  final String? publicadaEm;

  const BadgeDataAtualizacao({
    super.key,
    this.dataAtualizacaoFormatada,
    this.rotuloAtualizacao,
    this.publicadaEm,
  });

  @override
  Widget build(BuildContext context) {
    final dataBackend = dataAtualizacaoFormatada?.trim() ?? '';
    final dataLimpa = dataBackend.isNotEmpty
        ? dataBackend
        : DataFormatter.formatarDataPorExtenso(publicadaEm);
    final rotuloLimpo = rotuloAtualizacao?.trim() ?? '';

    if (dataLimpa.isEmpty && rotuloLimpo.isEmpty) {
      return const SizedBox.shrink();
    }

    final ehAtencao = rotuloLimpo == 'Recomendamos confirmar com o órgão';

    return Wrap(
      spacing: 8.0,
      runSpacing: 6.0,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (dataLimpa.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(
                child: Padding(
                  padding: EdgeInsets.only(top: 3.0),
                  child: Icon(
                    Icons.calendar_today_outlined,
                    size: 18.0,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 6.0),
              Flexible(
                child: Text(
                  'Informação verificada em $dataLimpa',
                  style: const TextStyle(
                    fontSize: 15.0,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        if (rotuloLimpo.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 4.0,
            ),
            decoration: BoxDecoration(
              color: ehAtencao
                  ? AppTheme.alertBackground
                  : AppTheme.badgeNeutralBg,
              borderRadius: BorderRadius.circular(4.0),
              border: Border.all(
                color: ehAtencao ? AppTheme.alertBorder : AppTheme.controlBorder,
                width: 1.0,
              ),
            ),
            child: Text(
              rotuloLimpo,
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: ehAtencao
                    ? AppTheme.alertForeground
                    : AppTheme.badgeNeutralText,
                height: 1.35,
              ),
            ),
          ),
      ],
    );
  }
}
