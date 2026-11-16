import React from 'react';
import { CheckCircle2, Lightbulb, Info, ExternalLink } from 'lucide-react';
import type { BlocoPublicado, ItemPublicado, ReferenciaPublica, NaturezaItemPublicado } from '../../types/service';
import { sanitizarUrlOficial } from '../../utils/urlOficial';
import { CardCanalAtendimento } from './CardCanalAtendimento';

export interface BlocosConteudoProps {
  blocos: BlocoPublicado[];
  referencias?: ReferenciaPublica[];
}

interface BadgeNaturezaProps {
  natureza: NaturezaItemPublicado;
}

const BadgeNatureza: React.FC<BadgeNaturezaProps> = ({ natureza }) => {
  if (natureza === 'OBRIGATORIO') {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#FFF0EB] text-[#9A2F19] border border-[#C4492E]">
        <CheckCircle2 className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Obrigatório</span>
      </span>
    );
  }

  if (natureza === 'RECOMENDACAO') {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#E6F3F1] text-[#084F4F] border border-[#0B6B6B]">
        <Lightbulb className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Recomendação</span>
      </span>
    );
  }

  if (natureza === 'OBSERVACAO') {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#F0F3F2] text-[#1F2933] border border-[#7B8985]">
        <Info className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Observação</span>
      </span>
    );
  }

  return null;
};

interface CartaoAusenciaProps {
  titulo: string;
  mensagem: string;
}

const CartaoAusencia: React.FC<CartaoAusenciaProps> = ({ titulo, mensagem }) => {
  return (
    <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px] flex items-start gap-4">
      <Info className="w-6 h-6 shrink-0 text-[#084F4F] mt-0.5" aria-hidden="true" />
      <div>
        <h3 className="text-lg font-semibold text-[#1F2933] mb-1">{titulo}</h3>
        <p className="text-base text-[#1F2933] leading-relaxed">{mensagem}</p>
      </div>
    </div>
  );
};

interface ItemConteudoProps {
  item: ItemPublicado;
  referencias: ReferenciaPublica[];
}

