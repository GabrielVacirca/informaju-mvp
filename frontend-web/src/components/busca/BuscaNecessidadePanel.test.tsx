import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { BuscaNecessidadePanel } from './BuscaNecessidadePanel';
import * as servicoService from '../../services/servicoService';
import type { NecessidadeBuscaResponse } from '../../types/service';

describe('BuscaNecessidadePanel (CT-O4-07 / CT-O4-08)', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  const mockRespostaIa: NecessidadeBuscaResponse = {
    termoOriginal: 'Minha mãe precisa de remédio para pressão',
    termoInterpretado: 'medicamentos gratuitos para hipertensão',
    orientacaoGeral:
      'Pessoas com 60 anos ou mais podem retirar medicamentos gratuitamente nas farmácias das UBS de Aracaju.',
    servicosRecomendados: [
      {
        id: 'srv-farmacia-basica-01',
        nome: 'Retirada de Medicamentos na Farmácia Básica',
        explicacaoBreve: 'Dispensação gratuita de remédios essenciais nas UBS de Aracaju.',
        orgaoNome: 'Secretaria Municipal da Saúde (SMS)',
        orgaoEsfera: 'MUNICIPAL',
        motivoRecomendacao: 'Fornece os medicamentos de uso contínuo sem nenhum custo.',
      },
    ],
    avisoTransparencia:
      'Esta orientação foi sugerida com apoio de inteligência artificial para auxiliar sua localização. O InformAju não substitui os órgãos públicos.',
    origem: 'GEMINI_AI',
  };

  it('deve renderizar campo de relato com contador de caracteres (0 / 500) e botão "Buscar orientação" com min-h-[48px]', () => {
    render(<BuscaNecessidadePanel onSelectService={vi.fn()} />);

    expect(
      screen.getByText(/prefere explicar com suas palavras\? conte o que você precisa\./i)
    ).toBeInTheDocument();

    const textarea = screen.getByLabelText(/conte o que você precisa/i);
    expect(textarea).toBeInTheDocument();
    expect(textarea).toHaveAttribute('maxlength', '500');

    expect(screen.getByText('0 / 500 caracteres')).toBeInTheDocument();

    const btnBuscar = screen.getByRole('button', { name: /buscar orientação/i });
    expect(btnBuscar).toBeInTheDocument();
    expect(btnBuscar).toHaveClass('min-h-[48px]');
  });

  it('deve validar relato vazio, só pontuação ("...") ou menor que 3 caracteres sem chamar API, exibir role="alert" e focar textarea', async () => {
    const spy = vi.spyOn(servicoService, 'buscarPorNecessidade');
    const user = userEvent.setup();

    render(<BuscaNecessidadePanel onSelectService={vi.fn()} />);

    const textarea = screen.getByLabelText(/conte o que você precisa/i);
    const btnBuscar = screen.getByRole('button', { name: /buscar orientação/i });

    await user.click(btnBuscar);
    expect(spy).not.toHaveBeenCalled();
    expect(screen.getByRole('alert')).toHaveTextContent(
      /conte com pelo menos 3 letras o que você precisa/i
    );
    expect(textarea).toHaveFocus();

    await user.type(textarea, '...');
    await user.click(btnBuscar);
    expect(spy).not.toHaveBeenCalled();
    expect(screen.getByRole('alert')).toHaveTextContent(
      /conte com pelo menos 3 letras o que você precisa/i
    );
  });

  it('deve exibir estado de carregamento com aria-busy="true", enviar POST via buscarPorNecessidade e renderizar orientação geral, cards recomendados com "Por que foi sugerido:" e avisoTransparencia (CT-O4-07)', async () => {
    let resolverPromessa!: (v: NecessidadeBuscaResponse) => void;
    const promessaPendente = new Promise<NecessidadeBuscaResponse>((resolve) => {
      resolverPromessa = resolve;
    });

    const spy = vi
      .spyOn(servicoService, 'buscarPorNecessidade')
      .mockReturnValueOnce(promessaPendente);
    const onSelectService = vi.fn();
    const user = userEvent.setup();

    const { container } = render(<BuscaNecessidadePanel onSelectService={onSelectService} />);

    const textarea = screen.getByLabelText(/conte o que você precisa/i);
    await user.type(textarea, 'Minha mãe precisa de remédio para pressão');

    const btnBuscar = screen.getByRole('button', { name: /buscar orientação/i });
    await user.click(btnBuscar);

    expect(container.querySelector('[aria-busy="true"]')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /buscando orientação/i })).toBeDisabled();

    resolverPromessa(mockRespostaIa);

    await waitFor(() => {
      const heading = screen.getByRole('heading', {
        level: 2,
        name: /orientação sugerida para sua necessidade/i,
      });
      expect(heading).toBeInTheDocument();
      expect(heading).toHaveFocus();
    });

    expect(spy).toHaveBeenCalledWith({
      descricaoNecessidade: 'Minha mãe precisa de remédio para pressão',
    });
    expect(screen.getByText(mockRespostaIa.orientacaoGeral)).toBeInTheDocument();
    expect(
      screen.getByRole('heading', { level: 3, name: 'Retirada de Medicamentos na Farmácia Básica' })
    ).toBeInTheDocument();
    expect(screen.getByText(/por que foi sugerido:/i)).toBeInTheDocument();
    expect(
      screen.getByText(/fornece os medicamentos de uso contínuo sem nenhum custo\./i)
    ).toBeInTheDocument();
    expect(screen.getByText(mockRespostaIa.avisoTransparencia)).toBeInTheDocument();

    // Não deve exibir o banner de fallback quando origem === GEMINI_AI
    expect(
      screen.queryByText(/busca realizada diretamente no catálogo oficial de serviços de aracaju/i)
    ).not.toBeInTheDocument();

    // Clica em Ver detalhes do serviço
    const btnDetalhes = screen.getByRole('button', {
      name: /ver detalhes do serviço: retirada de medicamentos na farmácia básica/i,
    });
    expect(btnDetalhes).toHaveClass('min-h-[48px]');
    await user.click(btnDetalhes);
    expect(onSelectService).toHaveBeenCalledWith('srv-farmacia-basica-01');
  });

  it('deve exibir aviso acolhedor e transparente de catálogo oficial quando origem === "FALLBACK_TEXTUAL" (CT-O4-08)', async () => {
    vi.spyOn(servicoService, 'buscarPorNecessidade').mockResolvedValueOnce({
      ...mockRespostaIa,
      origem: 'FALLBACK_TEXTUAL',
      orientacaoGeral: 'Encontramos serviços relacionados à sua busca no catálogo municipal de Aracaju.',
      avisoTransparencia: 'A busca foi realizada pelo catálogo oficial de serviços de Aracaju.',
    });

    const user = userEvent.setup();
    render(<BuscaNecessidadePanel onSelectService={vi.fn()} />);

    const textarea = screen.getByLabelText(/conte o que você precisa/i);
    await user.type(textarea, 'remédio de pressão');
    await user.click(screen.getByRole('button', { name: /buscar orientação/i }));

    await waitFor(() => {
      expect(
        screen.getByText(/busca realizada diretamente no catálogo oficial de serviços de aracaju/i)
      ).toBeInTheDocument();
    });

    expect(
      screen.getByText('A busca foi realizada pelo catálogo oficial de serviços de Aracaju.')
    ).toBeInTheDocument();
  });

  it('deve exibir mensagem orientadora amigável quando servicosRecomendados vier vazio', async () => {
    vi.spyOn(servicoService, 'buscarPorNecessidade').mockResolvedValueOnce({
      ...mockRespostaIa,
      servicosRecomendados: [],
      origem: 'FALLBACK_TEXTUAL',
    });

    const user = userEvent.setup();
    render(<BuscaNecessidadePanel onSelectService={vi.fn()} />);

    await user.type(screen.getByLabelText(/conte o que você precisa/i), 'algo muito específico');
    await user.click(screen.getByRole('button', { name: /buscar orientação/i }));

    await waitFor(() => {
      expect(
        screen.getByText(/não encontramos um serviço específico para essa descrição/i)
      ).toBeInTheDocument();
    });
  });

  it('deve exibir erro acolhedor preservando o texto digitado e permitir "Tentar novamente" em erro de rede ou HTTP 429', async () => {
    const spy = vi
      .spyOn(servicoService, 'buscarPorNecessidade')
      .mockRejectedValueOnce(new servicoService.LimiteRequisicoesError())
      .mockResolvedValueOnce(mockRespostaIa);

    const user = userEvent.setup();
    render(<BuscaNecessidadePanel onSelectService={vi.fn()} />);

    const textarea = screen.getByLabelText(/conte o que você precisa/i);
    await user.type(textarea, 'Minha mãe precisa de remédio para pressão');
    await user.click(screen.getByRole('button', { name: /buscar orientação/i }));

    await waitFor(() => {
      expect(
        screen.getByText(/foram feitas muitas consultas em pouco tempo/i)
      ).toBeInTheDocument();
    });
    expect(textarea).toHaveValue('Minha mãe precisa de remédio para pressão');

    const btnRetry = screen.getByRole('button', { name: /tentar novamente/i });
    await user.click(btnRetry);

    await waitFor(() => {
      expect(
        screen.getByRole('heading', { level: 3, name: 'Retirada de Medicamentos na Farmácia Básica' })
      ).toBeInTheDocument();
    });
    expect(spy).toHaveBeenCalledTimes(2);
  });
});
