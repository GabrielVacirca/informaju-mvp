/**
 * Tipos contratuais de Serviço Público (Contratos v1.0.0 - ADR-021)
 */

export interface ServicoResumo {
  id: string;
  nome: string;
  orgaoResponsavel: string;
  explicacaoBreve: string;
  categoria: string;
  publicadoEm: string;
}

export interface ServicoDetalhado extends ServicoResumo {
  explicacao: string;
  requisitos: string[];
  etapas: string[];
  canaisAtendimento: string[];
  fonteOficialUrl: string;
  dataAtualizacaoFonte: string;
  fonteFalhouUltimaColeta?: boolean;
}

export interface PaginatedResponse<T> {
  items: T[];
  pagina: number;
  tamanhoPagina: number;
  totalItens: number;
  totalPaginas: number;
}
