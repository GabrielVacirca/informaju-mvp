/**
 * Contratos oficiais do Catálogo de Serviços (ADR-021 / Feature 01)
 */

export type SituacaoBusca =
  | 'RESULTADOS'
  | 'SEM_CORRESPONDENCIA'
  | 'CATALOGO_VAZIO'
  | 'PAGINA_INVALIDA'
  | 'ERRO';

export interface OrgaoResumo {
  orgaoId: string;
  nome: string;
  esfera: 'MUNICIPAL' | 'ESTADUAL' | 'FEDERAL' | string;
}

export interface ResumoServico {
  servicoId: string;
  versaoPublicadaId: string;
  nome: string;
  explicacaoBreve: string;
  orgao: OrgaoResumo;
  publicadaEm: string;
}

export interface MetaBusca {
  requestId: string;
  pagina: number;
  tamanhoPagina: number;
  totalItens: number;
  totalPaginas: number;
  maxPagina: number;
  hasLimiteNavegacao: boolean;
  hasProxima: boolean;
  situacao: SituacaoBusca | string;
}

export interface ApiRespostaBusca {
  data: ResumoServico[];
  meta: MetaBusca;
}

export interface ApiErroItem {
  field?: string;
  code: string;
  message?: string;
}

export interface ApiErro {
  code: string;
  message: string;
  requestId?: string;
  details?: ApiErroItem[];
}

export interface ApiErroResponse {
  error: ApiErro;
}
