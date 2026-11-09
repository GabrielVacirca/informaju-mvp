# Feature 02: Tela de Detalhes do Serviço Público na Web com React 19 (Issue #11) Implementation Plan

**Status:** Concluído e 100% testado (39 testes Vitest). PR #18 aprovado nos 4 checks de CI e mesclado na branch `main` por Gabriel Vacirca em 09/11/2026. Issue #11 fechada no GitHub.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar a interface Web acessível da Tela de Detalhes do Serviço Público em React 19 / TypeScript / Vite / Tailwind CSS para o público 50+ em Aracaju, consumindo o endpoint `GET /api/v1/servicos/{servicoId}` e reproduzindo com fidelidade a identidade visual Acesso, as regras de transparência de fontes da ADR-017 e os design tokens aprovados na Onda 1.

**Architecture:** Frontend componentizado em React 19 modular e desacoplado:
1. Camada de tipos contratuais imutáveis (`types/service.ts`) estendida com os modelos de detalhes, blocos e transparência de verificação da ADR-021.
2. Camada de integração HTTP (`services/servicoService.ts`) consumindo `GET /api/v1/servicos/{servicoId}` com tratamento semântico de erros (404, 429, 500 e falha de rede).
3. Componentes especializados de apresentação (`components/detalhes/`): alerta de fonte indisponível (ADR-017), blocos de documentos, etapas e atendimento, e card de referências oficiais com indicação de links externos seguros.
4. Página de detalhes orquestrada (`pages/DetalheServicoPage.tsx`) com gerenciamento de foco por teclado, anúncios para leitores de tela e resiliência de estados de carregamento e erro.
5. Integração na aplicação (`App.tsx`) preservando intactos o termo, página, resultados e foco do card ao retornar para a busca.

**Tech Stack:** React 19, TypeScript ~5.7, Vite 6, Tailwind CSS 4, Lucide React, Vitest 3, Testing Library (`@testing-library/react`, `@testing-library/jest-dom`, `@testing-library/user-event`), JSDOM.

**Spec:**
- [docs/features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md](../../features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md) (Seção 4 - Raia Frontend Web)
- [docs/design/REVISAO-DETALHES-ONDA-1.md](../../design/REVISAO-DETALHES-ONDA-1.md) (Composição e estados aprovados)
- [docs/design/HANDOFF-ONDA-1.md](../../design/HANDOFF-ONDA-1.md) (Handoff UI/UX v1.1.0 da Onda 1)
- [docs/design/prototipos/DETALHES-WEB-MOBILE-v1.0.0.fragment.html](../../design/prototipos/DETALHES-WEB-MOBILE-v1.0.0.fragment.html) (HTML/CSS e comportamento aprovados)
- [docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md](../../development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md) (ADR-021, Seções 3.2, 3.3 e 4)
- [.agent/skills/acessibilidade-50-mais/SKILL.md](../../../.agent/skills/acessibilidade-50-mais/SKILL.md) (Diretrizes de acessibilidade 50+)
- [.agent/skills/react-best-practices/SKILL.md](../../../.agent/skills/react-best-practices/SKILL.md) (Boas práticas de engenharia React)

## Global Constraints

- Diretório do projeto: `frontend-web/`.
- Framework & Versões: React 19, TypeScript ~5.7, Vite 6, Tailwind CSS 4.
- Paleta Oficial Acesso: Teal Primário `#0B6B6B`, Teal Escuro `#084F4F`, Teal Suave `#E6F3F1`, Coral `#FF7A5C`, Fundo Alerta `#FFF0EB`, Texto Primário `#1F2933`, Texto Secundário `#46534F`, Superfície `#F7FAF9`, Papel/Cards `#FFFFFF`, Divisórias `#D7DEDC`, Borda de Campo `#7B8985` e Fundo Neutro `#F0F3F2`.
- Tipografia & Legibilidade 50+: Família `Source Sans 3` (fallback `sans-serif`); Título Detalhes 32px (peso 700, entrelinha 1.2); Títulos de Seção 24px (peso 600, entrelinha 1.35); Corpo de texto 18px (peso 400, entrelinha 1.6); Legendas e metadados 16px.
- Geometria & Alvos de Toque: Mínimo absoluto de 48x48px para qualquer área clicável (botão "Voltar", botões de retry, links externos).
- Botão "Voltar aos resultados": no topo da página, de fácil alcance com o texto *"← Voltar aos resultados"*, preservando termo, página e resultados da busca.
- Banner de Alerta de Fonte (ADR-017): renderizado antes das orientações caso qualquer referência oficial vinculada tenha `verificacao.estado === 'ULTIMA_TENTATIVA_FALHOU'` ou `aviso` não nulo, exibindo o texto exato aprovado: *"Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em [data]. Confirme as informações no canal oficial antes de seguir."*.
- Omissão de Blocos Vazios: Se o serviço não possuir itens publicados para documentos, etapas ou atendimento, omitir a respectiva seção sem exibir títulos órfãos ou marcadores vazios.
- Links Oficiais Seguros: Se houver URL oficial na referência, renderizar link externo com `target="_blank" rel="noopener noreferrer"`, ícone descritivo e legenda explícita *"Abre outro site em uma nova aba."*. Se `url` for nula, informar que a referência não possui link disponível sem gerar tags `<a>` quebradas.
- Limites da Orientação: Exibir no rodapé da página o texto de salvaguarda aprovado: *"Estas informações ajudam você a se orientar. O órgão responsável confirma as condições de atendimento. O InformAju não garante a concessão de benefícios."* e a data de publicação no InformAju.
- Anti-Jargão: Nenhum código técnico (404, 500, TypeError) na interface; mensagens humanas e acolhedoras para serviço não disponível ou erro de conexão.

## Review Focus

