import { describe, it, expect } from 'vitest';
import { apenasDigitos, ehTelefoneValido, formatarTelefone, gerarUriTel } from './telefone';

describe('telefone utils', () => {
  it('deve extrair apenas dígitos numéricos', () => {
    expect(apenasDigitos('(79) 3179-1450')).toBe('7931791450');
    expect(apenasDigitos('(79) 99876-5432')).toBe('79998765432');
    expect(apenasDigitos(null)).toBe('');
    expect(apenasDigitos(undefined)).toBe('');
  });

  it('deve validar telefones fixos (10 dígitos) e móveis (11 dígitos com 9) brasileiros', () => {
    expect(ehTelefoneValido('(79) 3179-1450')).toBe(true);
    expect(ehTelefoneValido('7931791450')).toBe(true);
    expect(ehTelefoneValido('(79) 99876-5432')).toBe(true);
    expect(ehTelefoneValido('79998765432')).toBe(true);

    // DDD inválido ou quantidade incorreta de dígitos
    expect(ehTelefoneValido('0031791450')).toBe(false);
    expect(ehTelefoneValido('793179145')).toBe(false); // 9 dígitos
    expect(ehTelefoneValido('793179145000')).toBe(false); // 12 dígitos
    expect(ehTelefoneValido('javascript:alert(1)')).toBe(false);
    expect(ehTelefoneValido(null)).toBe(false);
    expect(ehTelefoneValido('')).toBe(false);
  });

  it('deve formatar telefone no padrão canônico (XX) XXXX-XXXX ou (XX) 9XXXX-XXXX', () => {
    expect(formatarTelefone('7931791450')).toBe('(79) 3179-1450');
    expect(formatarTelefone('79998765432')).toBe('(79) 99876-5432');
    expect(formatarTelefone('texto qualquer')).toBe('texto qualquer');
    expect(formatarTelefone(null)).toBe('');
  });

  it('deve gerar URI segura tel:+55XXXXXXXXXXX somente para números válidos', () => {
    expect(gerarUriTel('(79) 3179-1450')).toBe('tel:+557931791450');
    expect(gerarUriTel('79998765432')).toBe('tel:+5579998765432');
    expect(gerarUriTel('invalido')).toBeNull();
    expect(gerarUriTel('javascript:void(0)')).toBeNull();
    expect(gerarUriTel(null)).toBeNull();
  });
});
