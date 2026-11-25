import { describe, it, expect, vi, beforeEach } from 'vitest';
import {
  buscarServicos,
  buscarDetalhesServico,
  buscarPorNecessidade,
  listarCategorias,
  obterOrientacaoLinguagemSimples,
  ServicoNaoDisponivelError,
  LimiteRequisicoesError,
  ErroValidacaoNecessidadeError,
} from './servicoService';
import type {
  ApiRespostaBusca,
  ApiRespostaDetalhe,
  NecessidadeBuscaResponse,
  OrientacaoLinguagemSimplesResponse,
} from '../types/service';

describe('servicoService.buscarServicos', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve buscar serviços com sucesso e retornar envelope padronizado', async () => {
    const mockResposta: ApiRespostaBusca = {
      data: [
        {
          servicoId: 'srv-cras-aracaju-01',
          versaoPublicadaId: 'ver-pub-2026-001',
          nome: 'Atendimento Social no CRAS',
          explicacaoBreve: 'Apoio e acolhimento para famílias em situação de vulnerabilidade.',
          orgao: {
            orgaoId: 'org-semfas-aju',
            nome: 'Secretaria Municipal da Assistência Social (SEMFAS)',
            esfera: 'MUNICIPAL',
          },
          publicadaEm: '2026-10-14T10:00:00Z',
        },
      ],
      meta: {
        requestId: 'req-123',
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

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => mockResposta,
    });

    const resultado = await buscarServicos('cras', 1, 20);

    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('/api/v1/servicos?termo=cras&pagina=1&tamanhoPagina=20'),
      expect.objectContaining({ headers: expect.any(Object) })
    );
    expect(resultado.data).toHaveLength(1);
    expect(resultado.data[0].servicoId).toBe('srv-cras-aracaju-01');
    expect(resultado.meta.situacao).toBe('RESULTADOS');
  });

  it('deve tratar resposta sem correspondência (data vazia)', async () => {
    const mockVazio: ApiRespostaBusca = {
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
    };

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => mockVazio,
    });

    const resultado = await buscarServicos('inexistente');
    expect(resultado.data).toHaveLength(0);
    expect(resultado.meta.situacao).toBe('SEM_CORRESPONDENCIA');
  });

  it('deve incluir parâmetro categoria na query string quando fornecido (MVP-13)', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({
        data: [],
        meta: { situacao: 'RESULTADOS', totalItens: 0, pagina: 1, tamanhoPagina: 20 },
      }),
    });

    await buscarServicos('vacina', 1, 20, 'saude');

    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('categoria=saude'),
      expect.any(Object)
    );
    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('termo=vacina'),
      expect.any(Object)
    );
  });

  it('deve permitir buscar apenas por categoria sem termo (MVP-13)', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({
        data: [],
        meta: { situacao: 'RESULTADOS', totalItens: 0, pagina: 1, tamanhoPagina: 20 },
      }),
    });

    await buscarServicos('', 1, 20, 'saude');

    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('categoria=saude'),
      expect.any(Object)
    );
    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.not.stringContaining('termo='),
      expect.any(Object)
    );
  });

  it('deve lançar erro tratado quando backend responder com 422 (termo inválido)', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 422,
      json: async () => ({
        error: {
          code: 'TERMO_OBRIGATORIO',
          message: 'Informe ao menos uma palavra ou nome para realizar a pesquisa.',
        },
      }),
    });

    await expect(buscarServicos('')).rejects.toThrow('Informe ao menos uma palavra ou nome para realizar a pesquisa.');
  });

  it('deve lançar erro acolhedor quando ocorrer falha de rede ou HTTP 500', async () => {
    globalThis.fetch = vi.fn().mockRejectedValue(new Error('Network request failed'));

    await expect(buscarServicos('cras')).rejects.toThrow(
      'Não foi possível conectar ao serviço de busca no momento.'
    );
  });
});

