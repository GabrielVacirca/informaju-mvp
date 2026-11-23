import React from 'react';
import { render, screen, act } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import {
  FonteProvider,
  useFonte,
  ESCALA_FONTE_STORAGE_KEY,
  ESCALAS_FONTE,
} from './FonteContext';

const ConsumidorTeste: React.FC = () => {
  const {
    escala,
    configEscala,
    podeDiminuir,
    podeAumentar,
    diminuirFonte,
    aumentarFonte,
    redefinirFonte,
    definirEscala,
  } = useFonte();

  return (
    <div>
      <span data-testid="nivel">{escala}</span>
      <span data-testid="rotulo">{configEscala.rotulo}</span>
      <span data-testid="percentual">{configEscala.percentual}</span>
      <span data-testid="pode-diminuir">{String(podeDiminuir)}</span>
      <span data-testid="pode-aumentar">{String(podeAumentar)}</span>
      <button type="button" onClick={diminuirFonte}>
        diminuir
      </button>
      <button type="button" onClick={aumentarFonte}>
        aumentar
      </button>
      <button type="button" onClick={redefinirFonte}>
        redefinir
      </button>
      <button type="button" onClick={() => definirEscala('grande')}>
        ir-grande
      </button>
    </div>
  );
};

describe('FonteContext', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
    window.localStorage.clear();
    document.documentElement.style.fontSize = '';
    document.documentElement.style.removeProperty('--escala-fonte');
    document.documentElement.removeAttribute('data-escala-fonte');
  });

  it('deve iniciar no nível padrão (100%) e aplicar fontSize 100% e --escala-fonte 1 no documentElement', () => {
    render(
      <FonteProvider>
        <ConsumidorTeste />
      </FonteProvider>
    );

    expect(screen.getByTestId('nivel')).toHaveTextContent('padrao');
    expect(screen.getByTestId('rotulo')).toHaveTextContent('Padrão (100%)');
    expect(screen.getByTestId('pode-diminuir')).toHaveTextContent('false');
    expect(screen.getByTestId('pode-aumentar')).toHaveTextContent('true');
    expect(document.documentElement.style.fontSize).toBe('100%');
    expect(document.documentElement.style.getPropertyValue('--escala-fonte')).toBe('1');
    expect(document.documentElement.getAttribute('data-escala-fonte')).toBe('padrao');
    expect(ESCALAS_FONTE.padrao.percentual).toBe(100);
    expect(ESCALAS_FONTE.media.percentual).toBe(115);
    expect(ESCALAS_FONTE.grande.percentual).toBe(130);
  });

  it('deve avançar escala padrao -> media (115%) -> grande (130%), respeitar limite máximo e persistir em localStorage', async () => {
    const user = userEvent.setup();
    render(
      <FonteProvider>
        <ConsumidorTeste />
      </FonteProvider>
    );

    await user.click(screen.getByRole('button', { name: 'aumentar' }));
    expect(screen.getByTestId('nivel')).toHaveTextContent('media');
    expect(screen.getByTestId('rotulo')).toHaveTextContent('Médio (115%)');
    expect(document.documentElement.style.fontSize).toBe('115%');
    expect(document.documentElement.style.getPropertyValue('--escala-fonte')).toBe('1.15');
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('media');

    await user.click(screen.getByRole('button', { name: 'aumentar' }));
    expect(screen.getByTestId('nivel')).toHaveTextContent('grande');
    expect(screen.getByTestId('rotulo')).toHaveTextContent('Grande (130%)');
    expect(screen.getByTestId('pode-aumentar')).toHaveTextContent('false');
    expect(document.documentElement.style.fontSize).toBe('130%');
    expect(document.documentElement.style.getPropertyValue('--escala-fonte')).toBe('1.3');
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('grande');

    // Clicar novamente no limite máximo mantém grande
    await user.click(screen.getByRole('button', { name: 'aumentar' }));
    expect(screen.getByTestId('nivel')).toHaveTextContent('grande');
  });

  it('deve diminuir escala grande -> media -> padrao e permitir redefinirFonte() em um passo', async () => {
    const user = userEvent.setup();
    window.localStorage.setItem(ESCALA_FONTE_STORAGE_KEY, 'grande');

    render(
      <FonteProvider>
        <ConsumidorTeste />
      </FonteProvider>
    );

    expect(screen.getByTestId('nivel')).toHaveTextContent('grande');

    await user.click(screen.getByRole('button', { name: 'diminuir' }));
    expect(screen.getByTestId('nivel')).toHaveTextContent('media');

    await user.click(screen.getByRole('button', { name: 'ir-grande' }));
    expect(screen.getByTestId('nivel')).toHaveTextContent('grande');

    await user.click(screen.getByRole('button', { name: 'redefinir' }));
    expect(screen.getByTestId('nivel')).toHaveTextContent('padrao');
    expect(window.localStorage.getItem(ESCALA_FONTE_STORAGE_KEY)).toBe('padrao');
  });

  it('deve cair silenciosamente para padrao quando localStorage contiver valor inválido/corrompido', () => {
    window.localStorage.setItem(ESCALA_FONTE_STORAGE_KEY, 'gigante');

    render(
      <FonteProvider>
        <ConsumidorTeste />
      </FonteProvider>
    );

    expect(screen.getByTestId('nivel')).toHaveTextContent('padrao');
    expect(document.documentElement.style.fontSize).toBe('100%');
  });

  it('deve operar em memória sem lançar exceção quando localStorage lançar SecurityError', async () => {
    const user = userEvent.setup();
    vi.spyOn(Storage.prototype, 'getItem').mockImplementation(() => {
      throw new DOMException('Blocked', 'SecurityError');
    });
    vi.spyOn(Storage.prototype, 'setItem').mockImplementation(() => {
      throw new DOMException('Blocked', 'SecurityError');
    });

    render(
      <FonteProvider>
        <ConsumidorTeste />
      </FonteProvider>
    );

    expect(screen.getByTestId('nivel')).toHaveTextContent('padrao');

    await act(async () => {
      await user.click(screen.getByRole('button', { name: 'aumentar' }));
    });

    expect(screen.getByTestId('nivel')).toHaveTextContent('media');
    expect(document.documentElement.style.fontSize).toBe('115%');
  });

  it('deve lançar erro explícito se useFonte for chamado fora de FonteProvider', () => {
    const consoleErrorSpy = vi.spyOn(console, 'error').mockImplementation(() => {});
    expect(() => render(<ConsumidorTeste />)).toThrow(
      'useFonte deve ser utilizado dentro de um FonteProvider'
    );
    consoleErrorSpy.mockRestore();
  });
});
