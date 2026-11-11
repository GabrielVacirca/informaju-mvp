import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { SecaoFontesOficiais } from './SecaoFontesOficiais';
import type { ReferenciaPublica } from '../../types/service';

describe('SecaoFontesOficiais', () => {
  it('deve renderizar referências com links seguros e mensagem de nova aba', () => {
    const refs: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-1',
        fonteId: 'fonte-cras',
        nome: 'CRAS no gov.br',
        orgaoNome: 'Ministério do Desenvolvimento e Assistência Social',
        url: 'https://www.gov.br/cras',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['explicacao', 'blocos'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_SUCESSO',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
          aviso: null,
        },
      },
    ];

    render(
      <SecaoFontesOficiais
        referencias={refs}
        publicadaEm="2026-10-14T10:00:00Z"
        limitesOrientacao="As informações ajudam a orientar."
      />
    );

    expect(screen.getByRole('heading', { level: 2, name: 'Fontes oficiais' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 3, name: 'CRAS no gov.br' })).toBeInTheDocument();
    const link = screen.getByRole('link', { name: /Consultar CRAS no gov.br/i });
    expect(link).toHaveAttribute('href', 'https://www.gov.br/cras');
    expect(link).toHaveAttribute('target', '_blank');
    expect(link).toHaveAttribute('rel', 'noopener noreferrer');
    expect(screen.getByText('Abre outro site em uma nova aba.')).toBeInTheDocument();
    expect(screen.getByText(/Publicação desta orientação no InformAju:/i)).toBeInTheDocument();
  });

  it('deve exibir mensagem apropriada quando a referência não tiver URL disponível', () => {
    const refsSemUrl: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-2',
        fonteId: 'fonte-manual',
        nome: 'Manual Interno SEMFAS',
        orgaoNome: 'Prefeitura de Aracaju',
        url: null,
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['blocos'],
        verificacao: {
          estado: 'SEM_TENTATIVA',
          tentativaRegistradaEm: null,
          ultimaVerificacaoBemSucedidaEm: null,
          aviso: null,
        },
      },
    ];

    render(
      <SecaoFontesOficiais
        referencias={refsSemUrl}
        publicadaEm="2026-10-14T10:00:00Z"
        limitesOrientacao="As informações ajudam a orientar."
      />
    );

    expect(
      screen.getByText(/Esta referência não tem um link disponível/i)
    ).toBeInTheDocument();
    expect(
      screen.getByText(/Ainda não há consulta registrada a esta fonte/i)
    ).toBeInTheDocument();
  });

  it('deve desconsiderar URLs perigosas ou inválidas (ex: javascript:)', () => {
    const refsUrlInsegura: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-3',
        fonteId: 'fonte-insegura',
        nome: 'Fonte Insegura',
        orgaoNome: 'Órgão de Teste',
        url: 'javascript:alert(1)',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['blocos'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_SUCESSO',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
          aviso: null,
        },
      },
    ];

    render(
      <SecaoFontesOficiais
        referencias={refsUrlInsegura}
        publicadaEm="2026-10-14T10:00:00Z"
        limitesOrientacao="As informações ajudam a orientar."
      />
    );

    expect(screen.queryByRole('link', { name: /Consultar Fonte Insegura/i })).not.toBeInTheDocument();
    expect(
      screen.getByText(/Esta referência não tem um link disponível/i)
    ).toBeInTheDocument();
  });
});
