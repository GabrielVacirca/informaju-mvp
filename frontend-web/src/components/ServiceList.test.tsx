import { render, screen } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import { ServiceList } from './ServiceList';
import type { ResumoServico, MetaBusca } from '../types/service';

describe('ServiceList', () => {
  const mockServicos: ResumoServico[] = [
    {
      servicoId: 'srv-01',
      versaoPublicadaId: 'v-01',
      nome: 'Atendimento no CRAS',
      explicacaoBreve: 'Apoio a famílias.',
      orgao: { orgaoId: 'org-1', nome: 'SEMFAS', esfera: 'MUNICIPAL' },
      publicadaEm: '2026-10-14T10:00:00Z',
    },
    {
      servicoId: 'srv-02',
      versaoPublicadaId: 'v-02',
      nome: 'Cartão do Idoso',
      explicacaoBreve: 'Gratuidade no transporte público.',
      orgao: { orgaoId: 'org-2', nome: 'SMTT', esfera: 'MUNICIPAL' },
      publicadaEm: '2026-10-14T10:00:00Z',
    },
  ];

  const mockMeta: MetaBusca = {
    requestId: 'req-1',
    pagina: 1,
    tamanhoPagina: 20,
    totalItens: 2,
    totalPaginas: 1,
    maxPagina: 1000,
    hasLimiteNavegacao: false,
    hasProxima: false,
    situacao: 'RESULTADOS',
  };

  it('deve renderizar total de serviços encontrados, termo buscado e lista de cards', () => {
    render(
      <ServiceList
        servicos={mockServicos}
        meta={mockMeta}
        termo="cras"
        onPageChange={vi.fn()}
        onSelectService={vi.fn()}
      />
    );

    const heading = screen.getByRole('heading', { level: 2, name: '2 serviços encontrados' });
    expect(heading).toBeInTheDocument();
    expect(heading).toHaveAttribute('tabIndex', '-1');

    expect(screen.getByText('Resultados para “cras”')).toBeInTheDocument();
    expect(screen.getByText('Atendimento no CRAS')).toBeInTheDocument();
    expect(screen.getByText('Cartão do Idoso')).toBeInTheDocument();
  });
});
