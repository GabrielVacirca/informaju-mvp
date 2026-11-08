# Feature 01: Tela de Busca de Serviços Públicos na Web com React 19 (Issue #8) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar a interface Web acessível de busca e listagem de serviços públicos em React 19 / TypeScript / Vite / Tailwind CSS para o público 50+ em Aracaju, consumindo o endpoint real `GET /api/v1/servicos` e reproduzindo com fidelidade a identidade visual Acesso e os design tokens consolidados no Handoff v1.1.0 da Onda 1.

**Architecture:** Frontend componentizado em React 19 modular e desacoplado: camada de tipos contratuais imutáveis (`types/service.ts`), camada de integração HTTP (`services/servicoService.ts`), componentes de interface acessíveis com semântica rica e alvos de toque >= 48px (`components/Header.tsx`, `components/SearchBar.tsx`, `components/ServiceCard.tsx`, `components/Pagination.tsx`, `components/SearchFeedback.tsx`, `components/Footer.tsx`) e orquestrador de estado e acessibilidade na tela principal (`App.tsx`), mantendo gerenciamento de foco por teclado, anúncios para leitores de tela (`aria-live`) e estados de resiliência sem jargões técnicos.

**Tech Stack:** React 19, TypeScript ~5.7, Vite 6, Tailwind CSS 4, Lucide React, Vitest 3, Testing Library (`@testing-library/react`, `@testing-library/jest-dom`, `@testing-library/user-event`), JSDOM.

**Spec:**
- [docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md](../../features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md) (Seção 4 - Raia Frontend Web)
- [docs/design/HANDOFF-ONDA-1.md](../../design/HANDOFF-ONDA-1.md) (Handoff UI/UX v1.1.0 da Onda 1)
- [docs/design/handoff/tokens-onda-1.json](../../design/handoff/tokens-onda-1.json) (Design tokens e medidas oficiais)
- [docs/design/prototipos/BUSCA-WEB-MOBILE-v1.1.0.fragment.html](../../design/prototipos/BUSCA-WEB-MOBILE-v1.1.0.fragment.html) (HTML/CSS e comportamento aprovados)
- [docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md](../../development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md) (ADR-021, Seção 3.1)
- [.agent/skills/acessibilidade-50-mais/SKILL.md](../../../.agent/skills/acessibilidade-50-mais/SKILL.md) (Diretrizes de acessibilidade 50+)
- [.agent/skills/react-best-practices/SKILL.md](../../../.agent/skills/react-best-practices/SKILL.md) (Boas práticas de engenharia React)

## Global Constraints

- Diretório do projeto: `frontend-web/`.
- Framework & Versões: React 19, TypeScript ~5.7, Vite 6, Tailwind CSS 4.
- Paleta Oficial Acesso (tokens-onda-1.json): Teal Primário `#0B6B6B`, Teal Escuro `#084F4F`, Teal Suave `#E6F3F1`, Coral `#FF7A5C`, Texto Primário `#1F2933`, Texto Secundário `#46534F`, Superfície `#F7FAF9`, Papel/Cards `#FFFFFF`, Divisórias `#D7DEDC`, Borda de Campo `#7B8985` e Fundo Neutro `#F0F3F2`.
- Tipografia & Legibilidade 50+: Família `Source Sans 3` (fallback `sans-serif`); Título Web 32px (peso 700, entrelinha 1.2); Título de Card 24px (peso 600, entrelinha 1.35); Corpo de texto 18px (peso 400, entrelinha 1.6); Legendas 16px.
- Geometria & Alvos de Toque: Mínimo absoluto de 48x48px para qualquer área interativa; Controles principais (campo de busca e botão "Buscar") com altura mínima de 56px (`min-h-[56px]`); Botão "Buscar" com largura mínima de 112px (`min-w-[112px]`); Raio de cantos de 6px nos controles e 8px nos cards.
- Layout Web: Campo de busca e botão "Buscar" dispostos lado a lado com gap de 12px em telas desktop/tablet, empilhados em telas estreitas (< 430px).
- Sem Rolagem Infinita: Paginação acessível com botões visíveis "Página anterior" e "Próxima página", e indicador "Página X de Y".
- Anti-Jargão & Linguagem Acolhedora: Proibido exibir códigos técnicos (404, 500, TypeError, NetworkError). Mensagens humanas acolhedoras para erro, busca vazia e catálogo deserto.
- Contrato da API: Consumir `GET /api/v1/servicos?termo={termo}&pagina={pagina}&tamanhoPagina={tamanhoPagina}` com envelope padronizado (`data` como lista e `meta` com metadados de navegação).
- Logo Oficial: Logo horizontal Acesso (`informaju-horizontal.svg`) no cabeçalho com largura de referência de 188px e altura de 46px.

## Review Focus

