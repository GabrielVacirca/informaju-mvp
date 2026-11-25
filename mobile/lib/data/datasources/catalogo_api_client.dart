import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/categoria_resumo.dart';
import '../models/detalhe_servico.dart';
import '../models/necessidade_busca.dart';
import '../models/orientacao_linguagem_simples.dart';
import '../models/resultado_busca.dart';

/// Exceção personalizada para falhas na comunicação com a API de catálogo
class CatalogoApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  const CatalogoApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  @override
  String toString() =>
      'CatalogoApiException(statusCode: $statusCode, code: $code, message: $message)';
}

/// Cliente HTTP para consulta de serviços públicos no backend do InformAju
class CatalogoApiClient {
  final String baseUrl;
  final http.Client _client;

  CatalogoApiClient({
    http.Client? client,
    String? baseUrl,
  })  : baseUrl = baseUrl ?? resolverBaseUrlPadrao(),
        _client = client ?? http.Client();

  /// Resolve a URL padrão de acordo com a plataforma de execução:
  /// - Variável de compilação `--dart-define=INFORMAJU_API_BASE_URL=...` (se informada)
  /// - Flutter Web em rede local (ex.: `http://192.168.1.4:3001` no celular Android): usa o mesmo host na porta `8080`
  /// - Emulador Android nativo: `http://10.0.2.2:8080/api/v1`
  /// - Windows Desktop, Web local, iOS Simulator, macOS, Linux: `http://localhost:8080/api/v1`
  static String resolverBaseUrlPadrao({Uri? uriBaseAtual}) {
    const envBaseUrl = String.fromEnvironment(
      'INFORMAJU_API_BASE_URL',
      defaultValue: '',
    );
    if (envBaseUrl.trim().isNotEmpty) {
      return envBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    }

    if (kIsWeb || uriBaseAtual != null) {
      final uri = uriBaseAtual ?? Uri.base;
      final host = uri.host.trim();
      if (host.isNotEmpty && host != 'localhost' && host != '127.0.0.1') {
        final scheme = (uri.scheme == 'http' || uri.scheme == 'https')
            ? uri.scheme
            : 'http';
        return '$scheme://$host:8080/api/v1';
      }
      return 'http://localhost:8080/api/v1';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8080/api/v1';
      case TargetPlatform.iOS:
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return 'http://localhost:8080/api/v1';
    }
  }

  /// Lista as categorias que possuem ao menos um serviço publicado (Onda 5 / MVP-13)
  Future<List<CategoriaResumo>> listarCategorias() async {
    final uri = Uri.parse('$baseUrl/categorias');

    return _executarGet<List<CategoriaResumo>>(
      uri: uri,
      mensagemPadraoHttp:
          'Não foi possível carregar as categorias de serviços no momento.',
      mensagemGenerica:
          'Ocorreu um erro ao carregar as categorias. Por favor, tente novamente.',
      onSuccess: (body) {
        final data = body['data'];
        if (data is! Map<String, dynamic>) {
          return const <CategoriaResumo>[];
        }
        final rawCategorias = data['categorias'];
        if (rawCategorias is! List) {
          return const <CategoriaResumo>[];
        }
        final categorias = rawCategorias
            .whereType<Map<String, dynamic>>()
            .map(CategoriaResumo.fromJson)
            .toList();
        return List<CategoriaResumo>.unmodifiable(categorias);
      },
    );
  }

  /// Realiza busca textual e/ou por categoria no catálogo publicado de serviços
  Future<ResultadoBusca> buscarServicos({
    String termo = '',
    String? categoria,
    int pagina = 1,
    int tamanhoPagina = 20,
  }) async {
    final categoriaNormalizada = categoria?.trim() ?? '';
    final queryParameters = <String, String>{
      if (termo.trim().isNotEmpty || categoriaNormalizada.isEmpty)
        'termo': termo,
      if (categoriaNormalizada.isNotEmpty) 'categoria': categoriaNormalizada,
      'pagina': pagina.toString(),
      'tamanhoPagina': tamanhoPagina.toString(),
    };

    final uri = Uri.parse('$baseUrl/servicos').replace(
      queryParameters: queryParameters,
    );

    return _executarGet<ResultadoBusca>(
      uri: uri,
      mensagemPadraoHttp: 'Não foi possível realizar a busca no momento.',
      mensagemGenerica:
          'Ocorreu um erro ao carregar as informações. Por favor, tente novamente.',
      onSuccess: (body) => ResultadoBusca.fromJson(body),
    );
  }

