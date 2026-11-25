import React, { useState } from 'react';
import { BookOpen, ChevronUp, AlertTriangle, ExternalLink, RefreshCw, Sparkles } from 'lucide-react';
import { obterOrientacaoLinguagemSimples } from '../../services/servicoService';
import type { OrientacaoLinguagemSimplesResponse } from '../../types/service';

export interface OrientacaoLinguagemSimplesProps {
  servicoId: string;
  servicoNome: string;
}

export const OrientacaoLinguagemSimples: React.FC<OrientacaoLinguagemSimplesProps> = ({
  servicoId,
  servicoNome,
}) => {
  const [expandido, setExpandido] = useState<boolean>(false);
  const [carregando, setCarregando] = useState<boolean>(false);
  const [dados, setDados] = useState<OrientacaoLinguagemSimplesResponse | null>(null);
  const [erro, setErro] = useState<string | null>(null);

  const carregar = async () => {
    setCarregando(true);
    setErro(null);
    try {
      const resp = await obterOrientacaoLinguagemSimples(servicoId);
      setDados(resp);
      setExpandido(true);
    } catch {
      setErro('Não foi possível carregar a explicação simplificada no momento.');
    } finally {
      setCarregando(false);
    }
  };

  const handleToggle = () => {
    if (expandido) {
      setExpandido(false);
      return;
    }

    if (dados) {
      setExpandido(true);
      return;
    }

    carregar();
  };

  return (
    <section
      aria-label={`Orientação em linguagem simples para ${servicoNome}`}
      className="my-6"
    >
      {!expandido ? (
        <div>
          <button
            type="button"
            onClick={handleToggle}
            disabled={carregando}
            aria-expanded={false}
            className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[8px] bg-[#E6F3F1] border border-[#0D6E6E] text-[#084F4F] hover:bg-[#D1EBE7] focus:outline-none focus:ring-3 focus:ring-[#084F4F] transition-colors disabled:opacity-75"
          >
            {carregando ? (
              <>
                <RefreshCw className="w-5 h-5 shrink-0 animate-spin" aria-hidden="true" />
                <span role="status" aria-busy="true">
                  Preparando explicação mais simples…
                </span>
              </>
            ) : (
              <>
                <BookOpen className="w-5 h-5 shrink-0 text-[#084F4F]" aria-hidden="true" />
                <span>Explicar em linguagem mais simples</span>
              </>
            )}
          </button>

          {erro && (
            <div
              role="alert"
              className="mt-3 p-4 bg-[#F0F3F2] border-l-4 border-[#FF7A5C] rounded-r-[6px] flex flex-wrap items-center justify-between gap-3"
            >
              <p className="text-base text-[#1F2933]">{erro}</p>
              <button
                type="button"
                onClick={carregar}
                className="inline-flex items-center gap-1.5 font-semibold text-sm min-h-[48px] px-4 py-2 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
              >
                <RefreshCw className="w-4 h-4" aria-hidden="true" />
                <span>Tentar novamente</span>
              </button>
            </div>
          )}
        </div>
      ) : (
        dados && (
          <div className="p-6 bg-[#E6F3F1] border-l-4 border-[#0D6E6E] rounded-r-[8px] text-[#1F2933] shadow-xs space-y-6">
            <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#CBD5E1] pb-4">
              <div className="flex items-center gap-2">
                <span className="inline-flex items-center gap-1.5 text-sm font-semibold px-3 py-1 rounded-[4px] bg-[#0D6E6E] text-white">
                  <Sparkles className="w-4 h-4" aria-hidden="true" />
                  Orientação em linguagem simples
                </span>
              </div>
              <button
                type="button"
                onClick={handleToggle}
                className="inline-flex items-center gap-1 font-semibold text-base text-[#084F4F] hover:text-[#063B3B] min-h-[48px] px-3 py-2 rounded-[6px] hover:bg-[#D1EBE7] focus:outline-none focus:ring-3 focus:ring-[#084F4F] transition-colors"
                aria-label="Ocultar explicação simples"
              >
                <ChevronUp className="w-5 h-5" aria-hidden="true" />
                <span>Ocultar explicação simples</span>
              </button>
            </div>

            {/* Em resumo */}
            <div>
              <h3 className="text-xl font-bold text-[#1F2933] mb-2">Em resumo</h3>
              <p className="text-lg text-[#1F2933] leading-relaxed">
                {dados.resumoSimples}
              </p>
            </div>

            {/* Para quem serve */}
            {dados.paraQuemServe && (
              <div>
                <h3 className="text-xl font-bold text-[#1F2933] mb-2">Para quem serve</h3>
                <p className="text-lg text-[#1F2933] leading-relaxed">
                  {dados.paraQuemServe}
                </p>
              </div>
            )}

            {/* O que fazer (passos principais) */}
            {dados.passosPrincipais && dados.passosPrincipais.length > 0 && (
              <div>
                <h3 className="text-xl font-bold text-[#1F2933] mb-2">
                  O que você precisa fazer
                </h3>
                <ol className="list-decimal pl-6 space-y-2 text-lg text-[#1F2933] leading-relaxed">
                  {dados.passosPrincipais.map((passo, idx) => (
                    <li key={`passo-${idx}`}>{passo}</li>
                  ))}
                </ol>
              </div>
            )}

            {/* Documentos principais */}
            {dados.documentosPrincipais && dados.documentosPrincipais.length > 0 && (
              <div>
                <h3 className="text-xl font-bold text-[#1F2933] mb-2">
                  Documentos necessários
                </h3>
                <ul className="list-disc pl-6 space-y-2 text-lg text-[#1F2933] leading-relaxed">
                  {dados.documentosPrincipais.map((doc, idx) => (
                    <li key={`doc-${idx}`}>{doc}</li>
                  ))}
                </ul>
              </div>
            )}

            {/* Pontos de atenção e limites */}
            {dados.pontosDeAtencao && dados.pontosDeAtencao.length > 0 && (
              <div className="p-4 bg-[#FFF8EB] border-l-4 border-[#D97706] rounded-r-[6px] space-y-2">
                <h3 className="text-lg font-bold text-[#92400E] flex items-center gap-2">
                  <AlertTriangle className="w-5 h-5 text-[#D97706] shrink-0" aria-hidden="true" />
                  <span>Pontos de atenção</span>
                </h3>
                <ul className="list-disc pl-6 space-y-1 text-base text-[#1F2933]">
                  {dados.pontosDeAtencao.map((ponto, idx) => (
                    <li key={`ponto-${idx}`}>{ponto}</li>
                  ))}
                </ul>
              </div>
            )}

            {/* Fontes oficiais */}
            {dados.fontesOficiais && dados.fontesOficiais.length > 0 && (
              <div className="border-t border-[#CBD5E1] pt-4">
                <h3 className="text-base font-bold text-[#46534F] mb-2">
                  Fontes oficiais que sustentam estas informações:
                </h3>
                <ul className="space-y-1">
                  {dados.fontesOficiais.map((fonte) => (
                    <li key={fonte.referenciaId}>
                      <a
                        href={fonte.urlOficial}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1.5 text-base font-semibold text-[#0B6B6B] hover:text-[#084F4F] underline underline-offset-4 focus:outline-none focus:ring-2 focus:ring-[#084F4F] rounded-[2px]"
                      >
                        <span>{fonte.titulo} ({fonte.orgaoNome})</span>
                        <ExternalLink className="w-4 h-4 shrink-0" aria-hidden="true" />
                        <span className="sr-only">(abre em nova aba)</span>
                      </a>
                    </li>
                  ))}
                </ul>
              </div>
            )}

            {/* Aviso de transparência */}
            {dados.avisoTransparencia && (
              <p className="text-sm text-[#46534F] italic border-t border-[#CBD5E1] pt-3">
                {dados.avisoTransparencia}
              </p>
            )}
          </div>
        )
      )}
    </section>
  );
};

export default OrientacaoLinguagemSimples;
