import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { Footer } from './Footer';

describe('Footer', () => {
  it('deve renderizar texto institucional do InformAju com papel contentinfo', () => {
    render(<Footer />);
    expect(screen.getByRole('contentinfo')).toBeInTheDocument();
    expect(
      screen.getByText('O InformAju reúne orientações. O atendimento é feito pelo órgão responsável.')
    ).toBeInTheDocument();
  });
});
