import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { BlocosConteudo } from './BlocosConteudo';
import type { BlocoPublicado, ReferenciaPublica } from '../../types/service';

describe('BlocosConteudo', () => {
  const referenciasExemplo: ReferenciaPublica[] = [
    {
      referenciaId: 'ref-semfas-01',
      fonteId: 'fonte-semfas',
      nome: 'Portal SEMFAS Aracaju',
      orgaoNome: 'Prefeitura Municipal de Aracaju',
      url: 'https://aracaju.se.gov.br/assistenciasocial',
      trechoOuSecao: 'Documentação CRAS',
      dataNaFonte: '2026-10-01',
      camposSustentados: ['blocos'],
      verificacao: {
        estado: 'ULTIMA_TENTATIVA_SUCESSO',
        tentativaRegistradaEm: '2026-10-14T08:00:00Z',
        ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
        aviso: null,
      },
    },
    {
      referenciaId: 'ref-govbr-01',
      fonteId: 'fonte-govbr',
      nome: 'Portal GOV.BR',
      orgaoNome: 'Ministério do Desenvolvimento e Assistência Social',
      url: 'https://www.gov.br/cras',
      trechoOuSecao: 'Orientações Gerais',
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

  it('deve renderizar Documentos, Etapas e Atendimento com itens válidos', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'DOCUMENTOS_REQUISITOS',
        itens: [
          { itemId: 'doc-1', ordem: 1, texto: 'Documento de identidade (RG)', referenciaIds: ['ref-semfas-01'], urlOficial: null, natureza: 'OBRIGATORIO' },
          { itemId: 'doc-2', ordem: 2, texto: 'Comprovante de residência em Aracaju', referenciaIds: ['ref-semfas-01'], urlOficial: null, natureza: 'RECOMENDACAO' },
        ],
      },
      {
        tipo: 'ETAPAS',
        itens: [
          { itemId: 'et-1', ordem: 1, texto: 'Compareça à unidade do CRAS', referenciaIds: ['ref-semfas-01'], urlOficial: null },
        ],
      },
      {
        tipo: 'ATENDIMENTO',
        itens: [
          { itemId: 'at-1', ordem: 1, texto: 'Atendimento presencial de segunda a sexta, das 8h às 16h.', referenciaIds: ['ref-semfas-01'], urlOficial: null },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={referenciasExemplo} />);

    expect(screen.getByRole('heading', { level: 2, name: 'O que levar?' })).toBeInTheDocument();
    expect(screen.getByText('Documento de identidade (RG)')).toBeInTheDocument();

    expect(screen.getByRole('heading', { level: 2, name: 'Como buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText('Compareça à unidade do CRAS')).toBeInTheDocument();

    expect(screen.getByRole('heading', { level: 2, name: 'Onde buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText(/Atendimento presencial de segunda a sexta/i)).toBeInTheDocument();
  });

  it('deve renderizar badges de natureza para Obrigatório, Recomendação e Observação, e omitir quando null', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'DOCUMENTOS_REQUISITOS',
        itens: [
          { itemId: 'doc-1', ordem: 1, texto: 'RG de todos', referenciaIds: [], urlOficial: null, natureza: 'OBRIGATORIO' },
          { itemId: 'doc-2', ordem: 2, texto: 'Cartão de vacina', referenciaIds: [], urlOficial: null, natureza: 'RECOMENDACAO' },
          { itemId: 'doc-3', ordem: 3, texto: 'Caderno de anotações', referenciaIds: [], urlOficial: null, natureza: 'OBSERVACAO' },
          { itemId: 'doc-4', ordem: 4, texto: 'Item sem categoria', referenciaIds: [], urlOficial: null, natureza: null },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={[]} />);

    expect(screen.getByText('Obrigatório')).toBeInTheDocument();
    expect(screen.getByText('Recomendação')).toBeInTheDocument();
    expect(screen.getByText('Observação')).toBeInTheDocument();

    expect(screen.getByText('Item sem categoria')).toBeInTheDocument();
  });

  it('deve vincular fontes oficiais por item e desduplicar referenciaIds', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'DOCUMENTOS_REQUISITOS',
        itens: [
          {
            itemId: 'doc-1',
            ordem: 1,
            texto: 'Certidão de nascimento',
            referenciaIds: ['ref-semfas-01', 'ref-semfas-01', 'ref-govbr-01'],
            urlOficial: null,
          },
          {
            itemId: 'doc-2',
            ordem: 2,
            texto: 'Comprovante sem referência conhecida',
            referenciaIds: ['ref-inexistente'],
            urlOficial: null,
          },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={referenciasExemplo} />);

    expect(screen.getByText('Fonte: Portal SEMFAS Aracaju, Portal GOV.BR')).toBeInTheDocument();
    expect(screen.getByText('Fonte: consulte as fontes oficiais do serviço abaixo')).toBeInTheDocument();
  });

  it('deve renderizar link acessível da fonte do item apenas quando urlOficial for válida', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'ETAPAS',
        itens: [
          {
            itemId: 'et-1',
            ordem: 1,
            texto: 'Agende atendimento online',
            referenciaIds: ['ref-semfas-01'],
            urlOficial: 'https://aracaju.se.gov.br/assistenciasocial',
          },
          {
            itemId: 'et-2',
            ordem: 2,
            texto: 'Etapa com URL perigosa',
            referenciaIds: ['ref-semfas-01'],
            urlOficial: 'javascript:alert(1)',
          },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={referenciasExemplo} />);

    const linkValido = screen.getByRole('link', { name: /Consultar fonte: Portal SEMFAS Aracaju/i });
    expect(linkValido).toBeInTheDocument();
    expect(linkValido).toHaveAttribute('href', 'https://aracaju.se.gov.br/assistenciasocial');
    expect(linkValido).toHaveAttribute('target', '_blank');
    expect(linkValido).toHaveAttribute('rel', 'noopener noreferrer');

    expect(linkValido.textContent).toContain('(abre outro site em nova aba)');

    expect(screen.queryByRole('link', { name: /javascript/i })).not.toBeInTheDocument();
  });

  it('deve exibir caixa calma de confirmação quando requerConfirmacaoOficial for true', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'ETAPAS',
        itens: [
          {
            itemId: 'et-1',
            ordem: 1,
            texto: 'Verifique se há vagas disponíveis',
            referenciaIds: ['ref-semfas-01'],
            urlOficial: null,
            requerConfirmacaoOficial: true,
          },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={referenciasExemplo} />);

    expect(screen.getByText(/Confirme antes de seguir:/i)).toBeInTheDocument();
    expect(screen.getByText(/esta orientação depende de confirmação direta no canal oficial do órgão/i)).toBeInTheDocument();
  });

  it('deve exibir cartões neutros de ausência conhecida (RN-05) para Documentos, Etapas e Atendimento quando vazios', () => {
    render(<BlocosConteudo blocos={[]} referencias={[]} />);

    expect(screen.getByRole('heading', { level: 2, name: 'O que levar?' })).toBeInTheDocument();
    expect(screen.getByText('Documentos e requisitos não confirmados pela fonte')).toBeInTheDocument();
    expect(screen.getByText(/A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento./i)).toBeInTheDocument();

    expect(screen.getByRole('heading', { level: 2, name: 'Como buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText('Passo a passo não detalhado pela fonte')).toBeInTheDocument();
    expect(screen.getByText(/A fonte oficial não detalhou etapas passo a passo para este serviço./i)).toBeInTheDocument();

    // Na Onda 3 (RN-05), Onde buscar atendimento? é SEMPRE exibido com cartão neutro quando vazio
    expect(screen.getByRole('heading', { level: 2, name: 'Onde buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText('Canais de atendimento não detalhados pela fonte')).toBeInTheDocument();
    expect(screen.getByText(/A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço./i)).toBeInTheDocument();
  });

  it('deve renderizar múltiplos canais de atendimento estruturados com CardCanalAtendimento', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'ATENDIMENTO',
        itens: [
          {
            itemId: 'at-1',
            ordem: 2,
            texto: 'Central Telefônica',
            referenciaIds: ['ref-semfas-01'],
            urlOficial: null,
            canalTipo: 'TELEFONICO',
            horario: '08h às 17h',
            exigeAgendamento: false,
            contato: '7931791450',
          },
          {
            itemId: 'at-2',
            ordem: 1,
            texto: 'CRAS Central',
            referenciaIds: ['ref-semfas-01'],
            urlOficial: null,
            canalTipo: 'PRESENCIAL',
            horario: '07h às 16h',
            exigeAgendamento: false,
            contato: 'Rua Principal, 100',
          },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={referenciasExemplo} />);

    expect(screen.getByRole('heading', { level: 2, name: 'Onde buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 3, name: 'CRAS Central' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 3, name: 'Central Telefônica' })).toBeInTheDocument();
    expect(screen.getByText('Atendimento Presencial')).toBeInTheDocument();
    expect(screen.getByText('Atendimento por Telefone')).toBeInTheDocument();
  });

  it('deve exibir cartão neutro de ausência quando o bloco tiver situacao === "SEM_DADOS_CONFIRMADOS"', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'DOCUMENTOS_REQUISITOS',
        situacao: 'SEM_DADOS_CONFIRMADOS',
        itens: [],
      },
      {
        tipo: 'ATENDIMENTO',
        situacao: 'SEM_DADOS_CONFIRMADOS',
        itens: [],
      },
    ];

    render(<BlocosConteudo blocos={blocos} referencias={[]} />);

    expect(screen.getByRole('heading', { level: 2, name: 'O que levar?' })).toBeInTheDocument();
    expect(screen.getByText('Documentos e requisitos não confirmados pela fonte')).toBeInTheDocument();

    expect(screen.getByRole('heading', { level: 2, name: 'Onde buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText('Canais de atendimento não detalhados pela fonte')).toBeInTheDocument();
  });
});
