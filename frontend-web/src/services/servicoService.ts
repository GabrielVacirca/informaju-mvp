import type { ApiRespostaBusca, ApiRespostaDetalhe, ApiErroResponse } from '../types/service';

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

/**
 * Consulta serviços públicos publicados na API REST do InformAju.
 *
 * @param termo Palavra-chave ou nome do serviço (mínimo 1 caracter)
 * @param pagina Página de resultados (base 1, padrão 1)
 * @param tamanhoPagina Itens por página (1 a 50, padrão 20)
 * @returns Envelope com data (lista de serviços) e meta (paginação e status)
 */
export async function buscarServicos(
  termo: string,
  pagina = 1,
  tamanhoPagina = 20
): Promise<ApiRespostaBusca> {
  const params = new URLSearchParams({
    termo,
    pagina: String(pagina),
    tamanhoPagina: String(tamanhoPagina),
  });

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
