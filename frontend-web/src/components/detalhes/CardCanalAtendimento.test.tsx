import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { CardCanalAtendimento } from './CardCanalAtendimento';
import type { ItemPublicado, ReferenciaPublica } from '../../types/service';

describe('CardCanalAtendimento', () => {
  const referenciasExemplo: ReferenciaPublica[] = [
    {
      referenciaId: 'ref-semfas-01',
      fonteId: 'fonte-semfas-portal',
      nome: 'Portal SEMFAS Aracaju',
      orgaoNome: 'Prefeitura Municipal de Aracaju',
      url: 'https://aracaju.se.gov.br/assistenciasocial',
      trechoOuSecao: 'Canais CRAS',
      dataNaFonte: '2026-10-01',
      camposSustentados: ['blocos'],
      verificacao: {
        estado: 'ULTIMA_TENTATIVA_SUCESSO',
        tentativaRegistradaEm: '2026-10-14T08:00:00Z',
        ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
        aviso: null,
      },
    },
  ];

  it('deve renderizar canal presencial com badge, endereço, horário e ordem de chegada', () => {
    const item: ItemPublicado = {
      itemId: 'at-pres-1',
      ordem: 1,
      texto: 'Centro de Referência de Assistência Social - CRAS',
      referenciaIds: ['ref-semfas-01'],
      urlOficial: null,
      canalTipo: 'PRESENCIAL',
      horario: 'Segunda a sexta-feira, das 07h às 16h',
      exigeAgendamento: false,
      contato: 'Rua São Cristóvão, 123 - Centro, Aracaju/SE',
    };

    render(<CardCanalAtendimento item={item} referencias={referenciasExemplo} />);

    expect(screen.getByText('Atendimento Presencial')).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 3, name: 'Centro de Referência de Assistência Social - CRAS' })).toBeInTheDocument();
    expect(screen.getByText('Rua São Cristóvão, 123 - Centro, Aracaju/SE')).toBeInTheDocument();
    expect(screen.getByText(/Segunda a sexta-feira, das 07h às 16h/i)).toBeInTheDocument();
    expect(screen.getByText('Ordem de chegada (sem agendamento)')).toBeInTheDocument();
    expect(screen.getByText(/Fonte: Portal SEMFAS Aracaju/i)).toBeInTheDocument();
  });

  it('deve renderizar canal telefônico com número formatado e botão de discagem acessível >= 48px', () => {
    const item: ItemPublicado = {
      itemId: 'at-tel-1',
      ordem: 2,
      texto: 'Central Telefônica SEMFAS',
      referenciaIds: ['ref-semfas-01'],
      urlOficial: null,
      canalTipo: 'TELEFONICO',
      horario: 'Segunda a sexta-feira, das 08h às 17h',
      exigeAgendamento: false,
      contato: '7931791450',
    };

    render(<CardCanalAtendimento item={item} referencias={referenciasExemplo} />);

    expect(screen.getByText('Atendimento por Telefone')).toBeInTheDocument();
    expect(screen.getByText('(79) 3179-1450')).toBeInTheDocument();

    const linkChamada = screen.getByRole('link', { name: /Ligar para o atendimento: \(79\) 3179-1450/i });
    expect(linkChamada).toBeInTheDocument();
    expect(linkChamada).toHaveAttribute('href', 'tel:+557931791450');
    expect(linkChamada.className).toContain('min-h-[48px]');
  });

  it('deve degradar para texto puro sem link <a> quando telefone for inválido', () => {
    const item: ItemPublicado = {
      itemId: 'at-tel-invalido',
      ordem: 1,
      texto: 'Telefone Não Formatável',
      referenciaIds: [],
      urlOficial: null,
      canalTipo: 'TELEFONICO',
      horario: null,
      exigeAgendamento: null,
      contato: 'Ramal 123 interno',
    };

    render(<CardCanalAtendimento item={item} referencias={[]} />);

    expect(screen.getByText('Ramal 123 interno')).toBeInTheDocument();
    expect(screen.queryByRole('link', { name: /Ligar para/i })).not.toBeInTheDocument();
  });

  it('deve renderizar canal digital com link seguro, aviso sr-only e badge de agendamento prévio', () => {
    const item: ItemPublicado = {
      itemId: 'at-dig-1',
      ordem: 3,
      texto: 'Portal de Serviços da Assistência Social',
      referenciaIds: ['ref-semfas-01'],
      urlOficial: 'https://aracaju.se.gov.br/assistenciasocial',
      canalTipo: 'DIGITAL',
      horario: 'Disponível 24 horas pela internet',
      exigeAgendamento: true,
      contato: 'Agendamento e orientações online no portal oficial.',
    };

    render(<CardCanalAtendimento item={item} referencias={referenciasExemplo} />);

    expect(screen.getByText('Atendimento pela Internet')).toBeInTheDocument();
    expect(screen.getByText('Agendamento e orientações online no portal oficial.')).toBeInTheDocument();
    expect(screen.getByText('Exige agendamento prévio')).toBeInTheDocument();

    const linkDigital = screen.getByRole('link', { name: /Consultar portal oficial/i });
    expect(linkDigital).toBeInTheDocument();
    expect(linkDigital).toHaveAttribute('href', 'https://aracaju.se.gov.br/assistenciasocial');
    expect(linkDigital).toHaveAttribute('target', '_blank');
    expect(linkDigital).toHaveAttribute('rel', 'noopener noreferrer');
    expect(linkDigital.textContent).toContain('(abre outro site em nova aba)');
  });

  it('deve omitir badge de agendamento quando exigeAgendamento for null ou undefined', () => {
    const item: ItemPublicado = {
      itemId: 'at-sem-agendamento',
      ordem: 1,
      texto: 'Posto de Informações',
      referenciaIds: [],
      urlOficial: null,
      canalTipo: 'PRESENCIAL',
      horario: null,
      exigeAgendamento: null,
      contato: 'Praça General Valadão',
    };

    render(<CardCanalAtendimento item={item} referencias={[]} />);

    expect(screen.queryByText(/Ordem de chegada/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Exige agendamento prévio/i)).not.toBeInTheDocument();
  });

  it('deve exibir caixa calma de confirmação quando requerConfirmacaoOficial for true', () => {
    const item: ItemPublicado = {
      itemId: 'at-confirmacao',
      ordem: 1,
      texto: 'Atendimento Volante',
      referenciaIds: [],
      urlOficial: null,
      canalTipo: 'PRESENCIAL',
      horario: null,
      exigeAgendamento: null,
      contato: 'Localização itinerante nos bairros',
      requerConfirmacaoOficial: true,
    };

    render(<CardCanalAtendimento item={item} referencias={[]} />);

    expect(screen.getByText(/Confirme antes de seguir:/i)).toBeInTheDocument();
    expect(screen.getByText(/esta orientação depende de confirmação direta no canal oficial do órgão/i)).toBeInTheDocument();
  });
});
