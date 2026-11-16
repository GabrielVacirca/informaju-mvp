import { render, screen, fireEvent } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { SearchBar } from './SearchBar';

describe('SearchBar', () => {
  it('deve renderizar campos com rótulos persistentes, dica e botão de 56px', () => {
    render(<SearchBar onSearch={vi.fn()} isLoading={false} />);

    expect(screen.getByRole('heading', { level: 1, name: /encontre um serviço público/i })).toBeInTheDocument();
    expect(screen.getByText(/não precisa de cadastro/i)).toBeInTheDocument();

    const label = screen.getByLabelText(/qual serviço você procura\?/i);
    expect(label).toBeInTheDocument();
    expect(label).toHaveAttribute('type', 'search');

    const button = screen.getByRole('button', { name: /buscar/i });
    expect(button).toBeInTheDocument();
    expect(button).toHaveClass('min-h-[56px]');
  });

  it('deve disparar onSearch com termo limpo ao clicar no botão ou pressionar Enter', async () => {
    const handleSearch = vi.fn();
    const user = userEvent.setup();
    render(<SearchBar onSearch={handleSearch} isLoading={false} />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, '  CRAS  ');

    const button = screen.getByRole('button', { name: /buscar/i });
    await user.click(button);

    expect(handleSearch).toHaveBeenCalledTimes(1);
    expect(handleSearch).toHaveBeenCalledWith('CRAS');

    // Testar com Enter
    await user.clear(input);
    await user.type(input, 'Idoso{enter}');
    expect(handleSearch).toHaveBeenCalledTimes(2);
    expect(handleSearch).toHaveBeenLastCalledWith('Idoso');
  });

  it('deve barrar termo vazio, marcar aria-invalid e exibir mensagem acolhedora', async () => {
    const handleSearch = vi.fn();
    const user = userEvent.setup();
    render(<SearchBar onSearch={handleSearch} isLoading={false} />);

    const button = screen.getByRole('button', { name: /buscar/i });
    await user.click(button);

    expect(handleSearch).not.toHaveBeenCalled();
    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    expect(input).toHaveAttribute('aria-invalid', 'true');
    expect(screen.getByRole('alert')).toHaveTextContent('Digite uma palavra para buscar.');
  });

  it('deve barrar termo maior que 200 caracteres com mensagem adequada', async () => {
    const handleSearch = vi.fn();
    const user = userEvent.setup();
    render(<SearchBar onSearch={handleSearch} isLoading={false} />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    const termoLongo = 'a'.repeat(201);
    fireEvent.change(input, { target: { value: termoLongo } });

    const button = screen.getByRole('button', { name: /buscar/i });
    await user.click(button);

    expect(handleSearch).not.toHaveBeenCalled();
    expect(input).toHaveAttribute('aria-invalid', 'true');
    expect(screen.getByRole('alert')).toHaveTextContent('Use uma busca mais curta, com até 200 caracteres.');
  });

  it('deve desabilitar botão e exibir estado de carregamento quando isLoading for true', () => {
    render(<SearchBar onSearch={vi.fn()} isLoading={true} />);

    const button = screen.getByRole('button', { name: /buscando…/i });
    expect(button).toBeDisabled();
  });
});
