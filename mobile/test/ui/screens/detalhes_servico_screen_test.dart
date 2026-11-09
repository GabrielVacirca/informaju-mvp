import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/ui/screens/detalhes_servico_screen.dart';

void main() {
  testWidgets('DetalhesServicoScreen deve carregar e renderizar seções e voltar com sucesso', (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'data': {
            'servicoId': 'srv-cras-aracaju-01',
            'versaoPublicadaId': 'ver-01',
            'nome': 'Atendimento no CRAS',
            'explicacao': 'Explicação completa do CRAS.',
            'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
            'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias em vulnerabilidade.'},
            'publicadaEm': '2026-10-14T10:00:00Z',
            'limitesOrientacao': 'Limites de teste.',
            'referencias': [
              {
                'referenciaId': 'ref-1',
                'fonteId': 'f-1',
                'nome': 'Portal Aracaju',
                'orgaoNome': 'Prefeitura',
                'url': 'https://aracaju.se.gov.br',
                'verificacao': {'estado': 'ULTIMA_TENTATIVA_SUCESSO'}
              }
            ],
            'blocos': [
              {
                'tipo': 'DOCUMENTOS_REQUISITOS',
                'itens': [
                  {'itemId': '1', 'ordem': 1, 'texto': 'RG ou CNH de todos.'}
                ]
              }
            ]
          }
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

    await tester.pumpWidget(
      MaterialApp(
        home: DetalhesServicoScreen(
          servicoId: 'srv-cras-aracaju-01',
          apiClient: apiClient,
        ),
      ),
    );

    // Estado inicial de carregamento
    expect(find.text('Carregando informações do serviço...'), findsOneWidget);
    await tester.pumpAndSettle();

    // Dados renderizados
    expect(find.text('Atendimento no CRAS'), findsOneWidget);
    expect(find.text('Explicação completa do CRAS.'), findsOneWidget);
    expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
    expect(find.text('RG ou CNH de todos.'), findsOneWidget);
    expect(find.text('Fontes oficiais consultadas'), findsOneWidget);
    expect(find.text('← Voltar aos resultados'), findsOneWidget);

    // Botão Voltar aciona pop
    await tester.tap(find.text('← Voltar aos resultados'));
    await tester.pumpAndSettle();
  });

  testWidgets('DetalhesServicoScreen deve renderizar FeedbackDetalhes.naoEncontrado em caso de 404', (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'error': {
            'code': 'SERVICO_NAO_DISPONIVEL',
            'message': 'As informações deste serviço não estão disponíveis para consulta no momento.'
          }
        }),
        404,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final apiClient = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

    await tester.pumpWidget(
      MaterialApp(
        home: DetalhesServicoScreen(
          servicoId: 'srv-inexistente',
          apiClient: apiClient,
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Serviço não disponível para consulta'), findsOneWidget);
    expect(find.text('Voltar aos resultados da busca'), findsOneWidget);
  });
}
