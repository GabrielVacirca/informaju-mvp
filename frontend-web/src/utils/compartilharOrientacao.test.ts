import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import {
  construirUrlPublicaServico,
  formatarTextoCompartilhamento,
  compartilharOrientacao,
} from './compartilharOrientacao';
import type { DetalheServico } from '../types/service';

const mockDetalheBase: DetalheServico = {
  servicoId: 'srv-cras-aracaju-01',
  versaoPublicadaId: 'ver-pub-2026-001',
  nome: 'Atendimento Social no CRAS',
  explicacao:
    'O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais do município. Nele, a família pode se inscrever ou atualizar o Cadastro Único (CadÚnico), solicitar auxílios e receber acompanhamento com assistentes sociais.',
  orgao: {
    orgaoId: 'org-semfas-aju',
    nome: 'Secretaria Municipal da Assistência Social (SEMFAS)',
    esfera: 'MUNICIPAL',
  },
  aplicabilidade: {
    municipio: 'Aracaju',
    uf: 'SE',
    descricao: 'Disponível para residentes de Aracaju/SE em situação de vulnerabilidade.',
  },
  limitesOrientacao: 'As informações contidas neste guia são informativas.',
  publicadaEm: '2026-10-14T10:00:00Z',
  referencias: [
    {
      referenciaId: 'ref-semfas-01',
      fonteId: 'fonte-semfas',
      nome: 'Portal da Assistência Social de Aracaju',
      orgaoNome: 'Prefeitura Municipal de Aracaju',
      url: 'https://www.aracaju.se.gov.br/assistenciasocial',
      trechoOuSecao: null,
      dataNaFonte: null,
      camposSustentados: ['nome', 'explicacao'],
      verificacao: {
        estado: 'ULTIMA_TENTATIVA_SUCESSO',
        tentativaRegistradaEm: '2026-10-14T08:00:00Z',
        ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
        aviso: null,
      },
    },
  ],
  blocos: [],
};

