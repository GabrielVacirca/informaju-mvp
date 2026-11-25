import type { DetalheServico } from '../types/service';
import { sanitizarUrlOficial } from './urlOficial';

export type StatusCompartilhamento = 'COMPARTILHADO' | 'COPIADO' | 'CANCELADO' | 'INDISPONIVEL';

export interface ResultadoCompartilhamento {
  status: StatusCompartilhamento;
}

/**
 * Trunca um texto em fronteira de palavra até um limite aproximado de caracteres.
 */
function truncarTextoEmFronteira(texto: string, limite = 220): string {
  const normalizado = texto.replace(/\s+/g, ' ').trim();
  if (normalizado.length <= limite) {
    return normalizado;
  }

  const sub = normalizado.slice(0, limite);
  const ultimoEspaco = sub.lastIndexOf(' ');
  const corte = ultimoEspaco > 0 ? sub.slice(0, ultimoEspaco) : sub;

  return `${corte} …`;
}

/**
 * Converte data ISO para o formato visual brasileiro dd/MM/yyyy.
 */
function formatarDataPublicacao(dataIso: string): string {
  try {
    const data = new Date(dataIso);
    if (isNaN(data.getTime())) {
      return dataIso.slice(0, 10);
    }
    const dia = String(data.getUTCDate()).padStart(2, '0');
    const mes = String(data.getUTCMonth() + 1).padStart(2, '0');
    const ano = data.getUTCFullYear();
    return `${dia}/${mes}/${ano}`;
  } catch {
    return dataIso.slice(0, 10);
  }
}

/**
 * Constrói a URL pública canônica para a rota direta do serviço.
 */
export function construirUrlPublicaServico(servicoId: string, customOrigin?: string): string {
  let origin =
    customOrigin ||
    (typeof import.meta !== 'undefined' && import.meta.env?.VITE_PUBLIC_WEB_ORIGIN) ||
    (typeof window !== 'undefined' ? window.location.origin : '') ||
    '';

  origin = origin.replace(/\/+$/, '');
  const idCodificado = encodeURIComponent(servicoId);

  return `${origin}/servicos/${idCodificado}`;
}

/**
 * Formata o texto canônico de orientação para compartilhamento público (RN-10).
 * Nunca inclui termos de busca, dados de usuário ou identificadores de sessão.
 */
export function formatarTextoCompartilhamento(
  detalhe: DetalheServico,
  urlServico: string,
  incluirUrlNoTexto = true
): string {
  const blocosTexto: string[] = [];

  // 1. Cabeçalho e identificação
  blocosTexto.push('InformAju — Orientação sobre serviço público');
  blocosTexto.push(`Serviço: ${detalhe.nome}\nÓrgão: ${detalhe.orgao.nome}`);

  // 2. Resumo
  const resumo = truncarTextoEmFronteira(detalhe.explicacao, 220);
  blocosTexto.push(`Resumo: ${resumo}`);

  // 3. Referência oficial principal
  if (detalhe.referencias && detalhe.referencias.length > 0) {
    const primeiraRefComUrl = detalhe.referencias.find((r) => sanitizarUrlOficial(r.url) !== null);

    if (primeiraRefComUrl) {
      const urlSanitizada = sanitizarUrlOficial(primeiraRefComUrl.url);
      blocosTexto.push(`Fonte oficial: ${primeiraRefComUrl.nome}\nLink oficial: ${urlSanitizada}`);
    } else {
      const primeiraRef = detalhe.referencias[0];
      blocosTexto.push(
        `Fonte oficial: ${primeiraRef.nome}\nConsulte pelo nome da fonte junto ao órgão responsável.`
      );
    }
  } else {
    blocosTexto.push('Consulte pelo nome do serviço junto ao órgão responsável.');
  }

  // 4. Alerta ADR-017 caso haja falha registrada em alguma fonte
  const referenciasComFalha = (detalhe.referencias || []).filter(
    (r) => r.verificacao?.estado === 'ULTIMA_TENTATIVA_FALHOU'
  );

  if (referenciasComFalha.length > 0) {
    const nomesFontes = referenciasComFalha.map((r) => r.nome).join(', ');
    const dataPub = formatarDataPublicacao(detalhe.publicadaEm);
    blocosTexto.push(
      `Atenção: não foi possível confirmar atualizações recentes em ${nomesFontes}; orientação publicada em ${dataPub}.`
    );
  }

  // 5. Link estável do InformAju (quando não for passado como url no navigator.share)
  if (incluirUrlNoTexto) {
    blocosTexto.push(`Ver mais detalhes no InformAju:\n${urlServico}`);
  }

  // 6. Nota de limites de orientação
  blocosTexto.push(
    'Nota: Orientação informativa baseada em fonte oficial. Confirme horários e condições no canal oficial antes de comparecer.'
  );

  return blocosTexto.join('\n\n');
}

/**
 * Aciona o compartilhamento nativo via Web Share API sem nenhum await prévio,
 * com cancelamento silencioso para AbortError e fallback para Clipboard.
 */
export async function compartilharOrientacao(
  detalhe: DetalheServico,
  urlServico: string
): Promise<ResultadoCompartilhamento> {
  const podeUsarShare = typeof navigator !== 'undefined' && typeof navigator.share === 'function';

  if (podeUsarShare) {
    try {
      // Chama navigator.share síncrono no primeiro tick do clique
      const textoParaShare = formatarTextoCompartilhamento(detalhe, urlServico, false);
      await navigator.share({
        title: detalhe.nome,
        text: textoParaShare,
        url: urlServico,
      });
      return { status: 'COMPARTILHADO' };
    } catch (err: unknown) {
      if (err instanceof Error && err.name === 'AbortError') {
        return { status: 'CANCELADO' };
      }
      // Outros erros caem para o fallback de cópia
    }
  }

  // Fallback Clipboard (Async Clipboard API em HTTPS/localhost)
  const textoCompleto = formatarTextoCompartilhamento(detalhe, urlServico, true);
  if (typeof navigator !== 'undefined' && navigator.clipboard?.writeText) {
    try {
      await navigator.clipboard.writeText(textoCompleto);
      return { status: 'COPIADO' };
    } catch {
      // Cai para fallback síncrono via DOM caso o contexto seja HTTP em rede local
    }
  }

  // Fallback síncrono via DOM para navegadores mobile em rede local HTTP (http://192.168.x.x)
  if (typeof document !== 'undefined' && typeof document.execCommand === 'function' && document.body) {
    try {
      const textarea = document.createElement('textarea');
      textarea.value = textoCompleto;
      textarea.setAttribute('readonly', '');
      textarea.style.position = 'fixed';
      textarea.style.top = '0';
      textarea.style.left = '-9999px';
      textarea.style.opacity = '0';
      document.body.appendChild(textarea);
      textarea.focus();
      textarea.select();
      textarea.setSelectionRange(0, textoCompleto.length);
      const copiado = document.execCommand('copy');
      document.body.removeChild(textarea);
      if (copiado) {
        return { status: 'COPIADO' };
      }
    } catch {
      return { status: 'INDISPONIVEL' };
    }
  }

  return { status: 'INDISPONIVEL' };
}
