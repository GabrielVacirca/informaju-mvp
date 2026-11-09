import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { App } from './App';
import * as servicoService from './services/servicoService';
import type { ApiRespostaBusca, ApiRespostaDetalhe } from './types/service';

describe('App - Integração da Tela de Busca e Detalhes', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  const mockRespostaBusca: ApiRespostaBusca = {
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

  const mockRespostaDetalhe: ApiRespostaDetalhe = {
    data: {
      servicoId: 'srv-cras-01',
      versaoPublicadaId: 'v-01',
      nome: 'Atendimento Social no CRAS',
      explicacao: 'O CRAS é a porta de entrada para serviços sociais.',
      orgao: {
        orgaoId: 'org-semfas',
        nome: 'Prefeitura de Aracaju · SEMFAS',
        esfera: 'MUNICIPAL',
      },
      aplicabilidade: {
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Famílias residentes em Aracaju.',
      },
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Estas informações ajudam a orientar.',
      referencias: [
        {
          referenciaId: 'ref-1',
          fonteId: 'fonte-1',
          nome: 'Portal SEMFAS',
          orgaoNome: 'Prefeitura de Aracaju',
          url: 'https://aracaju.se.gov.br',
          trechoOuSecao: null,
          dataNaFonte: null,
          camposSustentados: ['explicacao'],
          verificacao: {
            estado: 'ULTIMA_TENTATIVA_SUCESSO',
            tentativaRegistradaEm: '2026-10-14T08:00:00Z',
            ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
            aviso: null,
          },
        },
      ],
      blocos: [
        {
          tipo: 'DOCUMENTOS_REQUISITOS',
          itens: [
            { itemId: 'doc-1', ordem: 1, texto: 'RG dos familiares', referenciaIds: ['ref-1'], urlOficial: null },
          ],
        },
      ],
    },
    meta: {
      requestId: 'req-det-01',
    },
  };

  it('deve realizar busca com sucesso, renderizar lista e mover foco para o resultado', async () => {
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue(mockRespostaBusca);
    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');

    const btnBuscar = screen.getByRole('button', { name: /buscar/i });
    await user.click(btnBuscar);

    await waitFor(() => {
      const heading = screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' });
      expect(heading).toBeInTheDocument();
      expect(heading).toHaveFocus();
    });

    expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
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
      .mockResolvedValueOnce(mockRespostaBusca);

    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');
    await user.click(screen.getByRole('button', { name: /buscar/i }));

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: 'Não foi possível buscar agora' })).toBeInTheDocument();
    });

    const btnRetry = screen.getByRole('button', { name: /tentar novamente/i });
    await user.click(btnRetry);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' })).toBeInTheDocument();
    });
    expect(buscarSpy).toHaveBeenCalledTimes(2);
  });

  it('deve navegar para a tela de detalhes ao clicar no card e restaurar a busca e foco ao clicar em voltar', async () => {
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue(mockRespostaBusca);
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    const user = userEvent.setup();
    render(<App />);

    // 1. Faz busca
    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');
    await user.click(screen.getByRole('button', { name: /buscar/i }));

    await waitFor(() => {
      expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    });

    // 2. Clica em "Ver detalhes do serviço"
    const btnDetalhes = screen.getByRole('button', { name: /Ver detalhes do serviço: Atendimento Social no CRAS/i });
    await user.click(btnDetalhes);

    // 3. Verifica exibição de DetalheServicoPage
    await waitFor(() => {
      const heading = screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' });
      expect(heading).toBeInTheDocument();
      expect(heading).toHaveFocus();
    });
    expect(screen.getByText('RG dos familiares')).toBeInTheDocument();

    // 4. Clica em "Voltar aos resultados"
    const btnVoltar = screen.getByRole('button', { name: /Voltar aos resultados/i });
    await user.click(btnVoltar);

    // 5. Verifica que a tela de busca voltou, com termo preservado e foco no card de origem
    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' })).toBeInTheDocument();
    });

    const cardBtnAposVoltar = screen.getByRole('button', { name: /Ver detalhes do serviço: Atendimento Social no CRAS/i });
    expect(cardBtnAposVoltar).toBeInTheDocument();
    expect(cardBtnAposVoltar).toHaveFocus();
  });
});
