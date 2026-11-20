import { render, screen } from '@testing-library/react';
import { describe, it, expect, beforeEach } from 'vitest';
import { Header } from './Header';
import { FonteProvider } from '../context/FonteContext';

describe('Header', () => {
  beforeEach(() => {
    window.localStorage.clear();
  });

  it('deve renderizar a logo oficial Acesso com alt apropriado, o contexto de Aracaju, skip-link e controles de fonte', () => {
    render(
      <FonteProvider>
        <Header />
      </FonteProvider>
    );

    const logo = screen.getByRole('img', { name: /informaju/i });
    expect(logo).toBeInTheDocument();
    expect(logo).toHaveAttribute('width', '188');
    expect(logo).toHaveAttribute('height', '46');

    expect(screen.getByText(/aracaju · se/i)).toBeInTheDocument();
    expect(screen.getByRole('banner')).toBeInTheDocument();

    const skipLink = screen.getByRole('link', { name: /ir para o conteúdo principal/i });
    expect(skipLink).toHaveAttribute('href', '#conteudo-principal');

    expect(screen.getByRole('group', { name: /ajuste do tamanho do texto/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /diminuir tamanho do texto/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /restaurar tamanho padrão do texto/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /aumentar tamanho do texto/i })).toBeInTheDocument();
  });
});
