import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/detalhe_servico.dart';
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

  /// Resolve a URL padrão de acordo com a plataforma de execução
  /// - Emulador Android: 10.0.2.2:8080
  /// - Windows Desktop, Web, iOS Simulator, macOS, Linux: localhost:8080
  static String resolverBaseUrlPadrao() {
    if (kIsWeb) {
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

  /// Realiza busca textual no catálogo publicado de serviços
  Future<ResultadoBusca> buscarServicos({
    required String termo,
    int pagina = 1,
    int tamanhoPagina = 20,
  }) async {
    final uri = Uri.parse('$baseUrl/servicos').replace(
      queryParameters: {
        'termo': termo,
        'pagina': pagina.toString(),
        'tamanhoPagina': tamanhoPagina.toString(),
      },
    );

    try {
      final response = await _client.get(
        uri,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return ResultadoBusca.fromJson(body);
      }

      // Tratamento de erros HTTP estruturados (ex: 400, 422, 500)
      String mensagemAmigavel = 'Não foi possível realizar a busca no momento.';
      String? errorCode;

      try {
        final Map<String, dynamic> errorBody =
            jsonDecode(utf8.decode(response.bodyBytes));
        if (errorBody['error'] is Map) {
          final errorMap = errorBody['error'] as Map<String, dynamic>;
          errorCode = errorMap['code'] as String?;
          mensagemAmigavel = errorMap['message'] as String? ?? mensagemAmigavel;
        }
      } catch (_) {
        // Usa mensagem padrão caso o corpo não seja JSON padronizado
      }

      throw CatalogoApiException(
        message: mensagemAmigavel,
        statusCode: response.statusCode,
        code: errorCode,
      );
    } on TimeoutException {
      throw const CatalogoApiException(
        message: 'O servidor demorou muito para responder. Verifique sua conexão com a internet.',
      );
    } on SocketException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique sua internet.',
      );
    } on http.ClientException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique se o servidor está ativo e tente novamente.',
      );
    } on CatalogoApiException {
      rethrow;
    } catch (_) {
      throw const CatalogoApiException(
        message: 'Ocorreu um erro ao carregar as informações. Por favor, tente novamente.',
      );
    }
  }

  /// Obtém os detalhes completos de um serviço publicado por ID
  Future<DetalheServico> obterDetalhesServico(String servicoId) async {
    final uri = Uri.parse('$baseUrl/servicos/$servicoId');

    try {
      final response = await _client.get(
        uri,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        final data = body['data'] as Map<String, dynamic>? ?? {};
        return DetalheServico.fromJson(data);
      }

      String mensagemAmigavel =
          'As informações deste serviço não estão disponíveis para consulta no momento.';
      String? errorCode;

      try {
        final Map<String, dynamic> errorBody =
            jsonDecode(utf8.decode(response.bodyBytes));
        if (errorBody['error'] is Map) {
          final errorMap = errorBody['error'] as Map<String, dynamic>;
          errorCode = errorMap['code'] as String?;
          mensagemAmigavel = errorMap['message'] as String? ?? mensagemAmigavel;
        }
      } catch (_) {}

      throw CatalogoApiException(
        message: mensagemAmigavel,
        statusCode: response.statusCode,
        code: errorCode,
      );
    } on TimeoutException {
      throw const CatalogoApiException(
        message: 'O servidor demorou muito para responder. Verifique sua conexão com a internet.',
      );
    } on SocketException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique sua internet.',
      );
    } on http.ClientException {
      throw const CatalogoApiException(
        message: 'Não foi possível conectar ao servidor. Verifique se o servidor está ativo e tente novamente.',
      );
    } on CatalogoApiException {
      rethrow;
    } catch (_) {
      throw const CatalogoApiException(
        message: 'Ocorreu um erro ao carregar as informações do serviço. Por favor, tente novamente.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
