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
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12.0,
        runSpacing: 12.0,
        children: [
          _buildBotaoPagina(
            rotulo: 'Anterior',
            ativo: temAnterior,
            onPressed: temAnterior ? () => onMudarPagina(paginaAtual - 1) : null,
          ),
          Text(
            'Página $paginaAtual de $totalPaginas',
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          _buildBotaoPagina(
            rotulo: 'Próxima',
            ativo: podeAvancar,
            onPressed: podeAvancar ? () => onMudarPagina(paginaAtual + 1) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBotaoPagina({
    required String rotulo,
    required bool ativo,
    required VoidCallback? onPressed,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 96.0, minHeight: 48.0),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(96, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          foregroundColor: AppTheme.primaryDark,
          disabledForegroundColor: AppTheme.divider,
          side: BorderSide(
            color: ativo ? AppTheme.fieldBorder : AppTheme.divider,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
        ),
        child: Text(
          rotulo,
          style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
