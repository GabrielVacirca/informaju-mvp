import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { DetalheServicoPage } from './DetalheServicoPage';
import * as servicoService from '../services/servicoService';
import type { ApiRespostaDetalhe } from '../types/service';

describe('DetalheServicoPage', () => {
  const mockDetalhe: ApiRespostaDetalhe = {
    data: {
      servicoId: 'srv-cras-aracaju-01',
      versaoPublicadaId: 'ver-pub-01',
      nome: 'Atendimento Social no CRAS',
      explicacao: 'O CRAS é a porta de entrada para serviços sociais.',
      orgao: {
        orgaoId: 'org-semfas',
        nome: 'Prefeitura de Aracaju · SEMFAS',
        esfera: 'MUNICIPAL',
      },
      aplicabilidade: {
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Famílias em situação de vulnerabilidade em Aracaju.',
      },
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Estas informações ajudam a orientar.',
      referencias: [
        {
          referenciaId: 'ref-1',
          fonteId: 'fonte-1',
          nome: 'Portal SEMFAS',
          orgaoNome: 'Prefeitura de Aracaju',
          url: 'https://aracaju.se.gov.br',
          trechoOuSecao: null,
          dataNaFonte: null,
          camposSustentados: ['explicacao'],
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
            { itemId: 'doc-1', ordem: 1, texto: 'RG de todos os membros', referenciaIds: ['ref-1'], urlOficial: null },
          ],
        },
      ],
    },
    meta: {
      requestId: 'req-det-01',
    },
  };

  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve carregar dados do serviço, mover foco para o título h1 e acionar onBack ao clicar no botão voltar', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockDetalhe);
    const onBack = vi.fn();
    const user = userEvent.setup();

    render(<DetalheServicoPage servicoId="srv-cras-aracaju-01" onBack={onBack} cameFromSearch={true} />);

    expect(screen.getByText('Carregando informações')).toBeInTheDocument();

    await waitFor(
      () => {
        const heading = screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' });
        expect(heading).toBeInTheDocument();
        expect(heading).toHaveFocus();
      },
      { timeout: 4000 }
    );

    expect(screen.getByText('Prefeitura de Aracaju · SEMFAS')).toBeInTheDocument();
    expect(screen.getByText('Famílias em situação de vulnerabilidade em Aracaju.')).toBeInTheDocument();
    expect(screen.getByText('RG de todos os membros')).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 2, name: 'Como buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText('Passo a passo não detalhado pela fonte')).toBeInTheDocument();

    const btnVoltar = screen.getByRole('button', { name: /Voltar aos resultados/i });
    await user.click(btnVoltar);
    expect(onBack).toHaveBeenCalledTimes(1);

    // Deve renderizar o botão Compartilhar Orientação
    const btnCompartilhar = screen.getByRole('button', {
      name: /compartilhar orientação sobre atendimento social no cras/i,
    });
    expect(btnCompartilhar).toBeInTheDocument();
  });

  it('deve exibir rótulo "Ir para a busca de serviços" quando cameFromSearch for false (acesso direto)', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockDetalhe);
    const onBack = vi.fn();

    render(
      <DetalheServicoPage
        servicoId="srv-cras-aracaju-01"
        onBack={onBack}
        cameFromSearch={false}
      />
    );

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    const btnVoltar = screen.getByRole('button', { name: /Ir para a busca de serviços/i });
    expect(btnVoltar).toBeInTheDocument();
  });

  it('deve exibir mensagem amigável de serviço não disponível sem chamar a API quando isRotaInvalida for true', async () => {
    const buscarSpy = vi.spyOn(servicoService, 'buscarDetalhesServico');

    render(
      <DetalheServicoPage
        servicoId="invalido"
        onBack={vi.fn()}
        isRotaInvalida={true}
      />
    );

    expect(screen.getByText('Este serviço não está disponível para consulta')).toBeInTheDocument();
    expect(buscarSpy).not.toHaveBeenCalled();
  });

  it('deve exibir mensagem amigável quando o serviço não for encontrado (404)', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockRejectedValue(
      new servicoService.ServicoNaoDisponivelError()
    );

    render(<DetalheServicoPage servicoId="srv-inexistente" onBack={vi.fn()} />);

    await waitFor(() => {
      expect(screen.getByText('Este serviço não está disponível para consulta')).toBeInTheDocument();
    });
    expect(screen.getByText('Você pode voltar aos resultados e consultar outro serviço.')).toBeInTheDocument();
  });

  it('deve exibir BadgeDataAtualizacao no cabeçalho do detalhe e coexistir com AvisoFonteIndisponivel (ADR-017)', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue({
      ...mockDetalhe,
      data: {
        ...mockDetalhe.data,
        dataAtualizacaoFormatada: '20 de outubro de 2026',
        rotuloAtualizacao: 'Atualizado recentemente',
        referencias: [
          {
            ...mockDetalhe.data.referencias[0],
            verificacao: {
              estado: 'ULTIMA_TENTATIVA_FALHOU',
              tentativaRegistradaEm: '2026-10-21T08:00:00Z',
              ultimaVerificacaoBemSucedidaEm: '2026-10-20T08:00:00Z',
              aviso: {
                codigo: 'FONTE_INDISPONIVEL',
                fonteId: 'fonte-1',
                mensagem: 'A última tentativa de conferência automática com a fonte oficial falhou.',
              },
            },
          },
        ],
      },
    });

    render(<DetalheServicoPage servicoId="srv-cras-aracaju-01" onBack={vi.fn()} />);

    await waitFor(() => {
      expect(
        screen.getByText('Informação verificada em 20 de outubro de 2026')
      ).toBeInTheDocument();
    });

    expect(screen.getByText('Atualizado recentemente')).toBeInTheDocument();
    expect(screen.getByRole('alert')).toBeInTheDocument();
  });

  it('deve exibir badge de categoria no cabeçalho e botão de orientação em linguagem simples (MVP-12 e MVP-13)', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue({
      ...mockDetalhe,
      data: {
        ...mockDetalhe.data,
        categoriaSlug: 'assistencia-social',
        categoriaNome: 'Assistência Social e Benefícios',
      },
    });

    render(<DetalheServicoPage servicoId="srv-cras-aracaju-01" onBack={vi.fn()} />);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' })).toBeInTheDocument();
    });

    expect(screen.getByText('Assistência Social e Benefícios')).toBeInTheDocument();
    expect(
      screen.getByRole('button', { name: /explicar em linguagem mais simples/i })
    ).toBeInTheDocument();
  });
});
