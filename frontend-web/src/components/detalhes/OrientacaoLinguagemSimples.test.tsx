import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { OrientacaoLinguagemSimples } from './OrientacaoLinguagemSimples';
import * as servicoService from '../../services/servicoService';
import type { OrientacaoLinguagemSimplesResponse } from '../../types/service';

vi.mock('../../services/servicoService', () => ({
  obterOrientacaoLinguagemSimples: vi.fn(),
}));

const mockOrientacao: OrientacaoLinguagemSimplesResponse = {
  servicoId: 'srv-farmacia-basica-01',
  servicoNome: 'Retirada de Medicamentos na Farmácia Básica',
  resumoSimples: 'Você pode pegar remédios de graça para pressão e diabetes na farmácia do posto de saúde do seu bairro.',
  paraQuemServe: 'Para moradores de Aracaju com receita médica válida do SUS.',
  passosPrincipais: [
    'Passe pela consulta médica e pegue a receita.',
    'Vá até a farmácia da sua UBS.',
    'Apresente os documentos e retire os remédios disponíveis.',
  ],
  documentosPrincipais: [
    'Documento com foto e CPF',
    'Cartão do SUS',
    'Receita médica válida',
  ],
  pontosDeAtencao: [
    'A entrega depende da disponibilidade do remédio no estoque da unidade.',
  ],
  fontesOficiais: [
    {
      referenciaId: 'ref-sms-farmacia',
      titulo: 'Prefeitura de Aracaju — Assistência Farmacêutica',
      orgaoNome: 'Secretaria Municipal da Saúde (SMS)',
      urlOficial: 'https://www.aracaju.se.gov.br/saude/',
    },
  ],
  avisoTransparencia: 'Esta explicação foi simplificada com apoio de inteligência artificial a partir das informações oficiais cadastradas.',
  origem: 'GEMINI_AI',
};

describe('OrientacaoLinguagemSimples (MVP-12 / CT-O5-08)', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve renderizar inicialmente apenas o botão acionador com altura mínima de 48px', () => {
    render(
      <OrientacaoLinguagemSimples
        servicoId="srv-farmacia-basica-01"
        servicoNome="Retirada de Medicamentos na Farmácia Básica"
      />
    );

    const botaoAcionador = screen.getByRole('button', {
      name: /explicar em linguagem mais simples/i,
    });
    expect(botaoAcionador).toBeInTheDocument();
    expect(botaoAcionador).toHaveAttribute('aria-expanded', 'false');
    expect(botaoAcionador.className).toContain('min-h-[48px]');

    // Painel ainda não visível
    expect(screen.queryByText(/orientação em linguagem simples/i)).not.toBeInTheDocument();
  });

  it('deve acionar carregamento acessível e renderizar todos os blocos estruturados em caso de sucesso', async () => {
    vi.mocked(servicoService.obterOrientacaoLinguagemSimples).mockResolvedValueOnce(mockOrientacao);
    const user = userEvent.setup();

    render(
      <OrientacaoLinguagemSimples
        servicoId="srv-farmacia-basica-01"
        servicoNome="Retirada de Medicamentos na Farmácia Básica"
      />
    );

    const botaoAcionador = screen.getByRole('button', {
      name: /explicar em linguagem mais simples/i,
    });
    await user.click(botaoAcionador);

    // Indicador aria-busy e status de carregamento
    await waitFor(() => {
      expect(screen.getByText(/orientação em linguagem simples/i)).toBeInTheDocument();
    });

    expect(screen.getByText(mockOrientacao.resumoSimples)).toBeInTheDocument();
    expect(screen.getByText(mockOrientacao.paraQuemServe)).toBeInTheDocument();

    // Passos principais numerados
    expect(screen.getByText(mockOrientacao.passosPrincipais[0])).toBeInTheDocument();
    expect(screen.getByText(mockOrientacao.passosPrincipais[1])).toBeInTheDocument();

    // Documentos principais
    expect(screen.getByText(mockOrientacao.documentosPrincipais[0])).toBeInTheDocument();

    // Pontos de atenção destacados
    expect(screen.getByText(mockOrientacao.pontosDeAtencao[0])).toBeInTheDocument();

    // Fontes oficiais e transparência
    const linkOficial = screen.getByRole('link', {
      name: /prefeitura de aracaju — assistência farmacêutica/i,
    });
    expect(linkOficial).toBeInTheDocument();
    expect(linkOficial).toHaveAttribute('target', '_blank');
    expect(linkOficial).toHaveAttribute('rel', 'noopener noreferrer');

    expect(screen.getByText(mockOrientacao.avisoTransparencia)).toBeInTheDocument();

    // Botão de ocultar explicação
    const botaoOcultar = screen.getByRole('button', {
      name: /ocultar explicação simples/i,
    });
    expect(botaoOcultar).toBeInTheDocument();
    expect(botaoOcultar.className).toContain('min-h-[48px]');

    await user.click(botaoOcultar);
    expect(screen.queryByText(mockOrientacao.resumoSimples)).not.toBeInTheDocument();
  });

  it('deve renderizar orientação de fallback estruturado harmoniosamente (FALLBACK_ESTRUTURADO)', async () => {
    const mockFallback: OrientacaoLinguagemSimplesResponse = {
      ...mockOrientacao,
      origem: 'FALLBACK_ESTRUTURADO',
      avisoTransparencia: 'Esta explicação resumida foi montada diretamente a partir das informações oficiais cadastradas no InformAju.',
    };
    vi.mocked(servicoService.obterOrientacaoLinguagemSimples).mockResolvedValueOnce(mockFallback);
    const user = userEvent.setup();

    render(
      <OrientacaoLinguagemSimples
        servicoId="srv-farmacia-basica-01"
        servicoNome="Retirada de Medicamentos na Farmácia Básica"
      />
    );

    await user.click(screen.getByRole('button', { name: /explicar em linguagem mais simples/i }));

    await waitFor(() => {
      expect(screen.getByText(mockFallback.avisoTransparencia)).toBeInTheDocument();
    });
  });

  it('deve tratar erro com mensagem acolhedora sem jargão e botão tentar novamente >= 48px', async () => {
    vi.mocked(servicoService.obterOrientacaoLinguagemSimples).mockRejectedValueOnce(
      new Error('Falha de conexão')
    );
    const user = userEvent.setup();

    render(
      <OrientacaoLinguagemSimples
        servicoId="srv-farmacia-basica-01"
        servicoNome="Retirada de Medicamentos na Farmácia Básica"
      />
    );

    await user.click(screen.getByRole('button', { name: /explicar em linguagem mais simples/i }));

    await waitFor(() => {
      expect(
        screen.getByText(/não foi possível carregar a explicação simplificada no momento/i)
      ).toBeInTheDocument();
    });

    const botaoTentar = screen.getByRole('button', { name: /tentar novamente/i });
    expect(botaoTentar).toBeInTheDocument();
    expect(botaoTentar.className).toContain('min-h-[48px]');
  });
});
