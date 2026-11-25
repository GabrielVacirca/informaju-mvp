import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { ServiceCard } from './ServiceCard';
import type { ResumoServico } from '../types/service';

describe('ServiceCard', () => {
  const mockService: ResumoServico = {
    servicoId: 'srv-cras-01',
    versaoPublicadaId: 'ver-01',
    nome: 'Atendimento no CRAS',
    explicacaoBreve: 'Apoio e acolhimento para famílias em situação de vulnerabilidade.',
    orgao: {
      orgaoId: 'org-semfas',
      nome: 'Prefeitura de Aracaju · SEMFAS',
      esfera: 'MUNICIPAL',
    },
    publicadaEm: '2026-10-14T10:00:00Z',
  };

  it('deve renderizar dados do serviço e botão de detalhes com área de toque >= 48px', async () => {
    const handleSelect = vi.fn();
    const user = userEvent.setup();
    render(<ServiceCard service={mockService} onSelectService={handleSelect} />);

    expect(screen.getByRole('heading', { level: 3, name: 'Atendimento no CRAS' })).toBeInTheDocument();
    expect(screen.getByText(/apoio e acolhimento para famílias/i)).toBeInTheDocument();
    expect(screen.getByText('Prefeitura de Aracaju · SEMFAS')).toBeInTheDocument();

    const button = screen.getByRole('button', { name: 'Ver detalhes do serviço: Atendimento no CRAS' });
    expect(button).toBeInTheDocument();
    expect(button).toHaveClass('min-h-[48px]');

    await user.click(button);
    expect(handleSelect).toHaveBeenCalledWith('srv-cras-01');
  });

  it('deve exibir o badge de data de atualização e rótulo de frescor quando fornecidos no serviço', () => {
    render(
      <ServiceCard
        service={{
          ...mockService,
          dataAtualizacaoFormatada: '20 de outubro de 2026',
          rotuloAtualizacao: 'Atualizado recentemente',
        }}
        onSelectService={vi.fn()}
      />
    );

    expect(
      screen.getByText('Informação verificada em 20 de outubro de 2026')
    ).toBeInTheDocument();
    expect(screen.getByText('Atualizado recentemente')).toBeInTheDocument();
  });

  it('deve renderizar o badge de categoria quando categoriaNome for fornecida (MVP-13)', () => {
    render(
      <ServiceCard
        service={{
          ...mockService,
          categoriaSlug: 'saude',
          categoriaNome: 'Saúde',
        }}
        onSelectService={vi.fn()}
      />
    );

    expect(screen.getByText('Saúde')).toBeInTheDocument();
  });
});