1. **Termo vazio ou apenas espaços em branco:** O usuário clica em "Buscar" ou aperta Enter sem digitar nada (ou apenas espaços). A interface deve bloquear localmente o envio antes de chamar a API, aplicar `aria-invalid="true"` no input, exibir a mensagem *"Digite uma palavra para buscar."* no elemento associado com `role="alert"` e manter o foco no campo de busca.
2. **Termo longo (> 200 caracteres):** O usuário submete um texto com mais de 200 caracteres. O frontend deve barrar o envio localmente com a mensagem *"Use uma busca mais curta, com até 200 caracteres."*, respeitando o limite do contrato de backend sem disparar erro HTTP 422.
3. **Falha de rede ou indisponibilidade da API (HTTP 500 / Network Failure):** A aplicação não deve travar nem mostrar tela em branco. Deve exibir o componente de erro amigável (*"Não foi possível buscar agora. Tente novamente em alguns instantes. Sua busca foi mantida."*) acompanhado do botão acessível de 48px+ *"Tentar novamente"*, preservando o termo digitado.
4. **Navegação de limites e desativação de botões de página:** Na página inicial (`pagina = 1`), o botão "Página anterior" deve estar estritamente desabilitado (`disabled`). Na última página (`hasProxima == false` ou `pagina >= totalPaginas`), o botão "Próxima página" deve estar estritamente desabilitado. Ao mudar de página, o foco deve ser movido automaticamente para o cabeçalho de resultados (`h2` com `tabindex="-1"`), facilitando a leitura por idosos e tecnologias assistivas.
5. **Acessibilidade 50+ e navegação por teclado:** O formulário de busca deve disparar a pesquisa tanto pelo clique no botão quanto ao pressionar a tecla `Enter` no campo; todos os botões e links devem ter foco visível de alto contraste (`outline: 3px solid #084F4F`, `outline-offset: 3px`); os cards devem possuir ação descritiva com texto acessível contextualizado (`aria-label="Ver detalhes do serviço: [Nome do serviço]"`).

---

## File Structure

```text
frontend-web/
├── public/
│   └── assets/
│       └── informaju-horizontal.svg              # Logo oficial Acesso v1.1.0
├── src/
│   ├── assets/
│   │   └── informaju-horizontal.svg              # Cópia em assets para import direto
│   ├── types/
│   │   └── service.ts                            # Contratos TypeScript oficiais (ADR-021)
│   ├── services/
│   │   ├── api.ts                                # Cliente base / URL de configuração
│   │   └── servicoService.ts                     # Função buscarServicos(termo, pagina, tamanhoPagina)
│   ├── components/
│   │   ├── Header.tsx                            # Cabeçalho oficial com logo Acesso e contexto Aracaju
│   │   ├── SearchBar.tsx                         # Input 56px, validação local, botão 56px/112px
│   │   ├── ServiceCard.tsx                       # Card acessível com título 24px e ação 48px+
│   │   ├── Pagination.tsx                        # Controles de página anterior/próxima acessíveis
│   │   ├── ServiceList.tsx                       # Lista dos cards + cabeçalho de resultados + paginação
│   │   ├── SearchFeedback.tsx                    # Estados: carregando, vazio, catálogo sem pub, erro
│   │   └── Footer.tsx                            # Rodapé institucional do InformAju
│   ├── App.tsx                                   # Orquestrador da tela de busca, foco e aria-live
│   ├── index.css                                 # Tokens CSS oficiais e import da Source Sans 3
│   ├── main.tsx                                  # Ponto de entrada React 19
│   └── setupTests.ts                             # Configuração global do Testing Library / jest-dom
├── vite.config.ts                                # Configuração Vite com suporte a jsdom no Vitest
└── package.json                                  # Dependências e scripts
```

---

## Tasks

### Task 1: Configuração do Ambiente de Testes DOM (JSDOM & Testing Library)

**Files:**
- Modify: `frontend-web/package.json`
- Modify: `frontend-web/vite.config.ts`
- Create: `frontend-web/src/setupTests.ts`
- Create: `frontend-web/src/setupTests.test.ts`

**Interfaces:**
- Consumes: Nenhuma
- Produces: Ambiente Vitest com `jsdom`, `@testing-library/react` e `@testing-library/jest-dom` configurados para testes de componentes React.

- [ ] **Step 1: Write the failing test**

Criar `frontend-web/src/setupTests.test.ts` testando a disponibilidade do DOM e matchers do jest-dom:

```typescript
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
```

- [ ] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/setupTests.test.ts`  
Resultado esperado: FAIL com erro indicando que `document` não está definido ou matcher `toBeInTheDocument` não existe.

- [ ] **Step 3: Implement dependencies and configuration**

1. Adicionar dependências de desenvolvimento no `frontend-web/package.json`:
   - `@testing-library/react`: `^16.2.0`
   - `@testing-library/jest-dom`: `^6.6.3`
   - `@testing-library/user-event`: `^14.6.1`
   - `jsdom`: `^26.0.0`
2. Criar `frontend-web/src/setupTests.ts`:
   ```typescript
   import '@testing-library/jest-dom/vitest';
   ```
3. Atualizar `frontend-web/vite.config.ts` com o bloco `test`:
   ```typescript
   /// <reference types="vitest" />
   import { defineConfig } from 'vite';
   import react from '@vitejs/plugin-react';

   export default defineConfig({
     plugins: [react()],
     server: {
       port: 3000,
       proxy: {
         '/api': {
           target: 'http://localhost:8080',
           changeOrigin: true,
         },
       },
     },
     test: {
       globals: true,
       environment: 'jsdom',
       setupFiles: ['./src/setupTests.ts'],
     },
   });
   ```
4. Executar `cd frontend-web; npm install` para atualizar `package-lock.json`.

- [ ] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/setupTests.test.ts`  
Resultado esperado: PASS com 1 teste verde.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/package.json frontend-web/package-lock.json frontend-web/vite.config.ts frontend-web/src/setupTests.ts frontend-web/src/setupTests.test.ts
git commit -m "chore(web): configure jsdom and testing-library in vitest"
```

---

### Task 2: Design Tokens, Tipografia e Cabeçalho Oficial Acesso

**Files:**
- Create: `frontend-web/public/assets/informaju-horizontal.svg`
- Create: `frontend-web/src/assets/informaju-horizontal.svg`
- Modify: `frontend-web/src/index.css`
- Modify: `frontend-web/src/components/Header.tsx`
- Create: `frontend-web/src/components/Header.test.tsx`

**Interfaces:**
- Consumes: `docs/design/identidade/acesso-v1.0.0/mestres/informaju-horizontal.svg`, `docs/design/handoff/tokens-onda-1.json`
- Produces: `<Header />` acessível com a identidade visual Acesso, variáveis de cores semânticas e tipografia `Source Sans 3`.

- [ ] **Step 1: Write the failing test**

Criar `frontend-web/src/components/Header.test.tsx`:

```typescript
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
```

- [ ] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/components/Header.test.tsx`  
Resultado esperado: FAIL (Header atual usa título de texto antigo sem atributos da logo Acesso).

