# Issue #46: Web — Exploração por Categorias e Orientação em Linguagem Simples em React 19 (`O5-02`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar na aplicação Frontend Web do InformAju a exploração e navegação acessível por categorias cidadãs (`MVP-13`: `ListaCategorias`, botões $\ge 48\text{px}$, contagem, filtragem combinada com termo e preservação de filtro ao navegar para detalhes e voltar) e o painel de orientação em linguagem simples sob demanda (`MVP-12`: `OrientacaoLinguagemSimples` em `DetalheServicoPage`, botão $\ge 48\text{px}$, `aria-busy`, resumo, passos, documentos, pontos de atenção, links de fontes oficiais e aviso de transparência distinguindo IA de fallback estruturado), cumprindo integralmente os critérios `CT-O5-07` e `CT-O5-08`.

**Architecture:** Frontend SPA em React 19 / TypeScript / Vite / Tailwind CSS com foco em ergonomia 50+ (Silver Economy / WCAG AA). A camada de serviços (`servicoService.ts`) consome os contratos da Onda 5 (`GET /api/v1/categorias`, `GET /api/v1/servicos?categoria=...` e `POST /api/v1/servicos/{id}/linguagem-simples`). O componente `ListaCategorias` é incorporado à tela inicial de busca sob a seção *"Explorar por assunto"*, permitindo filtrar sem digitar termo ou refinar a busca textual, mantendo o estado no retorno dos detalhes. Na tela `DetalheServicoPage`, o componente `OrientacaoLinguagemSimples` é acionado sob demanda por botão acolhedor, exibindo explicação cidadã sem jargões e distinguindo transparentemente assistência de IA (`GEMINI_AI`) de resumo estruturado (`FALLBACK_ESTRUTURADO`), mantendo acesso direto e seguro às fontes oficiais.

**Tech Stack:** React 19, TypeScript 5.7+, Tailwind CSS 3.4+, Lucide React (ícones), Vitest / Testing Library / jsdom.

