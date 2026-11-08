import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { Pagination } from './Pagination';

describe('Pagination', () => {
  it('deve renderizar página atual e total, desabilitando botão anterior na página 1', async () => {
    const handlePageChange = vi.fn();
    const user = userEvent.setup();
    render(<Pagination pagina={1} totalPaginas={3} hasProxima={true} onPageChange={handlePageChange} />);

    expect(screen.getByText('Página 1 de 3')).toBeInTheDocument();

    const btnAnterior = screen.getByRole('button', { name: /página anterior/i });
    const btnProxima = screen.getByRole('button', { name: /próxima página/i });

    expect(btnAnterior).toBeDisabled();
    expect(btnProxima).toBeEnabled();

    await user.click(btnProxima);
    expect(handlePageChange).toHaveBeenCalledWith(2);
  });

  it('deve desabilitar próxima página quando hasProxima for false ou pagina >= totalPaginas', () => {
    render(<Pagination pagina={3} totalPaginas={3} hasProxima={false} onPageChange={vi.fn()} />);

    const btnAnterior = screen.getByRole('button', { name: /página anterior/i });
    const btnProxima = screen.getByRole('button', { name: /próxima página/i });

    expect(btnAnterior).toBeEnabled();
    expect(btnProxima).toBeDisabled();
  });
});
