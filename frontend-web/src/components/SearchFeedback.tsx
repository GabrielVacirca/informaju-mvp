import React from 'react';
import { Info } from 'lucide-react';

export type StatusBusca =
  | 'INICIAL'
  | 'CARREGANDO'
  | 'RESULTADOS'
  | 'VAZIO'
  | 'CATALOGO_VAZIO'
  | 'PAGINA_INVALIDA'
  | 'ERRO';

export interface SearchFeedbackProps {
  status: StatusBusca;
  termo?: string;
  onRetry?: () => void;
  onGoFirstPage?: () => void;
}

export const SearchFeedback: React.FC<SearchFeedbackProps> = ({
  status,
  onRetry,
  onGoFirstPage,
}) => {
  if (status === 'INICIAL' || status === 'RESULTADOS') {
    return null;
  }

  if (status === 'CARREGANDO') {
    return (
      <div className="mt-8 text-center sm:text-left" role="status" aria-live="polite">
        <p className="text-xl text-[#46534F]">
          Buscando serviços. Aguarde um instante…
        </p>
      </div>
    );
  }

  if (status === 'VAZIO') {
    return (
      <div
        className="mt-8 p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-[6px] text-[#1F2933]"
        role="region"
        aria-label="Aviso de busca sem correspondência"
      >
        <h2 className="text-2xl font-semibold flex items-center gap-2 mb-2">
          <Info className="w-6 h-6 text-[#46534F] shrink-0" aria-hidden="true" />
          <span>Não encontramos esse serviço</span>
        </h2>
        <p className="text-lg text-[#1F2933] leading-relaxed">
          Confira a palavra digitada ou tente uma palavra mais curta.
        </p>
      </div>
    );
  }

  if (status === 'CATALOGO_VAZIO') {
    return (
      <div
        className="mt-8 p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-[6px] text-[#1F2933]"
        role="region"
        aria-label="Aviso de catálogo sem publicação"
      >
        <h2 className="text-2xl font-semibold flex items-center gap-2 mb-2">
          <Info className="w-6 h-6 text-[#46534F] shrink-0" aria-hidden="true" />
          <span>Ainda não há serviços publicados</span>
        </h2>
        <p className="text-lg text-[#1F2933] leading-relaxed">
          Você pode tentar novamente mais tarde.
        </p>
      </div>
    );
  }

  if (status === 'PAGINA_INVALIDA') {
    return (
      <div
        className="mt-8 p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-[6px] text-[#1F2933]"
        role="region"
        aria-label="Aviso de página fora dos resultados"
      >
        <h2 className="text-2xl font-semibold flex items-center gap-2 mb-2">
          <Info className="w-6 h-6 text-[#46534F] shrink-0" aria-hidden="true" />
          <span>Esta página não tem mais resultados</span>
        </h2>
        <p className="text-lg text-[#1F2933] leading-relaxed mb-4">
          Os resultados podem ter mudado. Volte à primeira página para continuar.
        </p>
        {onGoFirstPage && (
          <button
            type="button"
            onClick={onGoFirstPage}
            className="min-h-[48px] px-5 py-3 font-semibold text-lg text-white bg-[#0B6B6B] hover:bg-[#084F4F] rounded-[6px] transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            Voltar à primeira página
          </button>
        )}
      </div>
    );
  }

  if (status === 'ERRO') {
    return (
      <div
        className="mt-8 p-6 bg-[#F0F3F2] border-l-4 border-[#FF7A5C] rounded-[6px] text-[#1F2933]"
        role="alert"
      >
        <h2 className="text-2xl font-semibold flex items-center gap-2 mb-2 text-[#1F2933]">
          <Info className="w-6 h-6 text-[#FF7A5C] shrink-0" aria-hidden="true" />
          <span>Não foi possível buscar agora</span>
        </h2>
        <p className="text-lg text-[#1F2933] leading-relaxed mb-4">
          Tente novamente em alguns instantes. Sua busca foi mantida.
        </p>
        {onRetry && (
          <button
            type="button"
            onClick={onRetry}
            className="min-h-[48px] px-6 py-3 font-semibold text-lg text-white bg-[#0B6B6B] hover:bg-[#084F4F] rounded-[6px] transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            Tentar novamente
          </button>
        )}
      </div>
    );
  }

  return null;
};

export default SearchFeedback;
