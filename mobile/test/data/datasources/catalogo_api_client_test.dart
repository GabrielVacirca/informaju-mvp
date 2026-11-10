import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';

void main() {
  test('resolverBaseUrlPadrao deve retornar URL adequada para a plataforma', () {
    final urlPadrao = CatalogoApiClient.resolverBaseUrlPadrao();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      expect(urlPadrao, 'http://localhost:8080/api/v1');
    } else {
      expect(urlPadrao, 'http://10.0.2.2:8080/api/v1');
    }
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
}
