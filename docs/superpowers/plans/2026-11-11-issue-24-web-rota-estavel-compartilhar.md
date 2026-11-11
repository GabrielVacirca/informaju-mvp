# Issue #24: Web — Rota Estável `/servicos/{servicoId}` e Compartilhar Orientação (`O2-05`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Implementar na aplicação Web (React 19 / TypeScript) o roteamento SPA nativo via History API com rota direta `/servicos/{servicoId}` e o recurso acessível "Compartilhar orientação" (`F13`/`MVP-06`), garantindo privacidade estrita (`RN-10`), acessibilidade 50+ e fechamento da jornada navegável da Release 1.

**Architecture:** A aplicação Web utiliza navegação SPA com History API (`pushState`, `replaceState`, `popstate`), parseando defensivamente `window.location.pathname`, ignorando query parameters externos (`?fbclid=`, `?utm_`) e mapeando HTTP 400/404 para o estado acolhedor de serviço indisponível. A funcionalidade de compartilhamento é estruturada em um formatador puro de texto canônico (`compartilharOrientacao.ts`), um componente acessível (`BotaoCompartilharOrientacao.tsx`) com Web Share API síncrona, fallback seguro para `navigator.clipboard` e anúncio em `<div role="status" aria-live="polite">` montada permanentemente no DOM. O botão de retorno e o logo no `Header` conduzem a navegação sem recarregar a página, preservando o foco e restaurando `document.title`.

**Tech Stack:** React 19, TypeScript, Vite, Tailwind CSS, Lucide React (`Share2`, `ArrowLeft`, `RefreshCw`), Vitest, React Testing Library, jsdom.

