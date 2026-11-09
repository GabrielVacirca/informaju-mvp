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
  testWidgets('BuscaServicosScreen deve buscar servicos e exibir lista com cards', (tester) async {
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

    // Realiza busca por "cras"
    await tester.enterText(find.byType(TextField), 'cras');
    await tester.tap(find.text('Buscar'));
    await tester.pump(); // inicia loading
    await tester.pumpAndSettle(); // finaliza requisição

    expect(find.text('Atendimento Social no CRAS'), findsOneWidget);
    expect(find.text('Ver detalhes do serviço'), findsOneWidget);
    expect(find.textContaining('1 serviço encontrado'), findsOneWidget);
  });

  testWidgets('BuscaServicosScreen deve navegar para DetalhesServicoScreen e voltar preservando estado', (tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.contains('/servicos/srv-cras-01')) {
        return http.Response(
          jsonEncode({
            "data": {
              "servicoId": "srv-cras-01",
              "versaoPublicadaId": "ver-01",
              "nome": "Atendimento Social no CRAS",
              "explicacao": "Explicação detalhada do CRAS.",
              "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
              "aplicabilidade": {"municipio": "Aracaju", "uf": "SE", "descricao": "Famílias em vulnerabilidade."},
              "publicadaEm": "2026-10-14T10:00:00Z",
              "limitesOrientacao": "Limites de teste.",
              "referencias": [],
              "blocos": []
            }
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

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

    // Realiza busca
    await tester.enterText(find.byType(TextField), 'cras');
    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();

    // Rola até o botão de detalhes e clica
    final verDetalhesFinder = find.text('Ver detalhes do serviço');
    await tester.ensureVisible(verDetalhesFinder);
    await tester.tap(verDetalhesFinder);
    await tester.pumpAndSettle();

    // Deve estar na tela de Detalhes
    expect(find.byType(DetalhesServicoScreen), findsOneWidget);
    expect(find.text('Explicação detalhada do CRAS.'), findsOneWidget);
    expect(find.textContaining('Voltar aos resultados'), findsOneWidget);

    // Clica em 'Voltar aos resultados'
    await tester.tap(find.textContaining('Voltar aos resultados'));
    await tester.pumpAndSettle();

    // Deve ter voltado para BuscaServicosScreen com resultado preservado
    expect(find.byType(DetalhesServicoScreen), findsNothing);
    expect(find.text('Atendimento Social no CRAS'), findsOneWidget);
    expect(find.textContaining('1 serviço encontrado'), findsOneWidget);
  });
}
