import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { Header } from './Header';

describe('Header', () => {
  it('deve renderizar a logo oficial Acesso com alt apropriado e o contexto de Aracaju', () => {
    render(<Header />);

    const logo = screen.getByRole('img', { name: /informaju/i });
    expect(logo).toBeInTheDocument();
    expect(logo).toHaveAttribute('width', '188');
    expect(logo).toHaveAttribute('height', '46');

    expect(screen.getByText(/aracaju · se/i)).toBeInTheDocument();
    expect(screen.getByRole('banner')).toBeInTheDocument();
  });
});
