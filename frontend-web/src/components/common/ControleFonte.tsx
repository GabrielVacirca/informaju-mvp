import React, { useState, useEffect, useRef } from 'react';
import { useFonte } from '../../context/FonteContext';

export const ControleFonte: React.FC = () => {
  const {
    escala,
    configEscala,
    podeDiminuir,
    podeAumentar,
    diminuirFonte,
    aumentarFonte,
    redefinirFonte,
  } = useFonte();

  const [anuncio, setAnuncio] = useState<string>('');
  const montadoRef = useRef<boolean>(false);

  useEffect(() => {
    if (!montadoRef.current) {
      montadoRef.current = true;
      return;
    }
    setAnuncio(`Tamanho do texto ajustado para ${configEscala.rotulo}.`);
  }, [configEscala.rotulo]);

  return (
    <div
      role="group"
      aria-label="Ajuste do tamanho do texto"
      className="flex flex-wrap items-center gap-2"
    >
      <span className="text-base font-medium text-[#1F2933] mr-1">
        Tamanho do texto: <strong className="font-semibold text-[#084F4F]">{configEscala.rotulo}</strong>
      </span>

      <div className="inline-flex flex-wrap items-center gap-1.5">
        <button
          type="button"
          onClick={diminuirFonte}
          disabled={!podeDiminuir}
          aria-disabled={!podeDiminuir}
          aria-label="Diminuir tamanho do texto"
          className="min-h-[48px] min-w-[48px] px-3 py-2 rounded-[6px] font-bold text-base text-[#084F4F] bg-[#F0F4F8] border border-[#CBD5E1] hover:bg-[#E6F3F1] hover:border-[#084F4F] transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F] disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:bg-[#F0F4F8] disabled:hover:border-[#CBD5E1]"
        >
          A-
        </button>

        <button
          type="button"
          onClick={redefinirFonte}
          aria-pressed={escala === 'padrao'}
          aria-label="Restaurar tamanho padrão do texto"
          className={`min-h-[48px] min-w-[48px] px-3 py-2 rounded-[6px] font-bold text-base transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F] border ${
            escala === 'padrao'
              ? 'bg-[#084F4F] text-white border-[#084F4F]'
              : 'bg-[#F0F4F8] text-[#084F4F] border-[#CBD5E1] hover:bg-[#E6F3F1] hover:border-[#084F4F]'
          }`}
        >
          A
        </button>

        <button
          type="button"
          onClick={aumentarFonte}
          disabled={!podeAumentar}
          aria-disabled={!podeAumentar}
          aria-label="Aumentar tamanho do texto"
          className="min-h-[48px] min-w-[48px] px-3 py-2 rounded-[6px] font-bold text-lg text-[#084F4F] bg-[#F0F4F8] border border-[#CBD5E1] hover:bg-[#E6F3F1] hover:border-[#084F4F] transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F] disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:bg-[#F0F4F8] disabled:hover:border-[#CBD5E1]"
        >
          A+
        </button>
      </div>

      <span className="sr-only" role="status" aria-live="polite" aria-atomic="true">
        {anuncio}
      </span>
    </div>
  );
};

export default ControleFonte;