- [ ] **Step 3: Implement Design Tokens and Header component**

1. Copiar `docs/design/identidade/acesso-v1.0.0/mestres/informaju-horizontal.svg` para `frontend-web/public/assets/informaju-horizontal.svg` e `frontend-web/src/assets/informaju-horizontal.svg`.
2. Atualizar `frontend-web/src/index.css` importando `Source Sans 3` e definindo os tokens CSS oficiais aprovados no Handoff v1.1.0:
   - Primary: `#0B6B6B`, PrimaryDark: `#084F4F`, PrimarySoft: `#E6F3F1`
   - Coral: `#FF7A5C`, Text: `#1F2933`, TextSecondary: `#46534F`
   - Surface: `#F7FAF9`, Paper: `#FFFFFF`, Divider: `#D7DEDC`
   - FieldBorder: `#7B8985`, NeutralSurface: `#F0F3F2`
   - Focus outline: `3px solid #084F4F`, outline-offset: `3px`
3. Atualizar `frontend-web/src/components/Header.tsx`:
   - Elemento `<header role="banner" className="bg-white border-b border-[#D7DEDC]">`
   - Contêiner centralizado com padding de `22px 24px`
   - Imagem da logo: `<img src="/assets/informaju-horizontal.svg" alt="InformAju" width="188" height="46" className="block max-w-full h-auto" />`
   - Contexto local: `<span className="text-base font-normal text-[#46534F]">Aracaju · SE</span>`

- [ ] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/components/Header.test.tsx`  
Resultado esperado: PASS com 1 teste verde.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/public/assets/informaju-horizontal.svg frontend-web/src/assets/informaju-horizontal.svg frontend-web/src/index.css frontend-web/src/components/Header.tsx frontend-web/src/components/Header.test.tsx
git commit -m "feat(web): apply acesso design tokens and header component"
```

---

### Task 3: Contratos TypeScript e Cliente de API de Busca

**Files:**
- Modify: `frontend-web/src/types/service.ts`
- Create: `frontend-web/src/services/servicoService.ts`
- Create: `frontend-web/src/services/servicoService.test.ts`

**Interfaces:**
- Consumes: Contrato `GET /api/v1/servicos` de `docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md` e `PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md`
- Produces:
  - Tipos: `OrgaoResumo`, `ResumoServico`, `MetaBusca`, `ApiRespostaBusca`, `ApiErroResponse`
  - Função: `buscarServicos(termo: string, pagina?: number, tamanhoPagina?: number): Promise<ApiRespostaBusca>`

- [ ] **Step 1: Write the failing test**

Criar `frontend-web/src/services/servicoService.test.ts` testando chamadas à API com mock global de `fetch`:

```typescript
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { buscarServicos } from './servicoService';
import type { ApiRespostaBusca } from '../types/service';

describe('servicoService.buscarServicos', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  it('deve buscar serviços com sucesso e retornar envelope padronizado', async () => {
    const mockResposta: ApiRespostaBusca = {
      data: [
        {
          servicoId: 'srv-cras-aracaju-01',
          versaoPublicadaId: 'ver-pub-2026-001',
          nome: 'Atendimento Social no CRAS',
          explicacaoBreve: 'Apoio e acolhimento para famílias em situação de vulnerabilidade.',
          orgao: {
            orgaoId: 'org-semfas-aju',
            nome: 'Secretaria Municipal da Assistência Social (SEMFAS)',
            esfera: 'MUNICIPAL',
          },
          publicadaEm: '2026-10-14T10:00:00Z',
        },
      ],
      meta: {
        requestId: 'req-123',
        pagina: 1,
        tamanhoPagina: 20,
        totalItens: 1,
        totalPaginas: 1,
        maxPagina: 1000,
        hasLimiteNavegacao: false,
        hasProxima: false,
        situacao: 'RESULTADOS',
      },
    };

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => mockResposta,
    });

    const resultado = await buscarServicos('cras', 1, 20);

    expect(globalThis.fetch).toHaveBeenCalledWith(
      expect.stringContaining('/api/v1/servicos?termo=cras&pagina=1&tamanhoPagina=20'),
      expect.objectContaining({ headers: expect.any(Object) })
    );
    expect(resultado.data).toHaveLength(1);
    expect(resultado.data[0].servicoId).toBe('srv-cras-aracaju-01');
    expect(resultado.meta.situacao).toBe('RESULTADOS');
  });

  it('deve tratar resposta sem correspondência (data vazia)', async () => {
    const mockVazio: ApiRespostaBusca = {
      data: [],
      meta: {
        requestId: 'req-vazio',
        pagina: 1,
        tamanhoPagina: 20,
        totalItens: 0,
        totalPaginas: 0,
        maxPagina: 1000,
        hasLimiteNavegacao: false,
        hasProxima: false,
        situacao: 'SEM_CORRESPONDENCIA',
      },
    };

    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      json: async () => mockVazio,
    });

    const resultado = await buscarServicos('inexistente');
    expect(resultado.data).toHaveLength(0);
    expect(resultado.meta.situacao).toBe('SEM_CORRESPONDENCIA');
  });

  it('deve lançar erro tratado quando backend responder com 422 (termo inválido)', async () => {
    globalThis.fetch = vi.fn().mockResolvedValue({
      ok: false,
      status: 422,
      json: async () => ({
        error: {
          code: 'TERMO_OBRIGATORIO',
          message: 'Informe ao menos uma palavra ou nome para realizar a pesquisa.',
        },
      }),
    });

    await expect(buscarServicos('')).rejects.toThrow('Informe ao menos uma palavra ou nome para realizar a pesquisa.');
  });

  it('deve lançar erro acolhedor quando ocorrer falha de rede ou HTTP 500', async () => {
    globalThis.fetch = vi.fn().mockRejectedValue(new Error('Network request failed'));

    await expect(buscarServicos('cras')).rejects.toThrow(
      'Não foi possível conectar ao serviço de busca no momento.'
    );
  });
});
```

