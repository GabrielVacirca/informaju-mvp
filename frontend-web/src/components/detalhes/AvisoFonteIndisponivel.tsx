import React from 'react';
import { AlertTriangle } from 'lucide-react';
import type { ReferenciaPublica } from '../../types/service';

export interface AvisoFonteIndisponivelProps {
  referencias: ReferenciaPublica[];
  publicadaEm: string;
}

export const AvisoFonteIndisponivel: React.FC<AvisoFonteIndisponivelProps> = ({
  referencias,
  publicadaEm,
}) => {
  const fontesAfetadas = referencias.filter(
    (ref) =>
      ref.verificacao?.estado === 'ULTIMA_TENTATIVA_FALHOU' ||
      Boolean(ref.verificacao?.aviso)
  );

  if (fontesAfetadas.length === 0) {
    return null;
  }

  const formatarData = (dataIso: string) => {
    try {
      const data = new Date(dataIso);
      if (isNaN(data.getTime())) return dataIso;
      return data.toLocaleDateString('pt-BR');
    } catch {
      return dataIso;
    }
  };

  const nomesFontes = fontesAfetadas.map((f) => f.nome).join(', ');

  return (
    <aside
      className="mt-6 p-5 border-l-4 border-[#FF7A5C] bg-[#FFF0EB] rounded-r-[8px] text-[#1F2933]"
      role="alert"
    >
      <h2 className="flex items-center gap-2 text-xl font-semibold text-[#1F2933] mb-2">
        <AlertTriangle className="w-6 h-6 text-[#FF7A5C] shrink-0" aria-hidden="true" />
        <span>Atenção à fonte</span>
      </h2>
      <p className="text-base text-[#46534F] mb-3">
        Fonte afetada: <span className="font-semibold">{nomesFontes}</span>
      </p>
      <p className="text-lg leading-relaxed">
        Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em{' '}
        <strong>{formatarData(publicadaEm)}</strong>. Confirme as informações no canal oficial antes de seguir.
      </p>
    </aside>
  );
};

export default AvisoFonteIndisponivel;
