import { render, screen, waitFor, act } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { App } from './App';
import * as servicoService from './services/servicoService';
import type { ApiRespostaBusca, ApiRespostaDetalhe, NecessidadeBuscaResponse } from './types/service';

describe('App - Integração da Tela de Busca e Detalhes', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
    window.localStorage.clear();
    document.documentElement.style.fontSize = '';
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

  it('deve carregar diretamente a tela de detalhes quando a URL inicial for /servicos/:id', async () => {
    window.history.pushState({}, '', '/servicos/srv-cras-01');
    const detalheSpy = vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    render(<App />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    expect(detalheSpy).toHaveBeenCalledWith('srv-cras-01');
    expect(screen.getByRole('button', { name: /Ir para a busca de serviços/i })).toBeInTheDocument();
  });

  it('deve ignorar query params externos (?fbclid, ?utm) na rota de detalhes e não repassá-los à API', async () => {
    window.history.pushState({}, '', '/servicos/srv-cras-01?fbclid=abc123xyz&utm_source=social&utm_medium=cpc');
    const detalheSpy = vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    render(<App />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    expect(detalheSpy).toHaveBeenCalledWith('srv-cras-01');
  });

  it('deve tolerar barra final na URL /servicos/:id/ carregando o serviço normalmente', async () => {
    window.history.pushState({}, '', '/servicos/srv-cras-01/');
    const detalheSpy = vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    render(<App />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    expect(detalheSpy).toHaveBeenCalledWith('srv-cras-01');
  });

  it('deve exibir tela de serviço indisponível sem disparar fetch para rotas inválidas ou caracteres ilegais', async () => {
    window.history.pushState({}, '', '/servicos/invalido@@@');
    const detalheSpy = vi.spyOn(servicoService, 'buscarDetalhesServico');

    render(<App />);

    await waitFor(() => {
      expect(screen.getByText('Este serviço não está disponível para consulta')).toBeInTheDocument();
    });

    expect(detalheSpy).not.toHaveBeenCalled();
    expect(screen.getByRole('button', { name: /Ir para a busca de serviços/i })).toBeInTheDocument();
  });

  it('deve conduzir foco para o campo de busca #ir-search-web ao clicar em "Ir para a busca" em acesso direto', async () => {
    window.history.pushState({}, '', '/servicos/srv-cras-01');
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);
    const user = userEvent.setup();

    render(<App />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    const btnIrBusca = screen.getByRole('button', { name: /Ir para a busca de serviços/i });
    await user.click(btnIrBusca);

    await waitFor(() => {
      const input = screen.getByLabelText(/qual serviço você procura\?/i);
      expect(input).toHaveFocus();
    });
    expect(window.location.pathname).toBe('/');
  });

  it('deve navegar para a busca via SPA ao clicar no logo do Header estando na tela de detalhes', async () => {
    window.history.pushState({}, '', '/servicos/srv-cras-01');
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);
    const user = userEvent.setup();

    render(<App />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    const logoLink = screen.getByRole('link', { name: /informaju/i });
    await user.click(logoLink);

    await waitFor(() => {
      const input = screen.getByLabelText(/qual serviço você procura\?/i);
      expect(input).toBeInTheDocument();
      expect(input).toHaveFocus();
    });
    expect(window.location.pathname).toBe('/');
  });

  it('deve sincronizar com popstate quando o usuário usar Voltar/Avançar do navegador', async () => {
    window.history.pushState({}, '', '/servicos/srv-cras-01');
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    render(<App />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    // Simula navegador voltando para /
    act(() => {
      window.history.pushState({}, '', '/');
      window.dispatchEvent(new PopStateEvent('popstate', { state: null }));
    });

    await waitFor(() => {
      expect(screen.getByLabelText(/qual serviço você procura\?/i)).toBeInTheDocument();
    });
  });

  it('deve permitir alternar para "Explicar minha necessidade", exibir serviços recomendados, navegar para detalhes e restaurar modo/resultados/foco ao voltar', async () => {
    window.history.pushState({}, '', '/');

    const mockNecessidade: NecessidadeBuscaResponse = {
      termoOriginal: 'Preciso de ajuda social no CRAS',
      termoInterpretado: 'atendimento socioassistencial CRAS',
      orientacaoGeral: 'Procure o CRAS de referência do seu bairro em Aracaju.',
      servicosRecomendados: [
        {
          id: 'srv-cras-01',
          nome: 'Atendimento Social no CRAS',
          explicacaoBreve: 'Apoio para famílias em vulnerabilidade social.',
          orgaoNome: 'Prefeitura de Aracaju · SEMFAS',
          orgaoEsfera: 'MUNICIPAL',
          motivoRecomendacao: 'O CRAS realiza o acolhimento e cadastro da família.',
        },
      ],
      avisoTransparencia:
        'Esta orientação foi sugerida com apoio de inteligência artificial para auxiliar sua localização.',
      origem: 'GEMINI_AI',
    };

    vi.spyOn(servicoService, 'buscarPorNecessidade').mockResolvedValue(mockNecessidade);
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    const user = userEvent.setup();
    render(<App />);

    const btnModoNecessidade = screen.getByRole('button', {
      name: /explicar minha necessidade/i,
    });
    expect(btnModoNecessidade).toHaveClass('min-h-[48px]');
    await user.click(btnModoNecessidade);
    expect(btnModoNecessidade).toHaveAttribute('aria-pressed', 'true');

    const textarea = screen.getByLabelText(/conte o que você precisa/i);
    await user.type(textarea, 'Preciso de ajuda social no CRAS');
    await user.click(screen.getByRole('button', { name: /buscar orientação/i }));

    await waitFor(() => {
      expect(
        screen.getByRole('heading', {
          level: 2,
          name: /orientação sugerida para sua necessidade/i,
        })
      ).toBeInTheDocument();
    });

    const btnDetalhes = screen.getByRole('button', {
      name: /ver detalhes do serviço: atendimento social no cras/i,
    });
    await user.click(btnDetalhes);

    await waitFor(() => {
      expect(
        screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })
      ).toBeInTheDocument();
    });

    const btnVoltar = screen.getByRole('button', { name: /voltar aos resultados/i });
    await user.click(btnVoltar);

    await waitFor(() => {
      expect(
        screen.getByRole('heading', {
          level: 2,
          name: /orientação sugerida para sua necessidade/i,
        })
      ).toBeInTheDocument();
    });

    expect(screen.getByLabelText(/conte o que você precisa/i)).toHaveValue(
      'Preciso de ajuda social no CRAS'
    );
    const btnDetalhesRestaurado = screen.getByRole('button', {
      name: /ver detalhes do serviço: atendimento social no cras/i,
    });
    expect(btnDetalhesRestaurado).toHaveFocus();
  });

  it('deve permitir ajustar tamanho de fonte via A+/A- no Header e manter escala aplicada ao navegar para DetalheServicoPage', async () => {
    window.history.pushState({}, '', '/');
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue(mockRespostaBusca);
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    const user = userEvent.setup();
    render(<App />);

    const btnAumentar = screen.getByRole('button', { name: /aumentar tamanho do texto/i });
    await user.click(btnAumentar);
    expect(document.documentElement.style.fontSize).toBe('115%');
    expect(window.localStorage.getItem('informaju_escala_fonte')).toBe('media');

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');
    await user.click(screen.getByRole('button', { name: /^buscar$/i }));

    await waitFor(() => {
      expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    });

    await user.click(
      screen.getByRole('button', { name: /ver detalhes do serviço: atendimento social no cras/i })
    );

    await waitFor(() => {
      expect(
        screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })
      ).toBeInTheDocument();
    });
    expect(document.documentElement.style.fontSize).toBe('115%');
  });

  it('deve permitir explorar por categoria, manter categoria ativa e restaurar filtro e foco ao voltar de detalhes (CT-O5-07)', async () => {
    window.history.pushState({}, '', '/');

    vi.spyOn(servicoService, 'listarCategorias').mockResolvedValue([
      {
        slug: 'assistencia-social',
        nome: 'Assistência Social e Benefícios',
        descricao: 'CRAS e benefícios',
        totalServicos: 1,
      },
    ]);

    const buscarSpy = vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue(mockRespostaBusca);
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockRespostaDetalhe);

    const user = userEvent.setup();
    render(<App />);

    // 1. Deve renderizar ListaCategorias na busca
    await waitFor(() => {
      expect(screen.getByRole('button', { name: /assistência social e benefícios/i })).toBeInTheDocument();
    });

    // 2. Clicar na categoria deve disparar busca por categoria
    await user.click(screen.getByRole('button', { name: /assistência social e benefícios/i }));

    expect(buscarSpy).toHaveBeenCalledWith('', 1, 20, 'assistencia-social');

    await waitFor(() => {
      expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    });

    // Banner de filtro ativo
    expect(screen.getByText(/mostrando serviços de:/i)).toBeInTheDocument();

    // 3. Clicar em ver detalhes
    const btnDetalhes = screen.getByRole('button', {
      name: /ver detalhes do serviço: atendimento social no cras/i,
    });
    await user.click(btnDetalhes);

    await waitFor(() => {
      expect(
        screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })
      ).toBeInTheDocument();
    });

    // 4. Voltar aos resultados deve restaurar categoria e foco
    const btnVoltar = screen.getByRole('button', { name: /voltar aos resultados/i });
    await user.click(btnVoltar);

    await waitFor(() => {
      expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
      expect(screen.getByText(/mostrando serviços de:/i)).toBeInTheDocument();
    });

    const btnRestaurado = screen.getByRole('button', {
      name: /ver detalhes do serviço: atendimento social no cras/i,
    });
    expect(btnRestaurado).toHaveFocus();

    // 5. Limpar categoria
    const btnLimpar = screen.getByRole('button', { name: /ver todas as categorias/i });
    await user.click(btnLimpar);

    expect(screen.queryByText(/mostrando serviços de:/i)).not.toBeInTheDocument();
  });

  it('deve exibir aviso calmo de fallback textual no fluxo completo da tela inicial quando backend responder FALLBACK_TEXTUAL', async () => {
    window.history.pushState({}, '', '/');

    vi.spyOn(servicoService, 'buscarPorNecessidade').mockResolvedValue({
      termoOriginal: 'remédio de pressão',
      termoInterpretado: 'remédio de pressão',
      orientacaoGeral: 'Encontramos serviços relacionados no catálogo municipal de Aracaju.',
      servicosRecomendados: [],
      avisoTransparencia: 'A busca foi realizada pelo catálogo oficial de serviços de Aracaju.',
      origem: 'FALLBACK_TEXTUAL',
    });

    const user = userEvent.setup();
    render(<App />);

    await user.click(screen.getByRole('button', { name: /explicar minha necessidade/i }));
    await user.type(screen.getByLabelText(/conte o que você precisa/i), 'remédio de pressão');
    await user.click(screen.getByRole('button', { name: /buscar orientação/i }));

    await waitFor(() => {
      expect(
        screen.getByText(/busca realizada diretamente no catálogo oficial de serviços de aracaju/i)
      ).toBeInTheDocument();
    });
  });
});
