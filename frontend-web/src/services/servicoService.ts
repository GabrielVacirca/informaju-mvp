import type {
  ApiRespostaBusca,
  ApiRespostaDetalhe,
  ApiErroResponse,
  NecessidadeBuscaRequest,
  NecessidadeBuscaResponse,
  ApiEnvelope,
  CategoriaResumo,
  ListaCategoriasResponse,
  OrientacaoLinguagemSimplesResponse,
} from '../types/service';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '/api/v1';

export class ServicoNaoDisponivelError extends Error {
  constructor(message = 'As informações deste serviço não estão disponíveis para consulta no momento.') {
    super(message);
    this.name = 'ServicoNaoDisponivelError';
  }
}

export class LimiteRequisicoesError extends Error {
  constructor(message = 'Foram feitas muitas consultas em pouco tempo. Tente novamente em alguns instantes.') {
    super(message);
    this.name = 'LimiteRequisicoesError';
  }
}

export class ErroValidacaoNecessidadeError extends Error {
  constructor(message = 'Descreva sua necessidade com pelo menos 3 caracteres (máximo 500).') {
    super(message);
    this.name = 'ErroValidacaoNecessidadeError';
  }
}

/**
 * Consulta serviços públicos publicados na API REST do InformAju.
 *
 * @param termo Palavra-chave ou nome do serviço (opcional quando categoria for informada)
 * @param pagina Página de resultados (base 1, padrão 1)
 * @param tamanhoPagina Itens por página (1 a 50, padrão 20)
 * @param categoria Slug da categoria para filtro opcional (ex.: "saude")
 * @returns Envelope com data (lista de serviços) e meta (paginação e status)
 */
export async function buscarServicos(
  termo: string,
  pagina = 1,
  tamanhoPagina = 20,
  categoria?: string
): Promise<ApiRespostaBusca> {
  const params = new URLSearchParams();
  if (termo && termo.trim()) {
    params.set('termo', termo.trim());
  }
  params.set('pagina', String(pagina));
  params.set('tamanhoPagina', String(tamanhoPagina));
  if (categoria && categoria.trim()) {
    params.set('categoria', categoria.trim().toLowerCase());
  }

  const url = `${API_BASE_URL}/servicos?${params.toString()}`;

  let response: Response;
  try {
    response = await fetch(url, {
      method: 'GET',
      headers: {
        Accept: 'application/json',
      },
    });
  } catch {
    throw new Error('Não foi possível conectar ao serviço de busca no momento.');
  }

  if (response.ok) {
    return (await response.json()) as ApiRespostaBusca;
  }

  if (response.status === 422) {
    try {
      const errorJson = (await response.json()) as ApiErroResponse;
      if (errorJson?.error?.message) {
        throw new Error(errorJson.error.message);
      }
    } catch (e) {
      if (e instanceof Error && e.message !== 'Unexpected end of JSON input') {
        throw e;
      }
    }
    throw new Error('Informe ao menos uma palavra ou nome para realizar a pesquisa.');
  }

  throw new Error('Não foi possível conectar ao serviço de busca no momento.');
}

/**
 * Consulta os detalhes completos de um serviço público publicado.
 *
 * @param servicoId Identificador único do serviço
 * @returns Envelope com data (detalhes do serviço, blocos e referências) e meta (requestId)
 */
export async function buscarDetalhesServico(servicoId: string): Promise<ApiRespostaDetalhe> {
  if (!servicoId || !servicoId.trim()) {
    throw new ServicoNaoDisponivelError();
  }

  const url = `${API_BASE_URL}/servicos/${encodeURIComponent(servicoId.trim())}`;

  let response: Response;
  try {
    response = await fetch(url, {
      method: 'GET',
      headers: {
        Accept: 'application/json',
      },
    });
  } catch {
    throw new Error('Não foi possível conectar ao catálogo no momento. Tente novamente em instantes.');
  }

  if (response.status === 404 || response.status === 400) {
    throw new ServicoNaoDisponivelError();
  }

  if (response.status === 429) {
    throw new LimiteRequisicoesError();
  }

  if (!response.ok) {
    throw new Error('Não foi possível conectar ao catálogo no momento. Tente novamente em instantes.');
  }

  return (await response.json()) as ApiRespostaDetalhe;
}

const MENSAGEM_ERRO_BUSCA_NECESSIDADE =
  'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.';

/**
 * Descoberta assistida por necessidade em linguagem natural (Onda 4 / MVP-11).
 *
 * @param request Objeto com descricaoNecessidade (3 a 500 caracteres)
 * @returns Orientação geral, serviços recomendados, aviso de transparência e origem (GEMINI_AI ou FALLBACK_TEXTUAL)
 */
