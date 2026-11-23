import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, beforeEach } from 'vitest';
import { ControleFonte } from './ControleFonte';
import { FonteProvider, ESCALA_FONTE_STORAGE_KEY } from '../../context/FonteContext';

describe('ControleFonte (CT-O4-05)', () => {
  beforeEach(() => {
    window.localStorage.clear();
    document.documentElement.style.fontSize = '';
    document.documentElement.style.removeProperty('--escala-fonte');
    document.documentElement.removeAttribute('data-escala-fonte');
  });

  it('deve renderizar botões A-, A e A+ com alvos mínimos de 48px e indicador "Tamanho do texto: Padrão (100%)"', () => {
    render(
      <FonteProvider>
        <ControleFonte />
      </FonteProvider>
    );

    expect(screen.getByRole('group', { name: /ajuste do tamanho do texto/i })).toBeInTheDocument();
    expect(screen.getByText(/tamanho do texto:/i)).toBeInTheDocument();
    expect(screen.getByText('Padrão (100%)')).toBeInTheDocument();

    const btnDiminuir = screen.getByRole('button', { name: /diminuir tamanho do texto/i });
    const btnPadrao = screen.getByRole('button', { name: /restaurar tamanho padrão do texto/i });
    const btnAumentar = screen.getByRole('button', { name: /aumentar tamanho do texto/i });

    expect(btnDiminuir).toHaveClass('min-h-[48px]', 'min-w-[48px]');
    expect(btnPadrao).toHaveClass('min-h-[48px]', 'min-w-[48px]');
    expect(btnAumentar).toHaveClass('min-h-[48px]', 'min-w-[48px]');
  });

  it('deve iniciar com A- desabilitado (disabled e aria-disabled="true") e A com aria-pressed="true"', () => {
    render(
      <FonteProvider>
        <ControleFonte />
      </FonteProvider>
    );

    const btnDiminuir = screen.getByRole('button', { name: /diminuir tamanho do texto/i });
    const btnPadrao = screen.getByRole('button', { name: /restaurar tamanho padrão do texto/i });
    const btnAumentar = screen.getByRole('button', { name: /aumentar tamanho do texto/i });

    expect(btnDiminuir).toBeDisabled();
    expect(btnDiminuir).toHaveAttribute('aria-disabled', 'true');
    expect(btnPadrao).toHaveAttribute('aria-pressed', 'true');
    expect(btnAumentar).not.toBeDisabled();
    expect(btnAumentar).toHaveAttribute('aria-disabled', 'false');
  });

  it('deve aumentar a fonte ao clicar em A+ (115% e depois 130%), desabilitar A+ no máximo, persistir em localStorage e anunciar mudança em role="status"', async () => {
    const user = userEvent.setup();
    render(
      <FonteProvider>
        <ControleFonte />
      </FonteProvider>
    );

    const btnPadrao = screen.getByRole('button', { name: /restaurar tamanho padrão do texto/i });
    const btnAumentar = screen.getByRole('button', { name: /aumentar tamanho do texto/i });

    await user.click(btnAumentar);

    expect(screen.getByText('Médio (115%)')).toBeInTheDocument();
    expect(btnPadrao).toHaveAttribute('aria-pressed', 'false');
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('media');
    expect(document.documentElement.style.fontSize).toBe('115%');
    expect(screen.getByRole('status')).toHaveTextContent(/tamanho do texto ajustado para médio \(115%\)/i);

    await user.click(btnAumentar);

    expect(screen.getByText('Grande (130%)')).toBeInTheDocument();
    expect(btnAumentar).toBeDisabled();
    expect(btnAumentar).toHaveAttribute('aria-disabled', 'true');
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('grande');
    expect(document.documentElement.style.fontSize).toBe('130%');
    expect(screen.getByRole('status')).toHaveTextContent(/tamanho do texto ajustado para grande \(130%\)/i);
  });

  it('deve diminuir ao clicar em A- e voltar ao padrão (100%) ao clicar em A', async () => {
    const user = userEvent.setup();
    window.localStorage.setItem(ESCALA_FONTE_STORAGE_KEY, 'grande');

    render(
      <FonteProvider>
        <ControleFonte />
      </FonteProvider>
    );

    const btnDiminuir = screen.getByRole('button', { name: /diminuir tamanho do texto/i });
    const btnPadrao = screen.getByRole('button', { name: /restaurar tamanho padrão do texto/i });

    await user.click(btnDiminuir);
    expect(screen.getByText('Médio (115%)')).toBeInTheDocument();
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('media');

    await user.click(btnPadrao);
    expect(screen.getByText('Padrão (100%)')).toBeInTheDocument();
    expect(btnPadrao).toHaveAttribute('aria-pressed', 'true');
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('padrao');
  });

  it('deve preservar o estado ao remontar o componente lendo do localStorage', () => {
    window.localStorage.setItem(ESCALA_FONTE_STORAGE_KEY, 'grande');

    const { unmount } = render(
      <FonteProvider>
        <ControleFonte />
      </FonteProvider>
    );

    expect(screen.getByText('Grande (130%)')).toBeInTheDocument();
    unmount();

    render(
      <FonteProvider>
        <ControleFonte />
      </FonteProvider>
    );

    expect(screen.getByText('Grande (130%)')).toBeInTheDocument();
    expect(document.documentElement.style.fontSize).toBe('130%');
  });
});
