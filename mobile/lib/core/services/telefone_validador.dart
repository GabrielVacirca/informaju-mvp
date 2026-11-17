/// Validador e formatador defensivo para números de telefone brasileiros com DDD (F09 / CT-O3-03 / CT-O3-06).
/// Suporta telefones fixos (10 dígitos) e móveis (11 dígitos).
class TelefoneValidador {
  TelefoneValidador._();

  static final RegExp _digitosRegex = RegExp(r'\D');
  static final RegExp _padraoFixo = RegExp(r'^[1-9]{2}[2-5][0-9]{7}$');
  static final RegExp _padraoMovel = RegExp(r'^[1-9]{2}9[0-9]{8}$');

  /// Remove todos os caracteres que não sejam dígitos numéricos.
  static String apenasDigitos(String? telefone) {
    if (telefone == null) {
      return '';
    }
    return telefone.replaceAll(_digitosRegex, '');
  }

  /// Valida se a string fornecida representa um telefone fixo (10 dígitos) ou móvel (11 dígitos)
  /// com DDD brasileiro válido (11 a 99).
  static bool ehValido(String? telefone) {
    if (telefone == null || telefone.trim().isEmpty) {
      return false;
    }
    final digitos = apenasDigitos(telefone);
    return _padraoFixo.hasMatch(digitos) || _padraoMovel.hasMatch(digitos);
  }

  /// Formata o telefone no padrão canônico:
  /// - Fixo: (XX) XXXX-XXXX
  /// - Móvel: (XX) 9XXXX-XXXX
  /// Se o número for inválido, retorna a string original inalterada.
  static String formatar(String? telefone) {
    if (telefone == null) {
      return '';
    }
    final digitos = apenasDigitos(telefone);
    if (_padraoFixo.hasMatch(digitos)) {
      return '(${digitos.substring(0, 2)}) ${digitos.substring(2, 6)}-${digitos.substring(6, 10)}';
    }
    if (_padraoMovel.hasMatch(digitos)) {
      return '(${digitos.substring(0, 2)}) ${digitos.substring(2, 7)}-${digitos.substring(7, 11)}';
    }
    return telefone;
  }

  /// Retorna o número formatado caso válido; se nulo ou inválido, retorna o valor original sem exceções.
  static String? formatarOuMesmo(String? telefone) {
    if (telefone == null) {
      return null;
    }
    if (ehValido(telefone)) {
      return formatar(telefone);
    }
    return telefone;
  }

  /// Gera a URI segura de chamada no formato "tel:+55XXXXXXXXXXX" contendo apenas dígitos numéricos.
  /// Retorna null se o telefone não for válido ou for nulo.
  static String? gerarUriTel(String? telefone) {
    if (!ehValido(telefone)) {
      return null;
    }
    final digitos = apenasDigitos(telefone);
    return 'tel:+55$digitos';
  }
}