1. **Serviço inexistente ou não publicado (HTTP 404 `SERVICO_NAO_DISPONIVEL`):** A aplicação deve exibir tela acolhedora (*"Este serviço não está disponível para consulta" / "Você pode voltar aos resultados e consultar outro serviço."*) com botão visível de 48px+ *"Voltar aos resultados"*, sem travamento e sem vazar se há versões em edição interna.
2. **Falha na verificação da fonte oficial vinculada (ADR-017 `FALHA_DE_FONTE`):** Quando a API retornar `verificacao.estado === 'ULTIMA_TENTATIVA_FALHOU'`, a página deve exibir o aviso em caixa destacada (`role="alert"`, fundo `#FFF0EB`, borda lateral `#FF7A5C`) identificando a fonte afetada e a data da versão publicada, mantendo as orientações do serviço visíveis.
3. **Serviço com blocos vazios ou ausentes (cenário de catálogo básico):** Se o serviço tiver apenas explicação básica e não possuir blocos de documentos, etapas ou atendimento, essas seções devem ser omitidas sem exibir caixas vazias ou marcadores em branco.
4. **Referência sem URL oficial (`url: null`):** Deve exibir o nome da referência e o órgão sem renderizar links mortos ou botões vazios, informando textualmente que a referência não possui link direto na internet.
5. **Preservação de estado e restauração de foco ao voltar:** Ao clicar em *"Voltar aos resultados"*, o termo de busca, a página da paginação e a lista de serviços devem ser mantidos idênticos, e o foco do teclado deve retornar exatamente para o botão *"Ver detalhes do serviço"* do card que abriu a tela.

---

## File Structure

```text
frontend-web/src/
├── types/
│   └── service.ts                                # Expansão com tipos DetalheServico, Bloco, Referencia, etc.
├── services/
│   ├── servicoService.ts                         # Adiciona buscarDetalhesServico(id)
│   └── servicoService.test.ts                    # Testes de integração HTTP para detalhes e erros
├── components/
│   ├── ServiceCard.tsx                           # Atualiza para suportar foco e ID identificador
│   └── detalhes/
│       ├── AvisoFonteIndisponivel.tsx            # Alerta visual de falha de fonte (ADR-017)
│       ├── AvisoFonteIndisponivel.test.tsx       # Teste unitário do aviso
│       ├── BlocosConteudo.tsx                    # Renderizadores de Documentos, Etapas e Atendimento
│       ├── BlocosConteudo.test.tsx               # Testes unitários de blocos estruturados
│       ├── SecaoFontesOficiais.tsx               # Cards de referências oficiais, links externos e salvaguardas
│       └── SecaoFontesOficiais.test.tsx          # Testes unitários das fontes e links seguros
├── pages/
│   ├── DetalheServicoPage.tsx                    # Página completa de detalhes do serviço
│   └── DetalheServicoPage.test.tsx               # Testes de integração da tela de detalhes
├── App.tsx                                       # Orquestrador de visualização (Busca vs Detalhes)
└── App.test.tsx                                  # Teste end-to-end do fluxo Busca -> Detalhes -> Voltar
```

---

## Tasks

### Task 1: Contratos de Tipos e Modelos de Detalhes (`src/types/service.ts`)

**Files:**
- Modify: `frontend-web/src/types/service.ts`
- Create: `frontend-web/src/types/service.test.ts`

**Interfaces:**
- Consumes: Tipos existentes `OrgaoResumo`, `SituacaoBusca`, `ApiErroResponse`.
- Produces: `Aplicabilidade`, `EstadoVerificacaoFonte`, `AvisoFonte`, `VerificacaoFonte`, `ReferenciaPublica`, `TipoBlocoPublicado`, `ItemPublicado`, `BlocoPublicado`, `DetalheServico`, `ApiRespostaDetalhe`.

- [x] **Step 1: Write the failing test**

Criar `frontend-web/src/types/service.test.ts`:
```typescript
import { describe, it, expect } from 'vitest';
import type { DetalheServico, ApiRespostaDetalhe, TipoBlocoPublicado } from './service';

describe('Tipos de Detalhe de Serviço (ADR-021)', () => {
  it('deve validar estrutura correta de DetalheServico com blocos e referências', () => {
    const detalhe: DetalheServico = {
      servicoId: 'srv-cras-aracaju-01',
      versaoPublicadaId: 'ver-pub-2026-001',
      nome: 'Atendimento Social no CRAS',
      explicacao: 'O Centro de Referência de Assistência Social (CRAS) apoia famílias.',
      orgao: {
        orgaoId: 'org-semfas-aju',
        nome: 'Secretaria Municipal da Assistência Social',
        esfera: 'MUNICIPAL',
      },
      aplicabilidade: {
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Disponível para residentes de Aracaju/SE.',
      },
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Estas informações ajudam a orientar.',
      referencias: [
        {
          referenciaId: 'ref-01',
          fonteId: 'fonte-01',
          nome: 'Portal SEMFAS',
          orgaoNome: 'Prefeitura de Aracaju',
          url: 'https://aracaju.se.gov.br',
          trechoOuSecao: 'CRAS',
          dataNaFonte: '2026-10-01',
          camposSustentados: ['nome', 'explicacao'],
          verificacao: {
            estado: 'ULTIMA_TENTATIVA_SUCESSO',
            tentativaRegistradaEm: '2026-10-14T08:00:00Z',
            ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
            aviso: null,
          },
        },
      ],
      blocos: [
        {
          tipo: 'DOCUMENTOS_REQUISITOS',
          itens: [
            {
              itemId: 'item-01',
              ordem: 1,
              texto: 'RG e CPF',
              referenciaIds: ['ref-01'],
              urlOficial: null,
            },
          ],
        },
      ],
    };

    expect(detalhe.servicoId).toBe('srv-cras-aracaju-01');
    expect(detalhe.blocos[0].tipo).toBe('DOCUMENTOS_REQUISITOS');
  });
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/types/service.test.ts`  
Resultado esperado: FAIL com erro de compilação TypeScript (tipos `DetalheServico`, `ApiRespostaDetalhe` não exportados).

- [x] **Step 3: Implement types in `frontend-web/src/types/service.ts`**

