/**
 * Utilitário defensivo para validação, sanitização e formatação de números de telefone brasileiros (F09 / CT-O3-03 / CT-O3-06).
 * Alinhado estritamente às regras do TelefoneValidador do backend.
 */

const DIGITOS_REGEX = /\D/g;
const PADRAO_FIXO = /^[1-9]{2}[2-5][0-9]{7}$/;
const PADRAO_MOVEL = /^[1-9]{2}9[0-9]{8}$/;

/**
 * Remove todos os caracteres não-dígitos da string.
 */
export function apenasDigitos(telefone?: string | null): string {
  if (!telefone) {
    return '';
  }
  return telefone.replace(DIGITOS_REGEX, '');
}

/**
 * Valida se a string representa um telefone fixo (10 dígitos) ou móvel (11 dígitos)
 * brasileiro com DDD válido (11 a 99).
 */
export function ehTelefoneValido(telefone?: string | null): boolean {
  const digitos = apenasDigitos(telefone);
  return PADRAO_FIXO.test(digitos) || PADRAO_MOVEL.test(digitos);
}

/**
 * Formata o telefone no padrão canônico:
 * - Fixo: (XX) XXXX-XXXX
 * - Móvel: (XX) 9XXXX-XXXX
 * Se for inválido ou nulo, retorna a string original (ou vazia se nula).
 */
export function formatarTelefone(telefone?: string | null): string {
  if (!telefone) {
    return '';
  }
  const digitos = apenasDigitos(telefone);
  if (PADRAO_FIXO.test(digitos)) {
    return `(${digitos.slice(0, 2)}) ${digitos.slice(2, 6)}-${digitos.slice(6, 10)}`;
  }
  if (PADRAO_MOVEL.test(digitos)) {
    return `(${digitos.slice(0, 2)}) ${digitos.slice(2, 7)}-${digitos.slice(7, 11)}`;
  }
  return telefone;
}

/**
 * Gera URI segura de chamada no formato "tel:+55XXXXXXXXXXX" contendo apenas dígitos numéricos.
 * Retorna null se o telefone for inválido ou nulo, prevenindo injeções de protocolos arbitrários.
 */
export function gerarUriTel(telefone?: string | null): string | null {
  if (!ehTelefoneValido(telefone)) {
    return null;
  }
  const digitos = apenasDigitos(telefone);
  return `tel:+55${digitos}`;
}
