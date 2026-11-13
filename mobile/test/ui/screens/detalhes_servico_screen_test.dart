import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/ui/screens/detalhes_servico_screen.dart';

void main() {
  testWidgets(
    'DetalhesServicoScreen deve carregar e renderizar seções, múltiplas falhas e voltar com sucesso',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação completa do CRAS.',
              'orgao': {
                'orgaoId': 'org-01',
                'nome': 'SEMFAS',
                'esfera': 'MUNICIPAL',
              },
              'aplicabilidade': {
                'municipio': 'Aracaju',
                'uf': 'SE',
                'descricao': 'Para famílias em vulnerabilidade.',
              },
              'publicadaEm': '2026-10-14T15:00:00Z',
              'limitesOrientacao': 'Limites de teste.',
              'referencias': [
                {
                  'referenciaId': 'ref-1',
                  'fonteId': 'f-1',
                  'nome': 'Portal Aracaju',
                  'orgaoNome': 'Prefeitura',
                  'url': 'https://aracaju.se.gov.br',
                  'verificacao': {'estado': 'ULTIMA_TENTATIVA_SUCESSO'},
                },
                {
                  'referenciaId': 'ref-2',
                  'fonteId': 'f-2',
                  'nome': 'Portal Federal',
                  'orgaoNome': 'Gov.br',
                  'url': null,
                  'verificacao': {'estado': 'ULTIMA_TENTATIVA_FALHOU'},
                },
              ],
              'blocos': [
                {
                  'tipo': 'DOCUMENTOS_REQUISITOS',
                  'itens': [
                    {'itemId': '1', 'ordem': 1, 'texto': 'RG ou CNH de todos.'},
                  ],
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );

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

      // Dados renderizados + banner ADR-017
      expect(find.text('Atendimento no CRAS'), findsOneWidget);
      expect(find.text('Aviso sobre a fonte oficial'), findsOneWidget);
      expect(
        find.textContaining('Fonte afetada: Portal Federal'),
        findsOneWidget,
      );
      expect(find.text('Explicação completa do CRAS.'), findsOneWidget);
      expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
      expect(find.text('RG ou CNH de todos.'), findsOneWidget);
      // Em conformidade com RN-05, Etapas agora é renderizado com cartão explicativo quando não houver itens
      expect(
        find.text('Como buscar atendimento (Passo a passo)'),
        findsOneWidget,
      );
      expect(
        find.text('Passo a passo não detalhado pela fonte'),
        findsOneWidget,
      );
      expect(find.text('Fontes oficiais consultadas'), findsOneWidget);
      expect(find.text('Consultar Portal Aracaju'), findsOneWidget);
      expect(find.text('Voltar aos resultados'), findsOneWidget);
      expect(find.text('← Voltar aos resultados'), findsNothing);

      // Botão Voltar aciona pop
      await tester.tap(find.text('Voltar aos resultados'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve renderizar FeedbackDetalhes.naoEncontrado em caso de 404',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'SERVICO_NAO_DISPONIVEL',
              'message': 'As informações deste serviço não estão disponíveis para consulta no momento.',
            },
          }),
          404,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );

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
    },
  );

  testWidgets(
    'DetalhesServicoScreen nao deve causar overflow em 320dp com escala de fonte em 200%',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento Social Especializado no CRAS',
              'explicacao': 'Explicação acessível.',
              'orgao': {
                'orgaoId': 'org-01',
                'nome': 'SEMFAS',
                'esfera': 'MUNICIPAL',
              },
              'aplicabilidade': {
                'municipio': 'Aracaju',
                'uf': 'SE',
                'descricao': 'Para famílias.',
              },
              'publicadaEm': '2026-10-14T15:00:00Z',
              'limitesOrientacao': 'Limites de teste.',
              'referencias': [
                {
                  'referenciaId': 'ref-1',
                  'fonteId': 'f-1',
                  'nome': 'Portal Oficial da Assistência Social',
                  'orgaoNome': 'Prefeitura de Aracaju',
                  'url': 'https://aracaju.se.gov.br',
                  'verificacao': {'estado': 'SEM_TENTATIVA'},
                },
              ],
              'blocos': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: DetalhesServicoScreen(
              servicoId: 'srv-cras-aracaju-01',
              apiClient: apiClient,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Voltar aos resultados'), findsOneWidget);
      expect(
        find.text('Ainda não há consulta registrada a esta fonte.'),
        findsOneWidget,
      );
      // Deve renderizar seções e cartões neutros RN-05 mesmo em 320dp sem overflow
      expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
      expect(
        find.text('Documentos e requisitos não confirmados pela fonte'),
        findsOneWidget,
      );
      expect(
        find.text('Como buscar atendimento (Passo a passo)'),
        findsOneWidget,
      );
      expect(
        find.text('Passo a passo não detalhado pela fonte'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve exibir secoes de documentos e etapas mesmo sem itens retornados (RN-05)',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação sem blocos detalhados.',
              'orgao': {
                'orgaoId': 'org-01',
                'nome': 'SEMFAS',
                'esfera': 'MUNICIPAL',
              },
              'aplicabilidade': {
                'municipio': 'Aracaju',
                'uf': 'SE',
                'descricao': 'Para famílias.',
              },
              'publicadaEm': '2026-10-14T15:00:00Z',
              'limitesOrientacao': 'Limites de teste.',
              'referencias': [],
              'blocos': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-cras-aracaju-01',
            apiClient: apiClient,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
      expect(
        find.text('Documentos e requisitos não confirmados pela fonte'),
        findsOneWidget,
      );
      expect(
        find.text('Como buscar atendimento (Passo a passo)'),
        findsOneWidget,
      );
      expect(
        find.text('Passo a passo não detalhado pela fonte'),
        findsOneWidget,
      );
      // Atendimento sem itens deve continuar omitido
      expect(find.text('Onde buscar atendimento'), findsNothing);
    },
  );
}
