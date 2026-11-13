/// Validador rigoroso de URLs para fontes oficiais e compartilhamento (ADR-021 / CT-O2-04 / CT-O2-11)
class UrlValidador {
  UrlValidador._();

  /// Valida e retorna uma [Uri] se a string fornecida for uma URL HTTP ou HTTPS válida,
  /// com host público estruturado (contendo pelo menos um ponto), sem credenciais (userInfo)
  /// e sem esquemas inseguros ou não-web (javascript:, ftp:, file:, mailto:).
  ///
  /// Retorna `null` se a URL for inválida, vazia ou insegura.
  static Uri? validarHttpHttps(String? url) {
    if (url == null) return null;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return null;
    }

    // Proibir credenciais embutidas na URL (ex: https://user:pass@host)
    if (uri.userInfo.isNotEmpty) {
      return null;
    }

    final host = uri.host.trim().toLowerCase();
    if (host.isEmpty) {
      return null;
    }

    // Exigir host estruturado com pelo menos um separador de domínio e proibir localhost
    if (host == 'localhost' || !host.contains('.') || host.startsWith('.') || host.endsWith('.')) {
      return null;
    }

    return uri;
  }
}