  /// Obtém os detalhes completos de um serviço publicado por ID
  Future<DetalheServico> obterDetalhesServico(String servicoId) async {
    final idNormalizado = servicoId.trim();
    if (idNormalizado.isEmpty) {
      throw const CatalogoApiException(
        message:
            'As informações deste serviço não estão disponíveis para consulta no momento.',
        statusCode: 404,
        code: 'SERVICO_NAO_DISPONIVEL',
      );
    }

    final uri = Uri.parse(
      '$baseUrl/servicos/${Uri.encodeComponent(idNormalizado)}',
    );

    return _executarGet<DetalheServico>(
      uri: uri,
      mensagemPadraoHttp:
          'Não foi possível carregar as informações do serviço no momento. Tente novamente.',
      mensagemGenerica:
          'Ocorreu um erro ao carregar as informações do serviço. Por favor, tente novamente.',
      onSuccess: (body) {
        final data = body['data'] as Map<String, dynamic>? ?? {};
        return DetalheServico.fromJson(data);
      },
    );
  }

  /// Realiza descoberta assistida por necessidade em linguagem natural (Onda 4 / MVP-11)
  Future<NecessidadeBuscaResponse> buscarPorNecessidade(
    String descricaoNecessidade,
  ) async {
    final textoNormalizado = descricaoNecessidade.trim();
    if (textoNormalizado.isEmpty) {
      throw const CatalogoApiException(
        message:
            'Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.',
        statusCode: 400,
        code: 'REQUISICAO_INVALIDA',
      );
    }

    final uri = Uri.parse('$baseUrl/servicos/busca-necessidade');
    const mensagemPadrao =
        'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.';

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({'descricaoNecessidade': textoNormalizado}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> &&
            decoded['success'] == true &&
            decoded['data'] is Map<String, dynamic>) {
          return NecessidadeBuscaResponse.fromJson(
            decoded['data'] as Map<String, dynamic>,
          );
        }
        throw const CatalogoApiException(
          message: mensagemPadrao,
          statusCode: 200,
          code: 'RESPOSTA_INESPERADA',
        );
      }

      if (response.statusCode == 429) {
        throw CatalogoApiException(
          message: _resolverMensagem429(response.headers),
          statusCode: 429,
          code: 'LIMITE_REQUISICOES',
        );
      }

      String mensagemAmigavel =
          response.statusCode == 400 || response.statusCode == 422
              ? 'Descreva sua necessidade com pelo menos 3 caracteres (máximo 500).'
              : mensagemPadrao;
      String? errorCode;

      try {
        final Map<String, dynamic> errorBody =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        if (errorBody['error'] is Map) {
          final errorMap = errorBody['error'] as Map<String, dynamic>;
          errorCode = errorMap['code'] as String?;
          mensagemAmigavel = errorMap['message'] as String? ?? mensagemAmigavel;
        }
      } catch (_) {
        // Mantém mensagem acolhedora padrão quando o corpo não é JSON estruturado
      }