- [ ] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/services/servicoService.test.ts`  
Resultado esperado: FAIL (arquivo `servicoService.ts` ainda não existe).

- [ ] **Step 3: Implement contracts and API client**

1. Atualizar `frontend-web/src/types/service.ts`:
   ```typescript
   export interface OrgaoResumo {
     orgaoId: string;
     nome: string;
     esfera: 'MUNICIPAL' | 'ESTADUAL' | 'FEDERAL' | string;
   }

   export interface ResumoServico {
     servicoId: string;
     versaoPublicadaId: string;
     nome: string;
     explicacaoBreve: string;
     orgao: OrgaoResumo;
     publicadaEm: string;
   }

   export interface MetaBusca {
     requestId: string;
     pagina: number;
     tamanhoPagina: number;
     totalItens: number;
     totalPaginas: number;
     maxPagina: number;
     hasLimiteNavegacao: boolean;
     hasProxima: boolean;
     situacao: 'RESULTADOS' | 'SEM_CORRESPONDENCIA' | string;
   }

   export interface ApiRespostaBusca {
     data: ResumoServico[];
     meta: MetaBusca;
   }

   export interface ApiErroItem {
     field?: string;
     code: string;
     message?: string;
   }

   export interface ApiErro {
     code: string;
     message: string;
     requestId?: string;
     details?: ApiErroItem[];
   }

   export interface ApiErroResponse {
     error: ApiErro;
   }
   ```
2. Criar `frontend-web/src/services/servicoService.ts`:
   - Constrói a URL usando `import.meta.env.VITE_API_BASE_URL || '/api/v1'`
   - Adiciona query params `termo`, `pagina` (default 1) e `tamanhoPagina` (default 20) com `URLSearchParams`
   - Faz o fetch e trata `response.ok`
   - Se status 422: extrai mensagem amigável do JSON de erro ou fallback
   - Se status >= 500 ou falha de rede: lança erro com mensagem amigável ("Não foi possível conectar ao serviço de busca no momento.")

- [ ] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/services/servicoService.test.ts`  
Resultado esperado: PASS com 4 testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/types/service.ts frontend-web/src/services/servicoService.ts frontend-web/src/services/servicoService.test.ts
git commit -m "feat(web): implement search api contracts and service client"
```

---

### Task 4: Componente de Busca Acessível (`SearchBar`)

**Files:**
- Create: `frontend-web/src/components/SearchBar.tsx`
- Create: `frontend-web/src/components/SearchBar.test.tsx`

**Interfaces:**
- Consumes: Handoff v1.1.0 (textos aprovados e medidas de controle)
- Produces: Componente `<SearchBar onSearch={handleSearch} isLoading={boolean} initialTerm={string} />`

- [ ] **Step 1: Write the failing test**

Criar `frontend-web/src/components/SearchBar.test.tsx`:

```typescript
import { render, screen } from '@testing-library/react';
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
    await user.type(input, termoLongo);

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
```

- [ ] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/components/SearchBar.test.tsx`  
Resultado esperado: FAIL (`SearchBar.tsx` não existe).

- [ ] **Step 3: Implement SearchBar component**

