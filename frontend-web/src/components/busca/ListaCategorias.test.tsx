import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { ListaCategorias } from './ListaCategorias';
import * as servicoService from '../../services/servicoService';
import type { CategoriaResumo } from '../../types/service';

vi.mock('../../services/servicoService', () => ({
  listarCategorias: vi.fn(),
}));

const mockCategorias: CategoriaResumo[] = [
  {
    slug: 'saude',
    nome: 'Saúde',
    descricao: 'Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde',
    totalServicos: 3,
  },
  {
    slug: 'assistencia-social',
    nome: 'Assistência Social e Benefícios',
    descricao: 'CRAS, CadÚnico e apoio para famílias e idosos',
    totalServicos: 2,
  },
  {
    slug: 'impostos-financas',
    nome: 'Impostos e Isenções',
    descricao: 'Isenção de IPTU e benefícios fiscais',
    totalServicos: 1,
  },
];

describe('ListaCategorias (MVP-13 / CT-O5-07)', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve carregar e renderizar as categorias com alvos >= 48px e contagem clara', async () => {
    vi.mocked(servicoService.listarCategorias).mockResolvedValueOnce(mockCategorias);

    render(
      <ListaCategorias
        categoriaAtiva={null}
        onSelectCategoria={vi.fn()}
        onLimparCategoria={vi.fn()}
      />
    );

    expect(screen.getByText(/carregando categorias/i)).toBeInTheDocument();

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: /explorar por assunto/i })).toBeInTheDocument();
    });

    const botaoSaude = screen.getByRole('button', { name: /saúde.*3 serviços/i });
    expect(botaoSaude).toBeInTheDocument();
    expect(botaoSaude).toHaveAttribute('aria-pressed', 'false');
    expect(botaoSaude.className).toContain('min-h-[48px]');

    const botaoImpostos = screen.getByRole('button', { name: /impostos e isenções.*1 serviço/i });
    expect(botaoImpostos).toBeInTheDocument();
  });

  it('deve disparar onSelectCategoria ao clicar no chip de categoria', async () => {
    vi.mocked(servicoService.listarCategorias).mockResolvedValueOnce(mockCategorias);
    const onSelectMock = vi.fn();
    const user = userEvent.setup();

    render(
      <ListaCategorias
        categoriaAtiva={null}
        onSelectCategoria={onSelectMock}
        onLimparCategoria={vi.fn()}
      />
    );

    await waitFor(() => {
      expect(screen.getAllByText('Saúde').length).toBeGreaterThan(0);
    });

    const botaoSaude = screen.getByRole('button', { name: /saúde/i });
    await user.click(botaoSaude);

    expect(onSelectMock).toHaveBeenCalledWith('saude', 'Saúde');
  });

  it('deve destacar categoria ativa com aria-pressed="true" e exibir banner com botão limpar', async () => {
    vi.mocked(servicoService.listarCategorias).mockResolvedValueOnce(mockCategorias);
    const onLimparMock = vi.fn();
    const user = userEvent.setup();

    render(
      <ListaCategorias
        categoriaAtiva="saude"
        nomeCategoriaAtiva="Saúde"
        onSelectCategoria={vi.fn()}
        onLimparCategoria={onLimparMock}
      />
    );

    await waitFor(() => {
      expect(screen.getAllByText('Saúde').length).toBeGreaterThan(0);
    });

    const botaoSaude = screen.getByRole('button', { name: /saúde.*3 serviços/i });
    expect(botaoSaude).toHaveAttribute('aria-pressed', 'true');

    // Banner com filtro ativo
    expect(screen.getByText(/mostrando serviços de:/i)).toBeInTheDocument();
    expect(screen.getAllByText('Saúde').length).toBeGreaterThanOrEqual(1);

    const botaoLimpar = screen.getByRole('button', { name: /ver todas as categorias|limpar filtro/i });
    expect(botaoLimpar).toBeInTheDocument();
    expect(botaoLimpar.className).toContain('min-h-[48px]');

    await user.click(botaoLimpar);
    expect(onLimparMock).toHaveBeenCalled();
  });

  it('deve lidar com falha de carregamento de forma amigável sem quebrar a tela', async () => {
    vi.mocked(servicoService.listarCategorias).mockRejectedValueOnce(new Error('Erro de conexão'));

    render(
      <ListaCategorias
        categoriaAtiva={null}
        onSelectCategoria={vi.fn()}
        onLimparCategoria={vi.fn()}
      />
    );

    await waitFor(() => {
      expect(
        screen.getByText(/não foi possível carregar as categorias no momento/i)
      ).toBeInTheDocument();
    });
  });
});