      throw CatalogoApiException(
        message: mensagemAmigavel,
        statusCode: response.statusCode,
        code: errorCode,
      );
    } on TimeoutException {
      throw const CatalogoApiException(
        message:
            'O servidor demorou muito para responder. Verifique sua conexão com a internet e tente novamente.',
      );
    } on SocketException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique sua internet.',
      );
    } on http.ClientException {
      throw const CatalogoApiException(
        message:
            'Não foi possível conectar ao servidor. Verifique se o servidor está ativo e tente novamente.',
      );
    } on CatalogoApiException {
      rethrow;
    } catch (_) {
      throw const CatalogoApiException(message: mensagemPadrao);
    }
  }

  /// Obtém orientação em linguagem simples para um serviço publicado (Onda 5 / MVP-12)
  Future<OrientacaoLinguagemSimples> obterOrientacaoLinguagemSimples(
    String servicoId,
  ) async {
    final idNormalizado = servicoId.trim();
    if (idNormalizado.isEmpty) {
      throw const CatalogoApiException(
        message:
            'As informações deste serviço não estão disponíveis para consulta no momento.',
        statusCode: 404,
        code: 'SERVICO_NAO_DISPONIVEL',
      );
    }

    final uri = Uri.parse(
      '$baseUrl/servicos/${Uri.encodeComponent(idNormalizado)}/linguagem-simples',
    );
    const mensagemPadrao =
        'Não foi possível preparar a explicação simplificada no momento. Tente novamente em alguns instantes.';

    try {
      final response = await _client
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> &&
            decoded['success'] == true &&
            decoded['data'] is Map<String, dynamic>) {
          return OrientacaoLinguagemSimples.fromJson(
            decoded['data'] as Map<String, dynamic>,
          );
        }
        throw const CatalogoApiException(
          message: mensagemPadrao,
          statusCode: 200,
          code: 'RESPOSTA_INESPERADA',
        );
      }

      if (response.statusCode == 429) {
        throw CatalogoApiException(
          message: _resolverMensagem429(response.headers),
          statusCode: 429,
          code: 'LIMITE_REQUISICOES',
        );
      }

      String mensagemAmigavel = response.statusCode == 404
          ? 'As informações deste serviço não estão disponíveis para consulta no momento.'
          : mensagemPadrao;
      String? errorCode;

      try {
        final Map<String, dynamic> errorBody =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        if (errorBody['error'] is Map) {
          final errorMap = errorBody['error'] as Map<String, dynamic>;
          errorCode = errorMap['code'] as String?;
          mensagemAmigavel = errorMap['message'] as String? ?? mensagemAmigavel;
        }
      } catch (_) {
        // Mantém mensagem acolhedora padrão quando o corpo não é JSON estruturado
      }

      throw CatalogoApiException(
        message: mensagemAmigavel,
        statusCode: response.statusCode,
        code: errorCode,
      );
    } on TimeoutException {
      throw const CatalogoApiException(
        message:
            'O servidor demorou muito para responder. Verifique sua conexão com a internet e tente novamente.',
      );
    } on SocketException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique sua internet.',
      );
    } on http.ClientException {
      throw const CatalogoApiException(
        message:
            'Não foi possível conectar ao servidor. Verifique se o servidor está ativo e tente novamente.',
      );
    } on CatalogoApiException {
      rethrow;
    } catch (_) {
      throw const CatalogoApiException(message: mensagemPadrao);
    }
  }

  Future<T> _executarGet<T>({
    required Uri uri,
    required String mensagemPadraoHttp,
    required String mensagemGenerica,
    required T Function(Map<String, dynamic> body) onSuccess,
  }) async {
    try {
      final response = await _client.get(
        uri,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return onSuccess(body);
      }

      if (response.statusCode == 429) {
        throw CatalogoApiException(
          message: _resolverMensagem429(response.headers),
          statusCode: 429,
          code: 'LIMITE_REQUISICOES',
        );
      }

      String mensagemAmigavel = response.statusCode == 404
          ? 'As informações deste serviço não estão disponíveis para consulta no momento.'
          : mensagemPadraoHttp;
      String? errorCode;

      try {
        final Map<String, dynamic> errorBody =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        if (errorBody['error'] is Map) {
          final errorMap = errorBody['error'] as Map<String, dynamic>;
          errorCode = errorMap['code'] as String?;
          mensagemAmigavel = errorMap['message'] as String? ?? mensagemAmigavel;
        }
      } catch (_) {
        // Usa mensagem padrão amigável caso o corpo não seja JSON estruturado
      }

      throw CatalogoApiException(
        message: mensagemAmigavel,
        statusCode: response.statusCode,
        code: errorCode,
      );
    } on TimeoutException {
      throw const CatalogoApiException(
        message:
            'O servidor demorou muito para responder. Verifique sua conexão com a internet.',
      );
    } on SocketException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique sua internet.',
      );
    } on http.ClientException {
      throw const CatalogoApiException(
        message:
            'Não foi possível conectar ao servidor. Verifique se o servidor está ativo e tente novamente.',
      );
    } on CatalogoApiException {
      rethrow;
    } catch (_) {
      throw CatalogoApiException(message: mensagemGenerica);
    }
  }

  String _resolverMensagem429(Map<String, String> headers) {
    String? retryAfter;
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'retry-after') {
        retryAfter = entry.value.trim();
        break;
      }
    }

    final segundos = retryAfter != null ? int.tryParse(retryAfter) : null;
    if (segundos != null && segundos > 0) {
      return 'Foram feitas muitas consultas em pouco tempo. Por favor, aguarde $segundos segundos antes de tentar novamente.';
    }

    return 'Foram feitas muitas consultas em pouco tempo. Por favor, aguarde um momento antes de tentar novamente.';
  }

  void dispose() {
    _client.close();
  }
}
