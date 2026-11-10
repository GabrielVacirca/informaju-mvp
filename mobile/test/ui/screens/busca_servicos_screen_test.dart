import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/ui/screens/busca_servicos_screen.dart';
import 'package:informaju_mobile/ui/screens/detalhes_servico_screen.dart';

void main() {
  testWidgets('BuscaServicosScreen deve buscar servicos, expor nome acessivel por card e exibir lista', (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          "data": [
            {
              "servicoId": "srv-cras-01",
              "versaoPublicadaId": "ver-01",
              "nome": "Atendimento Social no CRAS",
              "explicacaoBreve": "Acolhimento para famílias vulneráveis.",
              "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
              "publicadaEm": "2026-10-14T10:00:00Z"
            }
          ],
          "meta": {
            "requestId": "req-1",
            "pagina": 1,
            "tamanhoPagina": 20,
            "totalItens": 1,
            "totalPaginas": 1,
            "maxPagina": 1000,
            "hasLimiteNavegacao": false,
            "hasProxima": false,
            "situacao": "RESULTADOS"
          }
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = CatalogoApiClient(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BuscaServicosScreen(apiClient: apiClient),
      ),
    );

    expect(find.text('Encontre serviços públicos em Aracaju'), findsOneWidget);
    expect(find.text('Consulta pública e gratuita. Não precisa de cadastro.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'cras');
    await tester.tap(find.text('Buscar'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Atendimento Social no CRAS'), findsOneWidget);
    expect(find.text('Ver detalhes do serviço'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Ver detalhes do serviço: Atendimento Social no CRAS'),
      findsOneWidget,
    );
    expect(find.textContaining('1 serviço encontrado'), findsOneWidget);
  });

  testWidgets('BuscaServicosScreen deve preservar termo, pagina, resultados e posicao de scroll ao voltar dos detalhes', (tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.contains('/servicos/srv-cras-05')) {
        return http.Response(
          jsonEncode({
            "data": {
              "servicoId": "srv-cras-05",
              "versaoPublicadaId": "ver-05",
              "nome": "Serviço CRAS 05",
              "explicacao": "Explicação detalhada do Serviço 05.",
              "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
              "aplicabilidade": {"municipio": "Aracaju", "uf": "SE", "descricao": "Famílias em vulnerabilidade."},
              "publicadaEm": "2026-10-14T15:00:00Z",
              "limitesOrientacao": "Limites de teste.",
              "referencias": [],
              "blocos": []
            }
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      final pagina = int.tryParse(request.url.queryParameters['pagina'] ?? '1') ?? 1;
      final itens = List.generate(
        6,
        (i) => {
          "servicoId": "srv-cras-0${i + 1}",
          "versaoPublicadaId": "ver-${pagina}_${i + 1}",
          "nome": pagina == 2 ? "Serviço CRAS 0${i + 1}" : "Item P1 ${i + 1}",
          "explicacaoBreve": "Acolhimento social para famílias de Aracaju.",
          "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
          "publicadaEm": "2026-10-14T10:00:00Z"
        },
      );

      return http.Response(
        jsonEncode({
          "data": itens,
          "meta": {
            "requestId": "req-$pagina",
            "pagina": pagina,
            "tamanhoPagina": 20,
            "totalItens": 18,
            "totalPaginas": 3,
            "maxPagina": 1000,
            "hasLimiteNavegacao": false,
            "hasProxima": pagina < 3,
            "situacao": "RESULTADOS"
          }
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = CatalogoApiClient(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BuscaServicosScreen(apiClient: apiClient),
      ),
    );

    // Busca e navega para a página 2
    await tester.enterText(find.byType(TextField), 'cras');
    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Próxima'));
    await tester.tap(find.text('Próxima'));
    await tester.pumpAndSettle();

    expect(find.text('Página 2 de 3'), findsOneWidget);

    // Garante PageStorageKey e rola até o 5º serviço na página 2
    final scrollFinder = find.byKey(const PageStorageKey<String>('busca_servicos_scroll'));
    expect(scrollFinder, findsOneWidget);

    final quintoBotaoDetalhes = find.text('Ver detalhes do serviço').at(4);
    await tester.ensureVisible(quintoBotaoDetalhes);
    await tester.pumpAndSettle();

    final scrollViewAntes = tester.widget<SingleChildScrollView>(scrollFinder);
    final offsetAntes = scrollViewAntes.controller!.offset;
    expect(offsetAntes, greaterThan(0.0));

    // Entra na tela de Detalhes
    await tester.tap(quintoBotaoDetalhes);
    await tester.pumpAndSettle();

    expect(find.byType(DetalhesServicoScreen), findsOneWidget);
    expect(find.text('Explicação detalhada do Serviço 05.'), findsOneWidget);
    expect(find.text('Voltar aos resultados'), findsOneWidget);

    // Volta aos resultados
    await tester.tap(find.text('Voltar aos resultados'));
    await tester.pumpAndSettle();

    // Confirma preservação completa: termo, página 2, lista e posição do scroll
    expect(find.byType(DetalhesServicoScreen), findsNothing);
    expect(find.text('Serviço CRAS 05'), findsOneWidget);
    expect(find.text('Página 2 de 3'), findsOneWidget);
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.controller?.text, 'cras');
    expect(scrollViewAntes.controller!.offset, offsetAntes);
  });

  testWidgets('BuscaServicosScreen nao deve causar overflow em 320dp com escala de fonte em 200%', (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          "data": [
            {
              "servicoId": "srv-cras-01",
              "versaoPublicadaId": "ver-01",
              "nome": "Atendimento Social no CRAS",
              "explicacaoBreve": "Acolhimento para famílias vulneráveis.",
              "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
              "publicadaEm": "2026-10-14T10:00:00Z"
            }
          ],
          "meta": {
            "requestId": "req-1",
            "pagina": 1,
            "tamanhoPagina": 20,
            "totalItens": 25,
            "totalPaginas": 2,
            "maxPagina": 1000,
            "hasLimiteNavegacao": false,
            "hasProxima": true,
            "situacao": "RESULTADOS"
          }
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = CatalogoApiClient(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: BuscaServicosScreen(apiClient: apiClient),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'cras');
    await tester.ensureVisible(find.text('Buscar'));
    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Página 1 de 2'), findsOneWidget);
  });
}