Adicionar as definições imutáveis:
```typescript
export type TipoBlocoPublicado = 'DOCUMENTOS_REQUISITOS' | 'ETAPAS' | 'ATENDIMENTO';

export type EstadoVerificacaoFonte =
  | 'SEM_TENTATIVA'
  | 'ULTIMA_TENTATIVA_SUCESSO'
  | 'ULTIMA_TENTATIVA_FALHOU';

export interface Aplicabilidade {
  municipio: string;
  uf: string;
  descricao: string;
}

export interface AvisoFonte {
  codigo: string;
  fonteId: string;
  mensagem: string;
}

export interface VerificacaoFonte {
  estado: EstadoVerificacaoFonte;
  tentativaRegistradaEm: string | null;
  ultimaVerificacaoBemSucedidaEm: string | null;
  aviso: AvisoFonte | null;
}

export interface ReferenciaPublica {
  referenciaId: string;
  fonteId: string;
  nome: string;
  orgaoNome: string;
  url: string | null;
  trechoOuSecao: string | null;
  dataNaFonte: string | null;
  camposSustentados: string[];
  verificacao: VerificacaoFonte;
}

export interface ItemPublicado {
  itemId: string;
  ordem: number;
  texto: string;
  referenciaIds: string[];
  urlOficial: string | null;
}

export interface BlocoPublicado {
  tipo: TipoBlocoPublicado;
  itens: ItemPublicado[];
}

export interface DetalheServico {
  servicoId: string;
  versaoPublicadaId: string;
  nome: string;
  explicacao: string;
  orgao: OrgaoResumo;
  aplicabilidade: Aplicabilidade;
  publicadaEm: string;
  limitesOrientacao: string;
  referencias: ReferenciaPublica[];
  blocos: BlocoPublicado[];
}

export interface ApiRespostaDetalhe {
  data: DetalheServico;
  meta: {
    requestId: string;
  };
}
```

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/types/service.test.ts`  
Resultado esperado: PASS (1 teste aprovado).

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/types/service.ts frontend-web/src/types/service.test.ts
git commit -m "feat(web): define detail service models and contracts according to ADR-021"
```

---

### Task 2: Cliente HTTP de Detalhes (`src/services/servicoService.ts`)

**Files:**
- Modify: `frontend-web/src/services/servicoService.ts`
- Modify: `frontend-web/src/services/servicoService.test.ts`

**Interfaces:**
- Consumes: `ApiRespostaDetalhe`, `DetalheServico`, `buscarServicos`.
- Produces: `buscarDetalhesServico(servicoId: string): Promise<ApiRespostaDetalhe>`. Exceções tipadas `ServicoNaoDisponivelError`, `LimiteRequisicoesError`, `FalhaConexaoError`.

- [x] **Step 1: Write the failing tests**

Adicionar em `frontend-web/src/services/servicoService.test.ts`:
```typescript
import { buscarDetalhesServico, ServicoNaoDisponivelError, LimiteRequisicoesError } from './servicoService';

describe('buscarDetalhesServico', () => {
  it('deve retornar detalhes do serviço com sucesso (HTTP 200)', async () => {
    const mockDetalhe = {
      data: {
        servicoId: 'srv-01',
        nome: 'Atendimento CRAS',
        // ... dados mínimos
      },
      meta: { requestId: 'req-1' }
    };

    global.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => mockDetalhe,
    } as Response);

    const resultado = await buscarDetalhesServico('srv-01');
    expect(resultado.data.servicoId).toBe('srv-01');
    expect(global.fetch).toHaveBeenCalledWith(
      '/api/v1/servicos/srv-01',
      expect.objectContaining({ headers: expect.any(Object) })
    );
  });

  it('deve lançar ServicoNaoDisponivelError em caso de HTTP 404', async () => {
    global.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 404,
      json: async () => ({
        error: { code: 'SERVICO_NAO_DISPONIVEL', message: 'Serviço não disponível' }
      }),
    } as Response);

    await expect(buscarDetalhesServico('srv-invalido')).rejects.toThrow(ServicoNaoDisponivelError);
  });

  it('deve lançar LimiteRequisicoesError em caso de HTTP 429', async () => {
    global.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 429,
      json: async () => ({
        error: { code: 'LIMITE_DE_REQUISICOES', message: 'Muitas requisições' }
      }),
    } as Response);

    await expect(buscarDetalhesServico('srv-01')).rejects.toThrow(LimiteRequisicoesError);
  });
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/services/servicoService.test.ts`  
Resultado esperado: FAIL com erro de exportação inexistente de `buscarDetalhesServico`.

- [x] **Step 3: Implement `buscarDetalhesServico` in `frontend-web/src/services/servicoService.ts`**

Adicionar classes de erro personalizadas e a função:
```typescript
export class ServicoNaoDisponivelError extends Error {
  constructor(message = 'As informações deste serviço não estão disponíveis para consulta no momento.') {
    super(message);
    this.name = 'ServicoNaoDisponivelError';
  }
}

export class LimiteRequisicoesError extends Error {
  constructor(message = 'Foram feitas muitas consultas em pouco tempo. Tente novamente em alguns instantes.') {
    super(message);
    this.name = 'LimiteRequisicoesError';
  }
}

export async function buscarDetalhesServico(servicoId: string): Promise<ApiRespostaDetalhe> {
  if (!servicoId || !servicoId.trim()) {
    throw new ServicoNaoDisponivelError();
  }

  const endpoint = `/api/v1/servicos/${encodeURIComponent(servicoId.trim())}`;
  let response: Response;

  try {
    response = await fetch(endpoint, {
      method: 'GET',
      headers: {
        Accept: 'application/json',
      },
    });
  } catch {
    throw new Error('Falha de rede ao consultar detalhes do serviço.');
  }

  if (response.status === 404) {
    throw new ServicoNaoDisponivelError();
  }

  if (response.status === 429) {
    throw new LimiteRequisicoesError();
  }

  if (!response.ok) {
    throw new Error('Erro ao buscar detalhes do serviço no catálogo.');
  }

  return response.json() as Promise<ApiRespostaDetalhe>;
}
```

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/services/servicoService.test.ts`  
Resultado esperado: PASS com todos os testes de busca e detalhes aprovados.

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/services/servicoService.ts frontend-web/src/services/servicoService.test.ts
git commit -m "feat(web): implement buscarDetalhesServico client with specific domain errors"
```

---

### Task 3: Componente de Alerta de Fonte Afetada (`src/components/detalhes/AvisoFonteIndisponivel.tsx`)

