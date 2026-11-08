import { describe, it, expect } from 'vitest';

describe('Configuração do Ambiente de Testes Web', () => {
  it('deve ter acesso ao DOM com jsdom e matchers do jest-dom', () => {
    const div = document.createElement('div');
    div.textContent = 'InformAju 50+';
    document.body.appendChild(div);

    expect(div).toBeInTheDocument();
    expect(div).toHaveTextContent('InformAju 50+');
  });
});
