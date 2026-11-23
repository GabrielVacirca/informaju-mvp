import React, { useState, useRef, useEffect } from 'react';
import { Sparkles, Info, RefreshCw } from 'lucide-react';
import {
  buscarPorNecessidade,
  ErroValidacaoNecessidadeError,
  LimiteRequisicoesError,
} from '../../services/servicoService';
import type { NecessidadeBuscaResponse } from '../../types/service';

export interface BuscaNecessidadePanelProps {
  onSelectService: (servicoId: string) => void;
  relatoInicial?: string;
  resultadoInicial?: NecessidadeBuscaResponse | null;
  onEstadoChange?: (relato: string, resultado: NecessidadeBuscaResponse | null) => void;
  onAnuncioAcessivel?: (mensagem: string) => void;
}

const AVISO_TRANSPARENCIA_PADRAO =
  'Esta orientação foi sugerida por inteligência artificial para ajudar você a encontrar o serviço certo. O InformAju não substitui o atendimento oficial. Confirme sempre nos locais indicados.';

export const BuscaNecessidadePanel: React.FC<BuscaNecessidadePanelProps> = ({
  onSelectService,
  relatoInicial = '',
  resultadoInicial = null,
  onEstadoChange,
  onAnuncioAcessivel,
}) => {
  const [relato, setRelato] = useState<string>(relatoInicial);
  const [resultado, setResultado] = useState<NecessidadeBuscaResponse | null>(resultadoInicial);
  const [carregando, setCarregando] = useState<boolean>(false);
  const [erroValidacao, setErroValidacao] = useState<string>('');
  const [erroBusca, setErroBusca] = useState<string>('');

  const textareaRef = useRef<HTMLTextAreaElement>(null);
  const resultsHeadingRef = useRef<HTMLHeadingElement>(null);
  const deveFocarResultadoRef = useRef<boolean>(false);

  useEffect(() => {
    if (resultado && deveFocarResultadoRef.current) {
      deveFocarResultadoRef.current = false;
      resultsHeadingRef.current?.focus();
    }
  }, [resultado]);

  const validarRelato = (texto: string): string | null => {
    const limpo = texto.replace(/\s+/g, ' ').trim();
    const caracteresAlfanumericos = (limpo.match(/[\p{L}\p{N}]/gu) ?? []).length;

    if (!limpo || caracteresAlfanumericos < 3) {
      setErroValidacao('Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.');
      textareaRef.current?.focus();
      return null;
    }

    if (limpo.length > 500) {
      setErroValidacao('Use um relato mais curto, com até 500 caracteres.');
      textareaRef.current?.focus();
      return null;
    }

    return limpo;
  };

  const executarBuscaNecessidade = async (textoParaBuscar: string) => {
    setErroValidacao('');
    setErroBusca('');
    setCarregando(true);
    onAnuncioAcessivel?.('Analisando sua necessidade para encontrar os serviços certos. Por favor aguarde.');

    try {
      const resp = await buscarPorNecessidade({ descricaoNecessidade: textoParaBuscar });
      deveFocarResultadoRef.current = true;
      setResultado(resp);
      onEstadoChange?.(relato, resp);

      const qtd = resp.servicosRecomendados.length;
      const resumo =
        qtd === 0
          ? 'Orientação pronta. Nenhum serviço específico encontrado.'
          : qtd === 1
            ? 'Orientação pronta com 1 serviço recomendado.'
            : `Orientação pronta com ${qtd} serviços recomendados.`;
      onAnuncioAcessivel?.(resumo);
    } catch (err) {
      if (err instanceof ErroValidacaoNecessidadeError) {
        setErroValidacao(err.message);
        textareaRef.current?.focus();
      } else if (err instanceof LimiteRequisicoesError) {
        setErroBusca(err.message);
        onAnuncioAcessivel?.(err.message);
      } else if (err instanceof Error && err.message) {
        setErroBusca(err.message);
        onAnuncioAcessivel?.(err.message);
      } else {
        const msg = 'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.';
        setErroBusca(msg);
        onAnuncioAcessivel?.(msg);
      }
    } finally {
      setCarregando(false);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const validado = validarRelato(relato);
    if (!validado) {
      return;
    }
    void executarBuscaNecessidade(validado);
  };

  const handleChange = (e: React.ChangeEvent<HTMLTextAreaElement>) => {
    const novoRelato = e.target.value;
    setRelato(novoRelato);
    onEstadoChange?.(novoRelato, resultado);
    if (erroValidacao) {
      setErroValidacao('');
    }
  };

  const handleRetry = () => {
    const validado = validarRelato(relato);
    if (validado) {
      void executarBuscaNecessidade(validado);
    }
  };

  return (
    <section
      aria-labelledby="ir-necessidade-title"
      aria-busy={carregando}
      className="w-full"
    >
      <h1
        id="ir-necessidade-title"
        className="text-3xl sm:text-4xl font-bold text-[#1F2933] leading-tight mb-2 tracking-tight"
      >
        Encontre um serviço pela sua necessidade
      </h1>

      <p className="text-lg text-[#1F2933] mb-6">
        Prefere explicar com suas palavras? Conte o que você precisa.
      </p>

      <form noValidate onSubmit={handleSubmit} className="w-full">
        <label
          htmlFor="ir-necessidade-input"
          className="block text-xl font-semibold text-[#1F2933] mb-2"
        >
          Conte o que você precisa
        </label>

        <textarea
          ref={textareaRef}
          id="ir-necessidade-input"
          name="descricaoNecessidade"
          rows={4}
          maxLength={500}
          value={relato}
          onChange={handleChange}
          placeholder="Ex.: Minha mãe tem 68 anos e precisa de remédios para pressão sem pagar…"
          aria-invalid={Boolean(erroValidacao)}
          aria-describedby="ir-necessidade-hint ir-necessidade-contador ir-necessidade-error"
          className="w-full p-4 text-xl text-[#1F2933] bg-white border border-[#7B8985] rounded-[6px] leading-relaxed focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
        />

        <div className="flex flex-wrap justify-between items-center gap-2 mt-2">
          <p id="ir-necessidade-hint" className="text-base text-[#46534F]">
            Escreva sua situação como contaria para um atendente.
          </p>
          <p id="ir-necessidade-contador" className="text-base font-medium text-[#46534F]">
            {relato.length} / 500 caracteres
          </p>
        </div>

        <p
          id="ir-necessidade-error"
          role="alert"
          aria-live="polite"
          className="text-base font-semibold text-[#9A2F19] mt-2 min-h-[24px]"
        >
          {erroValidacao}
        </p>

        <div className="mt-3">
          <button
            type="submit"
            disabled={carregando}
            className="min-h-[48px] px-6 py-3 font-semibold text-lg text-white bg-[#084F4F] hover:bg-[#0B6B6B] rounded-[6px] transition-colors inline-flex items-center justify-center gap-2 focus:outline-none focus:ring-3 focus:ring-[#084F4F] disabled:bg-[#F0F3F2] disabled:text-[#46534F] disabled:cursor-wait"
          >
            <Sparkles className="w-5 h-5 shrink-0" aria-hidden="true" />
            <span>{carregando ? 'Buscando orientação…' : 'Buscar orientação'}</span>
          </button>
        </div>
      </form>

      {carregando && (
        <div
          role="status"
          className="mt-6 p-6 bg-[#F0F3F2] border-l-4 border-[#0B6B6B] rounded-r-[8px]"
        >
          <p className="text-lg font-semibold text-[#1F2933]">
            Analisando sua necessidade para encontrar os serviços certos…
          </p>
        </div>
      )}

      {!carregando && erroBusca && (
        <div
          role="alert"
          className="mt-6 p-6 bg-[#FFF0EB] border-l-4 border-[#FF7A5C] rounded-r-[8px]"
        >
          <h2 className="text-xl font-bold text-[#1F2933] mb-2">
            Não foi possível concluir a busca agora
          </h2>
          <p className="text-lg text-[#1F2933] mb-4">{erroBusca}</p>
          <button
            type="button"
            onClick={handleRetry}
            className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            <RefreshCw className="w-5 h-5 shrink-0" aria-hidden="true" />
            <span>Tentar novamente</span>
          </button>
        </div>
      )}

      {!carregando && !erroBusca && resultado && (
        <div className="mt-8 space-y-6">
          <div className="p-6 bg-[#E6F3F1] border-l-4 border-[#0D6E6E] rounded-r-[8px]">
            <h2
              ref={resultsHeadingRef}
              id="ir-necessidade-results-title"
              tabIndex={-1}
              className="flex items-center gap-2 text-2xl font-bold text-[#084F4F] mb-3 outline-none"
            >
              <Sparkles className="w-6 h-6 shrink-0" aria-hidden="true" />
              <span>Orientação sugerida para sua necessidade</span>
            </h2>
            <p className="text-lg text-[#1F2933] leading-relaxed">
              {resultado.orientacaoGeral}
            </p>
          </div>

          {resultado.origem === 'FALLBACK_TEXTUAL' && (
            <div
              role="note"
              className="p-4 bg-[#F0F4F8] border-l-4 border-[#084F4F] rounded-r-[8px] flex items-start gap-3"
            >
              <Info className="w-5 h-5 text-[#084F4F] shrink-0 mt-1" aria-hidden="true" />
              <p className="text-base text-[#1F2933]">
                Busca realizada diretamente no catálogo oficial de serviços de Aracaju.
              </p>
            </div>
          )}

          {resultado.servicosRecomendados.length > 0 ? (
            <div className="space-y-4">
              {resultado.servicosRecomendados.map((servico) => (
                <article
                  key={servico.id}
                  className="p-6 bg-white border border-[#D7DEDC] rounded-[8px] text-[#1F2933] shadow-xs"
                >
                  <h3 className="text-2xl font-semibold text-[#1F2933] leading-snug mb-2">
                    {servico.nome}
                  </h3>

                  <p className="text-lg text-[#1F2933] leading-relaxed mb-3">
                    {servico.explicacaoBreve}
                  </p>

                  <p className="text-base text-[#46534F] mb-4">{servico.orgaoNome}</p>

                  {servico.motivoRecomendacao && (
                    <div className="p-3.5 mb-4 bg-[#F7FAF9] border-l-4 border-[#0B6B6B] rounded-r-[6px]">
                      <p className="text-base text-[#1F2933]">
                        <strong className="font-semibold text-[#084F4F]">
                          Por que foi sugerido:{' '}
                        </strong>
                        <span>{servico.motivoRecomendacao}</span>
                      </p>
                    </div>
                  )}

                  <button
                    id={`btn-detalhes-nec-${servico.id}`}
                    type="button"
                    onClick={() => onSelectService(servico.id)}
                    aria-label={`Ver detalhes do serviço: ${servico.nome}`}
                    className="block w-full text-left font-semibold text-lg min-h-[48px] px-4 py-3 rounded-[6px] text-[#084F4F] bg-[#E6F3F1] hover:bg-[#F0F3F2] hover:border-[#0B6B6B] border border-transparent transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
                  >
                    Ver detalhes do serviço
                  </button>
                </article>
              ))}
            </div>
          ) : (
            <div className="p-6 bg-[#F0F3F2] border border-[#D7DEDC] rounded-[8px]">
              <p className="text-lg text-[#1F2933]">
                Não encontramos um serviço específico para essa descrição. Tente explicar com outras palavras ou use a busca por palavra-chave.
              </p>
            </div>
          )}

          <aside
            aria-label="Aviso de transparência sobre orientação automatizada"
            className="p-4 bg-[#F0F3F2] border border-[#D7DEDC] rounded-[8px] text-base text-[#46534F]"
          >
            <p>{resultado.avisoTransparencia || AVISO_TRANSPARENCIA_PADRAO}</p>
          </aside>
        </div>
      )}
    </section>
  );
};

export default BuscaNecessidadePanel;
