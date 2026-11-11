import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { BotaoCompartilharOrientacao } from './BotaoCompartilharOrientacao';
import * as compartilhador from '../../utils/compartilharOrientacao';
import type { DetalheServico } from '../../types/service';

const mockDetalhe: DetalheServico = {
  servicoId: 'srv-cras-aracaju-01',
  versaoPublicadaId: 'ver-pub-2026-001',
  nome: 'Atendimento Social no CRAS',
  explicacao: 'Apoio social no CRAS.',
  orgao: {
    id: 'org-semfas',
    nome: 'SEMFAS',
    esfera: 'MUNICIPAL',
  },
  aplicabilidade: {
    municipio: 'Aracaju',
    descricao: 'Para moradores de Aracaju.',
  },
  limitesOrientacao: 'Informativo.',
  publicadaEm: '2026-10-14T10:00:00Z',
  atualizadaEm: '2026-10-14T10:00:00Z',
  referencias: [],
  blocos: [],
};

describe('BotaoCompartilharOrientacao', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  it('deve renderizar botão acessível com rótulo, ícone decorativo, área mínima de 48px e região live permanente', () => {
    render(<BotaoCompartilharOrientacao detalhe={mockDetalhe} />);

    const botao = screen.getByRole('button', {
      name: /compartilhar orientação sobre atendimento social no cras/i,
    });
    expect(botao).toBeInTheDocument();
    expect(botao).toHaveTextContent('Compartilhar orientação');
    expect(botao.className).toContain('min-h-[48px]');

    const regiaoStatus = screen.getByRole('status');
    expect(regiaoStatus).toBeInTheDocument();
    expect(regiaoStatus).toHaveAttribute('aria-live', 'polite');
    expect(regiaoStatus).toBeEmptyDOMElement();
  });

  it('deve acionar compartilharOrientacao e atualizar região live com mensagem de sucesso ao copiar', async () => {
    vi.spyOn(compartilhador, 'compartilharOrientacao').mockResolvedValue({ status: 'COPIADO' });
    const user = userEvent.setup();

    render(<BotaoCompartilharOrientacao detalhe={mockDetalhe} />);

    const botao = screen.getByRole('button', {
      name: /compartilhar orientação sobre atendimento social no cras/i,
    });
    await user.click(botao);

    expect(compartilhador.compartilharOrientacao).toHaveBeenCalledTimes(1);

    await waitFor(() => {
      const regiaoStatus = screen.getByRole('status');
      expect(regiaoStatus).toHaveTextContent(
        'Orientação copiada. Agora você pode colar no WhatsApp ou onde preferir.'
      );
    });
  });

  it('não deve exibir mensagem de erro na região live quando o usuário cancelar o compartilhamento', async () => {
    vi.spyOn(compartilhador, 'compartilharOrientacao').mockResolvedValue({ status: 'CANCELADO' });
    const user = userEvent.setup();

    render(<BotaoCompartilharOrientacao detalhe={mockDetalhe} />);

    const botao = screen.getByRole('button', {
      name: /compartilhar orientação sobre atendimento social no cras/i,
    });
    await user.click(botao);

    const regiaoStatus = screen.getByRole('status');
    expect(regiaoStatus).toBeEmptyDOMElement();
  });

  it('deve exibir mensagem acolhedora sem jargão quando o compartilhamento estiver indisponível', async () => {
    vi.spyOn(compartilhador, 'compartilharOrientacao').mockResolvedValue({ status: 'INDISPONIVEL' });
    const user = userEvent.setup();

    render(<BotaoCompartilharOrientacao detalhe={mockDetalhe} />);

    const botao = screen.getByRole('button', {
      name: /compartilhar orientação sobre atendimento social no cras/i,
    });
    await user.click(botao);

    await waitFor(() => {
      const regiaoStatus = screen.getByRole('status');
      expect(regiaoStatus).toHaveTextContent(
        'Não foi possível compartilhar automaticamente neste aparelho. Você pode copiar o endereço desta página na barra do navegador.'
      );
    });
  });

  it('deve desabilitar o botão durante a operação para evitar duplo clique acidental', async () => {
    let resolverPromise: (val: { status: 'COPIADO' }) => void = () => {};
    const promisePendente = new Promise<{ status: 'COPIADO' }>((resolve) => {
      resolverPromise = resolve;
    });

    vi.spyOn(compartilhador, 'compartilharOrientacao').mockReturnValue(promisePendente);
    const user = userEvent.setup();

    render(<BotaoCompartilharOrientacao detalhe={mockDetalhe} />);

    const botao = screen.getByRole('button', {
      name: /compartilhar orientação sobre atendimento social no cras/i,
    });

    await user.click(botao);
    expect(botao).toBeDisabled();

    resolverPromise({ status: 'COPIADO' });
    await waitFor(() => {
      expect(botao).not.toBeDisabled();
    });
  });
});