**Spec:**
- `docs/tasks/ISSUES-ONDA-5.md` (Issue #46 — `O5-02`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md` (v1.0.0 — Seções 2, 3 e 4)
- `docs/design/HANDOFF-ONDA-5.md` (v1.0.0 — Seções 1 e 2)
- `docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md` (v1.0.0 — Seções 2.2 e 3)
- `.agent/skills/acessibilidade-50-mais/SKILL.md` (Alvos $\ge 48\text{px}$, contraste WCAG AA, Source Sans 3, feedback claro)

---

## Global Constraints

- **Alvos mínimos de clique e toque $\ge 48\text{px}$ (WCAG AA / 50+):** Todos os botões interativos (chips de categorias, botão de limpar filtro, botão *"Explicar em linguagem mais simples"*, botão de ocultar, links oficiais e botões de nova tentativa) DEVEM ter altura mínima de `48px` (`min-h-[48px]`), padding generoso e anel de foco visível (`focus:ring-3 focus:ring-[#084F4F]`).
- **Retrocompatibilidade estrita das assinaturas legadas (ADR-021):** A função `buscarServicos(termo: string, pagina?: number, tamanhoPagina?: number, categoria?: string)` deve continuar funcionando para chamadas existentes com apenas `termo`, sem quebrar os 120 testes já existentes.
- **Distinção clara e aviso de transparência (`MVP-12` / ADR-029):** O painel de orientação simplificada NUNCA deve ser confundido com o texto oficial do órgão. Deve exibir badge *"Orientação em linguagem simples"* e o parágrafo `avisoTransparencia` retornado pela API, informando explicitamente se veio de IA (`GEMINI_AI`) ou resumo estruturado (`FALLBACK_ESTRUTURADO`).
- **Links oficiais seguros com indicação de nova aba (ADR-021 / WCAG AA):** Links para `fontesOficiais` devem abrir em nova aba (`target="_blank" rel="noopener noreferrer"`) com indicação auditiva e textual clara (ex.: `(abre em nova aba)` e ícone `ExternalLink aria-hidden="true"`).
- **Preservação de contexto e foco ao navegar e voltar (`CT-O5-07`):** Ao selecionar uma categoria, abrir um serviço da lista e clicar em *"Voltar aos resultados"*, a categoria ativa, a página, os resultados exibidos e o foco no card do serviço que foi aberto DEVEM ser preservados.
- **Resiliência a telas pequenas (320px @ 200% zoom):** Nenhum card, chip ou lista pode provocar scroll horizontal ou truncar textos essenciais com reticências.

---

## Review Focus

1. **Seleção de categoria sem termo vs termo sem categoria vs ambos combinados (`CT-O5-07`):** Clicar em uma categoria (ex.: "Saúde") deve listar os serviços daquela categoria imediatamente sem exigir digitação na barra de busca; digitar termo deve buscar pelo termo na categoria ativa; limpar a categoria deve manter o termo ou voltar ao estado inicial sem erros.
2. **Preservação de categoria e foco ao voltar de detalhes (`CT-O5-07`):** Abrir detalhes de um serviço filtrado por categoria e acionar *"Voltar aos resultados"* deve manter o chip da categoria selecionado (`aria-pressed="true"`), o banner de categoria ativa visível, a lista inalterada e devolver o foco ao botão do card recém-visitado (`btn-detalhes-{id}`).
3. **Acionamento sob demanda de linguagem simples e estado de carregamento acessível (`CT-O5-08`):** O painel de linguagem simples não carrega automaticamente; ao ser clicado, o botão acionador exibe estado ocupado com `aria-busy="true"` e texto calmo *"Preparando explicação mais simples..."* sem travar a interface.
4. **Diferenciação visual e semântica entre `GEMINI_AI` e `FALLBACK_ESTRUTURADO` (`CT-O5-08`):** Respostas com `origem: "FALLBACK_ESTRUTURADO"` devem renderizar o aviso amigável de catálogo oficial da mesma forma harmoniosa que `GEMINI_AI`, mantendo os blocos estruturados (passos, documentos, pontos de atenção) e fontes oficiais do banco.
5. **Tratamento resiliente de erros em linguagem simples (404, 429 e rede):** Se a requisição de simplificação falhar, exibir mensagem acolhedora sem jargões com botão de tentar novamente $\ge 48\text{px}$, sem quebrar os outros blocos da página de detalhes.

---

## File Structure

```text
frontend-web/src/
├── types/
│   ├── service.ts                                # [Modify] Tipos CategoriaResumo, ListaCategoriasResponse, FonteOficialSimples, OrientacaoLinguagemSimplesResponse e extensão de ResumoServico/DetalheServico
│   └── service.test.ts                           # [Modify] Testes de tipagem e constratos da Onda 5
├── services/
│   ├── servicoService.ts                         # [Modify] Métodos listarCategorias, extensão de buscarServicos com categoria e obterOrientacaoLinguagemSimples
│   └── servicoService.test.ts                    # [Modify] Testes unitários para listarCategorias, busca com categoria e obterOrientacaoLinguagemSimples
├── components/
│   ├── ServiceCard.tsx                           # [Modify] Exibir badge acessível da categoria quando presente
│   ├── ServiceCard.test.tsx                      # [Modify] Testar renderização do badge de categoria no card
│   ├── busca/
│   │   ├── ListaCategorias.tsx                   # [Create] Componente de exploração e filtro por categorias (chips >= 48px, aria-pressed, contagem)
│   │   └── ListaCategorias.test.tsx              # [Create] Testes unitários do componente ListaCategorias
│   └── detalhes/
│       ├── OrientacaoLinguagemSimples.tsx        # [Create] Painel de orientação sob demanda (resumo, público, passos, docs, atenção, fontes, transparência)
│       └── OrientacaoLinguagemSimples.test.tsx   # [Create] Testes unitários do componente OrientacaoLinguagemSimples
├── pages/
│   ├── DetalheServicoPage.tsx                    # [Modify] Integrar OrientacaoLinguagemSimples abaixo da explicação oficial e badge da categoria no header
│   └── DetalheServicoPage.test.tsx               # [Modify] Testes de integração do painel de linguagem simples na página de detalhes
├── App.tsx                                       # [Modify] Integrar ListaCategorias, estado categoriaAtiva, banner de limpeza e preservação de filtro/foco ao voltar
└── App.test.tsx                                  # [Modify] Testes ponta a ponta de exploração por categorias (CT-O5-07)
```

---

## Task Decomposition

### Task 1: Contratos TypeScript e Extensão dos DTOs (`src/types/service.ts`)

**Files:**
- Modify: `frontend-web/src/types/service.ts:1-190`
- Modify: `frontend-web/src/types/service.test.ts:1-70`

**Interfaces:**
- Produces: `CategoriaResumo { slug: string; nome: string; descricao: string; totalServicos: number; }`
- Produces: `ListaCategoriasResponse { categorias: CategoriaResumo[]; }`
- Produces: `OrigemLinguagemSimples = 'GEMINI_AI' | 'FALLBACK_ESTRUTURADO'`
- Produces: `FonteOficialSimples { referenciaId: string; titulo: string; orgaoNome: string; urlOficial: string; }`
- Produces: `OrientacaoLinguagemSimplesResponse` (record completo do contrato `MVP-12`)
- Produces: `ResumoServico` e `DetalheServico` estendidos com `categoriaSlug?: string | null;` e `categoriaNome?: string | null;`

- [ ] **Step 1: Escrever testes unitários em `frontend-web/src/types/service.test.ts` cobrindo os novos tipos da Onda 5**

Adicionar testes em `service.test.ts` validando instanciação e propriedades obrigatórias de `CategoriaResumo`, `ListaCategoriasResponse`, `OrientacaoLinguagemSimplesResponse`, além de `categoriaSlug` e `categoriaNome` em `ResumoServico` e `DetalheServico`.

- [ ] **Step 2: Executar testes de tipos para verificar a falha**

Run: `cd frontend-web && npx vitest run src/types/service.test.ts`  
Expected: FAIL com erros de tipo TypeScript ou compilação por falta dos novos tipos.

- [ ] **Step 3: Implementar os novos tipos em `frontend-web/src/types/service.ts`**

Adicionar ao `service.ts`:
```typescript
export interface CategoriaResumo {
  slug: string;
  nome: string;
  descricao: string;
  totalServicos: number;
}

export interface ListaCategoriasResponse {
  categorias: CategoriaResumo[];
}

export type OrigemLinguagemSimples = 'GEMINI_AI' | 'FALLBACK_ESTRUTURADO';

export interface FonteOficialSimples {
  referenciaId: string;
  titulo: string;
  orgaoNome: string;
  urlOficial: string;
}

export interface OrientacaoLinguagemSimplesResponse {
  servicoId: string;
  servicoNome: string;
  resumoSimples: string;
  paraQuemServe: string;
  passosPrincipais: string[];
  documentosPrincipais: string[];
  pontosDeAtencao: string[];
  fontesOficiais: FonteOficialSimples[];
  avisoTransparencia: string;
  origem: OrigemLinguagemSimples;
}
```
E estender `ResumoServico` e `DetalheServico` com:
```typescript
categoriaSlug?: string | null;
categoriaNome?: string | null;
```

- [ ] **Step 4: Executar testes de tipos para verificar o sucesso**

Run: `cd frontend-web && npx vitest run src/types/service.test.ts`  
Expected: PASS com 100% de sucesso.

- [ ] **Step 5: Commit da Task 1**

```bash
git add frontend-web/src/types/service.ts frontend-web/src/types/service.test.ts
git commit -m "feat(web): adicionar contratos typescript da onda 5 para categorias e linguagem simples"
```

---

### Task 2: Camada de Serviço — `listarCategorias`, `buscarServicos` com categoria e `obterOrientacaoLinguagemSimples`

**Files:**
- Modify: `frontend-web/src/services/servicoService.ts:1-192`
- Modify: `frontend-web/src/services/servicoService.test.ts:1-250`

**Interfaces:**
- Consumes: Tipos de `src/types/service.ts`
- Produces: `listarCategorias(): Promise<CategoriaResumo[]>`
- Produces: `buscarServicos(termo: string, pagina?: number, tamanhoPagina?: number, categoria?: string): Promise<ApiRespostaBusca>`
- Produces: `obterOrientacaoLinguagemSimples(servicoId: string): Promise<OrientacaoLinguagemSimplesResponse>`

- [ ] **Step 1: Escrever testes unitários em `src/services/servicoService.test.ts`**

Adicionar testes em `servicoService.test.ts`:
1. `listarCategorias`:
   - Faz GET em `/api/v1/categorias` com header `Accept: application/json` e retorna `CategoriaResumo[]`.
   - Lança erro amigável em caso de falha de conexão ou HTTP 500.
2. `buscarServicos` com parâmetro `categoria`:
   - Quando `categoria` é fornecida, anexa `&categoria=saude` na query string.
   - Quando `termo` está vazio mas `categoria` está preenchida, não deve falhar client-side e deve disparar `GET /api/v1/servicos?pagina=1&tamanhoPagina=20&categoria=saude`.
   - Preserva comportamento existente quando `categoria` é omitida.
3. `obterOrientacaoLinguagemSimples`:
   - Faz POST em `/api/v1/servicos/{servicoId}/linguagem-simples` com header `Accept: application/json`.
   - Retorna o objeto `OrientacaoLinguagemSimplesResponse` em caso de HTTP 200.
   - Lança `ServicoNaoDisponivelError` quando resposta for HTTP 404 ou 400.
   - Lança `LimiteRequisicoesError` quando resposta for HTTP 429.
   - Lança erro genérico amigável em erro de conexão de rede.

- [ ] **Step 2: Executar testes de serviço para verificar as falhas**

Run: `cd frontend-web && npx vitest run src/services/servicoService.test.ts`  
Expected: FAIL indicando que `listarCategorias` e `obterOrientacaoLinguagemSimples` não existem e que `buscarServicos` não aceita categoria.

- [ ] **Step 3: Implementar os métodos em `src/services/servicoService.ts`**

1. Atualizar assinatura de `buscarServicos`:
```typescript
export async function buscarServicos(
  termo: string,
  pagina = 1,
  tamanhoPagina = 20,
  categoria?: string
): Promise<ApiRespostaBusca> {
  const params = new URLSearchParams();
  if (termo && termo.trim()) {
    params.set('termo', termo.trim());
  }
  params.set('pagina', String(pagina));
  params.set('tamanhoPagina', String(tamanhoPagina));
  if (categoria && categoria.trim()) {
    params.set('categoria', categoria.trim().toLowerCase());
  }

  const url = `${API_BASE_URL}/servicos?${params.toString()}`;
  // ... tratamento existente ...
}
```
2. Implementar `listarCategorias`:
```typescript
export async function listarCategorias(): Promise<CategoriaResumo[]> {
  const url = `${API_BASE_URL}/categorias`;
  let response: Response;
  try {
    response = await fetch(url, {
      method: 'GET',
      headers: { Accept: 'application/json' },
    });
  } catch {
    throw new Error('Não foi possível carregar as categorias no momento.');
  }

  if (!response.ok) {
    throw new Error('Não foi possível carregar as categorias no momento.');
  }

  const envelope = (await response.json()) as ApiEnvelope<ListaCategoriasResponse>;
  return envelope?.data?.categorias ?? [];
}
```
3. Implementar `obterOrientacaoLinguagemSimples`:
```typescript
export async function obterOrientacaoLinguagemSimples(
  servicoId: string
): Promise<OrientacaoLinguagemSimplesResponse> {
  if (!servicoId || !servicoId.trim()) {
    throw new ServicoNaoDisponivelError();
  }

  const url = `${API_BASE_URL}/servicos/${encodeURIComponent(servicoId.trim())}/linguagem-simples`;
  let response: Response;
  try {
    response = await fetch(url, {
      method: 'POST',
      headers: { Accept: 'application/json' },
    });
  } catch {
    throw new Error('Não foi possível carregar a explicação simplificada no momento.');
  }

  if (response.status === 404 || response.status === 400) {
    throw new ServicoNaoDisponivelError();
  }
  if (response.status === 429) {
    throw new LimiteRequisicoesError();
  }
  if (!response.ok) {
    throw new Error('Não foi possível carregar a explicação simplificada no momento.');
  }

  const envelope = (await response.json()) as ApiEnvelope<OrientacaoLinguagemSimplesResponse>;
  if (!envelope || !envelope.success || !envelope.data) {
    throw new Error('Não foi possível carregar a explicação simplificada no momento.');
  }
  return envelope.data;
}
```

- [ ] **Step 4: Executar testes de serviço para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/services/servicoService.test.ts`  
Expected: PASS com 100% de sucesso.

- [ ] **Step 5: Commit da Task 2**

```bash
git add frontend-web/src/services/servicoService.ts frontend-web/src/services/servicoService.test.ts
git commit -m "feat(web): implementar listarCategorias, suporte a categoria em buscarServicos e obterOrientacaoLinguagemSimples"
```

---

### Task 3: Componente `ListaCategorias` (`MVP-13`)

**Files:**
- Create: `frontend-web/src/components/busca/ListaCategorias.tsx`
- Create: `frontend-web/src/components/busca/ListaCategorias.test.tsx`

**Interfaces:**
- Consumes: `CategoriaResumo` de `src/types/service.ts`, `listarCategorias` de `src/services/servicoService.ts`
- Produces: `ListaCategoriasProps { categoriaAtiva: string | null; onSelectCategoria: (slug: string) => void; onLimparCategoria: () => void; }`
- Produces: Componente React acessível com botões $\ge 48\text{px}$, `aria-pressed`, contagem de serviços, banner ativo de filtro e estado de carregamento calmo.

- [ ] **Step 1: Escrever testes unitários em `src/components/busca/ListaCategorias.test.tsx`**

Testes cobrindo:
1. Renderização das categorias com nome e contagem (`3 serviços` ou `1 serviço`).
2. Todos os botões de categoria possuem altura mínima de 48px (`min-h-[48px]`), foco visível e `aria-pressed="false"` por padrão.
3. Ao clicar em uma categoria, dispara `onSelectCategoria(slug)` e aplica `aria-pressed="true"` com estilo destacado (`bg-[#084F4F] text-white`).
4. Quando `categoriaAtiva` está definida, exibe banner acessível informando *"Mostrando serviços de: [Nome da Categoria]"* e botão *"Ver todas as categorias / Limpar filtro"* ($\ge 48\text{px}$).
5. Clicar em *"Ver todas as categorias / Limpar filtro"* dispara `onLimparCategoria()`.
6. Lida com erro no carregamento exibindo aviso discreto sem quebrar a tela de busca.

- [ ] **Step 2: Executar o teste para verificar a falha**

Run: `cd frontend-web && npx vitest run src/components/busca/ListaCategorias.test.tsx`  
Expected: FAIL porque o arquivo ainda não existe.

- [ ] **Step 3: Implementar `src/components/busca/ListaCategorias.tsx`**

Implementar o componente:
- Cabeçalho de seção: `<section aria-labelledby="titulo-categorias" className="mt-6 mb-4">`
- Título: `<h2 id="titulo-categorias" className="text-xl font-bold text-[#1F2933] mb-3">Explorar por assunto</h2>`
- Grid/flex com botões:
  - Altura mínima `min-h-[48px]`, padding `px-4 py-3`, borda arredondada `rounded-[8px]`.
  - Estilo não-selecionado: `bg-white border-[#CBD5E1] text-[#1E2933] hover:border-[#084F4F] hover:bg-[#F0FDF4]`.
  - Estilo selecionado: `bg-[#084F4F] border-[#084F4F] text-white shadow-xs`.
  - Nome em `font-semibold text-lg`, contagem em `text-sm opacity-90`.
- Se `categoriaAtiva` estiver preenchida:
  - Banner calmo: fundo `#E6F3F1`, borda `#084F4F`, texto `#084F4F`, com botão *"Ver todas as categorias"* (`min-h-[48px] px-4 py-2 rounded-[6px] bg-[#084F4F] text-white font-semibold`).

- [ ] **Step 4: Executar testes de `ListaCategorias` para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/components/busca/ListaCategorias.test.tsx`  
Expected: PASS com 100% de sucesso.

- [ ] **Step 5: Commit da Task 3**

```bash
git add frontend-web/src/components/busca/ListaCategorias.tsx frontend-web/src/components/busca/ListaCategorias.test.tsx
git commit -m "feat(web): implementar componente ListaCategorias para navegacao por categorias"
```

---

### Task 4: Componente `OrientacaoLinguagemSimples` (`MVP-12`)

**Files:**
- Create: `frontend-web/src/components/detalhes/OrientacaoLinguagemSimples.tsx`
- Create: `frontend-web/src/components/detalhes/OrientacaoLinguagemSimples.test.tsx`

**Interfaces:**
- Consumes: `obterOrientacaoLinguagemSimples` de `src/services/servicoService.ts`, tipos de `src/types/service.ts`
- Produces: `OrientacaoLinguagemSimplesProps { servicoId: string; servicoNome: string; }`
- Produces: Componente React com botão acionador $\ge 48\text{px}$, `aria-busy`, resumo, público, passos numerados, documentos com bullets, pontos de atenção (`#FFF8EB`), links oficiais seguros (`target="_blank"`) e aviso de transparência.

- [ ] **Step 1: Escrever testes unitários em `src/components/detalhes/OrientacaoLinguagemSimples.test.tsx`**

Testes cobrindo:
1. Renderiza inicialmente apenas o botão acionador *"Explicar em linguagem mais simples"* com área $\ge 48\text{px}$.
2. Ao clicar, exibe estado de carregamento com `aria-busy="true"`, `role="status"` e texto *"Preparando explicação mais simples..."*.
3. Ao resolver com sucesso:
   - Exibe badge/etiqueta *"Orientação em linguagem simples"*.
   - Exibe `resumoSimples` sob a seção "Em resumo".
   - Exibe `paraQuemServe` sob a seção "Para quem serve".
   - Exibe `passosPrincipais` como lista ordenada (`<ol>`).
   - Exibe `documentosPrincipais` como lista com marcadores (`<ul>`).
   - Exibe `pontosDeAtencao` dentro de caixa suave `#FFF8EB` com borda âmbar `#D97706`.
   - Exibe `fontesOficiais` com links seguros (`target="_blank" rel="noopener noreferrer"`) e aviso de nova aba.
   - Exibe `avisoTransparencia` distinguindo a orientação da fonte oficial.
   - Permite ocultar a explicação através do botão *"Ocultar explicação simples"*.
4. Ao falhar a requisição: exibe mensagem acolhedora sem jargão e botão *"Tentar novamente"*.

- [ ] **Step 2: Executar testes para verificar a falha**

Run: `cd frontend-web && npx vitest run src/components/detalhes/OrientacaoLinguagemSimples.test.tsx`  
Expected: FAIL porque o componente ainda não existe.

- [ ] **Step 3: Implementar `src/components/detalhes/OrientacaoLinguagemSimples.tsx`**

Implementar o componente conforme as diretrizes do `HANDOFF-ONDA-5.md` e `acessibilidade-50-mais`:
- Botão acionador:
  ```tsx
  <button
    type="button"
    onClick={carregarExplicacao}
    aria-expanded={expandido}
    className="inline-flex items-center gap-2 font-semibold text-lg min-h-[48px] px-5 py-3 rounded-[8px] bg-[#E6F3F1] border border-[#0D6E6E] text-[#084F4F] hover:bg-[#D1EBE7] focus:outline-none focus:ring-3 focus:ring-[#084F4F] transition-colors"
  >
    <BookOpen className="w-5 h-5 shrink-0" aria-hidden="true" />
    <span>Explicar em linguagem mais simples</span>
  </button>
  ```
- Painel expandido: fundo `#E6F3F1`, borda lateral esquerda de `4px` `#0D6E6E`, cantos arredondados, padding `p-6`.
- Badge: `bg-[#0D6E6E] text-white text-sm font-semibold px-3 py-1 rounded-[4px] inline-block mb-3`.
- Botão recolher: *"Ocultar explicação simples"* com `min-h-[48px]`.
- Seções bem estruturadas:
  - `<h3 className="text-xl font-bold text-[#1F2933]">Em resumo</h3>`
  - `<h3 className="text-xl font-bold text-[#1F2933]">Para quem serve</h3>`
  - `<h3 className="text-xl font-bold text-[#1F2933]">O que você precisa fazer</h3>` (`<ol className="list-decimal pl-6 space-y-2">`)
  - `<h3 className="text-xl font-bold text-[#1F2933]">Documentos necessários</h3>` (`<ul className="list-disc pl-6 space-y-2">`)
  - Caixa de atenção: `bg-[#FFF8EB] border-l-4 border-[#D97706] p-4 rounded-r-[6px]` com `AlertTriangle` e lista de `pontosDeAtencao`.
  - Fontes oficiais com link seguro e ícone `ExternalLink`.
  - Nota de transparência: `<p className="text-sm text-[#46534F] italic border-t border-[#CBD5E1] pt-3">{dados.avisoTransparencia}</p>`.

- [ ] **Step 4: Executar testes de `OrientacaoLinguagemSimples` para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/components/detalhes/OrientacaoLinguagemSimples.test.tsx`  
Expected: PASS com 100% de sucesso.

- [ ] **Step 5: Commit da Task 4**

```bash
git add frontend-web/src/components/detalhes/OrientacaoLinguagemSimples.tsx frontend-web/src/components/detalhes/OrientacaoLinguagemSimples.test.tsx
git commit -m "feat(web): implementar componente OrientacaoLinguagemSimples com salvaguarda e acessibilidade 50+"
```

---

### Task 5: Integração em `ServiceCard` e `DetalheServicoPage`

**Files:**
- Modify: `frontend-web/src/components/ServiceCard.tsx:1-48`
- Modify: `frontend-web/src/components/ServiceCard.test.tsx:1-40`
- Modify: `frontend-web/src/pages/DetalheServicoPage.tsx:1-251`
- Modify: `frontend-web/src/pages/DetalheServicoPage.test.tsx:1-85`

**Interfaces:**
- Consumes: `ServiceCardProps`, `DetalheServicoPageProps`, `OrientacaoLinguagemSimples`
- Produces: Cards e página de detalhes exibindo a categoria associada e o painel de linguagem simples acionável.

- [ ] **Step 1: Escrever testes em `ServiceCard.test.tsx` e `DetalheServicoPage.test.tsx`**

1. Em `ServiceCard.test.tsx`:
   - Verificar que, se `service.categoriaNome` existir, renderiza badge acessível da categoria com texto legível.
2. Em `DetalheServicoPage.test.tsx`:
   - Verificar que a página renderiza a categoria no cabeçalho (quando presente).
   - Verificar que o componente `OrientacaoLinguagemSimples` é montado abaixo da explicação oficial e antes dos blocos detalhados.

- [ ] **Step 2: Executar testes para verificar a falha**

Run: `cd frontend-web && npx vitest run src/components/ServiceCard.test.tsx src/pages/DetalheServicoPage.test.tsx`  
Expected: FAIL porque a exibição da categoria e o componente de linguagem simples ainda não estão integrados.

- [ ] **Step 3: Modificar `ServiceCard.tsx` e `DetalheServicoPage.tsx`**

1. Em `ServiceCard.tsx`:
   - Se `service.categoriaNome` estiver preenchido, exibir badge calmo:
   ```tsx
   {service.categoriaNome && (
     <span className="inline-block text-sm font-semibold px-2.5 py-1 rounded-[4px] bg-[#E6F3F1] text-[#084F4F] mb-2 border border-[#CBD5E1]">
       {service.categoriaNome}
     </span>
   )}
   ```
2. Em `DetalheServicoPage.tsx`:
   - No `<header>`, se `detalhe.categoriaNome` estiver preenchido, exibir badge de categoria.
   - Após a seção "O que é?" e antes de "Para quem é?", incluir o componente `OrientacaoLinguagemSimples`:
   ```tsx
   <div className="my-6">
     <OrientacaoLinguagemSimples servicoId={detalhe.servicoId} servicoNome={detalhe.nome} />
   </div>
   ```

- [ ] **Step 4: Executar testes de `ServiceCard` e `DetalheServicoPage` para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/components/ServiceCard.test.tsx src/pages/DetalheServicoPage.test.tsx`  
Expected: PASS com 100% de sucesso.

- [ ] **Step 5: Commit da Task 5**

```bash
git add frontend-web/src/components/ServiceCard.tsx frontend-web/src/components/ServiceCard.test.tsx frontend-web/src/pages/DetalheServicoPage.tsx frontend-web/src/pages/DetalheServicoPage.test.tsx
git commit -m "feat(web): integrar badge de categoria em ServiceCard e painel de linguagem simples em DetalheServicoPage"
```

---

### Task 6: Integração no `App.tsx` com Preservação de Estado e Foco (`CT-O5-07`)

**Files:**
- Modify: `frontend-web/src/App.tsx:1-346`
- Modify: `frontend-web/src/App.test.tsx:1-250`

**Interfaces:**
- Consumes: `ListaCategorias`, `buscarServicos(termo, pagina, tamanho, categoria)`
- Produces: Fluxo completo de navegação e filtragem por categorias com preservação de estado ao navegar para detalhes e retornar (`CT-O5-07`).

- [ ] **Step 1: Escrever testes ponta a ponta em `src/App.test.tsx` cobrindo `CT-O5-07`**

Adicionar testes em `App.test.tsx`:
1. Renderiza `ListaCategorias` na busca por palavra-chave.
2. Clicar em uma categoria (ex.: "Saúde") busca imediatamente os serviços filtrados por categoria (`categoria=saude`), exibe os resultados e atualiza a região live acessível.
3. Clicar em *"Ver todas as categorias / Limpar filtro"* limpa a categoria ativa e retorna ao estado inicial.
4. Combinar termo na barra de busca com categoria ativa dispara busca contendo ambos os parâmetros.
5. Selecionar um serviço da lista filtrada por categoria, navegar para a tela de detalhes e clicar em *"Voltar aos resultados"* DEVE:
   - Manter a categoria ativa selecionada (`aria-pressed="true"`).
   - Manter a lista de serviços correspondente exibida.
   - Devolver o foco para o botão do card selecionado (`btn-detalhes-{id}`).

- [ ] **Step 2: Executar testes para verificar a falha**

Run: `cd frontend-web && npx vitest run src/App.test.tsx`  
Expected: FAIL porque `App.tsx` ainda não gerencia `categoriaAtiva` nem integra `ListaCategorias`.

- [ ] **Step 3: Modificar `src/App.tsx`**

1. Adicionar estados `categoriaAtiva: string | null` e `nomeCategoriaAtiva: string | null`:
```tsx
const [categoriaAtiva, setCategoriaAtiva] = useState<string | null>(null);
const [nomeCategoriaAtiva, setNomeCategoriaAtiva] = useState<string | null>(null);
```
2. Atualizar `executarBusca`:
```tsx
const executarBusca = async (termo: string, pagina = 1, categoria = categoriaAtiva) => {
  setTermoAtivo(termo);
  setPaginaAtual(pagina);
  setStatus('CARREGANDO');
  // ... chama buscarServicos(termo, pagina, 20, categoria ?? undefined) ...
};
```
3. Criar manipuladores:
- `handleSelectCategoria(slug: string, nome?: string)`: ativa a categoria e executa busca imediata com `termoAtivo` (ou vazio) e `slug`.
- `handleLimparCategoria()`: limpa `categoriaAtiva` e, se houver `termoAtivo`, busca só por termo; caso contrário, reseta status para `INICIAL`.
4. Renderizar `<ListaCategorias>` na tela de busca por palavra-chave entre o seletor de modos e a barra de busca / resultados.
5. Garantir que a restauração de foco em `useEffect` para `handleSelectService` e `handleBackToSearch` funcione perfeitamente com a categoria mantida.

- [ ] **Step 4: Executar testes de `App.test.tsx` para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/App.test.tsx`  
Expected: PASS com 100% de sucesso.

- [ ] **Step 5: Commit da Task 6**

```bash
git add frontend-web/src/App.tsx frontend-web/src/App.test.tsx
git commit -m "feat(web): integrar exploracao por categorias no App com preservacao de filtro e foco"
```

---

### Task 7: Validação Completa da Suíte Frontend (`CT-O5-07` e `CT-O5-08`) e Build de Produção

**Files:**
- Test: Suíte completa `frontend-web` (`npm test -- --run`)
- Build: `npm run build`

- [ ] **Step 1: Executar todos os testes do Vitest**

Run: `cd frontend-web && npm test -- --run`  
Expected: 100% de testes passando (mais de 130 testes verdes em todos os arquivos).

- [ ] **Step 2: Executar build de produção TypeScript e Vite**

Run: `cd frontend-web && npm run build`  
Expected: `tsc -b && vite build` com 0 erros e 0 warnings.

- [ ] **Step 3: Commit de encerramento da Issue #46**

```bash
git commit --allow-empty -m "chore(web): validar suite completa de testes e build de producao para issue 46"
```
