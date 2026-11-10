import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Cabeçalho institucional do InformAju
/// Exibe a logo Acesso oficial (164dp de referência) e a contextualização de Aracaju / SE.
class CabecalhoAcesso extends StatelessWidget {
  const CabecalhoAcesso({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      decoration: const BoxDecoration(
        color: AppTheme.paper,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.divider,
            width: 1.0,
          ),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12.0,
        runSpacing: 10.0,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 164.0),
            child: Image.asset(
              'assets/images/informaju-horizontal.png',
              width: 164,
              fit: BoxFit.contain,
              semanticLabel: 'InformAju - Guia de Serviços Públicos',
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.neutralSurface,
              borderRadius: BorderRadius.circular(4.0),
              border: Border.all(color: AppTheme.divider, width: 1.0),
            ),
            child: const Text(
              'Aracaju / SE',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
