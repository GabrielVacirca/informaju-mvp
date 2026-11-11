import React, { useState, useEffect } from 'react';
import { Share2 } from 'lucide-react';
import type { DetalheServico } from '../../types/service';
import { construirUrlPublicaServico, compartilharOrientacao } from '../../utils/compartilharOrientacao';

export interface BotaoCompartilharOrientacaoProps {
  detalhe: DetalheServico;
  customOrigin?: string;
}

export const BotaoCompartilharOrientacao: React.FC<BotaoCompartilharOrientacaoProps> = ({
  detalhe,
  customOrigin,
}) => {
  const [mensagemFeedback, setMensagemFeedback] = useState<string>('');
  const [isSharing, setIsSharing] = useState<boolean>(false);

  useEffect(() => {
    if (!mensagemFeedback) return;
    const timer = setTimeout(() => {
      setMensagemFeedback('');
    }, 6000);
    return () => clearTimeout(timer);
  }, [mensagemFeedback]);

  const handleCompartilhar = async () => {
    if (isSharing) return;

    setIsSharing(true);
    try {
      const url = construirUrlPublicaServico(detalhe.servicoId, customOrigin);
      const resultado = await compartilharOrientacao(detalhe, url);

      if (resultado.status === 'COPIADO') {
        setMensagemFeedback('Orientação copiada. Agora você pode colar no WhatsApp ou onde preferir.');
      } else if (resultado.status === 'INDISPONIVEL') {
        setMensagemFeedback(
          'Não foi possível compartilhar automaticamente neste aparelho. Você pode copiar o endereço desta página na barra do navegador.'
        );
      } else if (resultado.status === 'COMPARTILHADO') {
        setMensagemFeedback('');
      }
    } finally {
      setIsSharing(false);
    }
  };

  return (
    <div className="flex flex-col items-start gap-1">
      <button
        type="button"
        onClick={handleCompartilhar}
        disabled={isSharing}
        className="inline-flex items-center gap-2 px-5 py-3 rounded-[6px] min-h-[48px] bg-[#E6F3F1] hover:bg-[#d5ebe7] text-[#084F4F] font-semibold text-lg border-[1.5px] border-[#0B6B6B] focus:outline-none focus:ring-3 focus:ring-[#084F4F] transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
        aria-label={`Compartilhar orientação sobre ${detalhe.nome}`}
      >
        <Share2 className="w-5 h-5 shrink-0" aria-hidden="true" />
        <span>Compartilhar orientação</span>
      </button>

      {/* Região live mantida permanentemente montada no DOM para leitores de tela */}
      <div role="status" aria-live="polite" className="text-base text-[#1F2933] font-medium min-h-[24px]">
        {mensagemFeedback}
      </div>
    </div>
  );
};

export default BotaoCompartilharOrientacao;
