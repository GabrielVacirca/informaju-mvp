# Issue #40: Web — Controles de Tamanho de Texto (A-/A+), Destaque de Data e Busca por Necessidade (`O4-02`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar na aplicação Web (React 19 / TypeScript) os controles acessíveis de escala tipográfica (`A-`, `A`, `A+`) com persistência em `localStorage` (`MVP-10`), o badge acolhedor de data de atualização e frescor nos cards e na página de detalhes (`MVP-09`), e o painel de descoberta por necessidade em linguagem natural consumindo `POST /api/v1/servicos/busca-necessidade` com transparência de IA e suporte a `FALLBACK_TEXTUAL` (`MVP-11`).

**Architecture:** Os contratos TypeScript e o cliente `fetch` em `servicoService.ts` passam a consumir os novos campos temporais retrocompatíveis e o envelope `ApiResponse<NecessidadeBuscaResponse>` entregue no PR #42. O estado de escala tipográfica é centralizado em `FonteContext.tsx` (aplicando `font-size` percentual e `--escala-fonte` em `document.documentElement` para que toda a tipografia `rem` do Tailwind escale harmonicamente) e exposto via `ControleFonte.tsx` no `Header`. Os metadados temporais são renderizados pelo componente reutilizável `BadgeDataAtualizacao.tsx` (em `ServiceCard` e `DetalheServicoPage`), e a descoberta assistida vive no componente dedicado `BuscaNecessidadePanel.tsx`, alternável com a busca por palavra-chave em `App.tsx` preservando estado e foco ao retornar da tela de detalhes.

**Tech Stack:** React 19, TypeScript 5.7, Vite 6, Tailwind CSS v4, Lucide React (`Calendar`, `Sparkles`, `Info`, `RefreshCw`, `Search`, `MessageSquareText`), Vitest 5, React Testing Library 16, `@testing-library/user-event`, jsdom.

