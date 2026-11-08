import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Controles de paginação acessíveis com botões grandes de Anterior e Próxima
class PaginacaoBusca extends StatelessWidget {
  final int paginaAtual;
  final int totalPaginas;
  final bool hasProxima;
  final ValueChanged<int> onMudarPagina;

  const PaginacaoBusca({
    super.key,
    required this.paginaAtual,
    required this.totalPaginas,
    required this.hasProxima,
    required this.onMudarPagina,
  });

  @override
  Widget build(BuildContext context) {
    final bool temAnterior = paginaAtual > 1;
    final bool podeAvancar = hasProxima && paginaAtual < totalPaginas;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 48.0,
            child: OutlinedButton(
              onPressed: temAnterior ? () => onMudarPagina(paginaAtual - 1) : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(96, 48),
                foregroundColor: AppTheme.primaryDark,
                disabledForegroundColor: AppTheme.divider,
                side: BorderSide(
                  color: temAnterior ? AppTheme.fieldBorder : AppTheme.divider,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ),
              child: const Text(
                'Anterior',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Text(
            'Página $paginaAtual de $totalPaginas',
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          SizedBox(
            height: 48.0,
            child: OutlinedButton(
              onPressed: podeAvancar ? () => onMudarPagina(paginaAtual + 1) : null,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(96, 48),
                foregroundColor: AppTheme.primaryDark,
                disabledForegroundColor: AppTheme.divider,
                side: BorderSide(
                  color: podeAvancar ? AppTheme.fieldBorder : AppTheme.divider,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ),
              child: const Text(
                'Próxima',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
