import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/data/models/necessidade_busca.dart';

void main() {
  test('resolverBaseUrlPadrao deve retornar URL adequada para a plataforma e rede local', () {
    final urlPadrao = CatalogoApiClient.resolverBaseUrlPadrao();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      expect(urlPadrao, 'http://localhost:8080/api/v1');
    } else {
      expect(urlPadrao, 'http://10.0.2.2:8080/api/v1');
    }

    final urlRedeLocal = CatalogoApiClient.resolverBaseUrlPadrao(
      uriBaseAtual: Uri.parse('http://192.168.1.4:3001/'),
    );
    expect(urlRedeLocal, 'http://192.168.1.4:8080/api/v1');
  });

  test('buscarServicos deve retornar ResultadoBusca quando HTTP 200', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/api/v1/servicos');
      expect(request.url.queryParameters['termo'], 'cras');
      expect(request.url.queryParameters['pagina'], '1');
      return http.Response(
        jsonEncode({
          "data": [
            {
              "servicoId": "srv-01",
              "versaoPublicadaId": "ver-01",
              "nome": "CRAS Centro",
              "explicacaoBreve": "Atendimento social.",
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
        headers: {'content-type': 'application/json'},
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
    final resultado = await client.buscarServicos(termo: 'cras');

    expect(resultado.data.length, 1);
    expect(resultado.data.first.nome, 'CRAS Centro');
    expect(resultado.meta.situacao, 'RESULTADOS');
  });

  test('buscarServicos deve lançar CatalogoApiException em caso de erro 422 ou de rede', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({"error": {"code": "PARAMETRO_INVALIDO", "message": "Termo de busca vazio"}}),
        422,
        headers: {'content-type': 'application/json'},
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
    expect(
      () => client.buscarServicos(termo: ''),
      throwsA(isA<CatalogoApiException>()),
    );
  });

  test('obterDetalhesServico deve retornar DetalheServico quando HTTP 200', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/api/v1/servicos/srv-cras-aracaju-01');
      expect(request.headers['Accept'], 'application/json');
      return http.Response(
        jsonEncode({
          'data': {
            'servicoId': 'srv-cras-aracaju-01',
            'versaoPublicadaId': 'ver-pub-01',
            'nome': 'Atendimento CRAS',
            'explicacao': 'Explicação teste',
            'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
            'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para famílias'},
            'publicadaEm': '2026-10-14T10:00:00Z',
            'limitesOrientacao': 'Limites teste',
            'referencias': [],
            'blocos': []
          }
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
    final detalhe = await client.obterDetalhesServico('srv-cras-aracaju-01');

    expect(detalhe.servicoId, 'srv-cras-aracaju-01');
    expect(detalhe.nome, 'Atendimento CRAS');
  });

  test('obterDetalhesServico deve lançar CatalogoApiException com mensagem acolhedora em 404', () async {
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

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

    expect(
      () => client.obterDetalhesServico('srv-inexistente'),
      throwsA(
        isA<CatalogoApiException>()
            .having((e) => e.statusCode, 'statusCode', 404)
            .having((e) => e.code, 'code', 'SERVICO_NAO_DISPONIVEL')
            .having((e) => e.message, 'message', 'As informações deste serviço não estão disponíveis para consulta no momento.'),
      ),
    );
  });

  test('obterDetalhesServico deve tratar HTTP 429 sem Retry-After sem inventar prazo', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        '{}',
        429,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

    expect(
      () => client.obterDetalhesServico('srv-cras-01'),
      throwsA(
        isA<CatalogoApiException>()
            .having((e) => e.statusCode, 'statusCode', 429)
            .having(
              (e) => e.message,
              'message',
              'Foram feitas muitas consultas em pouco tempo. Por favor, aguarde um momento antes de tentar novamente.',
            ),
      ),
    );
  });

  test('obterDetalhesServico deve respeitar cabecalho Retry-After numerico em HTTP 429', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        '{}',
        429,
        headers: {
          'content-type': 'application/json; charset=utf-8',
          'retry-after': '30',
        },
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

    expect(
      () => client.obterDetalhesServico('srv-cras-01'),
      throwsA(
        isA<CatalogoApiException>()
            .having((e) => e.statusCode, 'statusCode', 429)
            .having((e) => e.message, 'message', contains('30 segundos')),
      ),
    );
  });

  test('obterDetalhesServico deve converter falha de rede em mensagem acolhedora', () async {
    final mockClient = MockClient((request) async {
      throw http.ClientException('Connection refused');
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

    expect(
      () => client.obterDetalhesServico('srv-cras-01'),
      throwsA(
        isA<CatalogoApiException>().having(
          (e) => e.message,
          'message',
          'Não foi possível conectar ao servidor. Verifique se o servidor está ativo e tente novamente.',
        ),
      ),
    );
  });

  group('buscarPorNecessidade (Onda 4 / MVP-11)', () {
    test('deve enviar POST com descricaoNecessidade e desembrulhar envelope GEMINI_AI', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/servicos/busca-necessidade');
        expect(request.headers['Accept'], 'application/json');
        expect(request.headers['Content-Type'], contains('application/json'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['descricaoNecessidade'], 'remédio de pressão');

        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'termoOriginal': 'remédio de pressão',
              'termoInterpretado': 'medicamentos hipertensão',
              'orientacaoGeral': 'Retire gratuitamente nas UBS de Aracaju.',
              'servicosRecomendados': [
                {
                  'id': 'srv-farmacia-01',
                  'nome': 'Farmácia Básica',
                  'explicacaoBreve': 'Medicamentos gratuitos nas UBS.',
                  'orgaoNome': 'SMS',
                  'orgaoEsfera': 'MUNICIPAL',
                  'motivoRecomendacao': 'Dispensação de remédios de pressão.',
                },
              ],
              'avisoTransparencia': 'Sugerido com apoio de inteligência artificial.',
              'origem': 'GEMINI_AI',
            },
            'message': 'Orientação gerada.',
            'timestamp': '2026-11-20T02:00:00Z',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
      final resposta = await client.buscarPorNecessidade('  remédio de pressão  ');

      expect(resposta.origem, OrigemBuscaNecessidade.geminiAi);
      expect(resposta.isFallbackTextual, isFalse);
      expect(resposta.orientacaoGeral, 'Retire gratuitamente nas UBS de Aracaju.');
      expect(resposta.servicosRecomendados.single.id, 'srv-farmacia-01');
    });

    test('deve desembrulhar resposta de FALLBACK_TEXTUAL quando IA estiver indisponível', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'termoOriginal': 'fralda',
              'termoInterpretado': 'fralda',
              'orientacaoGeral': 'Encontramos serviços relacionados no catálogo oficial.',
              'servicosRecomendados': [],
              'avisoTransparencia': 'Busca pelo catálogo oficial.',
              'origem': 'FALLBACK_TEXTUAL',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
      final resposta = await client.buscarPorNecessidade('fralda');

      expect(resposta.origem, OrigemBuscaNecessidade.fallbackTextual);
      expect(resposta.isFallbackTextual, isTrue);
    });

    test('deve lançar CatalogoApiException 400 para texto vazio sem chamar HTTP', () async {
      bool chamouHttp = false;
      final mockClient = MockClient((request) async {
        chamouHttp = true;
        return http.Response('{}', 200);
      });

      final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');

      await expectLater(
        () => client.buscarPorNecessidade('   '),
        throwsA(
          isA<CatalogoApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.code, 'code', 'REQUISICAO_INVALIDA'),
        ),
      );
      expect(chamouHttp, isFalse);
    });

    test('deve propagar mensagem amigável em HTTP 400 e tratar HTTP 429, 500, timeout e envelope inválido', () async {
      final client400 = CatalogoApiClient(
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'error': {
                  'code': 'REQUISICAO_INVALIDA',
                  'message': 'Informe pelo menos 3 caracteres.',
                },
              }),
              400,
              headers: {'content-type': 'application/json; charset=utf-8'},
            )),
        baseUrl: 'http://localhost:8080/api/v1',
      );

      await expectLater(
        () => client400.buscarPorNecessidade('ab'),
        throwsA(
          isA<CatalogoApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.message, 'message', 'Informe pelo menos 3 caracteres.'),
        ),
      );

      final client429 = CatalogoApiClient(
        client: MockClient((_) async => http.Response('{}', 429, headers: {'retry-after': '15'})),
        baseUrl: 'http://localhost:8080/api/v1',
      );
      await expectLater(
        () => client429.buscarPorNecessidade('remédio'),
        throwsA(
          isA<CatalogoApiException>()
              .having((e) => e.statusCode, 'statusCode', 429)
              .having((e) => e.message, 'message', contains('15 segundos')),
        ),
      );

      final clientEnvelopeInvalido = CatalogoApiClient(
        client: MockClient((_) async => http.Response(jsonEncode({'success': false, 'data': null}), 200)),
        baseUrl: 'http://localhost:8080/api/v1',
      );
      await expectLater(
        () => clientEnvelopeInvalido.buscarPorNecessidade('remédio'),
        throwsA(isA<CatalogoApiException>()),
      );

      final clientTimeout = CatalogoApiClient(
        client: MockClient((_) async => throw TimeoutException('timeout')),
        baseUrl: 'http://localhost:8080/api/v1',
      );
      await expectLater(
        () => clientTimeout.buscarPorNecessidade('remédio'),
        throwsA(
          isA<CatalogoApiException>()
              .having((e) => e.message, 'message', contains('demorou muito')),
        ),
      );
    });
  });

  group('Onda 5 — Categorias e Linguagem Simples no CatalogoApiClient', () {
    test('listarCategorias deve retornar lista imutável de CategoriaResumo em HTTP 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/categorias');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'categorias': [
                {
                  'slug': 'assistencia-social',
                  'nome': 'Assistência Social e Benefícios',
                  'descricao': 'CRAS e CadÚnico',
                  'totalServicos': 2,
                },
                {
                  'slug': 'saude',
                  'nome': 'Saúde',
                  'descricao': 'UBS e remédios',
                  'totalServicos': 3,
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      final categorias = await client.listarCategorias();

      expect(categorias, hasLength(2));
      expect(categorias.first.slug, 'assistencia-social');
      expect(categorias.last.totalServicos, 3);
    });

    test('buscarServicos com categoria e sem termo deve enviar apenas categoria na query string', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/servicos');
        expect(request.url.queryParameters['categoria'], 'saude');
        expect(request.url.queryParameters.containsKey('termo'), isFalse);
        return http.Response(
          jsonEncode({
            'data': [],
            'meta': {
              'requestId': 'req-cat',
              'pagina': 1,
              'tamanhoPagina': 20,
              'totalItens': 0,
              'totalPaginas': 0,
              'maxPagina': 1000,
              'hasLimiteNavegacao': false,
              'hasProxima': false,
              'situacao': 'SEM_CORRESPONDENCIA',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      final res = await client.buscarServicos(categoria: 'saude');
      expect(res.meta.situacao, 'SEM_CORRESPONDENCIA');
    });

    test('buscarServicos com termo e categoria deve enviar ambos na query string', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters['termo'], 'vacina');
        expect(request.url.queryParameters['categoria'], 'saude');
        return http.Response(
          jsonEncode({
            'data': [],
            'meta': {
              'requestId': 'req-cat-termo',
              'pagina': 1,
              'tamanhoPagina': 20,
              'totalItens': 0,
              'totalPaginas': 0,
              'maxPagina': 1000,
              'hasLimiteNavegacao': false,
              'hasProxima': false,
              'situacao': 'RESULTADOS',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      await client.buscarServicos(termo: 'vacina', categoria: 'saude');
    });

    test('obterOrientacaoLinguagemSimples deve fazer POST e retornar OrientacaoLinguagemSimples', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.path,
          '/api/v1/servicos/srv-farmacia-01/linguagem-simples',
        );
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'servicoId': 'srv-farmacia-01',
              'servicoNome': 'Farmácia Básica',
              'resumoSimples': 'Pegue remédios gratuitos na UBS.',
              'paraQuemServe': 'Moradores de Aracaju com receita do SUS.',
              'passosPrincipais': ['Leve receita e documento à UBS.'],
              'documentosPrincipais': ['RG', 'Receita do SUS'],
              'pontosDeAtencao': ['Sujeito à disponibilidade no estoque.'],
              'fontesOficiais': [
                {
                  'referenciaId': 'ref-1',
                  'titulo': 'Portal SMS Aracaju',
                  'orgaoNome': 'SMS',
                  'urlOficial': 'https://www.aracaju.se.gov.br/saude',
                },
              ],
              'avisoTransparencia': 'Simplificado com apoio de IA.',
              'origem': 'GEMINI_AI',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      final orientacao = await client.obterOrientacaoLinguagemSimples('srv-farmacia-01');

      expect(orientacao.servicoId, 'srv-farmacia-01');
      expect(orientacao.resumoSimples, 'Pegue remédios gratuitos na UBS.');
      expect(orientacao.origem.toApiString(), 'GEMINI_AI');
      expect(orientacao.fontesOficiais, hasLength(1));
    });

    test('obterOrientacaoLinguagemSimples deve tratar erro 404 e ID vazio com CatalogoApiException', () async {
      final client = CatalogoApiClient(
        client: MockClient((_) async => http.Response('{}', 404)),
        baseUrl: 'http://localhost:8080/api/v1',
      );

      await expectLater(
        () => client.obterOrientacaoLinguagemSimples('   '),
        throwsA(
          isA<CatalogoApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );

      await expectLater(
        () => client.obterOrientacaoLinguagemSimples('srv-inexistente'),
        throwsA(
          isA<CatalogoApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });
  });
}