describe('servicoService.buscarDetalhesServico', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve retornar detalhes do serviço com sucesso (HTTP 200)', async () => {
    const mockDetalhe: ApiRespostaDetalhe = {
      data: {
        servicoId: 'srv-cras-aracaju-01',
        versaoPublicadaId: 'ver-pub-2026-001',
        nome: 'Atendimento Social no CRAS',
        explicacao: 'O Centro de Referência de Assistência Social apoia famílias.',
        orgao: {
          orgaoId: 'org-semfas-aju',
          nome: 'Secretaria Municipal da Assistência Social',
          esfera: 'MUNICIPAL',
        },
        aplicabilidade: {
          municipio: 'Aracaju',
          uf: 'SE',
          descricao: 'Disponível para residentes de Aracaju/SE.',
        },
        publicadaEm: '2026-10-14T10:00:00Z',
        limitesOrientacao: 'Estas informações ajudam a orientar.',
        referencias: [],
        blocos: [],
      },
      meta: {
        requestId: 'req-det-01',
      },
    };

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => mockDetalhe,
    });

    const resultado = await buscarDetalhesServico('srv-cras-aracaju-01');
    expect(resultado.data.servicoId).toBe('srv-cras-aracaju-01');
    expect(globalThis.fetch).toHaveBeenCalledWith(
      '/api/v1/servicos/srv-cras-aracaju-01',
      expect.objectContaining({ headers: expect.any(Object) })
    );
  });

  it('deve lançar ServicoNaoDisponivelError quando HTTP 404', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 404,
      json: async () => ({
        error: { code: 'SERVICO_NAO_DISPONIVEL', message: 'Serviço indisponível' },
      }),
    });

    await expect(buscarDetalhesServico('srv-inexistente')).rejects.toThrow(ServicoNaoDisponivelError);
  });

  it('deve lançar ServicoNaoDisponivelError quando HTTP 400 (parâmetro/id inválido no backend)', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 400,
      json: async () => ({
        error: { code: 'PARAMETRO_DESCONHECIDO', message: 'Parâmetro inválido' },
      }),
    });

    await expect(buscarDetalhesServico('srv-invalido')).rejects.toThrow(ServicoNaoDisponivelError);
  });

  it('deve lançar LimiteRequisicoesError quando HTTP 429', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 429,
      json: async () => ({
        error: { code: 'LIMITE_DE_REQUISICOES', message: 'Muitas consultas' },
      }),
    });

    await expect(buscarDetalhesServico('srv-cras-aracaju-01')).rejects.toThrow(LimiteRequisicoesError);
  });

  it('deve lançar erro acolhedor de conexão em falha de rede', async () => {
    globalThis.fetch = vi.fn().mockRejectedValue(new Error('Network error'));

    await expect(buscarDetalhesServico('srv-cras-aracaju-01')).rejects.toThrow(
      'Não foi possível conectar ao catálogo no momento. Tente novamente em instantes.'
    );
  });
});