**Spec:**
- `docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md` (v1.0.0 — referência principal para Issue #40)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md` (v1.0.0 — contrato REST aprovado e entregue no Backend PR #42)
- `docs/design/HANDOFF-ONDA-4.md` (v0.1.0 — diretrizes visuais, contraste e semântica ARIA)
- `docs/tasks/ISSUES-ONDA-4.md` (§2 — Issue #40 `O4-02`)
- `.agent/skills/acessibilidade-50-mais/SKILL.md`

---

## Global Constraints

- **Reconciliação explícita de escala de fonte (`MVP-10`):** Adota-se a especificação consolidada em `GUIA-FEATURE-06` v1.0.0 e `ISSUES-ONDA-4.md` (Issue #40): três níveis `'padrao'` (`100%` / `16px`), `'media'` (`115%` / `18.4px`) e `'grande'` (`130%` / `20.8px`), persistidos em `localStorage` sob a chave `informaju_escala_fonte`. *(Observação para aprovação: o rascunho anterior `PROPOSTA-CONTRATOS-ONDA-4` §5 e `HANDOFF-ONDA-4` v0.1.0 mencionavam `100%/125%/150%` e `informaju_tamanho_fonte`; confirmar se mantemos `100%/115%/130%` + `informaju_escala_fonte` conforme o Guia v1.0.0).*
- **Contrato real do Backend (PR #42 / `ServicoController.java`):** `POST /api/v1/servicos/busca-necessidade` aceita `{ "descricaoNecessidade": "..." }` (3 a 500 caracteres) e retorna HTTP 200 no envelope `ApiResponse<NecessidadeBuscaResponse>` (`{ success: true, data: { termoOriginal, termoInterpretado, orientacaoGeral, servicosRecomendados, avisoTransparencia, origem }, message, timestamp }`). `servicoService.buscarPorNecessidade` deve desembrulhar `envelope.data`.
- **Retrocompatibilidade estrita (ADR-021):** `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` em `ResumoServico` e `DetalheServico` são opcionais (`?` e `| null`), preservando 100% dos 88 testes Vitest existentes.
- **Governança de IA e Transparência (RN-06 / ADR-029):** Exibir sempre `avisoTransparencia` no rodapé dos resultados recomendados; quando `origem === 'FALLBACK_TEXTUAL'`, exibir aviso acolhedor e explícito de que a busca foi realizada pelo catálogo oficial de Aracaju — nunca fingir que foi análise semântica por IA.
- **Acessibilidade 50+ e WCAG AA:**
  - Alvos de toque/clique `>= 48px` (`min-h-[48px]`) em todos os controles (`A-`, `A`, `A+`, abas de alternância, botão `"Buscar orientação"`, cards recomendados).
  - Contraste `>= 4.5:1` (`#1F2933` sobre `#FFFFFF`/`#F7FAF9`; `#084F4F` sobre `#F0F4F8` e `#E6F3F1`; `#9A2F19` sobre `#FFF0EB`); nunca transmitir estado apenas por cor.
  - Ícones decorativos com `aria-hidden="true"`; estados de carregamento com `aria-busy="true"` e anúncios via `aria-live="polite"`; zero jargão técnico em mensagens de erro.
  - Layout sem quebra ou overflow horizontal em viewport estreito (`320px`) com escala ampliada (`130%`).
- **Pré-requisito de ambiente local (Windows PowerShell):** `frontend-web/node_modules` não está instalado neste workspace e `npm.ps1` é bloqueado pela política do PowerShell; todos os comandos utilizam `npm.cmd --prefix frontend-web ...` e o passo inicial exige `npm.cmd --prefix frontend-web ci`.

---

## Review Focus

1. **`localStorage` indisponível (`SecurityError` em aba anônima/restrita) ou corrompido (`"gigante"`, `""`, JSON inválido):** `FonteProvider` não pode lançar exceção na montagem; deve cair silenciosamente para `'padrao'` (`100%`) e continuar funcionando em memória (Task 2).
2. **Erros HTTP 400 (validação), HTTP 429 (limite de requisições), HTTP 500, falha de rede ou envelope JSON inesperado em `POST /api/v1/servicos/busca-necessidade`:** `buscarPorNecessidade` e `BuscaNecessidadePanel` nunca podem exibir mensagens técnicas; devem preservar o relato digitado pelo cidadão e oferecer `"Tentar novamente"` (Task 1, Task 5).
3. **Campos temporais ausentes, nulos ou com data malformada (`dataAtualizacaoFormatada: null`, `publicadaEm: "data-invalida"`, `rotuloAtualizacao: null`):** `BadgeDataAtualizacao` não pode exibir `"Invalid Date"`, `"null"`, `"undefined"` nem renderizar container vazio no DOM (Task 4).
4. **Relato de necessidade vazio, só espaços/pontuação (`"   "`, `"..."`), curto (< 3 caracteres úteis) ou acima de 500 caracteres:** `BuscaNecessidadePanel` deve bloquear envio antes de chamar a API, anunciar erro acolhedor em `role="alert"` e devolver o foco ao `<textarea>` (Task 5).
5. **Retorno de `DetalheServicoPage` após abrir um serviço recomendado pela busca por necessidade:** ao clicar em `"Voltar aos resultados"`, o usuário deve voltar para o modo `"Explicar minha necessidade"` com o relato e os cards preservados e foco restaurado no botão de origem (`#btn-detalhes-nec-<id>`), sem regredir a restauração de foco da busca por palavra-chave (Task 6).

---

## File Structure

```text
frontend-web/src/
├── types/
│   ├── service.ts                                   # [Modify] Estender ResumoServico/DetalheServico e adicionar tipos da Busca por Necessidade + ApiEnvelope<T>
│   └── service.test.ts                              # [Modify] Testes de contrato para os novos tipos da Onda 4
├── services/
│   ├── servicoService.ts                            # [Modify] Adicionar ErroValidacaoNecessidadeError e buscarPorNecessidade(request)
│   └── servicoService.test.ts                       # [Modify] Testes unitários de buscarPorNecessidade (GEMINI_AI, FALLBACK_TEXTUAL, 400, 429, rede/500)
├── context/
│   ├── FonteContext.tsx                             # [Create] FonteProvider, useFonte, EscalaFonte, persistência defensiva em localStorage
│   └── FonteContext.test.tsx                        # [Create] Testes unitários do contexto de escala tipográfica
├── components/
│   ├── common/
│   │   ├── ControleFonte.tsx                        # [Create] Controles acessíveis A- / A / A+ com indicador textual e live region
│   │   ├── ControleFonte.test.tsx                   # [Create] Testes de interação, limites, ARIA e persistência (CT-O4-05)
│   │   ├── BadgeDataAtualizacao.tsx                 # [Create] Badge de data formatada e frescor com fallback seguro para nulos/inválidos
│   │   └── BadgeDataAtualizacao.test.tsx            # [Create] Testes de datas válidas, rótulos, fallback e nulos (CT-O4-06)
│   ├── busca/
│   │   ├── BuscaNecessidadePanel.tsx                # [Create] Painel acessível de busca por necessidade, orientação IA, cards e aviso FALLBACK_TEXTUAL
│   │   └── BuscaNecessidadePanel.test.tsx           # [Create] Testes de formulário, validação, IA, fallback, lista vazia e erro (CT-O4-07, CT-O4-08)
│   ├── Header.tsx                                   # [Modify] Integrar skip-link e ControleFonte com quebra responsiva para 320px
│   ├── Header.test.tsx                              # [Modify] Atualizar testes do Header com FonteProvider e presença de ControleFonte
│   ├── ServiceCard.tsx                              # [Modify] Exibir BadgeDataAtualizacao no card
│   └── ServiceCard.test.tsx                         # [Modify] Testar BadgeDataAtualizacao no card (com e sem campos da Onda 4)
├── pages/
│   ├── DetalheServicoPage.tsx                       # [Modify] Exibir BadgeDataAtualizacao logo abaixo do órgão responsável
│   └── DetalheServicoPage.test.tsx                  # [Modify] Verificar BadgeDataAtualizacao no detalhe mantendo AvisoFonteIndisponivel (ADR-017)
├── index.css                                        # [Modify] Definir --escala-fonte: 1 e proteção contra overflow horizontal em 320px
├── App.tsx                                          # [Modify] Envolver com FonteProvider, alternância Palavra-chave vs Necessidade, preservação de estado/foco
└── App.test.tsx                                     # [Modify] Testes de integração ponta a ponta Web (Onda 4 + regressão Ondas 1–3)
```

---

## Pré-requisito de Execução (Instalação de Dependências Web)

Antes da Task 1, garantir que as dependências de `frontend-web/` estejam instaladas e a baseline de 88 testes esteja verde:

```powershell
npm.cmd --prefix frontend-web ci
npm.cmd --prefix frontend-web test
```
Expected: `Test Files  21 passed (21)` e `Tests  88 passed (88)`.

---

## Task Decomposition

### Task 1: Contratos TypeScript e Cliente HTTP `buscarPorNecessidade` (`service.ts`, `servicoService.ts`)

**Files:**
- Modify: `frontend-web/src/types/service.ts:18-26,130-148`
- Modify: `frontend-web/src/services/servicoService.ts:1-111`
- Test: `frontend-web/src/types/service.test.ts`
- Test: `frontend-web/src/services/servicoService.test.ts`

**Interfaces:**
- Consumes: `API_BASE_URL`, `ApiErroResponse` e `LimiteRequisicoesError` já existentes em `servicoService.ts` / `service.ts`.
- Produces:
  - Em `frontend-web/src/types/service.ts`:
    - Campos opcionais em `ResumoServico` e `DetalheServico`:
      - `dataAtualizacaoFormatada?: string | null;`
      - `diasDesdeAtualizacao?: number | null;`
      - `rotuloAtualizacao?: string | null;`
    - `export type OrigemBuscaNecessidade = 'GEMINI_AI' | 'FALLBACK_TEXTUAL';`
    - `export interface ServicoRecomendado { id: string; nome: string; explicacaoBreve: string; orgaoNome: string; orgaoEsfera: 'MUNICIPAL' | 'ESTADUAL' | 'FEDERAL' | string; motivoRecomendacao: string; }`
    - `export interface NecessidadeBuscaRequest { descricaoNecessidade: string; textoNecessidade?: string; }`
    - `export interface NecessidadeBuscaResponse { termoOriginal: string; termoInterpretado: string; orientacaoGeral: string; servicosRecomendados: ServicoRecomendado[]; avisoTransparencia: string; origem: OrigemBuscaNecessidade; }`
    - `export interface ApiEnvelope<T> { success: boolean; data: T | null; message?: string | null; timestamp?: string; }`
  - Em `frontend-web/src/services/servicoService.ts`:
    - `export class ErroValidacaoNecessidadeError extends Error`
    - `export async function buscarPorNecessidade(request: NecessidadeBuscaRequest): Promise<NecessidadeBuscaResponse>`

- [x] **Step 1: Escrever testes que falham em `service.test.ts` e `servicoService.test.ts`**

Adicionar em `frontend-web/src/types/service.test.ts`:
- `deve aceitar campos de data de atualização em ResumoServico e DetalheServico e estrutura NecessidadeBuscaResponse` (verifica `origem: 'GEMINI_AI'`, `servicosRecomendados[0].motivoRecomendacao`, `dataAtualizacaoFormatada`, `diasDesdeAtualizacao`, `rotuloAtualizacao`).

Adicionar `describe('servicoService.buscarPorNecessidade', ...)` em `frontend-web/src/services/servicoService.test.ts`:
```ts
it('deve enviar POST /api/v1/servicos/busca-necessidade e desembrulhar ApiEnvelope com origem GEMINI_AI', async () => {
  // mock fetch 200 com { success: true, data: { termoOriginal, termoInterpretado, orientacaoGeral, servicosRecomendados, avisoTransparencia, origem: 'GEMINI_AI' } }
  // assert fetch chamado com method: 'POST', Content-Type: 'application/json', body JSON.stringify({ descricaoNecessidade })
  // assert resultado.origem === 'GEMINI_AI' e servicosRecomendados[0].id === 'srv-farmacia-basica-01'
});

it('deve retornar resposta válida quando backend acionar FALLBACK_TEXTUAL', async () => {
  // mock fetch 200 com origem: 'FALLBACK_TEXTUAL'
  // assert resultado.origem === 'FALLBACK_TEXTUAL'
});

it('deve lançar ErroValidacaoNecessidadeError com mensagem do backend quando HTTP 400', async () => {
  // mock fetch 400 com { error: { code: 'REQUISICAO_INVALIDA', message: 'O relato da necessidade deve ter entre 3 e 500 caracteres.' } }
  // expect rejects.toThrow(ErroValidacaoNecessidadeError) com a mensagem do backend
});

it('deve lançar LimiteRequisicoesError quando HTTP 429', async () => {
  // mock fetch 429 -> expect rejects.toThrow(LimiteRequisicoesError)
});

it('deve lançar mensagem acolhedora sem jargão técnico em falha de rede, HTTP 500 ou envelope inválido', async () => {
  // testa fetch rejeitado, HTTP 500 e HTTP 200 com { success: false, data: null }
  // expect rejects.toThrow('Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.')
});
```

- [x] **Step 2: Executar os testes para confirmar falha**

Run: `npm.cmd --prefix frontend-web test -- src/types/service.test.ts src/services/servicoService.test.ts`
Expected: FAIL indicando que `buscarPorNecessidade` e `ErroValidacaoNecessidadeError` não estão exportados.

- [x] **Step 3: Implementar os novos tipos em `service.ts` e `buscarPorNecessidade` em `servicoService.ts`**

- Em `frontend-web/src/types/service.ts`: adicionar os campos opcionais de `MVP-09` em `ResumoServico` e `DetalheServico` e declarar `OrigemBuscaNecessidade`, `ServicoRecomendado`, `NecessidadeBuscaRequest`, `NecessidadeBuscaResponse` e `ApiEnvelope<T>`.
- Em `frontend-web/src/services/servicoService.ts`:
  - Exportar `ErroValidacaoNecessidadeError` com mensagem padrão `'Descreva sua necessidade com pelo menos 3 caracteres (máximo 500).'`.
  - Implementar `buscarPorNecessidade(request: NecessidadeBuscaRequest): Promise<NecessidadeBuscaResponse>`: envia `POST ${API_BASE_URL}/servicos/busca-necessidade` com `{ descricaoNecessidade: request.descricaoNecessidade.trim() }`, headers `Content-Type: application/json` e `Accept: application/json`; trata 400 lendo `ApiErroResponse.error.message`, trata 429 com `LimiteRequisicoesError`, trata demais erros/rede/envelope sem `success === true || !data` com `'Não foi possível buscar orientações no momento. Tente novamente em alguns instantes.'`.

- [x] **Step 4: Executar testes e verificação de tipos**

Run: `npm.cmd --prefix frontend-web test -- src/types/service.test.ts src/services/servicoService.test.ts`
Expected: PASS em todos os testes de `service.test.ts` e `servicoService.test.ts`.

- [x] **Step 5: Commit**

```powershell
git add frontend-web/src/types/service.ts frontend-web/src/types/service.test.ts frontend-web/src/services/servicoService.ts frontend-web/src/services/servicoService.test.ts
git commit -m "feat(web): adicionar contratos da Onda 4 e cliente buscarPorNecessidade"
```

---

### Task 2: Contexto de Escala Tipográfica com Persistência Defensiva (`FonteContext.tsx`, `index.css`)

**Files:**
- Create: `frontend-web/src/context/FonteContext.tsx`
- Modify: `frontend-web/src/index.css:5-32`
- Test: `frontend-web/src/context/FonteContext.test.tsx`

**Interfaces:**
- Consumes: `React.createContext`, `window.localStorage`, `document.documentElement`.
- Produces:
  - Em `frontend-web/src/context/FonteContext.tsx`:
    - `export type EscalaFonte = 'padrao' | 'media' | 'grande';`
    - `export const ESCALA_FONTE_STORAGE_KEY = 'informaju_escala_fonte';`
    - `export interface ConfigEscalaFonte { nivel: EscalaFonte; fator: number; percentual: number; rotulo: string; }`
    - `export const ESCALAS_FONTE: Record<EscalaFonte, ConfigEscalaFonte>` com valores exatos:
      - `padrao`: `{ nivel: 'padrao', fator: 1, percentual: 100, rotulo: 'Padrão (100%)' }`
      - `media`: `{ nivel: 'media', fator: 1.15, percentual: 115, rotulo: 'Médio (115%)' }`
      - `grande`: `{ nivel: 'grande', fator: 1.3, percentual: 130, rotulo: 'Grande (130%)' }`
    - `export interface FonteContextValue { escala: EscalaFonte; configEscala: ConfigEscalaFonte; podeDiminuir: boolean; podeAumentar: boolean; diminuirFonte: () => void; aumentarFonte: () => void; redefinirFonte: () => void; definirEscala: (novaEscala: EscalaFonte) => void; }`
    - `export const FonteProvider: React.FC<{ children: React.ReactNode }>`
    - `export function useFonte(): FonteContextValue`

- [x] **Step 1: Escrever testes unitários em `frontend-web/src/context/FonteContext.test.tsx`**

Cobrir:
- `deve iniciar no nível padrão (100%) e aplicar fontSize 100% e --escala-fonte 1 no documentElement`.
- `deve avançar escala padrao -> media (115%) -> grande (130%), respeitar limite máximo e persistir em localStorage('informaju_escala_fonte')`.
- `deve diminuir escala grande -> media -> padrao e permitir redefinirFonte() em um passo`.
- `deve restaurar escala salva previamente em localStorage ao montar o FonteProvider`.
- `deve cair silenciosamente para padrao quando localStorage contiver valor inválido/corrompido ('gigante')`. *(Review Focus #1)*
- `deve operar em memória sem lançar exceção quando localStorage.getItem/setItem lançar SecurityError`. *(Review Focus #1)*
- `deve lançar erro explícito se useFonte for chamado fora de FonteProvider`.

- [x] **Step 2: Executar testes para confirmar falha**

Run: `npm.cmd --prefix frontend-web test -- src/context/FonteContext.test.tsx`
Expected: FAIL com erro de módulo não encontrado (`./FonteContext`).

- [x] **Step 3: Implementar `FonteContext.tsx` e atualizar `index.css`**

- Em `frontend-web/src/context/FonteContext.tsx`:
  - Leitura inicial lazy no `useState<EscalaFonte>` envolta em `try/catch`, validando se o valor lido pertence a `['padrao', 'media', 'grande']`.
  - Em `useEffect([escala])`: aplica `document.documentElement.style.fontSize = `${config.percentual}%``, `document.documentElement.style.setProperty('--escala-fonte', String(config.fator))`, `document.documentElement.setAttribute('data-escala-fonte', escala)` e grava em `localStorage.setItem(ESCALA_FONTE_STORAGE_KEY, escala)` dentro de `try/catch`.
  - `aumentarFonte`, `diminuirFonte` respeitam a ordem `['padrao', 'media', 'grande']` sem sair dos limites; `redefinirFonte` define `'padrao'`.
- Em `frontend-web/src/index.css`:
  - Adicionar `--escala-fonte: 1;` em `:root` e `overflow-x: clip;` em `body` para evitar barra de rolagem horizontal em telas `320px` com zoom tipográfico.

- [x] **Step 4: Executar testes para verificar passagem**

Run: `npm.cmd --prefix frontend-web test -- src/context/FonteContext.test.tsx`
Expected: PASS em todos os testes de `FonteContext.test.tsx`.

- [x] **Step 5: Commit**

```powershell
git add frontend-web/src/context/FonteContext.tsx frontend-web/src/context/FonteContext.test.tsx frontend-web/src/index.css
git commit -m "feat(web): adicionar FonteContext com escala tipografica e persistencia defensiva"
```

---

### Task 3: Controles Acessíveis `A-` / `A` / `A+` (`ControleFonte.tsx`) e Integração no `Header.tsx` (`CT-O4-05`)

**Files:**
- Create: `frontend-web/src/components/common/ControleFonte.tsx`
- Modify: `frontend-web/src/components/Header.tsx:1-41`
- Test: `frontend-web/src/components/common/ControleFonte.test.tsx`
- Test: `frontend-web/src/components/Header.test.tsx`

**Interfaces:**
- Consumes: `useFonte`, `FonteProvider`, `ESCALA_FONTE_STORAGE_KEY` de `frontend-web/src/context/FonteContext.tsx`.
- Produces:
  - `export const ControleFonte: React.FC` em `frontend-web/src/components/common/ControleFonte.tsx`.
  - `Header` em `frontend-web/src/components/Header.tsx` mantendo `HeaderProps { onNavigateHome?: (e: React.MouseEvent<HTMLAnchorElement>) => void; }`, agora contendo skip-link `#conteudo-principal` e `<ControleFonte />` na faixa superior acessível.

- [x] **Step 1: Escrever testes em `ControleFonte.test.tsx` e atualizar `Header.test.tsx`**

Em `frontend-web/src/components/common/ControleFonte.test.tsx` (`CT-O4-05`):
- `deve renderizar botões A-, A e A+ com alvos mínimos de 48px e indicador "Tamanho do texto: Padrão (100%)"`.
- `deve iniciar com A- desabilitado (disabled e aria-disabled="true") e A com aria-pressed="true"`.
- `deve aumentar a fonte ao clicar em A+ (115% e depois 130%), desabilitar A+ no máximo, persistir em localStorage e anunciar mudança em role="status"`.
- `deve diminuir ao clicar em A- e voltar ao padrão (100%) ao clicar em A`.
- `deve preservar o estado ao remontar o componente lendo do localStorage`.

Em `frontend-web/src/components/Header.test.tsx`:
- Envolver `<Header />` com `<FonteProvider>`, validar que a logo oficial Acesso (`width="188"`, `height="46"`), `"Aracaju · SE"`, o link de pular para o conteúdo principal (`href="#conteudo-principal"`) e os botões `A-`, `A`, `A+` são renderizados dentro de `role="banner"`.

- [x] **Step 2: Executar testes para confirmar falha**

Run: `npm.cmd --prefix frontend-web test -- src/components/common/ControleFonte.test.tsx src/components/Header.test.tsx`
Expected: FAIL por ausência de `ControleFonte.tsx` e ausência dos controles no `Header`.

- [x] **Step 3: Implementar `ControleFonte.tsx` e atualizar `Header.tsx`**

- Em `frontend-web/src/components/common/ControleFonte.tsx`:
  - Container `<div role="group" aria-label="Ajuste do tamanho do texto" className="flex flex-wrap items-center gap-2">`.
  - Indicador textual visível: `Tamanho do texto: {configEscala.rotulo}` (ex.: `Tamanho do texto: Padrão (100%)`).
  - Três `<button type="button">` com `min-h-[48px] min-w-[48px] px-3`, cores de alto contraste (`bg-[#F0F4F8] border-[#CBD5E1] text-[#084F4F]`, botão ativo/padrão com realce nítido + `aria-pressed`), foco visível `focus:outline-none focus:ring-3 focus:ring-[#084F4F]`:
    - `A-` (`aria-label="Diminuir tamanho do texto"`, `disabled={!podeDiminuir}`, `aria-disabled={!podeDiminuir}`)
    - `A` (`aria-label="Restaurar tamanho padrão do texto"`, `aria-pressed={escala === 'padrao'}`)
    - `A+` (`aria-label="Aumentar tamanho do texto"`, `disabled={!podeAumentar}`, `aria-disabled={!podeAumentar}`)
  - Região `<span className="sr-only" role="status" aria-live="polite">` anunciando mudanças (somente após interação do usuário, evitando ruído no carregamento inicial).
- Em `frontend-web/src/components/Header.tsx`:
  - Adicionar skip-link acessível (`sr-only focus:not-sr-only`) para `#conteudo-principal` no topo do `<header>`.
  - Adicionar barra superior sutil (`border-b border-[#E2E8F0] bg-[#F7FAF9]`) contendo `<ControleFonte />` alinhada à largura `max-w-4xl`, mantendo `flex-wrap` sem overflow em `320px`, acima da linha principal da logo Acesso e `"Aracaju · SE"`.

- [x] **Step 4: Executar testes para verificar passagem**

Run: `npm.cmd --prefix frontend-web test -- src/components/common/ControleFonte.test.tsx src/components/Header.test.tsx`
Expected: PASS em ambos os arquivos.

- [x] **Step 5: Commit**

```powershell
git add frontend-web/src/components/common/ControleFonte.tsx frontend-web/src/components/common/ControleFonte.test.tsx frontend-web/src/components/Header.tsx frontend-web/src/components/Header.test.tsx
git commit -m "feat(web): implementar controles acessiveis de tamanho de fonte A-/A/A+ no Header"
```

---

### Task 4: Badge de Data de Atualização e Frescor (`BadgeDataAtualizacao.tsx`) em `ServiceCard` e `DetalheServicoPage` (`CT-O4-06`)

**Files:**
- Create: `frontend-web/src/components/common/BadgeDataAtualizacao.tsx`
- Modify: `frontend-web/src/components/ServiceCard.tsx:1-40`
- Modify: `frontend-web/src/pages/DetalheServicoPage.tsx:1-10,180-208`
- Test: `frontend-web/src/components/common/BadgeDataAtualizacao.test.tsx`
- Test: `frontend-web/src/components/ServiceCard.test.tsx`
- Test: `frontend-web/src/pages/DetalheServicoPage.test.tsx`

**Interfaces:**
- Consumes: `Calendar` de `lucide-react`; `ResumoServico` e `DetalheServico` de `frontend-web/src/types/service.ts`.
- Produces:
  - Em `frontend-web/src/components/common/BadgeDataAtualizacao.tsx`:
    - `export interface BadgeDataAtualizacaoProps { dataAtualizacaoFormatada?: string | null; rotuloAtualizacao?: string | null; publicadaEm?: string | null; variante?: 'card' | 'detalhe'; }`
    - `export function formatarDataPublicacaoFallback(publicadaEm?: string | null): string | null`
    - `export const BadgeDataAtualizacao: React.FC<BadgeDataAtualizacaoProps>`

- [x] **Step 1: Escrever testes em `BadgeDataAtualizacao.test.tsx`, `ServiceCard.test.tsx` e `DetalheServicoPage.test.tsx`**

Em `frontend-web/src/components/common/BadgeDataAtualizacao.test.tsx` (`CT-O4-06`):
- `deve renderizar dataAtualizacaoFormatada ("Informação verificada em 20 de outubro de 2026") e rotuloAtualizacao ("Atualizado recentemente") com ícone Calendar aria-hidden`.
- `deve aplicar destaque acolhedor de atenção quando rotuloAtualizacao for "Recomendamos confirmar com o órgão"`.
- `deve usar fallback formatado de publicadaEm (ISO válido) quando dataAtualizacaoFormatada vier nulo/ausente`.
- `deve retornar vazio (não renderizar nada nem "Invalid Date") quando todos os campos forem nulos, vazios ou data inválida`. *(Review Focus #3)*

Em `frontend-web/src/components/ServiceCard.test.tsx`:
- Adicionar teste com `dataAtualizacaoFormatada: '20 de outubro de 2026'` e `rotuloAtualizacao: 'Atualizado recentemente'` verificando exibição no card; manter teste legado existente verde.

Em `frontend-web/src/pages/DetalheServicoPage.test.tsx`:
- Adicionar teste com `dataAtualizacaoFormatada` e `rotuloAtualizacao` no mock de `DetalheServico` verificando que o badge aparece no `<header>` logo abaixo do órgão responsável e coexiste com `AvisoFonteIndisponivel` (ADR-017) quando uma fonte falha.

- [x] **Step 2: Executar testes para confirmar falha**

Run: `npm.cmd --prefix frontend-web test -- src/components/common/BadgeDataAtualizacao.test.tsx src/components/ServiceCard.test.tsx src/pages/DetalheServicoPage.test.tsx`
Expected: FAIL por ausência de `BadgeDataAtualizacao.tsx`.

- [x] **Step 3: Implementar `BadgeDataAtualizacao.tsx` e integrar em `ServiceCard.tsx` e `DetalheServicoPage.tsx`**

- Em `frontend-web/src/components/common/BadgeDataAtualizacao.tsx`:
  - `formatarDataPublicacaoFallback`: valida `new Date(publicadaEm)` (`!Number.isNaN(date.getTime())`) e formata com `Intl.DateTimeFormat('pt-BR', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'America/Maceio' })`; retorna `null` se vazio ou inválido.
  - Determina `dataExibicao = dataAtualizacaoFormatada?.trim() || formatarDataPublicacaoFallback(publicadaEm)` e `rotulo = rotuloAtualizacao?.trim() || null`. Se ambos forem `null`, retorna `null`.
  - Renderiza `Calendar` (`aria-hidden="true"`), texto `"Informação verificada em ${dataExibicao}"` e pill de frescor:
    - Padrão (`"Atualizado recentemente"` / `"Informação verificada"`): `bg-[#F1F5F9] text-[#334155] border border-[#CBD5E1]` (contraste WCAG AA garantido).
    - Atenção (`"Recomendamos confirmar com o órgão"`): `bg-[#FFF0EB] text-[#9A2F19] border border-[#FF7A5C]`.
  - Layout com `flex flex-wrap items-center gap-2` para quebrar linha sem estourar em `320px`.
- Em `frontend-web/src/components/ServiceCard.tsx`: renderizar `<BadgeDataAtualizacao dataAtualizacaoFormatada={service.dataAtualizacaoFormatada} rotuloAtualizacao={service.rotuloAtualizacao} publicadaEm={service.publicadaEm} variante="card" />` entre o nome do órgão e o botão `"Ver detalhes do serviço"`.
- Em `frontend-web/src/pages/DetalheServicoPage.tsx`: renderizar `<BadgeDataAtualizacao dataAtualizacaoFormatada={detalhe.dataAtualizacaoFormatada} rotuloAtualizacao={detalhe.rotuloAtualizacao} publicadaEm={detalhe.publicadaEm} variante="detalhe" />` no `<header>` logo abaixo de `"Órgão responsável: ..."`.

- [x] **Step 4: Executar testes para verificar passagem**

Run: `npm.cmd --prefix frontend-web test -- src/components/common/BadgeDataAtualizacao.test.tsx src/components/ServiceCard.test.tsx src/pages/DetalheServicoPage.test.tsx`
Expected: PASS em todos os três arquivos.

- [x] **Step 5: Commit**

```powershell
git add frontend-web/src/components/common/BadgeDataAtualizacao.tsx frontend-web/src/components/common/BadgeDataAtualizacao.test.tsx frontend-web/src/components/ServiceCard.tsx frontend-web/src/components/ServiceCard.test.tsx frontend-web/src/pages/DetalheServicoPage.tsx frontend-web/src/pages/DetalheServicoPage.test.tsx
git commit -m "feat(web): exibir badge de data de atualizacao e frescor nos cards e detalhes"
```

---

### Task 5: Painel de Busca por Necessidade com IA e Fallback Transparente (`BuscaNecessidadePanel.tsx`) (`CT-O4-07`, `CT-O4-08`)

**Files:**
- Create: `frontend-web/src/components/busca/BuscaNecessidadePanel.tsx`
- Test: `frontend-web/src/components/busca/BuscaNecessidadePanel.test.tsx`

**Interfaces:**
- Consumes:
  - `buscarPorNecessidade`, `ErroValidacaoNecessidadeError`, `LimiteRequisicoesError` de `frontend-web/src/services/servicoService.ts`
  - `NecessidadeBuscaResponse`, `ServicoRecomendado` de `frontend-web/src/types/service.ts`
  - Ícones `Sparkles`, `Info`, `RefreshCw` de `lucide-react`
- Produces:
  - Em `frontend-web/src/components/busca/BuscaNecessidadePanel.tsx`:
    - `export interface BuscaNecessidadePanelProps { onSelectService: (servicoId: string) => void; relatoInicial?: string; resultadoInicial?: NecessidadeBuscaResponse | null; onEstadoChange?: (relato: string, resultado: NecessidadeBuscaResponse | null) => void; onAnuncioAcessivel?: (mensagem: string) => void; }`
    - `export const BuscaNecessidadePanel: React.FC<BuscaNecessidadePanelProps>`

- [x] **Step 1: Escrever testes em `frontend-web/src/components/busca/BuscaNecessidadePanel.test.tsx`**

Cobrir (`CT-O4-07`, `CT-O4-08` e Review Focus #2, #4):
- `deve renderizar campo de relato com contador de caracteres (0 / 500) e botão "Buscar orientação" com min-h-[48px]`.
- `deve validar relato vazio, só pontuação ("...") ou menor que 3 caracteres sem chamar API, exibir role="alert" e focar textarea`. *(Review Focus #4)*
- `deve exibir estado de carregamento com aria-busy="true", enviar POST via buscarPorNecessidade e renderizar orientação geral, cards recomendados com "Por que foi sugerido:" e avisoTransparencia (origem GEMINI_AI)` (`CT-O4-07`).
- `deve acionar onSelectService com o id do serviço recomendado ao clicar em "Ver detalhes do serviço"`.
- `deve exibir aviso acolhedor e transparente de catálogo oficial quando origem === 'FALLBACK_TEXTUAL'` (`CT-O4-08`).
- `deve exibir mensagem orientadora amigável quando servicosRecomendados vier vazio`.
- `deve exibir erro acolhedor preservando o texto digitado e permitir "Tentar novamente" em erro de rede ou HTTP 429`. *(Review Focus #2)*

- [x] **Step 2: Executar testes para confirmar falha**

Run: `npm.cmd --prefix frontend-web test -- src/components/busca/BuscaNecessidadePanel.test.tsx`
Expected: FAIL por módulo `BuscaNecessidadePanel` não encontrado.

- [x] **Step 3: Implementar `BuscaNecessidadePanel.tsx`**

Decisões fixadas pela especificação:
- Validação local antes da rede: `const limpo = relato.replace(/\s+/g, ' ').trim();` e contagem de caracteres alfanuméricos (`(limpo.match(/[\p{L}\p{N}]/gu) ?? []).length < 3`) -> erro `'Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.'`; `limpo.length > 500` -> erro `'Use um relato mais curto, com até 500 caracteres.'`; foco retornado ao `<textarea id="ir-necessidade-input">`.
- Contador acessível: `<p id="ir-necessidade-contador" className="text-base text-[#46534F]">{relato.length} / 500 caracteres</p>`.
- Placeholder orientador (`HANDOFF-ONDA-4.md`): `'Ex.: Minha mãe tem 68 anos e precisa de remédios para pressão sem pagar…'`.
- Durante requisição: container com `aria-busy="true"`, botão desabilitado exibindo `'Buscando orientação…'` e feedback `role="status"` (`'Analisando sua necessidade para encontrar os serviços certos…'`).
- Painel de resposta (`resultado`):
  - Caixa calma de orientação (`bg-[#E6F3F1] border-l-4 border-[#0D6E6E] rounded-r-[8px] p-6`): título `h2` (`id="ir-necessidade-results-title"`, `tabIndex={-1}`, focado via `useEffect` após nova busca) com texto `'Orientação sugerida para sua necessidade'` e parágrafo `resultado.orientacaoGeral`.
  - Se `resultado.origem === 'FALLBACK_TEXTUAL'`: banner informativo calmo (`bg-[#F0F4F8] border-l-4 border-[#084F4F] p-4 rounded-r-[8px]`) com ícone `Info` (`aria-hidden="true"`) informando explicitamente: `'Busca realizada diretamente no catálogo oficial de serviços de Aracaju.'`.
  - Lista de cards (`resultado.servicosRecomendados`): para cada `ServicoRecomendado`, `<article>` com `h3` (`servico.nome`), `explicacaoBreve`, `orgaoNome`, tarja destacada `Por que foi sugerido: {servico.motivoRecomendacao}` e botão `<button id="btn-detalhes-nec-${servico.id}" type="button" onClick={() => onSelectService(servico.id)} aria-label="Ver detalhes do serviço: ${servico.nome}" className="... min-h-[48px] ...">Ver detalhes do serviço</button>`.
  - Se `resultado.servicosRecomendados.length === 0`: caixa neutra convidando a reformular o relato ou usar a busca por palavra-chave.
  - Rodapé permanente de transparência anti-alucinação exibindo `resultado.avisoTransparencia` (com fallback textual do contrato se vazio).
- Notifica `onEstadoChange?.(relato, novoResultado)` e `onAnuncioAcessivel?.(...)` para sincronização com `App.tsx`.

- [x] **Step 4: Executar testes para verificar passagem**

Run: `npm.cmd --prefix frontend-web test -- src/components/busca/BuscaNecessidadePanel.test.tsx`
Expected: PASS em todos os testes de `BuscaNecessidadePanel.test.tsx`.

- [x] **Step 5: Commit**

```powershell
git add frontend-web/src/components/busca/BuscaNecessidadePanel.tsx frontend-web/src/components/busca/BuscaNecessidadePanel.test.tsx
git commit -m "feat(web): implementar painel acessivel BuscaNecessidadePanel com IA e fallback"
```

---

### Task 6: Integração na Tela Principal (`App.tsx`), Preservação de Estado/Foco e Verificação Final

**Files:**
- Modify: `frontend-web/src/App.tsx:1-259`
- Test: `frontend-web/src/App.test.tsx`

**Interfaces:**
- Consumes:
  - `FonteProvider` de `frontend-web/src/context/FonteContext.tsx`
  - `BuscaNecessidadePanel` de `frontend-web/src/components/busca/BuscaNecessidadePanel.tsx`
  - `NecessidadeBuscaResponse` de `frontend-web/src/types/service.ts`
- Produces:
  - `export type ModoBusca = 'PALAVRA_CHAVE' | 'NECESSIDADE';` em `frontend-web/src/App.tsx`.
  - Preserva integralmente `extrairRota`, `TipoRota`, `RotaAtiva` e todos os fluxos de roteamento SPA da Onda 2.

- [x] **Step 1: Escrever testes de integração em `frontend-web/src/App.test.tsx`**

Adicionar casos sem alterar os 11 testes existentes:
- `deve permitir alternar para "Explicar minha necessidade", exibir serviços recomendados, navegar para detalhes e restaurar modo/resultados/foco ao voltar`. *(Review Focus #5)*
- `deve permitir ajustar tamanho de fonte via A+/A- no Header e manter escala aplicada ao navegar para DetalheServicoPage`.
- `deve exibir aviso calmo de fallback textual no fluxo completo da tela inicial quando backend responder FALLBACK_TEXTUAL`.

- [x] **Step 2: Executar testes para confirmar falha**

Run: `npm.cmd --prefix frontend-web test -- src/App.test.tsx`
Expected: FAIL nos novos testes porque a alternância de modo e o `FonteProvider` ainda não estão integrados em `App.tsx`.

- [x] **Step 3: Integrar `FonteProvider`, alternância de modo e restauração de foco em `App.tsx`**

- Envolver a árvore retornada por `App` em `<FonteProvider>...</FonteProvider>`.
- Adicionar estados:
  - `modoBusca: ModoBusca` (padrão `'PALAVRA_CHAVE'`)
  - `relatoNecessidade: string` (`''`)
  - `resultadoNecessidade: NecessidadeBuscaResponse | null` (`null`)
  - `origemFocoRef` (`'PALAVRA_CHAVE' | 'NECESSIDADE'`) para saber se deve restaurar foco em `btn-detalhes-${id}` ou `btn-detalhes-nec-${id}` ao voltar de `DetalheServicoPage`.
- Na rota `'BUSCA'`, renderizar grupo acessível de alternância (`role="group" aria-label="Escolha como prefere buscar"`, botões `min-h-[48px]` com `aria-pressed` e ícones `Search` / `MessageSquareText` marcados com `aria-hidden="true"`):
  - Botão 1: `'Buscar por palavra-chave'`
  - Botão 2: `'Explicar minha necessidade'`
- Quando `modoBusca === 'PALAVRA_CHAVE'`, renderizar `SearchBar`, `SearchFeedback` e `ServiceList` exatamente como hoje.
- Quando `modoBusca === 'NECESSIDADE'`, renderizar `<BuscaNecessidadePanel onSelectService={handleSelectServiceFromNecessidade} relatoInicial={relatoNecessidade} resultadoInicial={resultadoNecessidade} onEstadoChange={...} onAnuncioAcessivel={setAnuncioAcessivel} />`.
- Ao clicar no logo (`handleNavigateHome`) ou voltar de acesso direto, manter comportamento existente retornando o foco ao campo ativo do modo atual.

- [x] **Step 4: Executar suíte completa de testes e build de produção**

Run:
```powershell
npm.cmd --prefix frontend-web test
npm.cmd --prefix frontend-web run build
```
Expected:
- `vitest run`: 100% dos arquivos e testes verdes (88 testes anteriores + novos testes da Onda 4, 0 falhas).
- `tsc -b && vite build`: compilação TypeScript estrita e bundle Vite concluídos com exit code `0` sem erros.

- [x] **Step 5: Commit**

```powershell
git add frontend-web/src/App.tsx frontend-web/src/App.test.tsx
git commit -m "feat(web): integrar FonteProvider e alternancia de Busca por Necessidade no App"
```

---

## Matriz de Cobertura dos Critérios da Issue #40

| Critério | Onde é implementado | Onde é verificado |
| :--- | :--- | :--- |
| **`CT-O4-05`** (`A-`, `A`, `A+` + `localStorage`) | Tasks 2 e 3 (`FonteContext.tsx`, `ControleFonte.tsx`, `Header.tsx`) | `FonteContext.test.tsx`, `ControleFonte.test.tsx`, `Header.test.tsx`, `App.test.tsx` |
| **`CT-O4-06`** (Badge de data amigável e seguro) | Tasks 1 e 4 (`service.ts`, `BadgeDataAtualizacao.tsx`, `ServiceCard.tsx`, `DetalheServicoPage.tsx`) | `BadgeDataAtualizacao.test.tsx`, `ServiceCard.test.tsx`, `DetalheServicoPage.test.tsx` |
| **`CT-O4-07`** (Busca por necessidade envia `POST` e exibe serviços + aviso IA) | Tasks 1, 5 e 6 (`servicoService.ts`, `BuscaNecessidadePanel.tsx`, `App.tsx`) | `servicoService.test.ts`, `BuscaNecessidadePanel.test.tsx`, `App.test.tsx` |
| **`CT-O4-08`** (Aviso acolhedor quando `origem === 'FALLBACK_TEXTUAL'`) | Tasks 1, 5 e 6 (`servicoService.ts`, `BuscaNecessidadePanel.tsx`, `App.tsx`) | `servicoService.test.ts`, `BuscaNecessidadePanel.test.tsx`, `App.test.tsx` |
| **Build & Regressão Web** (`tsc -b && vite build` + 88 testes existentes) | Task 6 | `npm.cmd --prefix frontend-web test` e `npm.cmd --prefix frontend-web run build` |
