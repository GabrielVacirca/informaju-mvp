import React from 'react';
import type { BlocoPublicado, ItemPublicado } from '../../types/service';

export interface BlocosConteudoProps {
  blocos: BlocoPublicado[];
}

export const BlocosConteudo: React.FC<BlocosConteudoProps> = ({ blocos }) => {
  const blocoDocumentos = blocos.find((b) => b.tipo === 'DOCUMENTOS_REQUISITOS' && b.itens.length > 0);
  const blocoEtapas = blocos.find((b) => b.tipo === 'ETAPAS' && b.itens.length > 0);
  const blocoAtendimento = blocos.find((b) => b.tipo === 'ATENDIMENTO' && b.itens.length > 0);

  const ordenarItens = (itens: ItemPublicado[]) => [...itens].sort((a, b) => a.ordem - b.ordem);

  return (
    <div className="space-y-8">
      {blocoDocumentos && (
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">O que levar?</h2>
          <ul className="list-disc pl-6 space-y-3 text-lg leading-relaxed text-[#1F2933]">
            {ordenarItens(blocoDocumentos.itens).map((item) => (
              <li key={item.itemId}>{item.texto}</li>
            ))}
          </ul>
        </section>
      )}

      {blocoEtapas && (
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Como buscar atendimento?</h2>
          <ol className="list-decimal pl-6 space-y-3 text-lg leading-relaxed text-[#1F2933]">
            {ordenarItens(blocoEtapas.itens).map((item) => (
              <li key={item.itemId}>{item.texto}</li>
            ))}
          </ol>
        </section>
      )}

      {blocoAtendimento && (
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Onde buscar atendimento?</h2>
          <div className="space-y-3 text-lg leading-relaxed text-[#1F2933]">
            {ordenarItens(blocoAtendimento.itens).map((item) => (
              <p key={item.itemId}>{item.texto}</p>
            ))}
          </div>
        </section>
      )}
    </div>
  );
};

export default BlocosConteudo;
