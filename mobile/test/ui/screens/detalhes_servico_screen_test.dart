import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/services/abridor_link_externo.dart';
import 'package:informaju_mobile/core/services/compartilhador_orientacao.dart';
import 'package:informaju_mobile/core/theme/escala_texto_notifier.dart';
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
      // Na Onda 3 (RN-05), a seção de atendimento é permanente e exibe ausência conhecida
      expect(find.text('Onde buscar atendimento'), findsOneWidget);
      expect(
        find.text('Canais de atendimento não detalhados pela fonte'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve renderizar FeedbackDetalhes.naoEncontrado em caso de HTTP 400',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'REQUISICAO_INVALIDA',
              'message': 'Requisição inválida.',
            },
          }),
          400,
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
            servicoId: 'srv-invalido',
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
    'DetalhesServicoScreen deve exibir botao in-flow Compartilhar orientacao e acionar CompartilhadorOrientacao',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação completa do CRAS.',
              'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias.'},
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

      String? textoCompartilhado;
      final compartilhador = _FakeCompartilhadorOrientacao(
        aoCompartilhar: (texto) {
          textoCompartilhado = texto;
          return const ResultadoCompartilhamento(
            status: StatusCompartilhamento.copiado,
            mensagemFeedback: 'Orientação copiada para a área de transferência.',
          );
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-cras-aracaju-01',
            apiClient: apiClient,
            compartilhador: compartilhador,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Botão in-flow renderizado com rótulo e tamanho mínimo 56dp
      final botaoFinder = find.widgetWithText(ElevatedButton, 'Compartilhar orientação');
      expect(botaoFinder, findsOneWidget);
      final botaoSize = tester.getSize(botaoFinder);
      expect(botaoSize.height, greaterThanOrEqualTo(56.0));

      // Clicar no botão aciona compartilhamento e exibe feedback SnackBar
      await tester.ensureVisible(botaoFinder);
      await tester.tap(botaoFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(textoCompartilhado, isNotNull);
      expect(textoCompartilhado, contains('InformAju — Orientação sobre serviço público'));
      expect(textoCompartilhado, contains('Atendimento no CRAS'));
      expect(find.text('Orientação copiada para a área de transferência.'), findsOneWidget);
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve abrir link oficial com AbridorLinkExterno e exibir SnackBar de erro de 6s em caso de falha',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação do CRAS.',
              'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias.'},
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

      final abridorFalho = _FakeAbridorLinkExterno(retorno: false);

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-cras-aracaju-01',
            apiClient: apiClient,
            abridorLink: abridorFalho,
          ),
        ),
      );

      await tester.pumpAndSettle();

      final linkOficialFinder = find.text('Consultar Portal Aracaju');
      await tester.scrollUntilVisible(linkOficialFinder, 500.0);
      expect(linkOficialFinder, findsOneWidget);

      await tester.tap(linkOficialFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(abridorFalho.ultimaUrlAberta, 'https://aracaju.se.gov.br');
      expect(
        find.text('Não foi possível abrir o link oficial no navegador. Tente novamente mais tarde.'),
        findsOneWidget,
      );
      expect(find.text('Fechar'), findsOneWidget);
    },
  );

  testWidgets(
    'DetalhesServicoScreen nao deve exibir SnackBar quando compartilhamento for cancelado pelo usuario',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação.',
              'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias.'},
              'publicadaEm': '2026-10-14T15:00:00Z',
              'limitesOrientacao': 'Limites.',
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

      final compartilhadorCancelado = _FakeCompartilhadorOrientacao(
        aoCompartilhar: (_) => const ResultadoCompartilhamento(
          status: StatusCompartilhamento.cancelado,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-cras-aracaju-01',
            apiClient: apiClient,
            compartilhador: compartilhadorCancelado,
          ),
        ),
      );

      await tester.pumpAndSettle();

      final botaoFinder = find.widgetWithText(ElevatedButton, 'Compartilhar orientação');
      await tester.ensureVisible(botaoFinder);
      await tester.tap(botaoFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve exibir feedback quando compartilhamento for indisponivel',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação.',
              'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias.'},
              'publicadaEm': '2026-10-14T15:00:00Z',
              'limitesOrientacao': 'Limites.',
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

      final compartilhadorIndisponivel = _FakeCompartilhadorOrientacao(
        aoCompartilhar: (_) => const ResultadoCompartilhamento(
          status: StatusCompartilhamento.indisponivel,
          mensagemFeedback: 'Não foi possível compartilhar a orientação no momento.',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-cras-aracaju-01',
            apiClient: apiClient,
            compartilhador: compartilhadorIndisponivel,
          ),
        ),
      );

      await tester.pumpAndSettle();

      final botaoFinder = find.widgetWithText(ElevatedButton, 'Compartilhar orientação');
      await tester.ensureVisible(botaoFinder);
      await tester.tap(botaoFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(
        find.text('Não foi possível compartilhar a orientação no momento.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve exibir secao Onde buscar atendimento permanente mesmo sem canais no payload (RN-05)',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-cras-aracaju-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Atendimento no CRAS',
              'explicacao': 'Explicação do CRAS.',
              'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias.'},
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
              ],
              'blocos': [
                {
                  'tipo': 'DOCUMENTOS_REQUISITOS',
                  'itens': [
                    {'itemId': '1', 'ordem': 1, 'texto': 'Documento'},
                  ],
                },
                {
                  'tipo': 'ETAPAS',
                  'itens': [
                    {'itemId': '2', 'ordem': 1, 'texto': 'Etapa'},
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

      await tester.pumpAndSettle();

      expect(find.text('Onde buscar atendimento'), findsOneWidget);
      expect(find.text('Canais de atendimento não detalhados pela fonte'), findsOneWidget);
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve exibir BadgeDataAtualizacao junto ao AvisoFonteBanner (ADR-017) sem overflow em 320x640 @ 200%',
    (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-farmacia-01',
              'versaoPublicadaId': 'ver-02',
              'nome': 'Retirada de Medicamentos na Farmácia Básica',
              'explicacao': 'Dispensação gratuita de medicamentos essenciais.',
              'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Residentes.'},
              'publicadaEm': '2026-10-20T14:00:00Z',
              'dataAtualizacaoFormatada': '20 de outubro de 2026',
              'diasDesdeAtualizacao': 28,
              'rotuloAtualizacao': 'Atualizado recentemente',
              'limitesOrientacao': 'Limites oficiais.',
              'referencias': [
                {
                  'referenciaId': 'ref-1',
                  'fonteId': 'f-1',
                  'nome': 'Portal SMS Aracaju',
                  'orgaoNome': 'Prefeitura de Aracaju',
                  'url': 'https://aracaju.se.gov.br',
                  'verificacao': {'estado': 'ULTIMA_TENTATIVA_FALHOU'},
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

      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final notifier = EscalaTextoNotifier(nivelInicial: NivelEscalaTexto.grande);

      await tester.pumpWidget(
        EscalaTextoScope(
          notifier: notifier,
          child: MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(2.6),
                viewInsets: EdgeInsets.only(bottom: 260),
              ),
              child: DetalhesServicoScreen(
                servicoId: 'srv-farmacia-01',
                apiClient: apiClient,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('A+'), findsOneWidget);
      expect(find.text('Aviso sobre a fonte oficial'), findsOneWidget);
      expect(
        find.text('Informação verificada em 20 de outubro de 2026'),
        findsOneWidget,
      );
      expect(find.text('Atualizado recentemente'), findsOneWidget);
    },
  );

  testWidgets(
    'DetalhesServicoScreen deve exibir botao Explicar em linguagem mais simples, renderizar orientacao e abrir link oficial (CT-O5-10)',
    (tester) async {
      final abridorFake = _FakeAbridorLinkExterno(retorno: true);

      final mockClient = MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path.endsWith(
              '/servicos/srv-farmacia-01/linguagem-simples',
            )) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'servicoId': 'srv-farmacia-01',
                'servicoNome': 'Farmácia Básica',
                'resumoSimples':
                    'Pegue remédios de graça na UBS do seu bairro.',
                'paraQuemServe':
                    'Moradores de Aracaju com receita médica do SUS.',
                'passosPrincipais': ['Vá à UBS com receita e documento.'],
                'documentosPrincipais': ['RG e CPF', 'Receita do SUS'],
                'pontosDeAtencao': [
                  'Confirme a disponibilidade do medicamento.',
                ],
                'fontesOficiais': [
                  {
                    'referenciaId': 'ref-sms',
                    'titulo': 'Portal da Saúde de Aracaju',
                    'orgaoNome': 'SMS',
                    'urlOficial': 'https://www.aracaju.se.gov.br/saude',
                  },
                ],
                'avisoTransparencia':
                    'Explicação simplificada com apoio de inteligência artificial.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-farmacia-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Farmácia Básica',
              'explicacao': 'Dispensação de medicamentos essenciais nas UBS.',
              'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {
                'municipio': 'Aracaju',
                'uf': 'SE',
                'descricao': 'Moradores',
              },
              'publicadaEm': '2026-10-20T10:00:00Z',
              'limitesOrientacao': 'Limites oficiais.',
              'referencias': [],
              'blocos': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-farmacia-01',
            apiClient: CatalogoApiClient(client: mockClient),
            abridorLink: abridorFake,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final btnSimples = find.text('Explicar em linguagem mais simples');
      expect(btnSimples, findsOneWidget);

      await tester.ensureVisible(btnSimples);
      await tester.tap(btnSimples);
      await tester.pumpAndSettle();

      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
      expect(
        find.text('Pegue remédios de graça na UBS do seu bairro.'),
        findsOneWidget,
      );

      final btnFonte = find.text('Consultar Portal da Saúde de Aracaju');
      await tester.ensureVisible(btnFonte);
      await tester.tap(btnFonte);
      await tester.pumpAndSettle();

      expect(abridorFake.ultimaUrlAberta, 'https://www.aracaju.se.gov.br/saude');
    },
  );
}

class _FakeAbridorLinkExterno implements AbridorLinkExterno {
  final bool retorno;
  String? ultimaUrlAberta;

  _FakeAbridorLinkExterno({this.retorno = true});

  @override
  Future<bool> abrir(String url) async {
    ultimaUrlAberta = url;
    return retorno;
  }
}

class _FakeCompartilhadorOrientacao implements CompartilhadorOrientacao {
  final ResultadoCompartilhamento Function(String texto) aoCompartilhar;

  _FakeCompartilhadorOrientacao({required this.aoCompartilhar});

  @override
  Future<ResultadoCompartilhamento> compartilhar(
    String texto, {
    String? assunto,
    Rect? sharePositionOrigin,
  }) async {
    return aoCompartilhar(texto);
  }
}