export async function buscarPorNecessidade(
  request: NecessidadeBuscaRequest
): Promise<NecessidadeBuscaResponse> {
  const descricaoLimpa = (request?.descricaoNecessidade ?? request?.textoNecessidade ?? '').trim();

  const url = `${API_BASE_URL}/servicos/busca-necessidade`;

  let response: Response;
  try {
    response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
      },
      body: JSON.stringify({
        descricaoNecessidade: descricaoLimpa,
      }),
    });
  } catch {
    throw new Error(MENSAGEM_ERRO_BUSCA_NECESSIDADE);
  }

  if (response.status === 400 || response.status === 422) {
    let mensagemValidacao: string | undefined;
    try {
      const errorJson = (await response.json()) as ApiErroResponse;
      if (errorJson?.error?.message) {
        mensagemValidacao = errorJson.error.message;
      }
    } catch {
      // Ignora erro de parse do payload de erro
    }
    throw new ErroValidacaoNecessidadeError(mensagemValidacao);
  }

  if (response.status === 429) {
    throw new LimiteRequisicoesError();
  }

  if (!response.ok) {
    throw new Error(MENSAGEM_ERRO_BUSCA_NECESSIDADE);
  }

  let envelope: ApiEnvelope<NecessidadeBuscaResponse>;
  try {
    envelope = (await response.json()) as ApiEnvelope<NecessidadeBuscaResponse>;
  } catch {
    throw new Error(MENSAGEM_ERRO_BUSCA_NECESSIDADE);
  }

  if (!envelope || !envelope.success || !envelope.data) {
    throw new Error(MENSAGEM_ERRO_BUSCA_NECESSIDADE);
  }

  return envelope.data;
}

const MENSAGEM_ERRO_CATEGORIAS = 'Não foi possível carregar as categorias no momento.';

/**
 * Consulta a lista de categorias que possuem serviços publicados (MVP-13).
 *
 * @returns Lista de categorias com contagem de serviços
 */
export async function listarCategorias(): Promise<CategoriaResumo[]> {
  const url = `${API_BASE_URL}/categorias`;

  let response: Response;
  try {
    response = await fetch(url, {
      method: 'GET',
      headers: {
        Accept: 'application/json',
      },
    });
  } catch {
    throw new Error(MENSAGEM_ERRO_CATEGORIAS);
  }

  if (!response.ok) {
    throw new Error(MENSAGEM_ERRO_CATEGORIAS);
  }

  let envelope: ApiEnvelope<ListaCategoriasResponse>;
  try {
    envelope = (await response.json()) as ApiEnvelope<ListaCategoriasResponse>;
  } catch {
    throw new Error(MENSAGEM_ERRO_CATEGORIAS);
  }

  if (!envelope || !envelope.success || !envelope.data) {
    throw new Error(MENSAGEM_ERRO_CATEGORIAS);
  }

  return envelope.data.categorias ?? [];
}

const MENSAGEM_ERRO_LINGUAGEM_SIMPLES =
  'Não foi possível carregar a explicação simplificada no momento.';

/**
 * Solicita orientação em linguagem simples para um serviço publicado (MVP-12).
 *
 * @param servicoId Identificador único do serviço
 * @returns Orientação simplificada com resumo, público-alvo, passos, documentos, pontos de atenção e fontes
 */
export async function obterOrientacaoLinguagemSimples(
  servicoId: string
): Promise<OrientacaoLinguagemSimplesResponse> {
  if (!servicoId || !servicoId.trim()) {
    throw new ServicoNaoDisponivelError();
  }

  const url = `${API_BASE_URL}/servicos/${encodeURIComponent(servicoId.trim())}/linguagem-simples`;

  let response: Response;
  try {
    response = await fetch(url, {
      method: 'POST',
      headers: {
        Accept: 'application/json',
      },
    });
  } catch {
    throw new Error(MENSAGEM_ERRO_LINGUAGEM_SIMPLES);
  }

  if (response.status === 404 || response.status === 400) {
    throw new ServicoNaoDisponivelError();
  }

  if (response.status === 429) {
    throw new LimiteRequisicoesError();
  }

  if (!response.ok) {
    throw new Error(MENSAGEM_ERRO_LINGUAGEM_SIMPLES);
  }

  let envelope: ApiEnvelope<OrientacaoLinguagemSimplesResponse>;
  try {
    envelope = (await response.json()) as ApiEnvelope<OrientacaoLinguagemSimplesResponse>;
  } catch {
    throw new Error(MENSAGEM_ERRO_LINGUAGEM_SIMPLES);
  }

  if (!envelope || !envelope.success || !envelope.data) {
    throw new Error(MENSAGEM_ERRO_LINGUAGEM_SIMPLES);
  }

  return envelope.data;
}