**Files:**
- Create: `frontend-web/src/components/detalhes/AvisoFonteIndisponivel.tsx`
- Create: `frontend-web/src/components/detalhes/AvisoFonteIndisponivel.test.tsx`

**Interfaces:**
- Consumes: `ReferenciaPublica[]`, `publicadaEm: string`.
- Produces: `<AvisoFonteIndisponivel referencias={referencias} publicadaEm={publicadaEm} />`.

- [x] **Step 1: Write the failing test**

Criar `frontend-web/src/components/detalhes/AvisoFonteIndisponivel.test.tsx`:
```typescript
import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { AvisoFonteIndisponivel } from './AvisoFonteIndisponivel';
import type { ReferenciaPublica } from '../../types/service';

describe('AvisoFonteIndisponivel (ADR-017)', () => {
  it('não deve renderizar nada se todas as fontes estiverem com verificação bem-sucedida', () => {
    const refs: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-1',
        fonteId: 'fonte-1',
        nome: 'Portal SEMFAS',
        orgaoNome: 'Prefeitura de Aracaju',
        url: 'https://exemplo.gov.br',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['nome'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_SUCESSO',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
          aviso: null,
        },
      },
    ];

    const { container } = render(
      <AvisoFonteIndisponivel referencias={refs} publicadaEm="2026-10-14T10:00:00Z" />
    );
    expect(container.firstChild).toBeNull();
  });

  it('deve renderizar aviso amarelo/coral com role="alert" se uma fonte falhou', () => {
    const refs: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-1',
        fonteId: 'fonte-1',
        nome: 'Página do CRAS no gov.br',
        orgaoNome: 'Governo Federal',
        url: 'https://gov.br',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['nome'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_FALHOU',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: null,
          aviso: {
            codigo: 'FALHA_DE_FONTE',
            fonteId: 'fonte-1',
            mensagem: 'Falha de conexão com portal',
          },
        },
      },
    ];

    render(
      <AvisoFonteIndisponivel referencias={refs} publicadaEm="2026-10-14T10:00:00Z" />
    );

    const alert = screen.getByRole('alert');
    expect(alert).toBeInTheDocument();
    expect(screen.getByText('Atenção à fonte')).toBeInTheDocument();
    expect(screen.getByText(/Fonte afetada: Página do CRAS no gov.br/i)).toBeInTheDocument();
    expect(
      screen.getByText(/Não foi possível confirmar atualizações nesta fonte no momento/i)
    ).toBeInTheDocument();
  });
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/components/detalhes/AvisoFonteIndisponivel.test.tsx`  
Resultado esperado: FAIL com arquivo/componente não encontrado.

- [x] **Step 3: Implement `AvisoFonteIndisponivel` in `src/components/detalhes/AvisoFonteIndisponivel.tsx`**

```tsx
import React from 'react';
import { AlertTriangle } from 'lucide-react';
import type { ReferenciaPublica } from '../../types/service';

export interface AvisoFonteIndisponivelProps {
  referencias: ReferenciaPublica[];
  publicadaEm: string;
}

export const AvisoFonteIndisponivel: React.FC<AvisoFonteIndisponivelProps> = ({
  referencias,
  publicadaEm,
}) => {
  const fontesAfetadas = referencias.filter(
    (ref) => ref.verificacao.estado === 'ULTIMA_TENTATIVA_FALHOU' || ref.verificacao.aviso !== null
  );

  if (fontesAfetadas.length === 0) {
    return null;
  }

  const formatarData = (dataIso: string) => {
    try {
      const data = new Date(dataIso);
      return data.toLocaleDateString('pt-BR');
    } catch {
      return dataIso;
    }
  };

  const nomesFontes = fontesAfetadas.map((f) => f.nome).join(', ');

  return (
    <aside
      className="mt-6 p-5 border-l-4 border-[#FF7A5C] bg-[#FFF0EB] rounded-r-[8px] text-[#1F2933]"
      role="alert"
    >
      <h2 className="flex items-center gap-2 text-xl font-semibold text-[#1F2933] mb-2">
        <AlertTriangle className="w-6 h-6 text-[#FF7A5C] shrink-0" aria-hidden="true" />
        <span>Atenção à fonte</span>
      </h2>
      <p className="text-base text-[#46534F] mb-3">
        Fonte afetada: <span className="font-semibold">{nomesFontes}</span>
      </p>
      <p className="text-lg leading-relaxed">
        Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em{' '}
        <strong>{formatarData(publicadaEm)}</strong>. Confirme as informações no canal oficial antes de seguir.
      </p>
    </aside>
  );
};

export default AvisoFonteIndisponivel;
```

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/components/detalhes/AvisoFonteIndisponivel.test.tsx`  
Resultado esperado: PASS (2 testes aprovados).

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/components/detalhes/AvisoFonteIndisponivel.tsx frontend-web/src/components/detalhes/AvisoFonteIndisponivel.test.tsx
git commit -m "feat(web): implement AvisoFonteIndisponivel banner adhering to ADR-017"
```

---

### Task 4: Componentes de Blocos Estruturados: Requisitos, Etapas e Atendimento (`src/components/detalhes/BlocosConteudo.tsx`)

**Files:**
- Create: `frontend-web/src/components/detalhes/BlocosConteudo.tsx`
- Create: `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`

**Interfaces:**
- Consumes: `BlocoPublicado[]`.
- Produces: `<BlocosConteudo blocos={blocos} />`.

- [x] **Step 1: Write the failing test**

Criar `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`:
```typescript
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
    expect(container.querySelectorAll('section')).toHaveLength(0);
  });
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/components/detalhes/BlocosConteudo.test.tsx`  
Resultado esperado: FAIL com componente inexistente.

- [x] **Step 3: Implement `BlocosConteudo` in `src/components/detalhes/BlocosConteudo.tsx`**