Criar `frontend-web/src/components/SearchBar.tsx`:
- Renderiza título `<h1>Encontre um serviço público</h1>` (text-3xl font-bold text-[#1F2933])
- Parágrafo de introdução: "Encontre informações sobre serviços em Aracaju."
- Nota acessível: "Não precisa de cadastro." (text-[#46534F])
- `<form noValidate onSubmit={handleSubmit}>`
- `<label htmlFor="ir-search-web">Qual serviço você procura?</label>` (text-xl font-semibold mb-2 block)
- Linha de busca: flex container (lado a lado desktop, coluna em telas estreitas, gap-3)
- `<input id="ir-search-web" type="search" ... className="min-h-[56px] text-xl p-3 border border-[#7B8985] rounded-[6px] w-full bg-white text-[#1F2933] focus:outline-none focus:ring-3 focus:ring-[#084F4F]" aria-describedby="ir-hint-web ir-error-web" />`
- Botão "Buscar" (ou "Buscando…" quando `isLoading`): `<button type="submit" disabled={isLoading} className="min-h-[56px] min-w-[112px] px-5 py-3 bg-[#0B6B6B] hover:bg-[#084F4F] text-white font-semibold text-lg rounded-[6px] disabled:bg-[#F0F3F2] disabled:text-[#46534F] disabled:cursor-wait">`
- Texto de dica: `<p id="ir-hint-web" className="text-base text-[#46534F] mt-2">Digite o nome ou uma palavra sobre o serviço.</p>`
- Texto de validação: `<p id="ir-error-web" role="alert" className="text-base font-semibold text-[#FF7A5C] mt-2 min-h-[24px]">{validationError}</p>`
- Limpeza automática de erro durante o evento `onChange`.

- [ ] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/components/SearchBar.test.tsx`  
Resultado esperado: PASS com 5 testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/SearchBar.tsx frontend-web/src/components/SearchBar.test.tsx
git commit -m "feat(web): implement accessible SearchBar component"
```

---

### Task 5: Componentes de Card de Serviço e Paginação (`ServiceCard` e `Pagination`)

**Files:**
- Create: `frontend-web/src/components/ServiceCard.tsx`
- Create: `frontend-web/src/components/ServiceCard.test.tsx`
- Create: `frontend-web/src/components/Pagination.tsx`
- Create: `frontend-web/src/components/Pagination.test.tsx`

**Interfaces:**
- Consumes: `ResumoServico` de `types/service.ts`, Tokens e HTML fragment do Handoff v1.1.0
- Produces:
  - `<ServiceCard service={ResumoServico} onSelectService={(id) => void} />`
  - `<Pagination pagina={number} totalPaginas={number} hasProxima={boolean} onPageChange={(page) => void} />`

- [ ] **Step 1: Write the failing tests**

1. Criar `frontend-web/src/components/ServiceCard.test.tsx`:
```typescript
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { ServiceCard } from './ServiceCard';
import type { ResumoServico } from '../types/service';

describe('ServiceCard', () => {
  const mockService: ResumoServico = {
    servicoId: 'srv-cras-01',
    versaoPublicadaId: 'ver-01',
    nome: 'Atendimento no CRAS',
    explicacaoBreve: 'Apoio e acolhimento para famílias em situação de vulnerabilidade.',
    orgao: {
      orgaoId: 'org-semfas',
      nome: 'Prefeitura de Aracaju · SEMFAS',
      esfera: 'MUNICIPAL',
    },
    publicadaEm: '2026-10-14T10:00:00Z',
  };

  it('deve renderizar dados do serviço e botão de detalhes com área de toque >= 48px', async () => {
    const handleSelect = vi.fn();
    const user = userEvent.setup();
    render(<ServiceCard service={mockService} onSelectService={handleSelect} />);

    expect(screen.getByRole('heading', { level: 3, name: 'Atendimento no CRAS' })).toBeInTheDocument();
    expect(screen.getByText(/apoio e acolhimento para famílias/i)).toBeInTheDocument();
    expect(screen.getByText('Prefeitura de Aracaju · SEMFAS')).toBeInTheDocument();

    const button = screen.getByRole('button', { name: 'Ver detalhes do serviço: Atendimento no CRAS' });
    expect(button).toBeInTheDocument();
    expect(button).toHaveClass('min-h-[48px]');

    await user.click(button);
    expect(handleSelect).toHaveBeenCalledWith('srv-cras-01');
  });
});
```

2. Criar `frontend-web/src/components/Pagination.test.tsx`:
```typescript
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
```

- [ ] **Step 2: Run tests to verify they fail**

Executar: `cd frontend-web; npm test src/components/ServiceCard.test.tsx src/components/Pagination.test.tsx`  
Resultado esperado: FAIL (arquivos não existem).

- [ ] **Step 3: Implement ServiceCard and Pagination components**

1. Criar `frontend-web/src/components/ServiceCard.tsx`:
   - `<article className="p-6 mt-4 bg-white border border-[#D7DEDC] rounded-[8px] text-[#1F2933]">`
   - `<h3>{service.nome}</h3>` (text-2xl font-semibold mb-3 leading-snug)
   - `<p className="text-lg leading-relaxed mb-4">{service.explicacaoBreve}</p>`
   - `<p className="text-base text-[#46534F] mb-4">{service.orgao.nome}</p>`
   - `<button type="button" onClick={() => onSelectService(service.servicoId)} aria-label={`Ver detalhes do serviço: ${service.nome}`} className="w-full text-left font-semibold text-lg min-h-[48px] px-4 py-3 rounded-[6px] text-[#084F4F] bg-[#E6F3F1] hover:bg-[#F0F3F2] focus-visible:outline focus-visible:outline-3 focus-visible:outline-[#084F4F]">Ver detalhes do serviço</button>`
2. Criar `frontend-web/src/components/Pagination.tsx`:
   - `<nav className="mt-6" aria-label="Páginas dos resultados">`
   - `<p className="text-lg text-[#46534F] mb-3">Página {pagina} de {totalPaginas}</p>`
   - Botões com classes: `min-h-[48px] px-5 py-3 border border-[#7B8985] rounded-[6px] font-semibold text-lg text-[#0B6B6B] bg-white hover:bg-[#E6F3F1] disabled:bg-[#F0F3F2] disabled:text-[#46534F] disabled:border-[#D7DEDC]`
   - Anterior dispara `onPageChange(pagina - 1)`; Próxima dispara `onPageChange(pagina + 1)`.

- [ ] **Step 4: Run tests to verify they pass**

Executar: `cd frontend-web; npm test src/components/ServiceCard.test.tsx src/components/Pagination.test.tsx`  
Resultado esperado: PASS com todos os testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/ServiceCard.tsx frontend-web/src/components/ServiceCard.test.tsx frontend-web/src/components/Pagination.tsx frontend-web/src/components/Pagination.test.tsx
git commit -m "feat(web): implement ServiceCard and Pagination components"
```

---

### Task 6: Componente de Feedback e Estados da Busca (`SearchFeedback`)

**Files:**
- Create: `frontend-web/src/components/SearchFeedback.tsx`
- Create: `frontend-web/src/components/SearchFeedback.test.tsx`

**Interfaces:**
- Consumes: Estados de interface aprovados em `HANDOFF-ONDA-1.md`
- Produces: `<SearchFeedback status={StatusBusca} termo={string} onRetry={() => void} onGoFirstPage={() => void} />`

- [ ] **Step 1: Write the failing test**

Criar `frontend-web/src/components/SearchFeedback.test.tsx`:

```typescript
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { SearchFeedback } from './SearchFeedback';

describe('SearchFeedback', () => {
  it('deve renderizar mensagem de carregando com texto humano', () => {
    render(<SearchFeedback status="CARREGANDO" />);
    expect(screen.getByText('Buscando serviços. Aguarde um instante…')).toBeInTheDocument();
  });

  it('deve renderizar aviso sem correspondência para busca vazia', () => {
    render(<SearchFeedback status="VAZIO" termo="xyz" />);
    expect(screen.getByRole('heading', { level: 2, name: 'Não encontramos esse serviço' })).toBeInTheDocument();
    expect(screen.getByText(/confira a palavra digitada ou tente uma palavra mais curta/i)).toBeInTheDocument();
  });

  it('deve renderizar aviso de catálogo sem publicação', () => {
    render(<SearchFeedback status="CATALOGO_VAZIO" />);
    expect(screen.getByRole('heading', { level: 2, name: 'Ainda não há serviços publicados' })).toBeInTheDocument();
    expect(screen.getByText(/você pode tentar novamente mais tarde/i)).toBeInTheDocument();
  });

  it('deve renderizar aviso de página fora dos resultados com botão para primeira página', async () => {
    const handleGoFirst = vi.fn();
    const user = userEvent.setup();
    render(<SearchFeedback status="PAGINA_INVALIDA" onGoFirstPage={handleGoFirst} />);

    expect(screen.getByRole('heading', { level: 2, name: 'Esta página não tem mais resultados' })).toBeInTheDocument();
    const btn = screen.getByRole('button', { name: 'Voltar à primeira página' });
    await user.click(btn);
    expect(handleGoFirst).toHaveBeenCalled();
  });

  it('deve renderizar aviso de erro de rede com botão Tentar novamente', async () => {
    const handleRetry = vi.fn();
    const user = userEvent.setup();
    render(<SearchFeedback status="ERRO" onRetry={handleRetry} />);

    expect(screen.getByRole('heading', { level: 2, name: 'Não foi possível buscar agora' })).toBeInTheDocument();
    expect(screen.getByText(/sua busca foi mantida/i)).toBeInTheDocument();

    const btn = screen.getByRole('button', { name: 'Tentar novamente' });
    expect(btn).toHaveClass('min-h-[48px]');
    await user.click(btn);
    expect(handleRetry).toHaveBeenCalled();
  });
});
```

- [ ] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/components/SearchFeedback.test.tsx`  
Resultado esperado: FAIL (`SearchFeedback.tsx` não existe).

- [ ] **Step 3: Implement SearchFeedback component**

Criar `frontend-web/src/components/SearchFeedback.tsx`:
- Tipo de status: `'INICIAL' | 'CARREGANDO' | 'VAZIO' | 'CATALOGO_VAZIO' | 'PAGINA_INVALIDA' | 'ERRO'`
- Retorna `null` quando `status === 'INICIAL'`
- Container do aviso: `<div className="p-5 mt-6 bg-[#F0F3F2] border-l-4 border-[#7B8985] rounded-[6px] text-[#1F2933]">`
- Ícone opcional com `lucide-react` (ex: `Info` com `aria-hidden="true"`)
- Botões de recuperação ("Voltar à primeira página" e "Tentar novamente") estilizados com `min-h-[48px] px-5 py-3 bg-[#0B6B6B] hover:bg-[#084F4F] text-white font-semibold rounded-[6px]`

- [ ] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/components/SearchFeedback.test.tsx`  
Resultado esperado: PASS com 5 testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/SearchFeedback.tsx frontend-web/src/components/SearchFeedback.test.tsx
git commit -m "feat(web): implement SearchFeedback component for all visual states"
```

---

### Task 7: Lista de Serviços e Rodapé Institucional (`ServiceList` e `Footer`)

**Files:**
- Create: `frontend-web/src/components/ServiceList.tsx`
- Create: `frontend-web/src/components/ServiceList.test.tsx`
- Create: `frontend-web/src/components/Footer.tsx`
- Create: `frontend-web/src/components/Footer.test.tsx`

**Interfaces:**
- Consumes: `ResumoServico`, `MetaBusca`, `ServiceCard`, `Pagination`
- Produces:
  - `<ServiceList servicos={ResumoServico[]} meta={MetaBusca} termo={string} onPageChange={(page) => void} onSelectService={(id) => void} />`
  - `<Footer />`

- [ ] **Step 1: Write the failing tests**

1. Criar `frontend-web/src/components/ServiceList.test.tsx`:
```typescript
import { render, screen } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import { ServiceList } from './ServiceList';
import type { ResumoServico, MetaBusca } from '../types/service';

describe('ServiceList', () => {
  const mockServicos: ResumoServico[] = [
    {
      servicoId: 'srv-01',
      versaoPublicadaId: 'v-01',
      nome: 'Atendimento no CRAS',
      explicacaoBreve: 'Apoio a famílias.',
      orgao: { orgaoId: 'org-1', nome: 'SEMFAS', esfera: 'MUNICIPAL' },
      publicadaEm: '2026-10-14T10:00:00Z',
    },
    {
      servicoId: 'srv-02',
      versaoPublicadaId: 'v-02',
      nome: 'Cartão do Idoso',
      explicacaoBreve: 'Gratuidade no transporte público.',
      orgao: { orgaoId: 'org-2', nome: 'SMTT', esfera: 'MUNICIPAL' },
      publicadaEm: '2026-10-14T10:00:00Z',
    },
  ];

  const mockMeta: MetaBusca = {
    requestId: 'req-1',
    pagina: 1,
    tamanhoPagina: 20,
    totalItens: 2,
    totalPaginas: 1,
    maxPagina: 1000,
    hasLimiteNavegacao: false,
    hasProxima: false,
    situacao: 'RESULTADOS',
  };

  it('deve renderizar total de serviços encontrados, termo buscado e lista de cards', () => {
    render(
      <ServiceList
        servicos={mockServicos}
        meta={mockMeta}
        termo="cras"
        onPageChange={vi.fn()}
        onSelectService={vi.fn()}
      />
    );

    const heading = screen.getByRole('heading', { level: 2, name: '2 serviços encontrados' });
    expect(heading).toBeInTheDocument();
    expect(heading).toHaveAttribute('tabIndex', '-1');

    expect(screen.getByText('Resultados para “cras”')).toBeInTheDocument();
    expect(screen.getByText('Atendimento no CRAS')).toBeInTheDocument();
    expect(screen.getByText('Cartão do Idoso')).toBeInTheDocument();
  });
});
```

2. Criar `frontend-web/src/components/Footer.test.tsx`:
```typescript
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
```

- [ ] **Step 2: Run tests to verify they fail**

Executar: `cd frontend-web; npm test src/components/ServiceList.test.tsx src/components/Footer.test.tsx`  
Resultado esperado: FAIL (arquivos não existem).

- [ ] **Step 3: Implement ServiceList and Footer components**

1. Criar `frontend-web/src/components/ServiceList.tsx`:
   - Renders header `<div className="mt-8">`
   - `<h2 id="ir-results-title" tabIndex={-1} className="text-2xl font-semibold text-[#1F2933] focus:outline-none focus:ring-3 focus:ring-[#084F4F] focus:rounded-[4px]">{meta.totalItens} {meta.totalItens === 1 ? 'serviço encontrado' : 'serviços encontrados'}</h2>`
   - `<p className="text-lg text-[#46534F] mt-1 mb-4">Resultados para “{termo}”</p>`
   - Lista `<div className="space-y-4">` com map de `servicos` renderizando `<ServiceCard />`
   - Se `meta.totalPaginas > 1`, renderiza `<Pagination />`
2. Criar `frontend-web/src/components/Footer.tsx`:
   - `<footer className="py-6 px-4 bg-[#F0F3F2] border-t border-[#D7DEDC] text-center text-lg text-[#46534F] mt-auto">`
   - "O InformAju reúne orientações. O atendimento é feito pelo órgão responsável."

- [ ] **Step 4: Run tests to verify they pass**

Executar: `cd frontend-web; npm test src/components/ServiceList.test.tsx src/components/Footer.test.tsx`  
Resultado esperado: PASS com todos os testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/ServiceList.tsx frontend-web/src/components/ServiceList.test.tsx frontend-web/src/components/Footer.tsx frontend-web/src/components/Footer.test.tsx
git commit -m "feat(web): implement ServiceList and Footer components"
```

---

### Task 8: Integração na Tela Principal (`App.tsx`), Gestão de Foco e Testes de Fluxo

**Files:**
- Modify: `frontend-web/src/App.tsx`
- Create: `frontend-web/src/App.test.tsx`

**Interfaces:**
- Consumes: `Header`, `SearchBar`, `SearchFeedback`, `ServiceList`, `Footer`, `buscarServicos`
- Produces: Aplicação completa da Tela de Busca Web da Onda 1 (Issue #8).

- [ ] **Step 1: Write the failing integration test**

Criar `frontend-web/src/App.test.tsx`:

```typescript
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { App } from './App';
import * as servicoService from './services/servicoService';
import type { ApiRespostaBusca } from './types/service';

describe('App - Integração da Tela de Busca', () => {
  beforeEach(() => {
    vi.restoreAllMocks();
  });

  const mockResposta: ApiRespostaBusca = {
    data: [
      {
        servicoId: 'srv-cras-01',
        versaoPublicadaId: 'v-01',
        nome: 'Atendimento Social no CRAS',
        explicacaoBreve: 'Apoio para famílias em vulnerabilidade social.',
        orgao: {
          orgaoId: 'org-semfas',
          nome: 'Prefeitura de Aracaju · SEMFAS',
          esfera: 'MUNICIPAL',
        },
        publicadaEm: '2026-10-14T10:00:00Z',
      },
    ],
    meta: {
      requestId: 'req-01',
      pagina: 1,
      tamanhoPagina: 20,
      totalItens: 1,
      totalPaginas: 1,
      maxPagina: 1000,
      hasLimiteNavegacao: false,
      hasProxima: false,
      situacao: 'RESULTADOS',
    },
  };

  it('deve realizar busca com sucesso, renderizar lista e mover foco para o resultado', async () => {
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue(mockResposta);
    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');

    const btnBuscar = screen.getByRole('button', { name: /buscar/i });
    await user.click(btnBuscar);

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' })).toBeInTheDocument();
    });

    expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    // Foco movido para o título de resultados
    expect(screen.getByRole('heading', { level: 2, name: '1 serviço encontrado' })).toHaveFocus();
  });

  it('deve exibir mensagem de sem correspondência quando API retornar lista vazia', async () => {
    vi.spyOn(servicoService, 'buscarServicos').mockResolvedValue({
      data: [],
      meta: {
        requestId: 'req-vazio',
        pagina: 1,
        tamanhoPagina: 20,
        totalItens: 0,
        totalPaginas: 0,
        maxPagina: 1000,
        hasLimiteNavegacao: false,
        hasProxima: false,
        situacao: 'SEM_CORRESPONDENCIA',
      },
    });

    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'naoexiste');
    await user.click(screen.getByRole('button', { name: /buscar/i }));

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: 'Não encontramos esse serviço' })).toBeInTheDocument();
    });
  });

  it('deve exibir aviso de erro de rede e permitir nova tentativa mantendo termo', async () => {
    const buscarSpy = vi.spyOn(servicoService, 'buscarServicos')
      .mockRejectedValueOnce(new Error('Falha de conexão'))
      .mockResolvedValueOnce(mockResposta);

    const user = userEvent.setup();
    render(<App />);

    const input = screen.getByLabelText(/qual serviço você procura\?/i);
    await user.type(input, 'CRAS');
    await user.click(screen.getByRole('button', { name: /buscar/i }));

    await waitFor(() => {
      expect(screen.getByRole('heading', { level: 2, name: 'Não foi possível buscar agora' })).toBeInTheDocument();
    });

    // Clicar em Tentar novamente
    const btnTentar = screen.getByRole('button', { name: 'Tentar novamente' });
    await user.click(btnTentar);

    await waitFor(() => {
      expect(screen.getByText('Atendimento Social no CRAS')).toBeInTheDocument();
    });

    expect(buscarSpy).toHaveBeenCalledTimes(2);
  });
});
```

- [ ] **Step 2: Run test to verify it fails**

Executar: `cd frontend-web; npm test src/App.test.tsx`  
Resultado esperado: FAIL (App.tsx ainda está na versão de scaffold de boas-vindas).

- [ ] **Step 3: Implement App orchestration**

Atualizar `frontend-web/src/App.tsx`:
- Estado da tela:
  - `termoAtivo`: string
  - `paginaAtual`: number
  - `status`: `'INICIAL' | 'CARREGANDO' | 'RESULTADOS' | 'VAZIO' | 'CATALOGO_VAZIO' | 'PAGINA_INVALIDA' | 'ERRO'`
  - `resultado`: `ApiRespostaBusca | null`
  - `mensagemAviso`: string
- Função `executarBusca(termo: string, pagina = 1)`:
  - Define status `'CARREGANDO'`
  - Invoca `buscarServicos(termo, pagina)`
  - Analisa retorno da API conforme ADR-021:
    - Se `data.length > 0`: status `'RESULTADOS'`
    - Se `data.length === 0`:
      - Se `meta.situacao === 'SEM_CORRESPONDENCIA'`: status `'VAZIO'`
      - Se `meta.totalItens === 0 && !termo`: status `'CATALOGO_VAZIO'`
      - Se `pagina > 1`: status `'PAGINA_INVALIDA'`
  - Em caso de exceção de rede: status `'ERRO'`
  - Após atualização do estado, aciona `requestAnimationFrame` para focar o título `h2` dos resultados (`#ir-results-title`) ou mensagem de aviso.
