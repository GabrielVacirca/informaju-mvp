import React from 'react';
import { Calendar } from 'lucide-react';

export interface BadgeDataAtualizacaoProps {
  dataAtualizacaoFormatada?: string | null;
  rotuloAtualizacao?: string | null;
  publicadaEm?: string | null;
  variante?: 'card' | 'detalhe';
}

/**
 * Formata uma data ISO-8601 válida em português claro ("14 de outubro de 2026")
 * no fuso local de Aracaju quando `dataAtualizacaoFormatada` não vier do backend.
 */
export function formatarDataPublicacaoFallback(publicadaEm?: string | null): string | null {
  if (!publicadaEm || !publicadaEm.trim()) {
    return null;
  }
  const data = new Date(publicadaEm.trim());
  if (Number.isNaN(data.getTime())) {
    return null;
  }
  try {
    return new Intl.DateTimeFormat('pt-BR', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
      timeZone: 'America/Maceio',
    }).format(data);
  } catch {
    return null;
  }
}

export const BadgeDataAtualizacao: React.FC<BadgeDataAtualizacaoProps> = ({
  dataAtualizacaoFormatada,
  rotuloAtualizacao,
  publicadaEm,
  variante = 'card',
}) => {
  const dataLimpa = dataAtualizacaoFormatada?.trim() || formatarDataPublicacaoFallback(publicadaEm);
  const rotuloLimpo = rotuloAtualizacao?.trim() || null;

  if (!dataLimpa && !rotuloLimpo) {
    return null;
  }

  const ehAtencao = rotuloLimpo === 'Recomendamos confirmar com o órgão';

  return (
    <div
      className={`flex flex-wrap items-center gap-2 text-base text-[#46534F] ${
        variante === 'detalhe' ? 'mt-2 mb-3' : 'mb-4'
      }`}
    >
      {dataLimpa && (
        <span className="inline-flex items-center gap-1.5">
          <Calendar className="w-4 h-4 text-[#084F4F] shrink-0" aria-hidden="true" />
          <span>Informação verificada em {dataLimpa}</span>
        </span>
      )}

      {rotuloLimpo && (
        <span
          className={`inline-block text-sm font-semibold px-2.5 py-0.5 rounded-[4px] border ${
            ehAtencao
              ? 'bg-[#FFF0EB] text-[#9A2F19] border-[#FF7A5C]'
              : 'bg-[#F1F5F9] text-[#334155] border-[#CBD5E1]'
          }`}
        >
          {rotuloLimpo}
        </span>
      )}
    </div>
  );
};

export default BadgeDataAtualizacao;