const ItemConteudo: React.FC<ItemConteudoProps> = ({ item, referencias }) => {
  // Resolução desduplicada de referências oficiais por item
  const refsResolvidas: ReferenciaPublica[] = [];
  const idsVistos = new Set<string>();

  for (const id of item.referenciaIds || []) {
    if (!idsVistos.has(id)) {
      idsVistos.add(id);
      const ref = referencias.find((r) => r.referenciaId === id);
      if (ref) {
        refsResolvidas.push(ref);
      }
    }
  }

  const textoFonte =
    refsResolvidas.length > 0
      ? `Fonte: ${refsResolvidas.map((r) => r.nome).join(', ')}`
      : 'Fonte: consulte as fontes oficiais do serviço abaixo';

  const urlValida = sanitizarUrlOficial(item.urlOficial);
  const nomeFonteLink = refsResolvidas[0]?.nome || 'do serviço';

  return (
    <div className="space-y-2">
      {item.natureza && (
        <div className="pt-1">
          <BadgeNatureza natureza={item.natureza} />
        </div>
      )}

      <p className="text-lg leading-relaxed text-[#1F2933]">{item.texto}</p>

      {item.requerConfirmacaoOficial && (
        <div className="p-4 my-2 rounded-[6px] bg-[#E6F3F1] border-l-4 border-[#0B6B6B] flex items-start gap-3">
          <Info className="w-5 h-5 shrink-0 text-[#084F4F] mt-0.5" aria-hidden="true" />
          <p className="text-base text-[#1F2933] leading-relaxed">
            <strong className="font-semibold text-[#084F4F]">Confirme antes de seguir:</strong> esta orientação depende de confirmação direta no canal oficial do órgão (ex.: disponibilidade, horário ou agendamento).
          </p>
        </div>
      )}

      <div className="space-y-1">
        <p className="text-base text-[#46534F]">{textoFonte}</p>

        {urlValida && (
          <a
            href={urlValida}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 font-semibold text-base min-h-[48px] py-2 text-[#084F4F] hover:text-[#0B6B6B] underline underline-offset-4 focus:outline-none focus:ring-3 focus:ring-[#084F4F] rounded-[4px]"
          >
            <span>Consultar fonte: {nomeFonteLink}</span>
            <span className="sr-only"> (abre outro site em nova aba)</span>
            <ExternalLink className="w-4 h-4 shrink-0" aria-hidden="true" />
          </a>
        )}
      </div>
    </div>
  );
};

export const BlocosConteudo: React.FC<BlocosConteudoProps> = ({ blocos, referencias = [] }) => {
  const ordenarItens = (itens: ItemPublicado[]) => [...itens].sort((a, b) => a.ordem - b.ordem);

  const blocoDocumentos = blocos.find((b) => b.tipo === 'DOCUMENTOS_REQUISITOS');
  const temItensDocumentos =
    blocoDocumentos &&
    blocoDocumentos.situacao !== 'SEM_DADOS_CONFIRMADOS' &&
    blocoDocumentos.itens.length > 0;

  const blocoEtapas = blocos.find((b) => b.tipo === 'ETAPAS');
  const temItensEtapas =
    blocoEtapas &&
    blocoEtapas.situacao !== 'SEM_DADOS_CONFIRMADOS' &&
    blocoEtapas.itens.length > 0;

  const blocoAtendimento = blocos.find((b) => b.tipo === 'ATENDIMENTO');
  const temItensAtendimento =
    blocoAtendimento &&
    blocoAtendimento.situacao !== 'SEM_DADOS_CONFIRMADOS' &&
    blocoAtendimento.itens.length > 0;

  return (
    <div className="space-y-8">
      {/* Seção "O que levar?" - sempre presente */}
      <section className="py-6 border-t border-[#D7DEDC]">
        <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">O que levar?</h2>
        {temItensDocumentos ? (
          <ul className="list-disc pl-6 space-y-4 text-[#1F2933]">
            {ordenarItens(blocoDocumentos.itens).map((item) => (
              <li key={item.itemId}>
                <ItemConteudo item={item} referencias={referencias} />
              </li>
            ))}
          </ul>
        ) : (
          <CartaoAusencia
            titulo="Documentos e requisitos não confirmados pela fonte"
            mensagem="A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento. Confirme no canal oficial do órgão antes de se deslocar."
          />
        )}
      </section>

      {/* Seção "Como buscar atendimento?" - sempre presente */}
      <section className="py-6 border-t border-[#D7DEDC]">
        <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Como buscar atendimento?</h2>
        {temItensEtapas ? (
          <ol className="list-decimal pl-6 space-y-4 text-[#1F2933]">
            {ordenarItens(blocoEtapas.itens).map((item) => (
              <li key={item.itemId}>
                <ItemConteudo item={item} referencias={referencias} />
              </li>
            ))}
          </ol>
        ) : (
          <CartaoAusencia
            titulo="Passo a passo não detalhado pela fonte"
            mensagem="A fonte oficial não detalhou etapas passo a passo para este serviço. Consulte os canais oficiais abaixo para receber orientação antes de ir."
          />
        )}
      </section>

      {/* Seção "Onde buscar atendimento?" - sempre presente (Onda 3 / RN-05) */}
      <section className="py-6 border-t border-[#D7DEDC]">
        <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Onde buscar atendimento?</h2>
        {temItensAtendimento ? (
          <div className="space-y-6">
            {ordenarItens(blocoAtendimento.itens).map((item) => (
              <CardCanalAtendimento key={item.itemId} item={item} referencias={referencias} />
            ))}
          </div>
        ) : (
          <CartaoAusencia
            titulo="Canais de atendimento não detalhados pela fonte"
            mensagem="A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço. Recomendamos consultar as fontes oficiais abaixo ou os canais centrais do órgão antes de se deslocar."
          />
        )}
      </section>
    </div>
  );
};

export default BlocosConteudo;
