import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import {
  BadgeDataAtualizacao,
  formatarDataPublicacaoFallback,
} from './BadgeDataAtualizacao';

describe('BadgeDataAtualizacao (CT-O4-06)', () => {
  it('deve renderizar dataAtualizacaoFormatada e rotuloAtualizacao com ícone Calendar aria-hidden', () => {
    const { container } = render(
      <BadgeDataAtualizacao
        dataAtualizacaoFormatada="20 de outubro de 2026"
        rotuloAtualizacao="Atualizado recentemente"
        variante="detalhe"
      />
    );

    expect(
      screen.getByText('Informação verificada em 20 de outubro de 2026')
    ).toBeInTheDocument();
    expect(screen.getByText('Atualizado recentemente')).toBeInTheDocument();

    const svgIcon = container.querySelector('svg');
    expect(svgIcon).toHaveAttribute('aria-hidden', 'true');
  });

  it('deve aplicar destaque acolhedor de atenção quando rotuloAtualizacao for "Recomendamos confirmar com o órgão"', () => {
    render(
      <BadgeDataAtualizacao
        dataAtualizacaoFormatada="10 de janeiro de 2026"
        rotuloAtualizacao="Recomendamos confirmar com o órgão"
      />
    );

    const rotulo = screen.getByText('Recomendamos confirmar com o órgão');
    expect(rotulo).toBeInTheDocument();
    expect(rotulo).toHaveClass('bg-[#FFF0EB]', 'text-[#9A2F19]');
  });

  it('deve usar fallback formatado de publicadaEm (ISO válido) quando dataAtualizacaoFormatada vier nulo/ausente', () => {
    expect(formatarDataPublicacaoFallback('2026-10-14T14:00:00Z')).toMatch(
      /14 de outubro de 2026/i
    );

    render(
      <BadgeDataAtualizacao
        dataAtualizacaoFormatada={null}
        publicadaEm="2026-10-14T14:00:00Z"
        rotuloAtualizacao="Informação verificada"
      />
    );

    expect(
      screen.getByText(/informação verificada em 14 de outubro de 2026/i)
    ).toBeInTheDocument();
    expect(screen.getByText('Informação verificada')).toBeInTheDocument();
  });

  it('deve retornar vazio (não renderizar nada nem "Invalid Date") quando todos os campos forem nulos, vazios ou data inválida', () => {
    expect(formatarDataPublicacaoFallback(null)).toBeNull();
    expect(formatarDataPublicacaoFallback('')).toBeNull();
    expect(formatarDataPublicacaoFallback('data-invalida')).toBeNull();

    const { container } = render(
      <BadgeDataAtualizacao
        dataAtualizacaoFormatada={null}
        rotuloAtualizacao={null}
        publicadaEm="data-invalida"
      />
    );

    expect(container.firstChild).toBeNull();
    expect(screen.queryByText(/invalid date/i)).not.toBeInTheDocument();
  });
});
