/**
 * Sanitiza e valida URLs oficiais para exibição e links externos (ADR-021 / Onda 2).
 *
 * Regras estritas de segurança e privacidade:
 * 1. Esquema deve ser estritamente 'http:' ou 'https:'.
 * 2. Hostname não pode ser vazio.
 * 3. Proibido credenciais embutidas (userInfo: username ou password).
 * 4. Esquemas executáveis ou perigosos (javascript:, data:, file:) retornam null.
 * 5. URLs relativas ou strings vazias/em branco retornam null.
 */
export function sanitizarUrlOficial(url: string | null | undefined): string | null {
  if (!url || typeof url !== 'string') {
    return null;
  }

  const trimmed = url.trim();
  if (!trimmed) {
    return null;
  }

  try {
    const parsed = new URL(trimmed);
    const protocol = parsed.protocol.toLowerCase();

    if (protocol !== 'http:' && protocol !== 'https:') {
      return null;
    }

    if (!parsed.hostname) {
      return null;
    }

    if (parsed.username || parsed.password) {
      return null;
    }

    return parsed.href;
  } catch {
    return null;
  }
}