```tsx
import React from 'react';
import type { BlocoPublicado, ItemPublicado } from '../../types/service';

export interface BlocosConteudoProps {
  blocos: BlocoPublicado[];
}

export const BlocosConteudo: React.FC<BlocosConteudoProps> = ({ blocos }) => {
  const blocoDocumentos = blocos.find((b) => b.tipo === 'DOCUMENTOS_REQUISITOS' && b.itens.length > 0);
  const blocoEtapas = blocos.find((b) => b.tipo === 'ETAPAS' && b.itens.length > 0);
  const blocoAtendimento = blocos.find((b) => b.tipo === 'ATENDIMENTO' && b.itens.length > 0);

  const ordenarItens = (itens: ItemPublicado[]) => [...itens].sort((a, b) => a.ordem - b.ordem);

  return (
    <div className="space-y-8">
      {blocoDocumentos && (
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">O que levar?</h2>
          <ul className="list-disc pl-6 space-y-3 text-lg leading-relaxed text-[#1F2933]">
            {ordenarItens(blocoDocumentos.itens).map((item) => (
              <li key={item.itemId}>{item.texto}</li>
            ))}
          </ul>
        </section>
      )}

      {blocoEtapas && (
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Como buscar atendimento?</h2>
          <ol className="list-decimal pl-6 space-y-3 text-lg leading-relaxed text-[#1F2933]">
            {ordenarItens(blocoEtapas.itens).map((item) => (
              <li key={item.itemId}>{item.texto}</li>
            ))}
          </ol>
        </section>
      )}

      {blocoAtendimento && (
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Onde buscar atendimento?</h2>
          <div className="space-y-3 text-lg leading-relaxed text-[#1F2933]">
            {ordenarItens(blocoAtendimento.itens).map((item) => (
              <p key={item.itemId}>{item.texto}</p>
            ))}
          </div>
        </section>
      )}
    </div>
  );
};

export default BlocosConteudo;
```

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/components/detalhes/BlocosConteudo.test.tsx`  
Resultado esperado: PASS (2 testes aprovados).

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/components/detalhes/BlocosConteudo.tsx frontend-web/src/components/detalhes/BlocosConteudo.test.tsx
git commit -m "feat(web): implement BlocosConteudo with accessible lists for documents, steps, and channels"
```

---

### Task 5: Componente de Fontes Oficiais e Rodapé Informativo (`src/components/detalhes/SecaoFontesOficiais.tsx`)

**Files:**
- Create: `frontend-web/src/components/detalhes/SecaoFontesOficiais.tsx`
- Create: `frontend-web/src/components/detalhes/SecaoFontesOficiais.test.tsx`

**Interfaces:**
- Consumes: `referencias: ReferenciaPublica[]`, `publicadaEm: string`, `limitesOrientacao: string`.
- Produces: `<SecaoFontesOficiais referencias={referencias} publicadaEm={publicadaEm} limitesOrientacao={limitesOrientacao} />`.

- [x] **Step 1: Write the failing test**

Criar `frontend-web/src/components/detalhes/SecaoFontesOficiais.test.tsx`:
```typescript
import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { SecaoFontesOficiais } from './SecaoFontesOficiais';
import type { ReferenciaPublica } from '../../types/service';

describe('SecaoFontesOficiais', () => {
  it('deve renderizar referências com links seguros e mensagem de nova aba', () => {
    const refs: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-1',
        fonteId: 'fonte-cras',
        nome: 'CRAS no gov.br',
        orgaoNome: 'Ministério do Desenvolvimento e Assistência Social',
        url: 'https://www.gov.br/cras',
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['explicacao', 'blocos'],
        verificacao: {
          estado: 'ULTIMA_TENTATIVA_SUCESSO',
          tentativaRegistradaEm: '2026-10-14T08:00:00Z',
          ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
          aviso: null,
        },
      },
    ];

    render(
      <SecaoFontesOficiais
        referencias={refs}
        publicadaEm="2026-10-14T10:00:00Z"
        limitesOrientacao="As informações ajudam a orientar."
      />
    );

    expect(screen.getByRole('heading', { level: 2, name: 'Fontes oficiais' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { level: 3, name: 'CRAS no gov.br' })).toBeInTheDocument();
    const link = screen.getByRole('link', { name: /Consultar CRAS no gov.br/i });
    expect(link).toHaveAttribute('href', 'https://www.gov.br/cras');
    expect(link).toHaveAttribute('target', '_blank');
    expect(link).toHaveAttribute('rel', 'noopener noreferrer');
    expect(screen.getByText('Abre outro site em uma nova aba.')).toBeInTheDocument();
    expect(screen.getByText(/Publicação desta orientação no InformAju:/i)).toBeInTheDocument();
  });

  it('deve exibir mensagem apropriada quando a referência não tiver URL disponível', () => {
    const refsSemUrl: ReferenciaPublica[] = [
      {
        referenciaId: 'ref-2',
        fonteId: 'fonte-manual',
        nome: 'Manual Interno SEMFAS',
        orgaoNome: 'Prefeitura de Aracaju',
        url: null,
        trechoOuSecao: null,
        dataNaFonte: null,
        camposSustentados: ['blocos'],
        verificacao: {
          estado: 'SEM_TENTATIVA',
          tentativaRegistradaEm: null,
          ultimaVerificacaoBemSucedidaEm: null,
          aviso: null,
        },
      },
    ];

    render(
      <SecaoFontesOficiais
        referencias={refsSemUrl}
        publicadaEm="2026-10-14T10:00:00Z"
        limitesOrientacao="As informações ajudam a orientar."
      />
    );

    expect(
      screen.getByText(/Esta referência não tem um link disponível/i)
    ).toBeInTheDocument();
    expect(
      screen.getByText(/Ainda não há consulta registrada a esta fonte/i)
    ).toBeInTheDocument();
  });
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/components/detalhes/SecaoFontesOficiais.test.tsx`  
Resultado esperado: FAIL com componente inexistente.

- [x] **Step 3: Implement `SecaoFontesOficiais` in `src/components/detalhes/SecaoFontesOficiais.tsx`**