describe('servicoService.buscarPorNecessidade', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  const mockRespostaIa: NecessidadeBuscaResponse = {
    termoOriginal: 'Minha mãe precisa de remédio para pressão',
    termoInterpretado: 'medicamentos gratuitos para hipertensão',
    orientacaoGeral: 'Pessoas idosas podem retirar medicamentos nas farmácias das UBS de Aracaju.',
    servicosRecomendados: [
      {
        id: 'srv-farmacia-basica-01',
        nome: 'Retirada de Medicamentos na Farmácia Básica',
        explicacaoBreve: 'Dispensação gratuita de remédios essenciais nas UBS de Aracaju.',
        orgaoNome: 'Secretaria Municipal da Saúde (SMS)',
        orgaoEsfera: 'MUNICIPAL',
        motivoRecomendacao: 'Fornece medicamentos de uso contínuo sem custo.',
      },
    ],
    avisoTransparencia:
      'Esta orientação foi sugerida com apoio de inteligência artificial para auxiliar sua localização.',
    origem: 'GEMINI_AI',
  };

  it('deve enviar POST /api/v1/servicos/busca-necessidade e desembrulhar ApiEnvelope com origem GEMINI_AI', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({
        success: true,
        data: mockRespostaIa,
        message: null,
        timestamp: '2026-11-20T02:00:00Z',
      }),
    });

    const resultado = await buscarPorNecessidade({
      descricaoNecessidade: '  Minha mãe precisa de remédio para pressão  ',
    });

    expect(globalThis.fetch).toHaveBeenCalledWith(
      '/api/v1/servicos/busca-necessidade',
      expect.objectContaining({
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Accept: 'application/json',
        },
        body: JSON.stringify({
          descricaoNecessidade: 'Minha mãe precisa de remédio para pressão',
        }),
      })
    );
    expect(resultado.origem).toBe('GEMINI_AI');
    expect(resultado.servicosRecomendados).toHaveLength(1);
    expect(resultado.servicosRecomendados[0].id).toBe('srv-farmacia-basica-01');
  });

  it('deve retornar resposta válida quando backend acionar FALLBACK_TEXTUAL', async () => {
    const mockFallback: NecessidadeBuscaResponse = {
      ...mockRespostaIa,
      origem: 'FALLBACK_TEXTUAL',
      avisoTransparencia: 'A busca foi realizada pelo catálogo oficial de serviços de Aracaju.',
    };

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({
        success: true,
        data: mockFallback,
        message: null,
      }),
    });

    const resultado = await buscarPorNecessidade({
      descricaoNecessidade: 'remédio de pressão',
    });

    expect(resultado.origem).toBe('FALLBACK_TEXTUAL');
    expect(resultado.avisoTransparencia).toContain('catálogo oficial');
  });

  it('deve lançar ErroValidacaoNecessidadeError com mensagem do backend quando HTTP 400', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 400,
      json: async () => ({
        error: {
          code: 'REQUISICAO_INVALIDA',
          message: 'O relato da necessidade deve ter entre 3 e 500 caracteres.',
        },
      }),
    });

    await expect(buscarPorNecessidade({ descricaoNecessidade: 'oi' })).rejects.toThrow(
      ErroValidacaoNecessidadeError
    );
    await expect(buscarPorNecessidade({ descricaoNecessidade: 'oi' })).rejects.toThrow(
      'O relato da necessidade deve ter entre 3 e 500 caracteres.'
    );
  });

  it('deve lançar LimiteRequisicoesError quando HTTP 429', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 429,
      json: async () => ({
        error: { code: 'LIMITE_DE_REQUISICOES', message: 'Muitas consultas' },
      }),
    });

    await expect(
      buscarPorNecessidade({ descricaoNecessidade: 'remédio de pressão' })
    ).rejects.toThrow(LimiteRequisicoesError);
  });

  it('deve lançar mensagem acolhedora sem jargão técnico em falha de rede, HTTP 500 ou envelope inválido', async () => {
    globalThis.fetch = vi.fn().mockRejectedValueOnce(new Error('Network error'));

    await expect(
      buscarPorNecessidade({ descricaoNecessidade: 'remédio de pressão' })
    ).rejects.toThrow(
      'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.'
    );

    globalThis.fetch = vi.fn().mockResolvedValueOnce({
      ok: false,
      status: 500,
      json: async () => ({ error: { code: 'ERRO_INTERNO' } }),
    });

    await expect(
      buscarPorNecessidade({ descricaoNecessidade: 'remédio de pressão' })
    ).rejects.toThrow(
      'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.'
    );

    globalThis.fetch = vi.fn().mockResolvedValueOnce({
      ok: true,
      status: 200,
      json: async () => ({ success: false, data: null }),
    });

    await expect(
      buscarPorNecessidade({ descricaoNecessidade: 'remédio de pressão' })
    ).rejects.toThrow(
      'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.'
    );
  });
});

