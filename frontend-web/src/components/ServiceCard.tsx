import React from 'react';
import type { ResumoServico } from '../types/service';
import { BadgeDataAtualizacao } from './common/BadgeDataAtualizacao';

export interface ServiceCardProps {
  service: ResumoServico;
  onSelectService: (servicoId: string) => void;
}

export const ServiceCard: React.FC<ServiceCardProps> = ({
  service,
  onSelectService,
}) => {
  return (
    <article className="p-6 mt-4 bg-white border border-[#D7DEDC] rounded-[8px] text-[#1F2933] shadow-xs">
      {service.categoriaNome && (
        <div className="mb-2">
          <span className="inline-block text-sm font-semibold px-2.5 py-1 rounded-[4px] bg-[#E6F3F1] text-[#084F4F] border border-[#CBD5E1]">
            {service.categoriaNome}
          </span>
        </div>
      )}

      <h3 className="text-2xl font-semibold text-[#1F2933] leading-snug mb-3">
        {service.nome}
      </h3>

      <p className="text-lg text-[#1F2933] leading-relaxed mb-4">
        {service.explicacaoBreve}
      </p>

      <p className="text-base text-[#46534F] mb-2">
        {service.orgao.nome}
      </p>

      <BadgeDataAtualizacao
        dataAtualizacaoFormatada={service.dataAtualizacaoFormatada}
        rotuloAtualizacao={service.rotuloAtualizacao}
        publicadaEm={service.publicadaEm}
        variante="card"
      />

      <button
        id={`btn-detalhes-${service.servicoId}`}
        type="button"
        onClick={() => onSelectService(service.servicoId)}
        aria-label={`Ver detalhes do serviço: ${service.nome}`}
        className="block w-full text-left font-semibold text-lg min-h-[48px] px-4 py-3 rounded-[6px] text-[#084F4F] bg-[#E6F3F1] hover:bg-[#F0F3F2] hover:border-[#0B6B6B] border border-transparent transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
      >
        Ver detalhes do serviço
      </button>
    </article>
  );
};

export default ServiceCard;
