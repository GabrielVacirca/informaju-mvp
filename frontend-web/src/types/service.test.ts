import { describe, it, expect } from 'vitest';
import type { DetalheServico, ApiRespostaDetalhe, TipoBlocoPublicado } from './service';

describe('Tipos de Detalhe de Serviço (ADR-021)', () => {
  it('deve validar estrutura correta de DetalheServico com blocos e referências', () => {
    const detalhe: DetalheServico = {
      servicoId: 'srv-cras-aracaju-01',
      versaoPublicadaId: 'ver-pub-2026-001',
      nome: 'Atendimento Social no CRAS',
      explicacao: 'O Centro de Referência de Assistência Social (CRAS) apoia famílias.',
      orgao: {
        orgaoId: 'org-semfas-aju',
        nome: 'Secretaria Municipal da Assistência Social',
        esfera: 'MUNICIPAL',
      },
      aplicabilidade: {
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Disponível para residentes de Aracaju/SE.',
      },
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Estas informações ajudam a orientar.',
      referencias: [
        {
          referenciaId: 'ref-01',
          fonteId: 'fonte-01',
          nome: 'Portal SEMFAS',
          orgaoNome: 'Prefeitura de Aracaju',
          url: 'https://aracaju.se.gov.br',
          trechoOuSecao: 'CRAS',
          dataNaFonte: '2026-10-01',
          camposSustentados: ['nome', 'explicacao'],
          verificacao: {
            estado: 'ULTIMA_TENTATIVA_SUCESSO',
            tentativaRegistradaEm: '2026-10-14T08:00:00Z',
            ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
            aviso: null,
          },
        },
      ],
      blocos: [
        {
          tipo: 'DOCUMENTOS_REQUISITOS',
          itens: [
            {
              itemId: 'item-01',
              ordem: 1,
              texto: 'RG e CPF',
              referenciaIds: ['ref-01'],
              urlOficial: null,
            },
          ],
        },
      ],
    };

    const resposta: ApiRespostaDetalhe = {
      data: detalhe,
      meta: {
        requestId: 'req-01',
      },
    };

    const tipo: TipoBlocoPublicado = 'DOCUMENTOS_REQUISITOS';

    expect(detalhe.servicoId).toBe('srv-cras-aracaju-01');
    expect(detalhe.blocos[0].tipo).toBe(tipo);
    expect(resposta.meta.requestId).toBe('req-01');
  });
});