describe('servicoService.listarCategorias (MVP-13)', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve retornar lista de categorias com sucesso', async () => {
    const mockCategorias = [
      {
        slug: 'saude',
        nome: 'Saúde',
        descricao: 'Vacinas e postos',
        totalServicos: 3,
      },
      {
        slug: 'assistencia-social',
        nome: 'Assistência Social',
        descricao: 'CRAS e benefícios',
        totalServicos: 2,
      },
    ];

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({
        success: true,
        data: { categorias: mockCategorias },
      }),
    });

    const resultado = await listarCategorias();

    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('/api/v1/categorias'),
      expect.objectContaining({
        method: 'GET',
        headers: { Accept: 'application/json' },
      })
    );
    expect(resultado).toHaveLength(2);
    expect(resultado[0].slug).toBe('saude');
  });

  it('deve lançar erro amigável quando backend falhar ou retornar erro', async () => {
    globalThis.fetch = vi.fn().mockRejectedValue(new Error('Network error'));

    await expect(listarCategorias()).rejects.toThrow(
      'Não foi possível carregar as categorias no momento.'
    );

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 500,
    });

    await expect(listarCategorias()).rejects.toThrow(
      'Não foi possível carregar as categorias no momento.'
    );
  });
});

describe('servicoService.obterOrientacaoLinguagemSimples (MVP-12)', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve obter orientação em linguagem simples com sucesso via POST', async () => {
    const mockResposta: OrientacaoLinguagemSimplesResponse = {
      servicoId: 'srv-farmacia-basica-01',
      servicoNome: 'Retirada de Medicamentos na Farmácia Básica',
      resumoSimples: 'Você pode pegar remédios de graça no posto.',
      paraQuemServe: 'Moradores com receita do SUS.',
      passosPrincipais: ['Vá à UBS'],
      documentosPrincipais: ['Receita médica'],
      pontosDeAtencao: ['Depende do estoque'],
      fontesOficiais: [
        {
          referenciaId: 'ref-1',
          titulo: 'Portal Saúde',
          orgaoNome: 'SMS',
          urlOficial: 'https://aracaju.se.gov.br/saude',
        },
      ],
      avisoTransparencia: 'Apoio de inteligência artificial.',
      origem: 'GEMINI_AI',
    };

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => ({
        success: true,
        data: mockResposta,
      }),
    });

    const resultado = await obterOrientacaoLinguagemSimples('srv-farmacia-basica-01');

    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('/api/v1/servicos/srv-farmacia-basica-01/linguagem-simples'),
      expect.objectContaining({
        method: 'POST',
        headers: { Accept: 'application/json' },
      })
    );
    expect(resultado.servicoId).toBe('srv-farmacia-basica-01');
    expect(resultado.origem).toBe('GEMINI_AI');
    expect(resultado.passosPrincipais).toContain('Vá à UBS');
  });

  it('deve lançar ServicoNaoDisponivelError para id vazio ou retorno 404/400', async () => {
    await expect(obterOrientacaoLinguagemSimples('')).rejects.toThrow(ServicoNaoDisponivelError);

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 404,
    });
    await expect(obterOrientacaoLinguagemSimples('srv-inexistente')).rejects.toThrow(
      ServicoNaoDisponivelError
    );
  });

  it('deve lançar LimiteRequisicoesError para status HTTP 429', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 429,
    });
    await expect(obterOrientacaoLinguagemSimples('srv-1')).rejects.toThrow(LimiteRequisicoesError);
  });

  it('deve lançar mensagem amigável sem jargão em erro de conexão de rede ou HTTP 500', async () => {
    globalThis.fetch = vi.fn().mockRejectedValue(new Error('Network error'));
    await expect(obterOrientacaoLinguagemSimples('srv-1')).rejects.toThrow(
      'Não foi possível carregar a explicação simplificada no momento.'
    );

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 500,
    });
    await expect(obterOrientacaoLinguagemSimples('srv-1')).rejects.toThrow(
      'Não foi possível carregar a explicação simplificada no momento.'
    );
  });
});
