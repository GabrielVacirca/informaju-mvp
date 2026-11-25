import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../data/models/categoria_resumo.dart';

/// Seção acessível para exploração de serviços públicos por categoria cidadã (Onda 5 / MVP-13).
class ListaCategoriasWidget extends StatelessWidget {
  final List<CategoriaResumo> categorias;
  final String? categoriaSelecionadaSlug;
  final ValueChanged<CategoriaResumo> onSelecionarCategoria;
  final VoidCallback onLimparCategoria;

  const ListaCategoriasWidget({
    super.key,
    required this.categorias,
    required this.categoriaSelecionadaSlug,
    required this.onSelecionarCategoria,
    required this.onLimparCategoria,
  });

  static String formatarRotulo(CategoriaResumo categoria) {
    final sufixo = categoria.totalServicos == 1
        ? '1 serviço'
        : '${categoria.totalServicos} serviços';
    return '${categoria.nome} ($sufixo)';
  }

  @override
  Widget build(BuildContext context) {
    if (categorias.isEmpty) {
      return const SizedBox.shrink();
    }

    CategoriaResumo? categoriaSelecionada;
    if (categoriaSelecionadaSlug != null) {
      for (final cat in categorias) {
        if (cat.slug == categoriaSelecionadaSlug) {
          categoriaSelecionada = cat;
          break;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: const Text(
            'Explorar por assunto',
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
              height: 1.3,
            ),
          ),
        ),
        const SizedBox(height: 6.0),
        const Text(
          'Toque em uma categoria para ver os serviços disponíveis em Aracaju:',
          style: TextStyle(
            fontSize: 16.0,
            color: AppTheme.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 12.0),
        Wrap(
          spacing: 10.0,
          runSpacing: 10.0,
          children: [
            for (final categoria in categorias)
              _buildBotaoCategoria(categoria),
          ],
        ),
        if (categoriaSelecionada != null) ...[
          const SizedBox(height: 16.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: const BoxDecoration(
              color: AppTheme.primarySoft,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(8.0),
                bottomRight: Radius.circular(8.0),
              ),
              border: Border(
                left: BorderSide(
                  color: AppTheme.orientacaoBorder,
                  width: 4.0,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Mostrando serviços de: ${categoriaSelecionada.nome}',
                  style: const TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                    height: 1.4,
                  ),
                ),
                if (categoriaSelecionada.descricao.trim().isNotEmpty) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    categoriaSelecionada.descricao,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: AppTheme.textDark,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 12.0),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56.0),
                  child: OutlinedButton.icon(
                    onPressed: onLimparCategoria,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48.0, 56.0),
                      backgroundColor: AppTheme.paper,
                      foregroundColor: AppTheme.primaryDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                      side: const BorderSide(
                        color: AppTheme.primaryDark,
                        width: 1.5,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                    ),
                    icon: const ExcludeSemantics(
                      child: Icon(Icons.close_rounded, size: 20.0),
                    ),
                    label: const Text(
                      'Ver todas as categorias / Limpar filtro',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBotaoCategoria(CategoriaResumo categoria) {
    final selecionada = categoria.slug == categoriaSelecionadaSlug;
    final rotulo = formatarRotulo(categoria);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56.0),
      child: OutlinedButton(
        onPressed: () => onSelecionarCategoria(categoria),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48.0, 56.0),
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 12.0,
          ),
          backgroundColor: selecionada ? AppTheme.primaryDark : AppTheme.paper,
          foregroundColor: selecionada ? AppTheme.paper : AppTheme.textDark,
          side: BorderSide(
            color: selecionada ? AppTheme.primaryDark : AppTheme.controlBorder,
            width: 1.5,
          ),
          textStyle: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
        ),
        child: Semantics(
          selected: selecionada,
          child: Text(rotulo),
        ),
      ),
    );
  }
}
