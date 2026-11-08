import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { SearchFeedback } from './SearchFeedback';

describe('SearchFeedback', () => {
  it('deve renderizar mensagem de carregando com texto humano', () => {
    render(<SearchFeedback status="CARREGANDO" />);
    expect(screen.getByText('Buscando serviços. Aguarde um instante…')).toBeInTheDocument();
  });

  it('deve renderizar aviso sem correspondência para busca vazia', () => {
    render(<SearchFeedback status="VAZIO" termo="xyz" />);
    expect(screen.getByRole('heading', { level: 2, name: 'Não encontramos esse serviço' })).toBeInTheDocument();
    expect(screen.getByText(/confira a palavra digitada ou tente uma palavra mais curta/i)).toBeInTheDocument();
  });

  it('deve renderizar aviso de catálogo sem publicação', () => {
    render(<SearchFeedback status="CATALOGO_VAZIO" />);
    expect(screen.getByRole('heading', { level: 2, name: 'Ainda não há serviços publicados' })).toBeInTheDocument();
    expect(screen.getByText(/você pode tentar novamente mais tarde/i)).toBeInTheDocument();
  });

  it('deve renderizar aviso de página fora dos resultados com botão para primeira página', async () => {
    const handleGoFirst = vi.fn();
    const user = userEvent.setup();
    render(<SearchFeedback status="PAGINA_INVALIDA" onGoFirstPage={handleGoFirst} />);

    expect(screen.getByRole('heading', { level: 2, name: 'Esta página não tem mais resultados' })).toBeInTheDocument();
    const btn = screen.getByRole('button', { name: 'Voltar à primeira página' });
    await user.click(btn);
    expect(handleGoFirst).toHaveBeenCalled();
  });

  it('deve renderizar aviso de erro de rede com botão Tentar novamente', async () => {
    const handleRetry = vi.fn();
    const user = userEvent.setup();
    render(<SearchFeedback status="ERRO" onRetry={handleRetry} />);

    expect(screen.getByRole('heading', { level: 2, name: 'Não foi possível buscar agora' })).toBeInTheDocument();
    expect(screen.getByText(/sua busca foi mantida/i)).toBeInTheDocument();

    const btn = screen.getByRole('button', { name: 'Tentar novamente' });
    expect(btn).toHaveClass('min-h-[48px]');
    await user.click(btn);
    expect(handleRetry).toHaveBeenCalled();
  });
});
