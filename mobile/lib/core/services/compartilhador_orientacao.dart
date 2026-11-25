import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'clipboard_fallback_stub.dart'
    if (dart.library.js_interop) 'clipboard_fallback_web.dart';

/// Estado resultante de uma tentativa de compartilhamento da orientação (F13 / MVP-06)
enum StatusCompartilhamento {
  compartilhado,
  copiado,
  cancelado,
  indisponivel,
}

/// Resultado estruturado contendo status e mensagem amigável para exibição
class ResultadoCompartilhamento {
  final StatusCompartilhamento status;
  final String? mensagemFeedback;

  const ResultadoCompartilhamento({
    required this.status,
    this.mensagemFeedback,
  });
}

typedef ShareCallback = Future<ShareResult> Function(
  String texto, {
  String? subject,
  Rect? sharePositionOrigin,
});

typedef ClipboardCallback = Future<void> Function(String texto);

/// Interface abstrata injetável para acionar compartilhamento nativo com fallback
abstract class CompartilhadorOrientacao {
  Future<ResultadoCompartilhamento> compartilhar(
    String texto, {
    String? assunto,
    Rect? sharePositionOrigin,
  });
}

/// Implementação nativa que delega para `share_plus` e utiliza `Clipboard` como fallback resiliente
class CompartilhadorOrientacaoNativo implements CompartilhadorOrientacao {
  final ShareCallback _share;
  final ClipboardCallback _clipboard;

  const CompartilhadorOrientacaoNativo({
    ShareCallback? customShare,
    ClipboardCallback? customClipboard,
  })  : _share = customShare ?? _defaultShare,
        _clipboard = customClipboard ?? _defaultClipboard;

  static Future<ShareResult> _defaultShare(
    String texto, {
    String? subject,
    Rect? sharePositionOrigin,
  }) async {
    // Em Flutter Web acessado por HTTP em IP de rede local (ex.: http://192.168.x.x),
    // o navegador desabilita `navigator.share` (exclusivo de HTTPS/localhost) e o
    // `share_plus` abre um `mailto:` indesejado. Nesses casos, sinalizamos `unavailable`
    // diretamente para acionar a cópia limpa da orientação para a área de transferência.
    if (kIsWeb) {
      final scheme = Uri.base.scheme.toLowerCase();
      final host = Uri.base.host.toLowerCase();
      final isContextoSeguroWebShare =
          scheme == 'https' || host == 'localhost' || host == '127.0.0.1';
      if (!isContextoSeguroWebShare) {
        return ShareResult.unavailable;
      }
    }
    return Share.share(
      texto,
      subject: subject,
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  static Future<void> _defaultClipboard(String texto) async {
    try {
      await Clipboard.setData(ClipboardData(text: texto));
    } catch (_) {
      final copiadoViaFallback = await copiarTextoFallbackPlataforma(texto);
      if (!copiadoViaFallback) {
        rethrow;
      }
    }
  }

  @override
  Future<ResultadoCompartilhamento> compartilhar(
    String texto, {
    String? assunto,
    Rect? sharePositionOrigin,
  }) async {
    try {
      final resultado = await _share(
        texto,
        subject: assunto,
        sharePositionOrigin: sharePositionOrigin,
      );

      switch (resultado.status) {
        case ShareResultStatus.success:
          return const ResultadoCompartilhamento(
            status: StatusCompartilhamento.compartilhado,
          );
        case ShareResultStatus.dismissed:
          // Usuário cancelou a folha nativa; NÃO copiar para o Clipboard
          return const ResultadoCompartilhamento(
            status: StatusCompartilhamento.cancelado,
          );
        case ShareResultStatus.unavailable:
          return await _copiarParaClipboard(texto);
      }
    } catch (_) {
      // Falha ou indisponibilidade de plugin nativo dispara fallback para a área de transferência
      return await _copiarParaClipboard(texto);
    }
  }

  Future<ResultadoCompartilhamento> _copiarParaClipboard(String texto) async {
    try {
      await _clipboard(texto);
      return const ResultadoCompartilhamento(
        status: StatusCompartilhamento.copiado,
        mensagemFeedback: 'Orientação copiada para a área de transferência.',
      );
    } catch (_) {
      return const ResultadoCompartilhamento(
        status: StatusCompartilhamento.indisponivel,
        mensagemFeedback: 'Não foi possível compartilhar a orientação no momento.',
      );
    }
  }
}
