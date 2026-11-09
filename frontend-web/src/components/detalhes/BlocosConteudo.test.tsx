import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { BlocosConteudo } from './BlocosConteudo';
import type { BlocoPublicado } from '../../types/service';

describe('BlocosConteudo', () => {
  it('deve omitir blocos ausentes e renderizar Documentos, Etapas e Atendimento quando presentes', () => {
    const blocos: BlocoPublicado[] = [
      {
        tipo: 'DOCUMENTOS_REQUISITOS',
        itens: [
          { itemId: 'doc-1', ordem: 1, texto: 'Documento de identidade (RG)', referenciaIds: ['ref-1'], urlOficial: null },
          { itemId: 'doc-2', ordem: 2, texto: 'Comprovante de residência em Aracaju', referenciaIds: ['ref-1'], urlOficial: null },
        ],
      },
      {
        tipo: 'ETAPAS',
        itens: [
          { itemId: 'et-1', ordem: 1, texto: 'Compareça à unidade do CRAS', referenciaIds: ['ref-1'], urlOficial: null },
        ],
      },
      {
        tipo: 'ATENDIMENTO',
        itens: [
          { itemId: 'at-1', ordem: 1, texto: 'Atendimento presencial de segunda a sexta, das 8h às 16h.', referenciaIds: ['ref-1'], urlOficial: null },
        ],
      },
    ];

    render(<BlocosConteudo blocos={blocos} />);

    expect(screen.getByRole('heading', { level: 2, name: 'O que levar?' })).toBeInTheDocument();
    expect(screen.getByText('Documento de identidade (RG)')).toBeInTheDocument();

    expect(screen.getByRole('heading', { level: 2, name: 'Como buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText('Compareça à unidade do CRAS')).toBeInTheDocument();

    expect(screen.getByRole('heading', { level: 2, name: 'Onde buscar atendimento?' })).toBeInTheDocument();
    expect(screen.getByText(/Atendimento presencial de segunda a sexta/i)).toBeInTheDocument();
  });

  it('não deve renderizar títulos de blocos vazios', () => {
    const { container } = render(<BlocosConteudo blocos={[]} />);
    expect(screen.queryByText('O que levar?')).not.toBeInTheDocument();
    expect(screen.queryByText('Como buscar atendimento?')).not.toBeInTheDocument();
    expect(screen.queryByText('Onde buscar atendimento?')).not.toBeInTheDocument();
    expect(container.querySelectorAll('section')).toHaveLength(0);
  });
});