describe('compartilharOrientacao', () => {
  describe('construirUrlPublicaServico', () => {
    it('deve construir URL publica com customOrigin sem barras extras', () => {
      const url = construirUrlPublicaServico('srv-cras-aracaju-01', 'https://informaju.aracaju.se.gov.br/');
      expect(url).toBe('https://informaju.aracaju.se.gov.br/servicos/srv-cras-aracaju-01');
    });

    it('deve codificar caracteres especiais no servicoId', () => {
      const url = construirUrlPublicaServico('srv cras/01', 'https://informaju.gov.br');
      expect(url).toBe('https://informaju.gov.br/servicos/srv%20cras%2F01');
    });
  });

  describe('formatarTextoCompartilhamento', () => {
    const urlServico = 'https://informaju.aracaju.se.gov.br/servicos/srv-cras-aracaju-01';

    it('deve formatar texto canônico completo com serviço, órgão, resumo, fonte oficial e URL do InformAju', () => {
      const texto = formatarTextoCompartilhamento(mockDetalheBase, urlServico, true);

      expect(texto).toContain('InformAju — Orientação sobre serviço público');
      expect(texto).toContain('Serviço: Atendimento Social no CRAS');
      expect(texto).toContain('Órgão: Secretaria Municipal da Assistência Social (SEMFAS)');
      expect(texto).toContain('Resumo: O Centro de Referência de Assistência Social (CRAS)');
      expect(texto).toContain('Fonte oficial: Portal da Assistência Social de Aracaju');
      expect(texto).toContain('Link oficial: https://www.aracaju.se.gov.br/assistenciasocial');
      expect(texto).toContain('Ver mais detalhes no InformAju:\nhttps://informaju.aracaju.se.gov.br/servicos/srv-cras-aracaju-01');
      expect(texto).toContain('Nota: Orientação informativa baseada em fonte oficial. Confirme horários e condições no canal oficial antes de comparecer.');
    });

    it('deve omitir a URL do InformAju quando incluirUrlNoTexto for falso (uso em navigator.share)', () => {
      const texto = formatarTextoCompartilhamento(mockDetalheBase, urlServico, false);

      expect(texto).not.toContain('Ver mais detalhes no InformAju:');
      expect(texto).not.toContain(urlServico);
      expect(texto).toContain('Serviço: Atendimento Social no CRAS');
    });

    it('deve truncar resumo em fronteira de palavra próximo a 220 caracteres com reticências', () => {
      const detalheLongo: DetalheServico = {
        ...mockDetalheBase,
        explicacao:
          'Primeira frase relativamente longa sobre atendimento assistencial e comunitário prestado na rede socioassistencial básica de Aracaju com múltiplos bairros atendidos e critérios específicos de renda familiar para concessão de benefícios eventuais e suporte contínuo para quem realmente precisa.',
      };

      const texto = formatarTextoCompartilhamento(detalheLongo, urlServico, true);
      const linhaResumo = texto.split('\n').find((l) => l.startsWith('Resumo: '));

      expect(linhaResumo).toBeDefined();
      expect(linhaResumo?.length).toBeLessThanOrEqual(235); // "Resumo: " (8) + ~220 + …
      expect(linhaResumo).toMatch(/…$/);
      // Não deve cortar palavras no meio
      expect(linhaResumo).not.toMatch(/\w…$/);
    });

    it('deve incluir aviso ADR-017 citando o nome da fonte quando houver falha de verificação', () => {
      const detalheComFalha: DetalheServico = {
        ...mockDetalheBase,
        referencias: [
          {
            ...mockDetalheBase.referencias[0],
            verificacao: {
              estado: 'ULTIMA_TENTATIVA_FALHOU',
              tentativaRegistradaEm: '2026-10-15T08:00:00Z',
              ultimaVerificacaoBemSucedidaEm: '2026-10-10T08:00:00Z',
              aviso: { codigo: 'FONTE_INDISPONIVEL', fonteId: 'fonte-semfas', mensagem: 'Fonte instável' },
            },
          },
        ],
      };

      const texto = formatarTextoCompartilhamento(detalheComFalha, urlServico, true);
      expect(texto).toContain(
        'Atenção: não foi possível confirmar atualizações recentes em Portal da Assistência Social de Aracaju; orientação publicada em 14/10/2026.'
      );
    });

    it('deve orientar busca textual quando referência não tiver URL oficial válida (sem inventar URL)', () => {
      const detalheSemUrl: DetalheServico = {
        ...mockDetalheBase,
        referencias: [
          {
            ...mockDetalheBase.referencias[0],
            url: 'javascript:alert(1)', // url insegura que deve ser sanitizada
          },
        ],
      };

      const texto = formatarTextoCompartilhamento(detalheSemUrl, urlServico, true);
      expect(texto).toContain('Fonte oficial: Portal da Assistência Social de Aracaju');
      expect(texto).toContain('Consulte pelo nome da fonte junto ao órgão responsável.');
      expect(texto).not.toContain('Link oficial:');
      expect(texto).not.toContain('javascript');
    });

    it('nunca deve conter termos de busca, dados pessoais ou IDs internos (RN-10)', () => {
      const texto = formatarTextoCompartilhamento(mockDetalheBase, urlServico, true);
      expect(texto).not.toContain('termo');
      expect(texto).not.toContain('busca');
      expect(texto).not.toContain('cpf');
      expect(texto).not.toContain('usuario');
      expect(texto).not.toContain('req-');
    });
  });

  describe('compartilharOrientacao', () => {
    const urlServico = 'https://informaju.aracaju.se.gov.br/servicos/srv-cras-aracaju-01';

    beforeEach(() => {
      vi.restoreAllMocks();
    });

    afterEach(() => {
      vi.restoreAllMocks();
    });

    it('deve retornar COMPARTILHADO quando navigator.share for executado com sucesso', async () => {
      const mockShare = vi.fn().mockResolvedValue(undefined);
      Object.defineProperty(navigator, 'share', {
        value: mockShare,
        configurable: true,
        writable: true,
      });

      const resultado = await compartilharOrientacao(mockDetalheBase, urlServico);

      expect(resultado).toEqual({ status: 'COMPARTILHADO' });
      expect(mockShare).toHaveBeenCalledTimes(1);
      expect(mockShare).toHaveBeenCalledWith(
        expect.objectContaining({
          title: 'Atendimento Social no CRAS',
          url: urlServico,
        })
      );
    });

    it('deve retornar CANCELADO silenciosamente quando o usuário cancelar (AbortError)', async () => {
      const abortError = new Error('Operação cancelada pelo usuário');
      abortError.name = 'AbortError';
      const mockShare = vi.fn().mockRejectedValue(abortError);
      const mockWriteText = vi.fn().mockResolvedValue(undefined);

      Object.defineProperty(navigator, 'share', {
        value: mockShare,
        configurable: true,
        writable: true,
      });
      Object.defineProperty(navigator, 'clipboard', {
        value: { writeText: mockWriteText },
        configurable: true,
        writable: true,
      });

      const resultado = await compartilharOrientacao(mockDetalheBase, urlServico);

      expect(resultado).toEqual({ status: 'CANCELADO' });
      expect(mockWriteText).not.toHaveBeenCalled();
    });

    it('deve acionar fallback do Clipboard e retornar COPIADO quando navigator.share falhar com outro erro', async () => {
      const mockShare = vi.fn().mockRejectedValue(new Error('Share falhou'));
      const mockWriteText = vi.fn().mockResolvedValue(undefined);

      Object.defineProperty(navigator, 'share', {
        value: mockShare,
        configurable: true,
        writable: true,
      });
      Object.defineProperty(navigator, 'clipboard', {
        value: { writeText: mockWriteText },
        configurable: true,
        writable: true,
      });

      const resultado = await compartilharOrientacao(mockDetalheBase, urlServico);

      expect(resultado).toEqual({ status: 'COPIADO' });
      expect(mockWriteText).toHaveBeenCalledTimes(1);
      expect(mockWriteText).toHaveBeenCalledWith(
        expect.stringContaining('Ver mais detalhes no InformAju:')
      );
    });

    it('deve acionar fallback do Clipboard e retornar COPIADO quando navigator.share for indefinido', async () => {
      Object.defineProperty(navigator, 'share', {
        value: undefined,
        configurable: true,
        writable: true,
      });
      const mockWriteText = vi.fn().mockResolvedValue(undefined);
      Object.defineProperty(navigator, 'clipboard', {
        value: { writeText: mockWriteText },
        configurable: true,
        writable: true,
      });

      const resultado = await compartilharOrientacao(mockDetalheBase, urlServico);

      expect(resultado).toEqual({ status: 'COPIADO' });
      expect(mockWriteText).toHaveBeenCalledTimes(1);
    });

    it('deve retornar INDISPONIVEL quando navigator.share e navigator.clipboard falharem', async () => {
      Object.defineProperty(navigator, 'share', {
        value: undefined,
        configurable: true,
        writable: true,
      });
      const mockWriteText = vi.fn().mockRejectedValue(new Error('Clipboard sem permissão'));
      Object.defineProperty(navigator, 'clipboard', {
        value: { writeText: mockWriteText },
        configurable: true,
        writable: true,
      });

      const resultado = await compartilharOrientacao(mockDetalheBase, urlServico);

      expect(resultado).toEqual({ status: 'INDISPONIVEL' });
    });
  });
});