- Elemento de anúncio para leitores de tela:
  `<div className="sr-only" role="status" aria-live="polite" aria-atomic="true">{anuncioAcessivel}</div>`
- Estrutura da página:
  `<div className="min-h-screen flex flex-col bg-[#F7FAF9] text-[#1F2933]">`
  `<Header />`
  `<main className="flex-1 max-w-4xl mx-auto px-4 sm:px-7 py-9 w-full" id="conteudo-principal">`
  `<SearchBar onSearch={(t) => executarBusca(t, 1)} isLoading={status === 'CARREGANDO'} initialTerm={termoAtivo} />`
  `<SearchFeedback status={status} termo={termoAtivo} onRetry={() => executarBusca(termoAtivo, paginaAtual)} onGoFirstPage={() => executarBusca(termoAtivo, 1)} />`
  `{status === 'RESULTADOS' && resultado && (<ServiceList servicos={resultado.data} meta={resultado.meta} termo={termoAtivo} onPageChange={(p) => executarBusca(termoAtivo, p)} onSelectService={handleSelectService} />)}`
  `</main>`
  `<Footer />`
  `</div>`

- [ ] **Step 4: Run test to verify it passes**

Executar: `cd frontend-web; npm test src/App.test.tsx`  
Resultado esperado: PASS com 3 testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/App.tsx frontend-web/src/App.test.tsx
git commit -m "feat(web): integrate search screen flow and keyboard focus management"
```

---

### Task 9: Verificação Completa da Suite e Build de Produção

**Files:**
- N/A (Verificação de regressão e build)

**Interfaces:**
- Consumes: Todo o código e testes produzidos nas Tasks 1 a 8
- Produces: Relatório 100% verde de testes unitários (`npm test`) e build limpo do TypeScript/Vite (`npm run build`).

- [ ] **Step 1: Run complete test suite**

Executar: `cd frontend-web; npm test`  
Resultado esperado: 100% de aprovação em todos os arquivos de teste:
- `src/setupTests.test.ts`
- `src/components/Header.test.tsx`
- `src/services/servicoService.test.ts`
- `src/components/SearchBar.test.tsx`
- `src/components/ServiceCard.test.tsx`
- `src/components/Pagination.test.tsx`
- `src/components/SearchFeedback.test.tsx`
- `src/components/ServiceList.test.tsx`
- `src/components/Footer.test.tsx`
- `src/App.test.tsx`

- [ ] **Step 2: Run production build and typecheck**

Executar: `cd frontend-web; npm run build`  
Resultado esperado: Build do Vite e TypeScript concluídos com código de saída 0 e arquivos gerados em `dist/`.

- [ ] **Step 3: Verification commit if any build adjustments needed**

```bash
git status
# Se houver ajustes
git commit -m "chore(web): ensure clean production build for search screen"
```
