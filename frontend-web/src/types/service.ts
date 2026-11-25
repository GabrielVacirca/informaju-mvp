/**
 * Contratos oficiais do Catálogo de Serviços (ADR-021 / Features 01 e 02)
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
  dataAtualizacaoFormatada?: string | null;
  diasDesdeAtualizacao?: number | null;
  rotuloAtualizacao?: string | null;
  categoriaSlug?: string | null;
  categoriaNome?: string | null;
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

/* ==========================================================================
   Modelos de Detalhes do Serviço (Feature 02 e 03 / ADR-021 / ADR-017 / Onda 2)
   ========================================================================== */

export type TipoBlocoPublicado = 'DOCUMENTOS_REQUISITOS' | 'ETAPAS' | 'ATENDIMENTO';

export type NaturezaItemPublicado = 'OBRIGATORIO' | 'RECOMENDACAO' | 'OBSERVACAO';

export type CanalTipo = 'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO';

export type SituacaoBlocoPublicado = 'COM_ITENS' | 'SEM_DADOS_CONFIRMADOS';

export type EstadoVerificacaoFonte =
  | 'SEM_TENTATIVA'
  | 'ULTIMA_TENTATIVA_SUCESSO'
  | 'ULTIMA_TENTATIVA_FALHOU';

export interface Aplicabilidade {
  municipio: string;
  uf: string;
  descricao: string;
}

export interface AvisoFonte {
  codigo: string;
  fonteId: string;
  mensagem: string;
}

export interface VerificacaoFonte {
  estado: EstadoVerificacaoFonte;
  tentativaRegistradaEm: string | null;
  ultimaVerificacaoBemSucedidaEm: string | null;
  aviso: AvisoFonte | null;
}

export interface ReferenciaPublica {
  referenciaId: string;
  fonteId: string;
  nome: string;
  orgaoNome: string;
  url: string | null;
  trechoOuSecao: string | null;
  dataNaFonte: string | null;
  camposSustentados: string[];
  verificacao: VerificacaoFonte;
}

export interface ItemPublicado {
  itemId: string;
  ordem: number;
  texto: string;
  referenciaIds: string[];
  urlOficial: string | null;
  natureza?: NaturezaItemPublicado | null;
  requerConfirmacaoOficial?: boolean;
  canalTipo?: CanalTipo | null;
  horario?: string | null;
  exigeAgendamento?: boolean | null;
  contato?: string | null;
}

export interface BlocoPublicado {
  tipo: TipoBlocoPublicado;
  itens: ItemPublicado[];
  situacao?: SituacaoBlocoPublicado | null;
  referenciaIds?: string[] | null;
}

export interface DetalheServico {
  servicoId: string;
  versaoPublicadaId: string;
  nome: string;
  explicacao: string;
  orgao: OrgaoResumo;
  aplicabilidade: Aplicabilidade;
  publicadaEm: string;
  dataAtualizacaoFormatada?: string | null;
  diasDesdeAtualizacao?: number | null;
  rotuloAtualizacao?: string | null;
  categoriaSlug?: string | null;
  categoriaNome?: string | null;
  limitesOrientacao: string;
  referencias: ReferenciaPublica[];
  blocos: BlocoPublicado[];
}

export interface ApiRespostaDetalhe {
  data: DetalheServico;
  meta: {
    requestId: string;
  };
}

/* ==========================================================================
   Modelos de Descoberta por Necessidade (Feature 06 / Onda 4 / MVP-11)
   ========================================================================== */

export type OrigemBuscaNecessidade = 'GEMINI_AI' | 'FALLBACK_TEXTUAL';

export interface ServicoRecomendado {
  id: string;
  nome: string;
  explicacaoBreve: string;
  orgaoNome: string;
  orgaoEsfera: 'MUNICIPAL' | 'ESTADUAL' | 'FEDERAL' | string;
  motivoRecomendacao: string;
}

export interface NecessidadeBuscaRequest {
  descricaoNecessidade: string;
  textoNecessidade?: string;
}

export interface NecessidadeBuscaResponse {
  termoOriginal: string;
  termoInterpretado: string;
  orientacaoGeral: string;
  servicosRecomendados: ServicoRecomendado[];
  avisoTransparencia: string;
  origem: OrigemBuscaNecessidade;
}

export interface ApiEnvelope<T> {
  success: boolean;
  data: T | null;
  message?: string | null;
  timestamp?: string;
}

/* ==========================================================================
   Modelos de Categorias e Orientação em Linguagem Simples (Onda 5 / MVP-12 e MVP-13)
   ========================================================================== */

export interface CategoriaResumo {
  slug: string;
  nome: string;
  descricao: string;
  totalServicos: number;
}

export interface ListaCategoriasResponse {
  categorias: CategoriaResumo[];
}

export type OrigemLinguagemSimples = 'GEMINI_AI' | 'FALLBACK_ESTRUTURADO';

export interface FonteOficialSimples {
  referenciaId: string;
  titulo: string;
  orgaoNome: string;
  urlOficial: string;
}

export interface OrientacaoLinguagemSimplesResponse {
  servicoId: string;
  servicoNome: string;
  resumoSimples: string;
  paraQuemServe: string;
  passosPrincipais: string[];
  documentosPrincipais: string[];
  pontosDeAtencao: string[];
  fontesOficiais: FonteOficialSimples[];
  avisoTransparencia: string;
  origem: OrigemLinguagemSimples;
}