```tsx
import React from 'react';
import { ExternalLink } from 'lucide-react';
import type { ReferenciaPublica } from '../../types/service';

export interface SecaoFontesOficiaisProps {
  referencias: ReferenciaPublica[];
  publicadaEm: string;
  limitesOrientacao: string;
}

export const SecaoFontesOficiais: React.FC<SecaoFontesOficiaisProps> = ({
  referencias,
  publicadaEm,
  limitesOrientacao,
}) => {
  const formatarData = (dataIso: string) => {
    try {
      return new Date(dataIso).toLocaleDateString('pt-BR');
    } catch {
      return dataIso;
    }
  };

  return (
    <div className="space-y-6">
      <section className="p-6 bg-[#E6F3F1] rounded-[8px] border border-[#D7DEDC]">
        <h2 className="text-2xl font-semibold text-[#1F2933] mb-6">Fontes oficiais</h2>

        <div className="space-y-6">
          {referencias.map((ref, idx) => (
            <div
              key={ref.referenciaId}
              className={`space-y-3 ${idx > 0 ? 'pt-6 border-t border-[#7B8985]' : ''}`}
            >
              <h3 className="text-xl font-semibold text-[#1F2933]">{ref.nome}</h3>
              <p className="text-base text-[#46534F]">{ref.orgaoNome}</p>

              {ref.verificacao.estado === 'SEM_TENTATIVA' && (
                <p className="text-base font-semibold text-[#1F2933]">
                  Ainda não há consulta registrada a esta fonte.
                </p>
              )}

              {ref.url ? (
                <div>
                  <a
                    href={ref.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center justify-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
                  >
                    <span>Consultar {ref.nome}</span>
                    <ExternalLink className="w-5 h-5 shrink-0" aria-hidden="true" />
                  </a>
                  <p className="text-sm text-[#46534F] mt-2">Abre outro site em uma nova aba.</p>
                </div>
              ) : (
                <p className="text-base text-[#46534F] italic">
                  Esta referência não tem um link disponível. Use o nome da fonte e do órgão para buscar confirmação no canal oficial.
                </p>
              )}
            </div>
          ))}
        </div>

        <p className="mt-6 pt-4 border-t border-[#7B8985] text-base text-[#46534F]">
          Publicação desta orientação no InformAju:{' '}
          <span className="font-semibold text-[#1F2933]">{formatarData(publicadaEm)}</span>
        </p>
      </section>

      <p className="text-base text-[#46534F] leading-relaxed">
        {limitesOrientacao ||
          'Estas informações ajudam você a se orientar. O órgão responsável confirma as condições de atendimento. O InformAju não garante a concessão de benefícios.'}
      </p>
    </div>
  );
};

export default SecaoFontesOficiais;
```

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/components/detalhes/SecaoFontesOficiais.test.tsx`  
Resultado esperado: PASS (2 testes aprovados).

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/components/detalhes/SecaoFontesOficiais.tsx frontend-web/src/components/detalhes/SecaoFontesOficiais.test.tsx
git commit -m "feat(web): implement SecaoFontesOficiais with secure external links and official boundaries"
```

---

### Task 6: Página de Detalhes Completa (`src/pages/DetalheServicoPage.tsx`)

**Files:**
- Create: `frontend-web/src/pages/DetalheServicoPage.tsx`
- Create: `frontend-web/src/pages/DetalheServicoPage.test.tsx`

**Interfaces:**
- Consumes: `servicoId: string`, `onBack: () => void`, `buscarDetalhesServico`.
- Produces: `<DetalheServicoPage servicoId={servicoId} onBack={onBack} />`.

- [x] **Step 1: Write the failing test**

Criar `frontend-web/src/pages/DetalheServicoPage.test.tsx`:
```typescript
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { DetalheServicoPage } from './DetalheServicoPage';
import * as servicoService from '../services/servicoService';
import type { ApiRespostaDetalhe } from '../types/service';

describe('DetalheServicoPage', () => {
  const mockDetalhe: ApiRespostaDetalhe = {
    data: {
      servicoId: 'srv-cras-aracaju-01',
      versaoPublicadaId: 'ver-pub-01',
      nome: 'Atendimento Social no CRAS',
      explicacao: 'O CRAS é a porta de entrada para serviços sociais.',
      orgao: {
        orgaoId: 'org-semfas',
        nome: 'Prefeitura de Aracaju · SEMFAS',
        esfera: 'MUNICIPAL',
      },
      aplicabilidade: {
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Orientações para quem busca atendimento em Aracaju.',
      },
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Estas informações ajudam a orientar.',
      referencias: [
        {
          referenciaId: 'ref-1',
          fonteId: 'fonte-1',
          nome: 'Portal SEMFAS',
          orgaoNome: 'Prefeitura de Aracaju',
          url: 'https://aracaju.se.gov.br',
          trechoOuSecao: null,
          dataNaFonte: null,
          camposSustentados: ['explicacao'],
          verificacao: {
            estado: 'ULTIMA_TENTATIVA_SUCESSO',
            tentativaRegistradaEm: '2026-10-14T08:00:00Z',
            ultimaVerificacaoBemSucedidaEm: '2026-10-14T08:00:00Z',
            aviso: null,
          },
        },
      ],
      blocos: [
        {
          tipo: 'DOCUMENTOS_REQUISITOS',
          itens: [
            { itemId: 'doc-1', ordem: 1, texto: 'RG de todos os membros', referenciaIds: ['ref-1'], urlOficial: null },
          ],
        },
      ],
    },
    meta: {
      requestId: 'req-det-01',
    },
  };

  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve carregar dados do serviço, mover foco para o título h1 e acionar onBack ao clicar no botão voltar', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockResolvedValue(mockDetalhe);
    const onBack = vi.fn();
    const user = userEvent.setup();

    render(<DetalheServicoPage servicoId="srv-cras-aracaju-01" onBack={onBack} />);

    expect(screen.getByText('Carregando informações')).toBeInTheDocument();

    await waitFor(() => {
      const heading = screen.getByRole('heading', { level: 1, name: 'Atendimento Social no CRAS' });
      expect(heading).toBeInTheDocument();
      expect(heading).toHaveFocus();
    });

    expect(screen.getByText('Prefeitura de Aracaju · SEMFAS')).toBeInTheDocument();
    expect(screen.getByText('Orientações para quem busca atendimento em Aracaju.')).toBeInTheDocument();
    expect(screen.getByText('RG de todos os membros')).toBeInTheDocument();

    const btnVoltar = screen.getByRole('button', { name: /Voltar aos resultados/i });
    await user.click(btnVoltar);
    expect(onBack).toHaveBeenCalledTimes(1);
  });

  it('deve exibir mensagem amigável quando o serviço não for encontrado (404)', async () => {
    vi.spyOn(servicoService, 'buscarDetalhesServico').mockRejectedValue(
      new servicoService.ServicoNaoDisponivelError()
    );

    render(<DetalheServicoPage servicoId="srv-inexistente" onBack={vi.fn()} />);

    await waitFor(() => {
      expect(screen.getByText('Este serviço não está disponível para consulta')).toBeInTheDocument();
    });
    expect(screen.getByText('Você pode voltar aos resultados e consultar outro serviço.')).toBeInTheDocument();
  });
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/pages/DetalheServicoPage.test.tsx`  
Resultado esperado: FAIL com componente não encontrado.

