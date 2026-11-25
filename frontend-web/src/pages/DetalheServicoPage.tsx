import React, { useState, useEffect, useRef } from 'react';
import { ArrowLeft, RefreshCw } from 'lucide-react';
import { buscarDetalhesServico, ServicoNaoDisponivelError, LimiteRequisicoesError } from '../services/servicoService';
import { AvisoFonteIndisponivel } from '../components/detalhes/AvisoFonteIndisponivel';
import { BlocosConteudo } from '../components/detalhes/BlocosConteudo';
import { SecaoFontesOficiais } from '../components/detalhes/SecaoFontesOficiais';
import { BotaoCompartilharOrientacao } from '../components/detalhes/BotaoCompartilharOrientacao';
import { OrientacaoLinguagemSimples } from '../components/detalhes/OrientacaoLinguagemSimples';
import { BadgeDataAtualizacao } from '../components/common/BadgeDataAtualizacao';
import type { DetalheServico } from '../types/service';

export interface DetalheServicoPageProps {
  servicoId: string;
  onBack: () => void;
  cameFromSearch?: boolean;
  isRotaInvalida?: boolean;
}

type EstadoDetalhe = 'CARREGANDO' | 'SUCESSO' | 'NAO_DISPONIVEL' | 'LIMITE' | 'ERRO';

