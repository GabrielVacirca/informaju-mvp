import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/paginacao_busca.dart';

void main() {
  testWidgets('PaginacaoBusca deve desabilitar botao anterior na primeira pagina', (tester) async {
    int? paginaChamada;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: PaginacaoBusca(
            paginaAtual: 1,
            totalPaginas: 3,
            hasProxima: true,
            onMudarPagina: (p) => paginaChamada = p,
          ),
        ),
      ),
    );

    expect(find.text('Página 1 de 3'), findsOneWidget);

    // Botão anterior desabilitado -> toque não chama callback
    await tester.tap(find.text('Anterior'));
    expect(paginaChamada, isNull);

    // Botão próxima habilitado -> toque avança para página 2
    await tester.tap(find.text('Próxima'));
    expect(paginaChamada, 2);
  });

  testWidgets('PaginacaoBusca deve desabilitar botao proxima quando hasProxima for falso', (tester) async {
    int? paginaChamada;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: PaginacaoBusca(
            paginaAtual: 3,
            totalPaginas: 3,
            hasProxima: false,
            onMudarPagina: (p) => paginaChamada = p,
          ),
        ),
      ),
    );

    expect(find.text('Página 3 de 3'), findsOneWidget);

    // Botão próxima desabilitado -> toque não chama callback
    await tester.tap(find.text('Próxima'));
    expect(paginaChamada, isNull);

    // Botão anterior habilitado -> toque volta para página 2
    await tester.tap(find.text('Anterior'));
    expect(paginaChamada, 2);
  });
}
