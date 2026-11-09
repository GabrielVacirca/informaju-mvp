import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { AvisoFonteIndisponivel } from './AvisoFonteIndisponivel';
import type { ReferenciaPublica } from '../../types/service';

describe('AvisoFonteIndisponivel (ADR-017)', () => {
  it('não deve renderizar nada se todas as fontes estiverem com verificação bem-sucedida', () => {
    const refs: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-1',
        fonteId: 'fonte-1',
        nome: 'Portal SEMFAS',
        orgaoNome: 'Prefeitura de Aracaju',
        url: 'https://exemplo.gov.br',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['nome'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_SUCESSO',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
          aviso: null,
        },
      },
    ];

    const { container } = render(
      <AvisoFonteIndisponivel referencias={refs} publicadaEm="2026-10-14T10:00:00Z" />
    );
    expect(container.firstChild).toBeNull();
  });

  it('deve renderizar aviso amarelo/coral com role="alert" se uma fonte falhou', () => {
    const refs: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-1',
        fonteId: 'fonte-1',
        nome: 'Página do CRAS no gov.br',
        orgaoNome: 'Governo Federal',
        url: 'https://gov.br',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['nome'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_FALHOU',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: null,
          aviso: {
            codigo: 'FALHA_DE_FONTE',
            fonteId: 'fonte-1',
            mensagem: 'Falha de conexão com portal',
          },
        },
      },
    ];

    render(
      <AvisoFonteIndisponivel referencias={refs} publicadaEm="2026-10-14T10:00:00Z" />
    );

    const alert = screen.getByRole('alert');
    expect(alert).toBeInTheDocument();
    expect(screen.getByText('Atenção à fonte')).toBeInTheDocument();
    expect(screen.getByText(/Fonte afetada:/i)).toBeInTheDocument();
    expect(screen.getByText(/Página do CRAS no gov.br/i)).toBeInTheDocument();
    expect(
      screen.getByText(/Não foi possível confirmar atualizações nesta fonte no momento/i)
    ).toBeInTheDocument();
  });
});
