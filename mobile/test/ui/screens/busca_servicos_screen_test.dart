import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/core/theme/escala_texto_notifier.dart';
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
    await tester.ensureVisible(find.text('Buscar'));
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
    await tester.ensureVisible(find.text('Buscar'));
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

  testWidgets('BuscaServicosScreen deve alternar para Explicar minha necessidade, abrir detalhes com badge de frescor e preservar estado ao voltar (CT-O4-11)', (tester) async {
    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/servicos/busca-necessidade')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'termoOriginal': 'remédio de pressão',
              'termoInterpretado': 'medicamentos gratuitos hipertensão',
              'orientacaoGeral': 'Retire medicamentos para hipertensão gratuitamente nas UBS.',
              'servicosRecomendados': [
                {
                  'id': 'srv-farmacia-01',
                  'nome': 'Farmácia Básica',
                  'explicacaoBreve': 'Dispensação gratuita de remédios essenciais nas UBS.',
                  'orgaoNome': 'SMS',
                  'orgaoEsfera': 'MUNICIPAL',
                  'motivoRecomendacao': 'Fornece medicamentos de uso contínuo sem custo.',
                },
              ],
              'avisoTransparencia': 'Sugerido com apoio de inteligência artificial.',
              'origem': 'GEMINI_AI',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.url.path.endsWith('/servicos/srv-farmacia-01')) {
        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-farmacia-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Farmácia Básica',
              'explicacao': 'Dispensação gratuita de remédios essenciais nas UBS.',
              'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Residentes.'},
              'publicadaEm': '2026-10-20T14:00:00Z',
              'dataAtualizacaoFormatada': '20 de outubro de 2026',
              'diasDesdeAtualizacao': 28,
              'rotuloAtualizacao': 'Atualizado recentemente',
              'limitesOrientacao': 'Limites oficiais.',
              'referencias': [],
              'blocos': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      return http.Response('{}', 404);
    });

    final apiClient = CatalogoApiClient(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BuscaServicosScreen(apiClient: apiClient),
      ),
    );

    final botaoModoNecessidade = find.text('Explicar minha necessidade');
    expect(botaoModoNecessidade, findsOneWidget);

    await tester.tap(botaoModoNecessidade);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'remédio de pressão');
    await tester.ensureVisible(find.text('Buscar orientação'));
    await tester.tap(find.text('Buscar orientação'));
    await tester.pumpAndSettle();

    expect(find.text('Orientação sugerida para sua necessidade'), findsOneWidget);
    expect(find.text('Farmácia Básica'), findsOneWidget);

    await tester.ensureVisible(find.text('Ver detalhes do serviço'));
    await tester.tap(find.text('Ver detalhes do serviço'));
    await tester.pumpAndSettle();

    expect(find.byType(DetalhesServicoScreen), findsOneWidget);
    expect(find.text('Informação verificada em 20 de outubro de 2026'), findsOneWidget);
    expect(find.text('Atualizado recentemente'), findsOneWidget);

    await tester.tap(find.text('Voltar aos resultados'));
    await tester.pumpAndSettle();

    // Relato e resultados preservados no modo necessidade
    expect(find.byType(DetalhesServicoScreen), findsNothing);
    expect(find.text('Orientação sugerida para sua necessidade'), findsOneWidget);
    expect(find.text('Farmácia Básica'), findsOneWidget);
    final campo = tester.widget<TextField>(find.byType(TextField));
    expect(campo.controller?.text, 'remédio de pressão');
  });

  testWidgets('BuscaServicosScreen em modo necessidade com EscalaTextoScope não deve dar overflow em 320x640 @ 200% com teclado aberto e deve expor SemanticsFlag.isSelected nos botões de modo', (tester) async {
    final handle = tester.ensureSemantics();
    final notifier = EscalaTextoNotifier(nivelInicial: NivelEscalaTexto.grande);
    final apiClient = CatalogoApiClient(
      client: MockClient((_) async => http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'termoOriginal': 'remédio de pressão',
                'termoInterpretado': 'medicamentos',
                'orientacaoGeral': 'Retire gratuitamente nas UBS de Aracaju.',
                'servicosRecomendados': [
                  {
                    'id': 'srv-farmacia-01',
                    'nome': 'Farmácia Básica',
                    'explicacaoBreve': 'Medicamentos gratuitos.',
                    'orgaoNome': 'SMS',
                    'orgaoEsfera': 'MUNICIPAL',
                    'motivoRecomendacao': 'Atende hipertensão.',
                  },
                ],
                'avisoTransparencia': 'Sugerido por IA.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          )),
    );

    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      EscalaTextoScope(
        notifier: notifier,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.6),
              viewInsets: EdgeInsets.only(bottom: 260),
            ),
            child: BuscaServicosScreen(apiClient: apiClient),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);

    final btnPalavraSem = tester.getSemantics(
      find.widgetWithText(OutlinedButton, 'Pesquisar por palavra-chave'),
    );
    final btnNecSem = tester.getSemantics(
      find.widgetWithText(OutlinedButton, 'Explicar minha necessidade'),
    );
    expect(btnPalavraSem.flagsCollection.isSelected, Tristate.isTrue);
    expect(btnNecSem.flagsCollection.isSelected, Tristate.isFalse);

    await tester.ensureVisible(find.text('Explicar minha necessidade'));
    await tester.tap(find.text('Explicar minha necessidade'));
    await tester.pumpAndSettle();

    expect(
      tester
          .getSemantics(find.widgetWithText(OutlinedButton, 'Explicar minha necessidade'))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.widgetWithText(OutlinedButton, 'Pesquisar por palavra-chave'))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );

    await tester.enterText(find.byType(TextField), 'remédio de pressão');
    await tester.ensureVisible(find.text('Buscar orientação'));
    await tester.tap(find.text('Buscar orientação'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Farmácia Básica'), findsOneWidget);
    handle.dispose();
  });

  testWidgets(
    'BuscaServicosScreen deve listar categorias, filtrar por categoria e preservar filtro ao abrir detalhes e voltar (CT-O5-09)',
    (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/categorias')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'categorias': [
                  {
                    'slug': 'saude',
                    'nome': 'Saúde',
                    'descricao': 'Vacinas e remédios gratuitos',
                    'totalServicos': 2,
                  },
                  {
                    'slug': 'transporte-mobilidade',
                    'nome': 'Transporte e Mobilidade',
                    'descricao': 'Passe livre e estacionamento',
                    'totalServicos': 1,
                  },
                ],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.endsWith('/servicos') &&
            request.url.queryParameters['categoria'] == 'saude') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'servicoId': 'srv-vacina-01',
                  'versaoPublicadaId': 'ver-01',
                  'nome': 'Vacinação para Pessoas 50+ e Idosos',
                  'explicacaoBreve': 'Imunização gratuita nas UBS de Aracaju.',
                  'orgao': {
                    'orgaoId': 'sms',
                    'nome': 'SMS',
                    'esfera': 'MUNICIPAL',
                  },
                  'publicadaEm': '2026-10-20T10:00:00Z',
                  'categoriaSlug': 'saude',
                  'categoriaNome': 'Saúde',
                },
              ],
              'meta': {
                'requestId': 'req-saude',
                'pagina': 1,
                'tamanhoPagina': 20,
                'totalItens': 1,
                'totalPaginas': 1,
                'maxPagina': 1000,
                'hasLimiteNavegacao': false,
                'hasProxima': false,
                'situacao': 'RESULTADOS',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.endsWith('/servicos/srv-vacina-01')) {
          return http.Response(
            jsonEncode({
              'data': {
                'servicoId': 'srv-vacina-01',
                'versaoPublicadaId': 'ver-01',
                'nome': 'Vacinação para Pessoas 50+ e Idosos',
                'explicacao': 'Calendário de vacinação nas UBS de Aracaju.',
                'orgao': {
                  'orgaoId': 'sms',
                  'nome': 'SMS',
                  'esfera': 'MUNICIPAL',
                },
                'aplicabilidade': {
                  'municipio': 'Aracaju',
                  'uf': 'SE',
                  'descricao': 'Pessoas 50+',
                },
                'publicadaEm': '2026-10-20T10:00:00Z',
                'limitesOrientacao': 'Leve documento e cartão de vacina.',
                'categoriaSlug': 'saude',
                'categoriaNome': 'Saúde',
                'referencias': [],
                'blocos': [],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response('{}', 404);
      });

      final apiClient = CatalogoApiClient(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BuscaServicosScreen(apiClient: apiClient),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Explorar por assunto'), findsOneWidget);
      expect(find.text('Saúde (2 serviços)'), findsOneWidget);

      await tester.ensureVisible(find.text('Saúde (2 serviços)'));
      await tester.tap(find.text('Saúde (2 serviços)'));
      await tester.pumpAndSettle();

      expect(find.text('Mostrando serviços de: Saúde'), findsOneWidget);
      expect(find.text('Vacinação para Pessoas 50+ e Idosos'), findsOneWidget);
      expect(
        find.textContaining('1 serviço encontrado em "Saúde"'),
        findsOneWidget,
      );

      // Abre detalhes e volta
      await tester.ensureVisible(find.text('Ver detalhes do serviço'));
      await tester.tap(find.text('Ver detalhes do serviço'));
      await tester.pumpAndSettle();

      expect(find.byType(DetalhesServicoScreen), findsOneWidget);
      await tester.tap(find.text('Voltar aos resultados'));
      await tester.pumpAndSettle();

      // Categoria ativa e resultados preservados
      expect(find.text('Mostrando serviços de: Saúde'), findsOneWidget);
      expect(find.text('Vacinação para Pessoas 50+ e Idosos'), findsOneWidget);

      // Limpa filtro de categoria
      await tester.ensureVisible(
        find.text('Ver todas as categorias / Limpar filtro'),
      );
      await tester.tap(find.text('Ver todas as categorias / Limpar filtro'));
      await tester.pumpAndSettle();

      expect(find.text('Mostrando serviços de: Saúde'), findsNothing);
      expect(find.text('Vacinação para Pessoas 50+ e Idosos'), findsNothing);
    },
  );

  testWidgets(
    'BuscaServicosScreen deve sincronizar texto editado/apagado no CampoBusca ao selecionar ou limpar categoria e ignorar resposta atrasada de busca anterior',
    (tester) async {
      final completerPrimeiraBusca = Completer<http.Response>();
      final queriesServicos = <Map<String, String>>[];

      final mockClient = MockClient((request) {
        if (request.url.path.endsWith('/categorias')) {
          return Future.value(
            http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'categorias': [
                    {
                      'slug': 'saude',
                      'nome': 'Saúde',
                      'descricao': 'Vacinas e remédios',
                      'totalServicos': 1,
                    },
                  ],
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            ),
          );
        }

        if (request.url.path.endsWith('/servicos')) {
          queriesServicos.add(Map<String, String>.from(request.url.queryParameters));
          if (queriesServicos.length == 1) {
            return completerPrimeiraBusca.future;
          }
          return Future.value(
            http.Response(
              jsonEncode({
                'data': [
                  {
                    'servicoId': 'srv-vacina-01',
                    'versaoPublicadaId': 'ver-01',
                    'nome': 'Vacinação 50+',
                    'explicacaoBreve': 'Vacinas nas UBS.',
                    'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
                    'publicadaEm': '2026-10-20T10:00:00Z',
                  },
                ],
                'meta': {
                  'requestId': 'req-${queriesServicos.length}',
                  'pagina': 1,
                  'tamanhoPagina': 20,
                  'totalItens': 1,
                  'totalPaginas': 1,
                  'maxPagina': 1000,
                  'hasLimiteNavegacao': false,
                  'hasProxima': false,
                  'situacao': 'RESULTADOS',
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            ),
          );
        }

        return Future.value(http.Response('{}', 404));
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BuscaServicosScreen(
            apiClient: CatalogoApiClient(client: mockClient),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1) Seleciona categoria (1ª requisição fica pendente) e limpa filtro antes de completar
      await tester.ensureVisible(find.text('Saúde (1 serviço)'));
      await tester.tap(find.text('Saúde (1 serviço)'));
      await tester.pump();

      await tester.ensureVisible(
        find.text('Ver todas as categorias / Limpar filtro'),
      );
      await tester.tap(find.text('Ver todas as categorias / Limpar filtro'));
      await tester.pump();

      // A resposta atrasada chega depois que o usuário já limpou o filtro: deve ser ignorada
      completerPrimeiraBusca.complete(
        http.Response(
          jsonEncode({
            'data': [
              {
                'servicoId': 'srv-atrasado',
                'versaoPublicadaId': 'ver-01',
                'nome': 'Serviço Atrasado',
                'explicacaoBreve': 'Não deve aparecer.',
                'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
                'publicadaEm': '2026-10-20T10:00:00Z',
              },
            ],
            'meta': {
              'requestId': 'req-atrasado',
              'pagina': 1,
              'tamanhoPagina': 20,
              'totalItens': 1,
              'totalPaginas': 1,
              'maxPagina': 1000,
              'hasLimiteNavegacao': false,
              'hasProxima': false,
              'situacao': 'RESULTADOS',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Serviço Atrasado'), findsNothing);

      // 2) Digita termo no campo sem clicar Buscar e toca na categoria: envia termo + categoria
      await tester.enterText(find.byType(TextField), 'vacina');
      await tester.pump();
      await tester.ensureVisible(find.text('Saúde (1 serviço)'));
      await tester.tap(find.text('Saúde (1 serviço)'));
      await tester.pumpAndSettle();

      expect(queriesServicos.last['termo'], 'vacina');
      expect(queriesServicos.last['categoria'], 'saude');
      expect(
        find.text('1 serviço encontrado para "vacina" em "Saúde":'),
        findsOneWidget,
      );

      // 3) Apaga o texto do campo e clica em Limpar filtro: como o campo está vazio, deve voltar ao estado inicial sem re-buscar 'vacina'
      final qtdRequisicoesAntesLimpar = queriesServicos.length;
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      await tester.ensureVisible(
        find.text('Ver todas as categorias / Limpar filtro'),
      );
      await tester.tap(find.text('Ver todas as categorias / Limpar filtro'));
      await tester.pumpAndSettle();

      expect(queriesServicos.length, qtdRequisicoesAntesLimpar);
      expect(find.text('Vacinação 50+'), findsNothing);
    },
  );
}
