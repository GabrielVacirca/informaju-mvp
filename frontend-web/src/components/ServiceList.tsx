import React from 'react';
import type { ResumoServico, MetaBusca } from '../types/service';
import { ServiceCard } from './ServiceCard';
import { Pagination } from './Pagination';

export interface ServiceListProps {
  servicos: ResumoServico[];
  meta: MetaBusca;
  termo: string;
  onPageChange: (novaPagina: number) => void;
  onSelectService: (servicoId: string) => void;
}

export const ServiceList: React.FC<ServiceListProps> = ({
  servicos,
  meta,
  termo,
  onPageChange,
  onSelectService,
}) => {
  const contagemTexto =
    meta.totalItens === 1
      ? '1 serviço encontrado'
      : `${meta.totalItens} serviços encontrados`;

  return (
    <div className="mt-8">
      <h2
        id="ir-results-title"
        tabIndex={-1}
        className="text-2xl font-semibold text-[#1F2933] focus:outline-none focus:ring-3 focus:ring-[#084F4F] focus:rounded-[4px]"
      >
        {contagemTexto}
      </h2>

      <p className="text-lg text-[#46534F] mt-1 mb-4">
        Resultados para “{termo}”
      </p>

      <div className="space-y-4">
        {servicos.map((servico) => (
          <ServiceCard
            key={servico.servicoId}
            service={servico}
            onSelectService={onSelectService}
          />
        ))}
      </div>

      {meta.totalPaginas > 1 && (
        <Pagination
          pagina={meta.pagina}
          totalPaginas={meta.totalPaginas}
          hasProxima={meta.hasProxima}
          onPageChange={onPageChange}
        />
      )}
    </div>
  );
};

export default ServiceList;