- [x] **Step 3: Implement `DetalheServicoPage` in `src/pages/DetalheServicoPage.tsx`**

```tsx
import React, { useState, useEffect, useRef } from 'react';
import { ArrowLeft, RefreshCw, AlertCircle } from 'lucide-react';
import { buscarDetalhesServico, ServicoNaoDisponivelError, LimiteRequisicoesError } from '../services/servicoService';
import { AvisoFonteIndisponivel } from '../components/detalhes/AvisoFonteIndisponivel';
import { BlocosConteudo } from '../components/detalhes/BlocosConteudo';
import { SecaoFontesOficiais } from '../components/detalhes/SecaoFontesOficiais';
import type { DetalheServico } from '../types/service';

export interface DetalheServicoPageProps {
  servicoId: string;
  onBack: () => void;
}

type EstadoDetalhe = 'CARREGANDO' | 'SUCESSO' | 'NAO_DISPONIVEL' | 'LIMITE' | 'ERRO';

export const DetalheServicoPage: React.FC<DetalheServicoPageProps> = ({ servicoId, onBack }) => {
  const [estado, setEstado] = useState<EstadoDetalhe>('CARREGANDO');
  const [detalhe, setDetalhe] = useState<DetalheServico | null>(null);
  const titleRef = useRef<HTMLHeadingElement>(null);

  const carregarDetalhes = async () => {
    setEstado('CARREGANDO');
    try {
      const resp = await buscarDetalhesServico(servicoId);
      setDetalhe(resp.data);
      setEstado('SUCESSO');
    } catch (err) {
      if (err instanceof ServicoNaoDisponivelError) {
        setEstado('NAO_DISPONIVEL');
      } else if (err instanceof LimiteRequisicoesError) {
        setEstado('LIMITE');
      } else {
        setEstado('ERRO');
      }
    }
  };

  useEffect(() => {
    carregarDetalhes();
  }, [servicoId]);

  useEffect(() => {
    if (estado === 'SUCESSO') {
      titleRef.current?.focus();
    }
  }, [estado]);

  const renderBackBtn = () => (
    <button
      type="button"
      onClick={onBack}
      className="inline-flex items-center gap-2 font-semibold text-lg text-[#0B6B6B] hover:text-[#084F4F] min-h-[48px] py-2 mb-6 underline underline-offset-4 focus:outline-none focus:ring-3 focus:ring-[#084F4F] rounded-[4px]"
      aria-label="Voltar aos resultados da busca"
    >
      <ArrowLeft className="w-5 h-5 shrink-0" aria-hidden="true" />
      <span>Voltar aos resultados</span>
    </button>
  );

  if (estado === 'CARREGANDO') {
    return (
      <div className="w-full">
        {renderBackBtn()}
        <h1 tabIndex={-1} className="text-3xl font-bold text-[#1F2933] mb-4 outline-none">
          Carregando informações
        </h1>
        <p className="text-lg text-[#46534F]" role="status">
          Buscando os detalhes do serviço. Aguarde um instante…
        </p>
      </div>
    );
  }

  if (estado === 'NAO_DISPONIVEL') {
    return (
      <div className="w-full">
        {renderBackBtn()}
        <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px]">
          <h1 tabIndex={-1} className="text-2xl font-bold text-[#1F2933] mb-2 outline-none">
            Este serviço não está disponível para consulta
          </h1>
          <p className="text-lg text-[#46534F]">
            Você pode voltar aos resultados e consultar outro serviço.
          </p>
        </div>
      </div>
    );
  }

  if (estado === 'LIMITE') {
    return (
      <div className="w-full" role="alert">
        {renderBackBtn()}
        <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px]">
          <h1 tabIndex={-1} className="text-2xl font-bold text-[#1F2933] mb-2 outline-none">
            Aguarde antes de tentar novamente
          </h1>
          <p className="text-lg text-[#46534F] mb-4">
            Foram feitas muitas consultas em pouco tempo. Tente novamente em alguns instantes.
          </p>
          <button
            type="button"
            onClick={carregarDetalhes}
            className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            <RefreshCw className="w-5 h-5" aria-hidden="true" />
            <span>Tentar novamente</span>
          </button>
        </div>
      </div>
    );
  }

  if (estado === 'ERRO' || !detalhe) {
    return (
      <div className="w-full" role="alert">
        {renderBackBtn()}
        <div className="p-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-r-[8px]">
          <h1 tabIndex={-1} className="text-2xl font-bold text-[#1F2933] mb-2 outline-none">
            Não foi possível carregar as informações
          </h1>
          <p className="text-lg text-[#46534F] mb-4">
            Tente novamente em alguns instantes. Sua busca foi mantida.
          </p>
          <button
            type="button"
            onClick={carregarDetalhes}
            className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]"
          >
            <RefreshCw className="w-5 h-5" aria-hidden="true" />
            <span>Tentar novamente</span>
          </button>
        </div>
      </div>
    );
  }

  return (
    <article className="w-full">
      {renderBackBtn()}

      <header className="mb-6">
        <h1
          ref={titleRef}
          tabIndex={-1}
          className="text-3xl sm:text-4xl font-bold text-[#1F2933] leading-tight mb-3 outline-none"
        >
          {detalhe.nome}
        </h1>
        <p className="text-lg text-[#46534F] mb-2">
          Órgão responsável: <span className="font-semibold">{detalhe.orgao.nome}</span>
        </p>
        <p className="text-lg text-[#1F2933]">
          {detalhe.aplicabilidade.descricao || 'Orientações para quem busca atendimento em Aracaju.'}
        </p>
      </header>

      <AvisoFonteIndisponivel
        referencias={detalhe.referencias}
        publicadaEm={detalhe.publicadaEm}
      />

      <div className="mt-8 space-y-8">
        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-3">O que é?</h2>
          <p className="text-lg text-[#1F2933] leading-relaxed mb-3">{detalhe.explicacao}</p>
          {detalhe.referencias.length > 0 && (
            <p className="text-base text-[#46534F]">
              Fonte: {detalhe.referencias[0].nome}.
            </p>
          )}
        </section>

        <section className="py-6 border-t border-[#D7DEDC]">
          <h2 className="text-2xl font-semibold text-[#1F2933] mb-3">Para quem é?</h2>
          <p className="text-lg text-[#1F2933] leading-relaxed mb-3">
            {detalhe.aplicabilidade.descricao}
          </p>
          <p className="text-base text-[#46534F]">
            Fontes: {detalhe.referencias.map((r) => r.nome).join(', ')}.
          </p>
        </section>

        <BlocosConteudo blocos={detalhe.blocos} />

        <SecaoFontesOficiais
          referencias={detalhe.referencias}
          publicadaEm={detalhe.publicadaEm}
          limitesOrientacao={detalhe.limitesOrientacao}
        />
      </div>
    </article>
  );
};

export default DetalheServicoPage;
```

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/pages/DetalheServicoPage.test.tsx`  
Resultado esperado: PASS (2 testes aprovados).

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/pages/DetalheServicoPage.tsx frontend-web/src/pages/DetalheServicoPage.test.tsx
git commit -m "feat(web): implement DetalheServicoPage with accessible states, typography, and keyboard focus"
```