**Spec:**
- `docs/tasks/ISSUES-ONDA-2.md` (Issue #24 - `O2-05`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (§4.2, `CT-O2-07` a `CT-O2-10`, `CT-O2-15`)
- `docs/design/HANDOFF-ONDA-2.md` (§2.1 e §3)
- `docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md` (§3)
- `.agent/skills/acessibilidade-50-mais/SKILL.md`

## Global Constraints

- **Privacidade inegociável (RN-10):** O texto compartilhado **nunca** pode conter termo buscado, dados pessoais, identificadores de sessão ou parâmetros de rastreamento.
- **Roteamento defensivo (CT-O2-09):** Parsear exclusivamente `window.location.pathname`, ignorando query strings externas (`?utm_...`, `?fbclid=`), decodificando com `try/catch` (`decodeURIComponent`) e validando IDs contra `^[a-zA-Z0-9_-]{1,128}$`.
- **Acesso direto vs. Busca:** Em acesso direto (`!fromSearch`), o botão exibe `"← Ir para a busca de serviços"`, navega via `pushState` para `/` e foca `#ir-search-web`; ao vir da busca (`fromSearch === true`), exibe `"← Voltar aos resultados"` e restaura a lista com foco no card de origem.
- **Limpeza de foco:** Limpar `ultimoCardFocadoRef.current = null` imediatamente após conduzir o foco para o card de origem na restauração da busca.
- **Web Share sem `await` prévio (CT-O2-10):** Chamar `navigator.share` diretamente no manipulador de clique sem nenhum `await` anterior; omitir link duplicado ao final de `text` quando `url` for fornecida; silenciar `AbortError`; acionar fallback Clipboard apenas se `share` for indisponível ou falhar.
- **Região Live permanente no DOM:** O feedback do compartilhamento deve atualizar o texto de `<div role="status" aria-live="polite">` mantida permanentemente montada no DOM.
- **Acessibilidade 50+:** Alvo de toque `>= 48px` (`min-h-[48px]`), contraste textual `>= 4.5:1` (`#084F4F` sobre `#E6F3F1` tem ~8.24:1), ícones com `aria-hidden="true"` e rótulo visível contido no `aria-label` (WCAG 2.5.3).
- **Mapeamento de HTTP 400:** `buscarDetalhesServico` deve tratar tanto HTTP 400 (`REQUISICAO_INVALIDA`) quanto HTTP 404 (`SERVICO_NAO_DISPONIVEL`) como `ServicoNaoDisponivelError`.

## Review Focus

1. **Tentativa de compartilhamento com cancelamento pelo usuário (`AbortError`):** Não deve acionar cópia para o Clipboard nem exibir mensagem de erro ou indisponibilidade (Task 1, Step 1).
2. **Rota direta com query strings externas sujas (`/servicos/srv-cras-aracaju-01?fbclid=123&utm_source=gov`):** Deve carregar o serviço normalmente sem repassar parâmetros externos para a API de catálogo (Task 3, Step 1).
3. **Identificador inválido ou malformado na URL (`/servicos/%E0%A4%A` ou `/servicos/invalido@@`):** Deve renderizar a tela acolhedora de serviço não disponível sem disparar requisição HTTP 400 para o backend (Task 3, Step 1).
4. **Navegação de retorno em acesso direto vs. retorno de busca:** Acesso direto via link compartilhado exibe `"Ir para a busca de serviços"` e foca o campo de busca (`#ir-search-web`) via `pushState` sem chamar `history.back()`; retorno de busca foca o card de origem e limpa a referência (Task 3, Step 1).
5. **Formatação de texto compartilhado sem vazamento de dados privados:** Deve incluir nome, órgão, resumo truncado em ~220 caracteres, link oficial válido, aviso ADR-017 caso haja falha, link do InformAju e nenhuma informação de busca ou usuário (Task 1, Step 1).

---

## File Structure

```text
frontend-web/src/
├── utils/
│   ├── compartilharOrientacao.ts          # [Create] Formatação pura e execução Web Share / Clipboard
│   └── compartilharOrientacao.test.ts     # [Create] Testes unitários do formatador e compartilhamento
├── components/
│   ├── Header.tsx                         # [Modify] Interceptar clique no logo via SPA preservando Ctrl/Cmd
│   └── detalhes/
│       ├── BotaoCompartilharOrientacao.tsx      # [Create] Botão acessível 48px + aria-live polite permanente
│       └── BotaoCompartilharOrientacao.test.tsx # [Create] Testes do botão (clique, feedback, duplo clique)
├── services/
│   ├── servicoService.ts                  # [Modify] Mapear HTTP 400 e 404 para ServicoNaoDisponivelError
│   └── servicoService.test.ts             # [Modify] Testes para HTTP 400 retornando ServicoNaoDisponivelError
├── pages/
│   ├── DetalheServicoPage.tsx             # [Modify] Inserir botão de compartilhar, suporte a cameFromSearch e rota inválida
│   └── DetalheServicoPage.test.tsx        # [Modify] Testes de cameFromSearch e presença do botão de compartilhar
├── App.tsx                                # [Modify] Roteador SPA History API, popstate, document.title, foco
└── App.test.tsx                           # [Modify] Testes de rota direta, query params sujos e retorno SPA
```

---

## Task Decomposition

### Task 1: Formatador de Texto e Utilitário de Compartilhamento (`compartilharOrientacao.ts`)

**Files:**
- Create: `frontend-web/src/utils/compartilharOrientacao.ts`
- Test: `frontend-web/src/utils/compartilharOrientacao.test.ts`

**Interfaces:**
- Consumes:
  - `DetalheServico`, `ReferenciaPublica` de `frontend-web/src/types/service.ts`
  - `sanitizarUrlOficial` de `frontend-web/src/utils/urlOficial.ts`
- Produces:
  - `export function construirUrlPublicaServico(servicoId: string, customOrigin?: string): string`
  - `export function formatarTextoCompartilhamento(detalhe: DetalheServico, urlServico: string, incluirUrlNoTexto?: boolean): string`
  - `export type StatusCompartilhamento = 'COMPARTILHADO' | 'COPIADO' | 'CANCELADO' | 'INDISPONIVEL'`
  - `export interface ResultadoCompartilhamento { status: StatusCompartilhamento }`
  - `export async function compartilharOrientacao(detalhe: DetalheServico, urlServico: string): Promise<ResultadoCompartilhamento>`

- [x] **Step 1: Escrever testes unitários em `compartilharOrientacao.test.ts`**

Criar `frontend-web/src/utils/compartilharOrientacao.test.ts`:
- Testar `construirUrlPublicaServico`:
  - Retorna `{origin}/servicos/{encodeURIComponent(id)}` limpando barras extras.
- Testar `formatarTextoCompartilhamento`:
  - Contém cabeçalho `InformAju — Orientação sobre serviço público`.
  - Contém `Serviço: {nome}` e `Órgão: {orgao.nome}`.
  - Trunca `explicacao` longa em fronteira de palavra (~220 chars + `…`).
  - Inclui primeira referência com URL oficial sanitizada (`Fonte oficial: ...`, `Link oficial: ...`).
  - Se referência não tiver URL válida, inclui texto instrucional sem URL inventada.
  - Se houver referência com `ULTIMA_TENTATIVA_FALHOU`, inclui aviso citando o nome da fonte afetada e data em `dd/MM/yyyy`.
  - Quando `incluirUrlNoTexto === true`, inclui bloco `Ver mais detalhes no InformAju:\n{urlServico}`.
  - Quando `incluirUrlNoTexto === false`, **omite** o bloco de URL do InformAju no corpo do texto (para não duplicar quando passado em `navigator.share({ url })`).
  - Inclui nota de rodapé de limites.
  - Comprova que **não vaza** termos de busca ou dados privados (`RN-10`).
- Testar `compartilharOrientacao`:
  - Quando `navigator.share` tiver sucesso: retorna `{ status: 'COMPARTILHADO' }`.
  - Quando `navigator.share` lançar `AbortError`: retorna `{ status: 'CANCELADO' }` e não chama `navigator.clipboard`.
  - Quando `navigator.share` lançar outro erro ou for `undefined`: aciona fallback de `navigator.clipboard.writeText` e retorna `{ status: 'COPIADO' }`.
  - Quando tanto `share` quanto `clipboard` falharem: retorna `{ status: 'INDISPONIVEL' }`.

- [x] **Step 2: Executar testes no Vitest e verificar falha esperada**

Run: `cd frontend-web && npx vitest run src/utils/compartilharOrientacao.test.ts`
Expected: FAIL (arquivo ainda não existe).

- [x] **Step 3: Implementar `compartilharOrientacao.ts`**

Criar `frontend-web/src/utils/compartilharOrientacao.ts`:
- Função `truncarTextoEmFronteira(texto: string, limite = 220): string`: normaliza espaços, trunca no último espaço `<= limite` e adiciona `…` se exceder.
- Função `formatarDataPublicacao(dataIso: string): string`: converte ISO para `dd/MM/yyyy`.
- Função `construirUrlPublicaServico(servicoId: string, customOrigin?: string): string`:
  - Obtém origem de `customOrigin` ou `import.meta.env.VITE_PUBLIC_WEB_ORIGIN` ou `typeof window !== 'undefined' ? window.location.origin : ''`.
  - Remove trailing slash e retorna `${origin}/servicos/${encodeURIComponent(servicoId)}`.
- Função `formatarTextoCompartilhamento(detalhe, urlServico, incluirUrlNoTexto = true)`: monta as linhas com base no template canônico de `HANDOFF-ONDA-2.md` §2.1.
- Função `compartilharOrientacao(detalhe, urlServico)`:
  - Invoca `navigator.share` síncrono no início.
  - `catch` de `AbortError` retorna `{ status: 'CANCELADO' }`.
  - Fallback para `navigator.clipboard?.writeText`.

- [x] **Step 4: Executar testes no Vitest e verificar aprovação**

Run: `cd frontend-web && npx vitest run src/utils/compartilharOrientacao.test.ts`
Expected: PASS (todos os testes verdes).

- [x] **Step 5: Commit da Task 1**

```bash
git add frontend-web/src/utils/compartilharOrientacao.ts frontend-web/src/utils/compartilharOrientacao.test.ts
git commit -m "feat(web): implementar utilitario e formatador puro de compartilhamento de orientacao"
```

---

### Task 2: Componente `BotaoCompartilharOrientacao` com Acessibilidade e Feedback Live

**Files:**
- Create: `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.tsx`
- Test: `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.test.tsx`

**Interfaces:**
- Consumes:
  - `DetalheServico` de `frontend-web/src/types/service.ts`
  - `construirUrlPublicaServico`, `compartilharOrientacao` de `frontend-web/src/utils/compartilharOrientacao.ts`
- Produces:
  - `export interface BotaoCompartilharOrientacaoProps { detalhe: DetalheServico }`
  - `export const BotaoCompartilharOrientacao: React.FC<BotaoCompartilharOrientacaoProps>`

- [x] **Step 1: Escrever testes em `BotaoCompartilharOrientacao.test.tsx`**

Criar `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.test.tsx`:
- Renderiza botão com texto `"Compartilhar orientação"`, ícone com `aria-hidden="true"`, classe `min-h-[48px]` e `aria-label="Compartilhar orientação sobre {detalhe.nome}"`.
- Contém `<div role="status" aria-live="polite">` montada no DOM.
- Ao clicar e o compartilhamento resultar em `COPIADO`: atualiza a região live com `"Orientação copiada. Agora você pode colar no WhatsApp ou onde preferir."`.
- Ao clicar e resultar em `CANCELADO`: região live permanece vazia (nenhum erro anunciado).
- Ao clicar e resultar em `INDISPONIVEL`: atualiza com `"Não foi possível compartilhar automaticamente neste aparelho. Você pode copiar o endereço desta página na barra do navegador."`.
- Proteção contra clique duplo: botão fica desabilitado (`isSharing === true`) durante a resolução da promise.

- [x] **Step 2: Executar testes no Vitest e verificar falha esperada**

Run: `cd frontend-web && npx vitest run src/components/detalhes/BotaoCompartilharOrientacao.test.tsx`
Expected: FAIL.

- [x] **Step 3: Implementar `BotaoCompartilharOrientacao.tsx`**

Criar `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.tsx`:
- Usar ícone `Share2` de `lucide-react` com `aria-hidden="true"`.
- Estilizar conforme tokens Acesso Onda 2:
  `className="inline-flex items-center gap-2 px-5 py-3 rounded-[6px] min-h-[48px] bg-[#E6F3F1] hover:bg-[#d5ebe7] text-[#084F4F] font-semibold text-lg border-[1.5px] border-[#0B6B6B] focus:outline-none focus:ring-3 focus:ring-[#084F4F] transition-colors disabled:opacity-50 disabled:cursor-not-allowed"`
- Gerenciar estado `mensagemFeedback` e `isSharing`.
- Região live acessível:
  `<div role="status" aria-live="polite" className="mt-2 text-base text-[#1F2933] font-medium min-h-[24px]">{mensagemFeedback}</div>`

- [x] **Step 4: Executar testes no Vitest e confirmar aprovação**

Run: `cd frontend-web && npx vitest run src/components/detalhes/BotaoCompartilharOrientacao.test.tsx`
Expected: PASS.

- [x] **Step 5: Commit da Task 2**

```bash
git add frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.tsx frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.test.tsx
git commit -m "feat(web): criar componente acessivel BotaoCompartilharOrientacao com regiao live persistente"
```

---

### Task 3: Mapeamento de Erro HTTP 400 no `servicoService` e Ajustes em `Header` e `DetalheServicoPage`

**Files:**
- Modify: `frontend-web/src/services/servicoService.ts`
- Modify: `frontend-web/src/services/servicoService.test.ts`
- Modify: `frontend-web/src/components/Header.tsx`
- Modify: `frontend-web/src/pages/DetalheServicoPage.tsx`
- Modify: `frontend-web/src/pages/DetalheServicoPage.test.tsx`

**Interfaces:**
- Consumes: `BotaoCompartilharOrientacao`, `ServicoNaoDisponivelError`
- Produces:
  - `buscarDetalhesServico`: trata status 400 (`REQUISICAO_INVALIDA`) lançando `ServicoNaoDisponivelError`.
  - `Header`: aceita prop `onNavigateHome?: (e: React.MouseEvent<HTMLAnchorElement>) => void` e intercepta `<a href="/">` sem quebrar Ctrl/Cmd+clique.
  - `DetalheServicoPage`:
    - Props: `servicoId: string; onBack: () => void; cameFromSearch?: boolean; isRotaInvalida?: boolean;`
    - Insere `BotaoCompartilharOrientacao` logo abaixo do cabeçalho do serviço (`<header className="mb-6">`).
    - Renderiza `"Voltar aos resultados"` quando `cameFromSearch === true` e `"Ir para a busca de serviços"` quando `cameFromSearch === false`.

- [x] **Step 1: Escrever testes para HTTP 400 em `servicoService.test.ts` e novos comportamentos em `DetalheServicoPage.test.tsx`**

Em `frontend-web/src/services/servicoService.test.ts`:
- Adicionar teste: `buscarDetalhesServico deve lançar ServicoNaoDisponivelError quando API retornar status 400`.

Em `frontend-web/src/pages/DetalheServicoPage.test.tsx`:
- Adicionar teste: quando `cameFromSearch === false`, botão de voltar exibe rótulo `"Ir para a busca de serviços"`.
- Adicionar teste: renderiza `BotaoCompartilharOrientacao` quando os dados do serviço forem carregados com sucesso.
- Adicionar teste: quando `isRotaInvalida === true`, exibe diretamente a tela acolhedora de serviço indisponível sem chamar `buscarDetalhesServico`.

- [x] **Step 2: Executar testes no Vitest e verificar falhas esperadas**

Run: `cd frontend-web && npx vitest run src/services/servicoService.test.ts src/pages/DetalheServicoPage.test.tsx`
Expected: FAIL.

- [x] **Step 3: Implementar alterações em `servicoService.ts`, `Header.tsx` e `DetalheServicoPage.tsx`**

1. Em `frontend-web/src/services/servicoService.ts`:
```typescript
  if (response.status === 404 || response.status === 400) {
    throw new ServicoNaoDisponivelError();
  }
```
2. Em `frontend-web/src/components/Header.tsx`:
Adicionar prop `onNavigateHome?: (e: React.MouseEvent<HTMLAnchorElement>) => void` e evento `onClick`:
```typescript
  const handleClick = (e: React.MouseEvent<HTMLAnchorElement>) => {
    if (onNavigateHome && !e.ctrlKey && !e.metaKey && !e.shiftKey && !e.altKey && e.button === 0) {
      e.preventDefault();
      onNavigateHome(e);
    }
  };
```
3. Em `frontend-web/src/pages/DetalheServicoPage.tsx`:
- Aceitar `cameFromSearch = false` e `isRotaInvalida = false`.
- Se `isRotaInvalida === true`, inicializar ou setar `setEstado('NAO_DISPONIVEL')` sem disparar `buscarDetalhesServico`.
- No botão de retorno:
```typescript
  const labelVoltar = cameFromSearch ? 'Voltar aos resultados' : 'Ir para a busca de serviços';
  const ariaLabelVoltar = cameFromSearch ? 'Voltar aos resultados da busca' : 'Ir para a busca de serviços públicos';
```
- Logo abaixo de `<header className="mb-6">...</header>`, adicionar:
```tsx
  <div className="mb-6">
    <BotaoCompartilharOrientacao detalhe={detalhe} />
  </div>
```

- [x] **Step 4: Executar testes no Vitest e confirmar aprovação**

Run: `cd frontend-web && npx vitest run src/services/servicoService.test.ts src/pages/DetalheServicoPage.test.tsx`
Expected: PASS.

- [x] **Step 5: Commit da Task 3**

```bash
git add frontend-web/src/services/servicoService.ts frontend-web/src/services/servicoService.test.ts frontend-web/src/components/Header.tsx frontend-web/src/pages/DetalheServicoPage.tsx frontend-web/src/pages/DetalheServicoPage.test.tsx
git commit -m "feat(web): suportar HTTP 400 como indisponivel, cameFromSearch em DetalheServicoPage e SPA no Header"
```

---

### Task 4: Roteamento SPA na History API, Sincronização `popstate`, `document.title` e Restauração de Foco (`App.tsx`)

**Files:**
- Modify: `frontend-web/src/App.tsx`
- Modify: `frontend-web/src/App.test.tsx`

**Interfaces:**
- Consumes: `DetalheServicoPage`, `Header`, `buscarServicos`
- Produces:
  - Roteamento completo para `/` e `/servicos/{servicoId}`.
  - Sincronização via `window.addEventListener('popstate')`.
  - Tratamento de `document.title`:
    - Busca / Raiz: `"InformAju - Guia Acessível de Serviços Públicos de Aracaju"`
    - Detalhes carregando: `"Carregando serviço — InformAju"`
    - Detalhes (atualizado por `DetalheServicoPage` ou após resolver): `"{nome} — InformAju"`
    - Não disponível / erro: `"Serviço não disponível — InformAju"`
  - Condução e limpeza de foco: `#ir-search-web` ao voltar de link direto; card de origem ao voltar da busca, limpando `ultimoCardFocadoRef.current = null`.
  - Manutenção permanente da `<div className="sr-only" role="status" aria-live="polite">` global montada no DOM.

- [x] **Step 1: Escrever testes de integração em `App.test.tsx`**

Em `frontend-web/src/App.test.tsx`:
- Testar: Abertura direta na URL `/servicos/srv-cras-aracaju-01` renderiza tela de detalhes sem exigir clique prévio na busca.
- Testar: Abertura direta com query params sujos `/servicos/srv-cras-aracaju-01?fbclid=xyz&utm_medium=social` carrega o serviço e não repassa parâmetros desconhecidos.
- Testar: Rota com barra final `/servicos/srv-cras-aracaju-01/` normaliza a URL via `replaceState` e carrega normalmente.
- Testar: Rota malformada com encoding inválido `/servicos/%E0%A4%A` ou caracteres ilegais `/servicos/invalido@@@` exibe tela de serviço indisponível sem disparar fetch.
- Testar: Em acesso direto, clicar no botão `"Ir para a busca de serviços"` conduz a URL para `/` e move o foco para o campo de busca `#ir-search-web`.
- Testar: Navegação pelo botão Voltar/Avançar do navegador dispara evento `popstate` e atualiza a view correspondente.
- Testar: Clicar na logo do `Header` navega para `/` via SPA mantendo a aplicação montada.

- [x] **Step 2: Executar testes no Vitest e verificar falhas esperadas**

Run: `cd frontend-web && npx vitest run src/App.test.tsx`
Expected: FAIL nos novos cenários de rota.

- [x] **Step 3: Implementar o roteador SPA em `App.tsx`**

Em `frontend-web/src/App.tsx`:
1. Função pura auxiliar `extrairRota(pathname: string)`:
   - Se `pathname === '/'` ou vazio: `{ tipo: 'BUSCA' }`.
   - Se `pathname.startsWith('/servicos')`:
     - Remover `/servicos` do início.
     - Se o resto estiver vazio ou for apenas `/`: `{ tipo: 'ROTA_INVALIDA' }`.
     - Remover barra final se houver.
     - Remover barra inicial do ID.
     - Decodificar com `try/catch` para `decodeURIComponent`.
     - Validar regex: `^[a-zA-Z0-9_-]{1,128}$`.
     - Se válido: `{ tipo: 'DETALHES', servicoId }`.
     - Se inválido: `{ tipo: 'ROTA_INVALIDA' }`.
   - Outras rotas: `{ tipo: 'ROTA_INVALIDA' }`.
2. Estado em `App`:
   - `rotaAtiva`: `{ tipo: 'BUSCA' | 'DETALHES' | 'ROTA_INVALIDA', servicoId?: string }`.
   - `cameFromSearch`: `boolean` (inicializado com `Boolean(window.history.state?.fromSearch)`).
3. Efeito de `popstate`:
   - Escuta `popstate`, atualiza `rotaAtiva` e `cameFromSearch`.
4. Atualização de `document.title`:
   - Ao estar em busca: restaura `"InformAju - Guia Acessível de Serviços Públicos de Aracaju"`.
5. Transição de tela:
   - `handleSelectService(servicoId)`:
     `window.history.pushState({ fromSearch: true }, '', `/servicos/${encodeURIComponent(servicoId)}`);`
     `setCameFromSearch(true);`
     `setRotaAtiva({ tipo: 'DETALHES', servicoId });`
   - `handleBackToSearch()`:
     `window.history.pushState({}, '', '/');`
     `setRotaAtiva({ tipo: 'BUSCA' });`
     Se `cameFromSearch`: foca card de origem e limpa `ultimoCardFocadoRef.current = null`.
     Se `!cameFromSearch`: foca `#ir-search-web`.
   - `handleNavigateHome()`:
     `window.history.pushState({}, '', '/');`
     `setRotaAtiva({ tipo: 'BUSCA' });`
     foca `#ir-search-web`.
6. Garantir que a `<div className="sr-only" role="status" aria-live="polite">` continue montada incondicionalmente no layout principal.

- [x] **Step 4: Executar testes de `App.test.tsx` e confirmar aprovação**

Run: `cd frontend-web && npx vitest run src/App.test.tsx`
Expected: PASS.

- [x] **Step 5: Commit da Task 4**

```bash
git add frontend-web/src/App.tsx frontend-web/src/App.test.tsx
git commit -m "feat(web): implementar roteador SPA na History API com popstate, document.title e foco defensivo"
```

---

### Task 5: Validação Integrada, Documentação SPA Fallback e Verificação Completa

**Files:**
- Modify: `docs/superpowers/plans/2026-11-11-issue-24-web-rota-estavel-compartilhar.md`
- Documentation: Nota técnica de fallback SPA (Nginx/CloudFront/S3)

**Interfaces:**
- Consumes: Todas as implementações das Tasks 1–4.
- Verifies:
  - `npm test` 100% verde (todas as suítes da aplicação Web passando).
  - `npm run build` executado com sucesso e zero avisos de tipo TypeScript.

- [x] **Step 1: Executar suite completa de testes e build no frontend-web**

Run: `cd frontend-web && npm test -- --run`
Expected: PASS (todas as suítes verdes).

Run: `cd frontend-web && npm run build`
Expected: PASS (build de produção no diretório `dist/` limpo).

- [x] **Step 2: Commit de finalização da Issue #24**

```bash
git add docs/superpowers/plans/2026-11-11-issue-24-web-rota-estavel-compartilhar.md
git commit -m "docs(plan): registrar conclusao da Issue #24 e nota de SPA fallback"
```

---

## Final Verification Checklist

- [x] `cd frontend-web && npm test -- --run` executa com 100% de sucesso.
- [x] `cd frontend-web && npm run build` gera a distribuição limpa sem erros de compilação TypeScript.
- [x] A rota `/servicos/{servicoId}` carrega diretamente o serviço ignorando query params externos.
- [x] Rotas inválidas (`/servicos/`, `/servicos/%E0%A4%A`, `/rota-inexistente`) exibem a tela acolhedora de indisponibilidade sem chamar a API de catálogo.
- [x] Em acesso direto (`!cameFromSearch`), o botão exibe `"Ir para a busca de serviços"` e foca `#ir-search-web` via `pushState` (sem usar `history.back()`).
- [x] Em acesso vindo da busca (`cameFromSearch === true`), o botão exibe `"Voltar aos resultados"` e restaura a lista com foco no card de origem, limpando a referência em seguida.
- [x] O botão `"Compartilhar orientação"` está posicionado em fluxo abaixo do cabeçalho do serviço com alvo mínimo de 48px e feedback anunciado em `<div role="status" aria-live="polite">` persistente.
- [x] `navigator.share` é chamado sem `await` prévio, trata `AbortError` silenciosamente e aciona fallback Clipboard em indisponibilidade/erro.
- [x] O texto compartilhado cumpre o template canônico de `HANDOFF-ONDA-2.md` §2.1 sem vazar dados pessoais ou termos de busca (`RN-10`).
- [x] O link do logo em `Header.tsx` navega para `/` via SPA preservando atalhos de teclado e cliques com teclas modificadoras.

---

## Self-Review

1. **Spec coverage:** Todos os critérios de aceite da Issue #24 (`CT-O2-07`, `CT-O2-08`, `CT-O2-09`, `CT-O2-10`, `CT-O2-15`) foram cobertos nas Tasks 1 a 5.
2. **Step scan:** Cada step especifica arquivos exatos, comandos `vitest`, comportamentos de borda e testes dedicados.
3. **Type consistency:** Tipos, contratos e enums mantêm conformidade com `PROPOSTA-CONTRATOS-ONDA-2.md` e `HANDOFF-ONDA-2.md`.
4. **Review Focus:** Os 5 cenários críticos (`AbortError`, query strings externas, IDs malformados na URL, foco de retorno e ausência de vazamento de dados privados) possuem testes unitários e de integração explícitos.
5. **Proportion:** O plano é direto, mantendo o foco exclusivo no frontend Web da Issue #24 sem misturar com a raia Mobile (Issue #25).

---

## Nota Técnica de Implantação: SPA Fallback para Produção (S3 / CloudFront / Nginx)

Com a introdução das rotas estáveis `/servicos/{servicoId}` via History API, qualquer requisição direta do navegador (F5 ou abertura por link compartilhado) fará uma requisição HTTP `GET /servicos/...` ao servidor web de hospedagem estática.
Para que a aplicação funcione em produção sem retornar HTTP 404 estático do servidor web:

1. **Nginx:**
   ```nginx
   location / {
       try_files $uri $uri/ /index.html;
   }
   ```
2. **AWS CloudFront / S3:**
   - Configurar Custom Error Response para HTTP 404 e HTTP 403 com resposta 200 OK apontando para `/index.html`.
3. **Vercel / Netlify:**
   - Já suportado via rewrites em `vercel.json` ou `_redirects` (`/* /index.html 200`).