export const DetalheServicoPage: React.FC<DetalheServicoPageProps> = ({
  servicoId,
  onBack,
  cameFromSearch = false,
  isRotaInvalida = false,
}) => {
  const [estado, setEstado] = useState<EstadoDetalhe>(isRotaInvalida ? 'NAO_DISPONIVEL' : 'CARREGANDO');
  const [detalhe, setDetalhe] = useState<DetalheServico | null>(null);
  const titleRef = useRef<HTMLHeadingElement>(null);
  const statusHeadingRef = useRef<HTMLHeadingElement>(null);

  const carregarDetalhes = async () => {
    if (isRotaInvalida) {
      setEstado('NAO_DISPONIVEL');
      return;
    }
    setEstado('CARREGANDO');
    try {
      const resp = await buscarDetalhesServico(servicoId);
      setDetalhe(resp.data);
      setEstado('SUCESSO');
    } catch (err) {
      if (err instanceof ServicoNaoDisponivelError) {
        setEstado('NAO_DISPONIVEL');
      } else if (err instanceof LimiteRequisicoesError) {
        setEstado('LIMITE');
      } else {
        setEstado('ERRO');
      }
    }
  };

  useEffect(() => {
    if (isRotaInvalida) {
      setEstado('NAO_DISPONIVEL');
    } else {
      carregarDetalhes();
    }
  }, [servicoId, isRotaInvalida]);

  useEffect(() => {
    if (estado === 'SUCESSO' && detalhe) {
      document.title = `${detalhe.nome} — InformAju`;
      titleRef.current?.focus();
    } else if (estado === 'NAO_DISPONIVEL' || isRotaInvalida) {
      document.title = 'Serviço não disponível — InformAju';
      statusHeadingRef.current?.focus();
    } else if (estado !== 'CARREGANDO') {
      statusHeadingRef.current?.focus();
    }
  }, [estado, detalhe, isRotaInvalida]);

  const renderBackBtn = () => {
    const labelVoltar = cameFromSearch ? 'Voltar aos resultados' : 'Ir para a busca de serviços';
    const ariaLabelVoltar = cameFromSearch
      ? 'Voltar aos resultados da busca'
      : 'Ir para a busca de serviços públicos';

    return (
      <button
        type="button"
        onClick={onBack}
        className="inline-flex items-center gap-2 font-semibold text-lg text-[#0B6B6B] hover:text-[#084F4F] min-h-[48px] py-2 mb-6 underline underline-offset-4 focus:outline-none focus:ring-3 focus:ring-[#084F4F] rounded-[4px]"
        aria-label={ariaLabelVoltar}
      >
        <ArrowLeft className="w-5 h-5 shrink-0" aria-hidden="true" />
        <span>{labelVoltar}</span>
      </button>
    );
  };

  if (estado === 'CARREGANDO') {
    return (
      <div className="w-full">
        {renderBackBtn()}
        <h1 tabIndex={-1} className="text-3xl font-bold text-[#1F2933] mb-4 outline-none">
          Carregando informações
        </h1>
        <p className="text-lg text-[#46534F]" role="status">
          Buscando os detalhes do serviço. Aguarde um instante…
        </p>
      </div>
    );
  }

  if (estado === 'NAO_DISPONIVEL') {
    return (
      <div className="w-full">
        {renderBackBtn()}
        <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px]">
          <h1
            ref={statusHeadingRef}
            tabIndex={-1}
            className="text-2xl font-bold text-[#1F2933] mb-2 outline-none"
          >
            Este serviço não está disponível para consulta
          </h1>
          <p className="text-lg text-[#46534F]">
            Você pode voltar aos resultados e consultar outro serviço.
          </p>
        </div>
      </div>
    );
  }

  if (estado === 'LIMITE') {
    return (
      <div className="w-full" role="alert">
        {renderBackBtn()}
        <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px]">
          <h1
            ref={statusHeadingRef}
            tabIndex={-1}
            className="text-2xl font-bold text-[#1F2933] mb-2 outline-none"
          >
            Aguarde antes de tentar novamente
          </h1>
          <p className="text-lg text-[#46534F] mb-4">
            Foram feitas muitas consultas em pouco tempo. Tente novamente em alguns instantes.
          </p>
          <button
            type="button"
            onClick={carregarDetalhes}
            className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            <RefreshCw className="w-5 h-5" aria-hidden="true" />
            <span>Tentar novamente</span>
          </button>
        </div>
      </div>
    );
  }

  if (estado === 'ERRO' || !detalhe) {
    return (
      <div className="w-full" role="alert">
        {renderBackBtn()}
        <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px]">
          <h1
            ref={statusHeadingRef}
            tabIndex={-1}
            className="text-2xl font-bold text-[#1F2933] mb-2 outline-none"
          >
            Não foi possível carregar as informações
          </h1>
          <p className="text-lg text-[#46534F] mb-4">
            Tente novamente em alguns instantes. Sua busca foi mantida.
          </p>
          <button
            type="button"
            onClick={carregarDetalhes}
            className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            <RefreshCw className="w-5 h-5" aria-hidden="true" />
            <span>Tentar novamente</span>
          </button>
        </div>
      </div>
    );
  }

  return (
    <article className="w-full">
      {renderBackBtn()}

      <header className="mb-6">
        {detalhe.categoriaNome && (
          <div className="mb-2">
            <span className="inline-block text-sm font-semibold px-2.5 py-1 rounded-[4px] bg-[#E6F3F1] text-[#084F4F] border border-[#CBD5E1]">
              {detalhe.categoriaNome}
            </span>
          </div>
        )}
        <h1
          ref={titleRef}
          tabIndex={-1}
          className="text-3xl sm:text-4xl font-bold text-[#1F2933] leading-tight mb-3 outline-none"
        >
          {detalhe.nome}
        </h1>
        <p className="text-lg text-[#46534F] mb-2">
          Órgão responsável: <span className="font-semibold">{detalhe.orgao.nome}</span>
        </p>
        <BadgeDataAtualizacao
          dataAtualizacaoFormatada={detalhe.dataAtualizacaoFormatada}
          rotuloAtualizacao={detalhe.rotuloAtualizacao}
          publicadaEm={detalhe.publicadaEm}
          variante="detalhe"
        />
        <p className="text-lg text-[#1F2933]">
          Orientações para quem busca atendimento em {detalhe.aplicabilidade?.municipio || 'Aracaju'}.
        </p>
      </header>

      <div className="mb-6">
        <BotaoCompartilharOrientacao detalhe={detalhe} />
      </div>

      <AvisoFonteIndisponivel
        referencias={detalhe.referencias}
        publicadaEm={detalhe.publicadaEm}
      />

      <div className="mt-8 space-y-8">
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-3">O que é?</h2>
          <p className="text-lg text-[#1F2933] leading-relaxed mb-3">{detalhe.explicacao}</p>
          {detalhe.referencias.length > 0 && (
            <p className="text-base text-[#46534F] mb-4">
              Fonte: {detalhe.referencias[0].nome}.
            </p>
          )}

          <OrientacaoLinguagemSimples
            servicoId={detalhe.servicoId}
            servicoNome={detalhe.nome}
          />
        </section>

        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-3">Para quem é?</h2>
          <p className="text-lg text-[#1F2933] leading-relaxed mb-3">
            {detalhe.aplicabilidade?.descricao}
          </p>
          {detalhe.referencias.length > 0 && (
            <p className="text-base text-[#46534F]">
              Fontes: {detalhe.referencias.map((r) => r.nome).join(', ')}.
            </p>
          )}
        </section>

        <BlocosConteudo blocos={detalhe.blocos} referencias={detalhe.referencias} />

        <SecaoFontesOficiais
          referencias={detalhe.referencias}
          publicadaEm={detalhe.publicadaEm}
          limitesOrientacao={detalhe.limitesOrientacao}
        />
      </div>
    </article>
  );
};

export default DetalheServicoPage;
