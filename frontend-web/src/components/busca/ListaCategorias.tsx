import React, { useState, useEffect } from 'react';
import { Layers, X, RefreshCw } from 'lucide-react';
import { listarCategorias } from '../../services/servicoService';
import type { CategoriaResumo } from '../../types/service';

export interface ListaCategoriasProps {
  categoriaAtiva: string | null;
  nomeCategoriaAtiva?: string | null;
  onSelectCategoria: (slug: string, nome?: string) => void;
  onLimparCategoria: () => void;
}

export const ListaCategorias: React.FC<ListaCategoriasProps> = ({
  categoriaAtiva,
  nomeCategoriaAtiva,
  onSelectCategoria,
  onLimparCategoria,
}) => {
  const [categorias, setCategorias] = useState<CategoriaResumo[]>([]);
  const [carregando, setCarregando] = useState<boolean>(true);
  const [erro, setErro] = useState<string | null>(null);

  const carregar = async () => {
    setCarregando(true);
    setErro(null);
    try {
      const lista = await listarCategorias();
      setCategorias(lista);
    } catch {
      setErro('Não foi possível carregar as categorias no momento.');
    } finally {
      setCarregando(false);
    }
  };

  useEffect(() => {
    carregar();
  }, []);

  const categoriaSelecionadaObj = categorias.find((c) => c.slug === categoriaAtiva);
  const nomeExibicao =
    nomeCategoriaAtiva || categoriaSelecionadaObj?.nome || categoriaAtiva;

  if (carregando) {
    return (
      <section aria-labelledby="titulo-categorias" className="mt-4 mb-6">
        <h2 id="titulo-categorias" className="text-xl font-bold text-[#1F2933] mb-2">
          Explorar por assunto
        </h2>
        <p className="text-base text-[#46534F]" role="status">
          Carregando categorias…
        </p>
      </section>
    );
  }

  if (erro) {
    return (
      <section aria-labelledby="titulo-categorias" className="mt-4 mb-6">
        <h2 id="titulo-categorias" className="text-xl font-bold text-[#1F2933] mb-2">
          Explorar por assunto
        </h2>
        <div className="p-4 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[6px] flex flex-wrap items-center justify-between gap-3">
          <p className="text-base text-[#1F2933]">{erro}</p>
          <button
            type="button"
            onClick={carregar}
            aria-label="Tentar carregar categorias novamente"
            className="inline-flex items-center gap-1.5 font-semibold text-sm min-h-[48px] px-3 py-2 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            <RefreshCw className="w-4 h-4" aria-hidden="true" />
            <span>Tentar novamente</span>
          </button>
        </div>
      </section>
    );
  }

  if (categorias.length === 0) {
    return null;
  }

  return (
    <section aria-labelledby="titulo-categorias" className="mt-4 mb-6">
      <div className="flex items-center justify-between gap-2 mb-3">
        <h2 id="titulo-categorias" className="text-xl font-bold text-[#1F2933]">
          Explorar por assunto
        </h2>
      </div>

      {categoriaAtiva && (
        <div
          role="region"
          aria-label="Filtro de categoria ativo"
          className="mb-4 p-4 bg-[#E6F3F1] border-l-4 border-[#084F4F] rounded-r-[8px] flex flex-wrap items-center justify-between gap-3"
        >
          <div className="flex items-center gap-2">
            <Layers className="w-5 h-5 text-[#084F4F] shrink-0" aria-hidden="true" />
            <p className="text-base sm:text-lg text-[#084F4F]">
              Mostrando serviços de: <strong className="font-bold">{nomeExibicao}</strong>
            </p>
          </div>
          <button
            type="button"
            onClick={onLimparCategoria}
            className="inline-flex items-center gap-1.5 font-semibold text-base min-h-[48px] px-4 py-2 rounded-[6px] bg-[#084F4F] hover:bg-[#063B3B] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
            aria-label="Ver todas as categorias / Limpar filtro"
          >
            <X className="w-5 h-5 shrink-0" aria-hidden="true" />
            <span>Ver todas as categorias</span>
          </button>
        </div>
      )}

      <div
        role="group"
        aria-label="Categorias de serviços disponíveis"
        className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3"
      >
        {categorias.map((cat) => {
          const isSelected = categoriaAtiva === cat.slug;
          const labelContagem =
            cat.totalServicos === 1 ? '1 serviço' : `${cat.totalServicos} serviços`;

          return (
            <button
              key={cat.slug}
              type="button"
              onClick={() => onSelectCategoria(cat.slug, cat.nome)}
              aria-pressed={isSelected}
              className={`min-h-[48px] p-3 sm:px-4 sm:py-3.5 rounded-[8px] border text-left transition-colors flex flex-col justify-between gap-1 focus:outline-none focus:ring-3 focus:ring-[#084F4F] ${
                isSelected
                  ? 'bg-[#084F4F] border-[#084F4F] text-white shadow-xs'
                  : 'bg-white border-[#CBD5E1] text-[#1E2933] hover:border-[#084F4F] hover:bg-[#F0FDF4]'
              }`}
            >
              <span className="font-semibold text-base sm:text-lg leading-snug">
                {cat.nome}
              </span>
              <span
                className={`text-sm ${
                  isSelected ? 'text-[#E6F3F1] font-medium' : 'text-[#46534F]'
                }`}
              >
                {labelContagem}
              </span>
            </button>
          );
        })}
      </div>
    </section>
  );
};

export default ListaCategorias;
