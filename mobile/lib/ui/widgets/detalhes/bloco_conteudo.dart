import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../data/models/bloco_publicado.dart';

/// Componente que renderiza os blocos temáticos (Documentos, Etapas e Atendimento)
class BlocoConteudo extends StatelessWidget {
  final BlocoPublicado bloco;

  const BlocoConteudo({
    super.key,
    required this.bloco,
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

  @override
  Widget build(BuildContext context) {
    if (bloco.itens.isEmpty) {
      return const SizedBox.shrink();
    }

    final titulo = _tituloBloco(bloco.tipo);
    final icone = _iconeBloco(bloco.tipo);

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
            children: [
              Icon(icone, color: AppTheme.primaryTeal, size: 26.0),
              const SizedBox(width: 10.0),
              Expanded(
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
            ],
          ),
          const SizedBox(height: 16.0),
          ...bloco.itens.map((item) => _renderItem(item)),
        ],
      ),
    );
  }

  Widget _renderItem(ItemPublicado item) {
    if (bloco.tipo == TipoBlocoPublicado.etapas) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32.0,
              height: 32.0,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.primaryTeal,
                shape: BoxShape.circle,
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
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                item.texto,
                style: const TextStyle(
                  fontSize: 18.0,
                  color: AppTheme.textDark,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (bloco.tipo == TipoBlocoPublicado.documentosRequisitos) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2.0),
              child: Icon(
                Icons.check_circle_outline,
                color: AppTheme.primaryTeal,
                size: 22.0,
              ),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: Text(
                item.texto,
                style: const TextStyle(
                  fontSize: 18.0,
                  color: AppTheme.textDark,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Atendimento
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2.0),
            child: Icon(
              Icons.info_outline,
              color: AppTheme.primaryTeal,
              size: 22.0,
            ),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Text(
              item.texto,
              style: const TextStyle(
                fontSize: 18.0,
                color: AppTheme.textDark,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
