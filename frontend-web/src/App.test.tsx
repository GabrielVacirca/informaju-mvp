import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { App } from './App';
import * as servicoService from './services/servicoService';
import type { ApiRespostaBusca } from './types/service';

describe('App - Integração da Tela de Busca', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  const mockResposta: ApiRespostaBusca = {
    data: [
      {
        servicoId: 'srv-cras-01',
        versaoPublicadaId: 'v-01',
        nome: 'Atendimento Social no CRAS',
        explicacaoBreve: 'Apoio para famílias em vulnerabilidade social.',
        orgao: {
          orgaoId: 'org-semfas',
          nome: 'Prefeitura de Aracaju · SEMFAS',
          esfera: 'MUNICIPAL',
        },
        publicadaEm: '2026-10-14T10:00:00Z',
      },
    ],
    meta: {
      requestId: 'req-01',
      pagina: 1,
      tamanhoPagina: 20,
      totalItens: 1,
      totalPaginas: 1,
      maxPagina: 1000,
      hasLimiteNavegacao: false,
      hasProxima: false,
      situacao: 'RESULTADOS',
    },
  };

  it('deve realizar busca com sucesso, renderizar lista e mover foco para o resultado', async () => {
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue(mockResposta);
    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');

    const btnBuscar = screen.getByRole('button', { name: /buscar/i });
    await user.click(btnBuscar);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' })).toBeInTheDocument();
    });

    expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    // Foco movido para o título de resultados
    expect(screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' })).toHaveFocus();
  });

  it('deve exibir mensagem de sem correspondência quando API retornar lista vazia', async () => {
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue({
      data: [],
      meta: {
        requestId: 'req-vazio',
        pagina: 1,
        tamanhoPagina: 20,
        totalItens: 0,
        totalPaginas: 0,
        maxPagina: 1000,
        hasLimiteNavegacao: false,
        hasProxima: false,
        situacao: 'SEM_CORRESPONDENCIA',
      },
    });

    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'naoexiste');
    await user.click(screen.getByRole('button', { name: /buscar/i }));

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: 'Não encontramos esse serviço' })).toBeInTheDocument();
    });
  });

  it('deve exibir aviso de erro de rede e permitir nova tentativa mantendo termo', async () => {
    const buscarSpy = vi.spyOn(servicoService, 'buscarServicos')
      .mockRejectedValueOnce(new Error('Falha de conexão'))
      .mockResolvedValueOnce(mockResposta);

    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');
    await user.click(screen.getByRole('button', { name: /buscar/i }));

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: 'Não foi possível buscar agora' })).toBeInTheDocument();
    });

    // Clicar em Tentar novamente
    const btnTentar = screen.getByRole('button', { name: 'Tentar novamente' });
    await user.click(btnTentar);

    await waitFor(() => {
      expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    });

    expect(buscarSpy).toHaveBeenCalledTimes(2);
  });
});
