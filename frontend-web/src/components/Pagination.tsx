import React from 'react';

export interface PaginationProps {
  pagina: number;
  totalPaginas: number;
  hasProxima: boolean;
  onPageChange: (novaPagina: number) => void;
}

export const Pagination: React.FC<PaginationProps> = ({
  pagina,
  totalPaginas,
  hasProxima,
  onPageChange,
}) => {
  const isAnteriorDisabled = pagina <= 1;
  const isProximaDisabled = !hasProxima || pagina >= totalPaginas;

  return (
    <nav className="mt-8 pt-4 border-t border-[#D7DEDC]" aria-label="Páginas dos resultados">
      <p className="text-lg text-[#46534F] mb-4">
        Página {pagina} de {totalPaginas}
      </p>

      <div className="flex flex-wrap gap-3">
        <button
          type="button"
          disabled={isAnteriorDisabled}
          onClick={() => onPageChange(pagina - 1)}
          aria-label={`Ir para a página anterior, página ${pagina - 1}`}
          className="flex-1 min-w-[140px] min-h-[48px] px-5 py-3 border border-[#7B8985] rounded-[6px] font-semibold text-lg text-[#0B6B6B] bg-white hover:bg-[#E6F3F1] disabled:bg-[#F0F3F2] disabled:text-[#46534F] disabled:border-[#D7DEDC] disabled:cursor-not-allowed transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
        >
          Página anterior
        </button>

        <button
          type="button"
          disabled={isProximaDisabled}
          onClick={() => onPageChange(pagina + 1)}
          aria-label={`Ir para a próxima página, página ${pagina + 1}`}
          className="flex-1 min-w-[140px] min-h-[48px] px-5 py-3 border border-[#7B8985] rounded-[6px] font-semibold text-lg text-[#0B6B6B] bg-white hover:bg-[#E6F3F1] disabled:bg-[#F0F3F2] disabled:text-[#46534F] disabled:border-[#D7DEDC] disabled:cursor-not-allowed transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
        >
          Próxima página
        </button>
      </div>
    </nav>
  );
};

export default Pagination;
