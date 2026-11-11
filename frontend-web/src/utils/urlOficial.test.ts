import { describe, it, expect } from 'vitest';
import { sanitizarUrlOficial } from './urlOficial';

describe('sanitizarUrlOficial', () => {
  it('deve aceitar URLs HTTP e HTTPS válidas', () => {
    expect(sanitizarUrlOficial('https://aracaju.se.gov.br/assistencia')).toBe('https://aracaju.se.gov.br/assistencia');
    expect(sanitizarUrlOficial('http://aracaju.se.gov.br/servico')).toBe('http://aracaju.se.gov.br/servico');
  });

  it('deve rejeitar URLs com credenciais embutidas (userInfo)', () => {
    expect(sanitizarUrlOficial('https://usuario:senha@aracaju.se.gov.br')).toBeNull();
    expect(sanitizarUrlOficial('http://admin@aracaju.se.gov.br')).toBeNull();
  });

  it('deve rejeitar esquemas executáveis ou perigosos', () => {
    expect(sanitizarUrlOficial('javascript:alert(1)')).toBeNull();
    expect(sanitizarUrlOficial('data:text/html,<script></script>')).toBeNull();
    expect(sanitizarUrlOficial('file:///etc/passwd')).toBeNull();
  });

  it('deve rejeitar URLs inválidas, relativas ou vazias', () => {
    expect(sanitizarUrlOficial('')).toBeNull();
    expect(sanitizarUrlOficial('   ')).toBeNull();
    expect(sanitizarUrlOficial('/caminho/relativo')).toBeNull();
    expect(sanitizarUrlOficial('não-e-url')).toBeNull();
    expect(sanitizarUrlOficial(null)).toBeNull();
    expect(sanitizarUrlOficial(undefined)).toBeNull();
  });
});