---

### Task 7: Integração da Navegação de Busca e Detalhes no `App.tsx`

**Files:**
- Modify: `frontend-web/src/components/ServiceCard.tsx`
- Modify: `frontend-web/src/App.tsx`
- Modify: `frontend-web/src/App.test.tsx`

**Interfaces:**
- Consumes: `ServiceCard`, `DetalheServicoPage`.
- Produces: Fluxo ponta a ponta: Busca ➔ Detalhes ➔ Voltar com preservação de estado, termo e foco.

- [x] **Step 1: Write the failing integration test**

Atualizar `frontend-web/src/App.test.tsx` adicionando o teste de navegação completa:
```typescript
it('deve navegar para a tela de detalhes ao clicar no card e restaurar a busca e foco ao clicar em voltar', async () => {
  // Configuração dos mocks de buscarServicos e buscarDetalhesServico
  // 1. Executa busca
  // 2. Clica em "Ver detalhes do serviço"
  // 3. Verifica renderização de DetalheServicoPage e foco no h1
  // 4. Clica em "Voltar aos resultados"
  // 5. Verifica que o termo, a lista e a página continuam preservados e o foco voltou ao card
});
```

- [x] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/App.test.tsx`  
Resultado esperado: FAIL (App.tsx ainda não renderiza DetalheServicoPage ao selecionar serviço).

- [x] **Step 3: Update `ServiceCard.tsx` and `App.tsx`**

1. Em `ServiceCard.tsx`: Adicionar `id={`btn-detalhes-${service.servicoId}`}` no botão de detalhes para localização precisa de foco.
2. Em `App.tsx`:
   - Gerenciar estado de tela: `const [servicoIdAtivo, setServicoIdAtivo] = useState<string | null>(null);`
   - Salvar ID do elemento de origem ao abrir detalhes: `ultimoCardFocadoRef.current = servicoId;`
   - Ao clicar em `onBack`:
     - Limpar `servicoIdAtivo(null)`.
     - No `useEffect`, focar o elemento `document.getElementById(`btn-detalhes-${ultimoCardFocadoRef.current}`)`.
   - Renderizar condicionalmente: Se `servicoIdAtivo` não for nulo, renderiza `<DetalheServicoPage servicoId={servicoIdAtivo} onBack={handleBackToSearch} />`, senão renderiza o formulário de busca e a lista de resultados.

- [x] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/App.test.tsx`  
Resultado esperado: PASS com todos os testes de integração verdes.

- [x] **Step 5: Commit**

```bash
git add frontend-web/src/components/ServiceCard.tsx frontend-web/src/App.tsx frontend-web/src/App.test.tsx
git commit -m "feat(web): integrate search and detail screen navigation with focus and state preservation"
```

---

### Task 8: Verificação Completa da Suíte de Testes e Build de Produção

**Files:**
- Test: Toda a suíte de testes de `frontend-web/`
- Build: Arquivos de produção em `frontend-web/dist/`

**Interfaces:**
- Consumes: Todos os componentes e testes desenvolvidos nas Tasks 1 a 7.
- Produces: Relatório 100% verde do Vitest (`npm test`) e compilação limpa do TypeScript e Vite (`npm run build`).

- [x] **Step 1: Run complete test suite**

Executar: `cd frontend-web; npm test`  
Resultado esperado: 100% de aprovação em todos os arquivos de teste:
- `src/types/service.test.ts`
- `src/services/servicoService.test.ts`
- `src/components/detalhes/AvisoFonteIndisponivel.test.tsx`
- `src/components/detalhes/BlocosConteudo.test.tsx`
- `src/components/detalhes/SecaoFontesOficiais.test.tsx`
- `src/pages/DetalheServicoPage.test.tsx`
- `src/components/SearchBar.test.tsx`
- `src/components/ServiceCard.test.tsx`
- `src/components/ServiceList.test.tsx`
- `src/components/Pagination.test.tsx`
- `src/components/SearchFeedback.test.tsx`
- `src/components/Header.test.tsx`
- `src/components/Footer.test.tsx`
- `src/App.test.tsx`

- [x] **Step 2: Run production build and typecheck**

Executar: `cd frontend-web; npm run build`  
Resultado esperado: Saída de build concluída com código de retorno 0 e bundle gerado em `frontend-web/dist/`.

- [x] **Step 3: Commit and Push**

```bash
git status
git commit -m "chore(web): verify complete test suite and production build for Issue #11"
```
