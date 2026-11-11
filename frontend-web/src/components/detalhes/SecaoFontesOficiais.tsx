import React from 'react';
import { ExternalLink } from 'lucide-react';
import type { ReferenciaPublica } from '../../types/service';
import { sanitizarUrlOficial } from '../../utils/urlOficial';

export interface SecaoFontesOficiaisProps {
  referencias: ReferenciaPublica[];
  publicadaEm: string;
  limitesOrientacao: string;
}

export const SecaoFontesOficiais: React.FC<SecaoFontesOficiaisProps> = ({
  referencias,
  publicadaEm,
  limitesOrientacao,
}) => {
  const formatarData = (dataIso: string) => {
    try {
      const data = new Date(dataIso);
      if (isNaN(data.getTime())) return dataIso;
      return data.toLocaleDateString('pt-BR');
    } catch {
      return dataIso;
    }
  };

  return (
    <div className="space-y-6">
      <section className="p-6 bg-[#E6F3F1] rounded-[8px] border border-[#D7DEDC]">
        <h2 className="text-2xl font-semibold text-[#1F2933] mb-6">Fontes oficiais</h2>

        <div className="space-y-6">
          {referencias.map((ref, idx) => {
            const urlValida = sanitizarUrlOficial(ref.url);

            return (
              <div
                key={ref.referenciaId}
                className={`space-y-3 ${idx > 0 ? 'pt-6 border-t border-[#7B8985]' : ''}`}
              >
                <h3 className="text-xl font-semibold text-[#1F2933]">{ref.nome}</h3>
                <p className="text-base text-[#46534F]">{ref.orgaoNome}</p>

                {ref.verificacao?.estado === 'SEM_TENTATIVA' && (
                  <p className="text-base font-semibold text-[#1F2933]">
                    Ainda não há consulta registrada a esta fonte.
                  </p>
                )}

                {urlValida ? (
                  <div>
                    <a
                      href={urlValida}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center justify-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
                    >
                      <span>Consultar {ref.nome}</span>
                      <ExternalLink className="w-5 h-5 shrink-0" aria-hidden="true" />
                    </a>
                    <p className="text-sm text-[#46534F] mt-2">Abre outro site em uma nova aba.</p>
                  </div>
                ) : (
                  <p className="text-base text-[#46534F] italic">
                    Esta referência não tem um link disponível. Use o nome da fonte e do órgão para buscar confirmação no canal oficial.
                  </p>
                )}
              </div>
            );
          })}
        </div>

        <p className="mt-6 pt-4 border-t border-[#7B8985] text-base text-[#46534F]">
          Publicação desta orientação no InformAju:{' '}
          <span className="font-semibold text-[#1F2933]">{formatarData(publicadaEm)}</span>
        </p>
      </section>

      <p className="text-base text-[#46534F] leading-relaxed">
        {limitesOrientacao ||
          'Estas informações ajudam você a se orientar. O órgão responsável confirma as condições de atendimento. O InformAju não garante a concessão de benefícios.'}
      </p>
    </div>
  );
};

export default SecaoFontesOficiais;
