import React from 'react';
import { MapPin, Phone, Globe, Clock, Calendar, CheckCircle2, Info, ExternalLink } from 'lucide-react';
import type { ItemPublicado, ReferenciaPublica, CanalTipo } from '../../types/service';
import { sanitizarUrlOficial } from '../../utils/urlOficial';
import { formatarTelefone, gerarUriTel, ehTelefoneValido } from '../../utils/telefone';

export interface CardCanalAtendimentoProps {
  item: ItemPublicado;
  referencias?: ReferenciaPublica[];
}

interface BadgeModalidadeProps {
  canalTipo?: CanalTipo | null;
}

const BadgeModalidade: React.FC<BadgeModalidadeProps> = ({ canalTipo }) => {
  if (canalTipo === 'PRESENCIAL') {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#E6F3F1] text-[#084F4F] border border-[#0B6B6B]">
        <MapPin className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Atendimento Presencial</span>
      </span>
    );
  }

  if (canalTipo === 'TELEFONICO') {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#E6F3F1] text-[#084F4F] border border-[#0B6B6B]">
        <Phone className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Atendimento por Telefone</span>
      </span>
    );
  }

  if (canalTipo === 'DIGITAL') {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#E6F3F1] text-[#084F4F] border border-[#0B6B6B]">
        <Globe className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Atendimento pela Internet</span>
      </span>
    );
  }

  return (
    <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#F0F3F2] text-[#1F2933] border border-[#7B8985]">
      <Info className="w-4 h-4 shrink-0" aria-hidden="true" />
      <span>Canal de Atendimento</span>
    </span>
  );
};

interface BadgeAgendamentoProps {
  exigeAgendamento?: boolean | null;
}

const BadgeAgendamento: React.FC<BadgeAgendamentoProps> = ({ exigeAgendamento }) => {
  if (exigeAgendamento === false) {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#E6F3F1] text-[#084F4F] border border-[#0B6B6B]">
        <CheckCircle2 className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Ordem de chegada (sem agendamento)</span>
      </span>
    );
  }

  if (exigeAgendamento === true) {
    return (
      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-[4px] text-sm font-semibold bg-[#FFF0EB] text-[#9A2F19] border border-[#C4492E]">
        <Calendar className="w-4 h-4 shrink-0" aria-hidden="true" />
        <span>Exige agendamento prévio</span>
      </span>
    );
  }

  return null;
};

export const CardCanalAtendimento: React.FC<CardCanalAtendimentoProps> = ({
  item,
  referencias = [],
}) => {
  // Resolução de referências oficiais por canal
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

  const isTelefone = item.canalTipo === 'TELEFONICO';
  const isTelefoneValido = isTelefone && ehTelefoneValido(item.contato);
  const uriTel = isTelefoneValido ? gerarUriTel(item.contato) : null;
  const telefoneFormatado = isTelefoneValido ? formatarTelefone(item.contato) : item.contato;

  const urlValida = sanitizarUrlOficial(item.urlOficial);

  return (
    <article className="p-6 bg-white border border-[#D7DEDC] rounded-[8px] space-y-4 shadow-sm">
      {/* Cabeçalho do Card com Badges */}
      <div className="flex flex-wrap items-center gap-2">
        <BadgeModalidade canalTipo={item.canalTipo} />
        <BadgeAgendamento exigeAgendamento={item.exigeAgendamento} />
      </div>

      {/* Título do canal */}
      <h3 className="text-xl font-bold text-[#1F2933] leading-snug">{item.texto}</h3>

      {/* Informações de contato / endereço / telefone */}
      {item.contato && (
        <div>
          {isTelefoneValido ? (
            <p className="text-2xl font-bold text-[#084F4F] tracking-wide">{telefoneFormatado}</p>
          ) : (
            <p className="text-lg text-[#1F2933] leading-relaxed">{item.contato}</p>
          )}
        </div>
      )}

      {/* Horário de funcionamento */}
      {item.horario && (
        <div className="flex items-center gap-2 text-base text-[#46534F]">
          <Clock className="w-5 h-5 shrink-0 text-[#46534F]" aria-hidden="true" />
          <span>Horário: {item.horario}</span>
        </div>
      )}

      {/* Alerta de confirmação prévia */}
      {item.requerConfirmacaoOficial && (
        <div className="p-4 rounded-[6px] bg-[#E6F3F1] border-l-4 border-[#0B6B6B] flex items-start gap-3">
          <Info className="w-5 h-5 shrink-0 text-[#084F4F] mt-0.5" aria-hidden="true" />
          <p className="text-base text-[#1F2933] leading-relaxed">
            <strong className="font-semibold text-[#084F4F]">Confirme antes de seguir:</strong> esta orientação depende de confirmação direta no canal oficial do órgão (ex.: disponibilidade, horário ou agendamento).
          </p>
        </div>
      )}

      {/* Botões de Ação Direta */}
      {uriTel && (
        <div className="pt-2">
          <a
            href={uriTel}
            className="inline-flex items-center justify-center gap-2 font-semibold text-lg min-h-[48px] px-6 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
            aria-label={`Ligar para o atendimento: ${telefoneFormatado}`}
          >
            <Phone className="w-5 h-5 shrink-0" aria-hidden="true" />
            <span>Ligar para o atendimento</span>
          </a>
        </div>
      )}

      {urlValida && (
        <div className="pt-2">
          <a
            href={urlValida}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center justify-center gap-2 font-semibold text-lg min-h-[48px] px-6 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
            aria-label="Consultar portal oficial (abre outro site em nova aba)"
          >
            <span>Consultar portal oficial</span>
            <span className="sr-only"> (abre outro site em nova aba)</span>
            <ExternalLink className="w-5 h-5 shrink-0" aria-hidden="true" />
          </a>
        </div>
      )}

      {/* Fonte do item */}
      <div className="pt-1">
        <p className="text-base text-[#46534F]">{textoFonte}</p>
      </div>
    </article>
  );
};

export default CardCanalAtendimento;
