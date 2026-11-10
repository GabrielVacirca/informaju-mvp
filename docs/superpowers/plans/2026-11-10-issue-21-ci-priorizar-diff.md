# Issue #21 (`O2-02` / `CT-O2-14`): Priorização de Arquivos de Código no Recorte de Diff do Bot de Code Review Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Evoluir `.github/scripts/ai-code-review.js` em arquitetura em camadas para priorizar arquivos de código-fonte e testes (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de `docs/` e demais arquivos ao aplicar o recorte de `50000` caracteres enviado à Gemini API, garantindo comportamento idêntico no GitHub Actions e cobertura automatizada com `node --test`.

**Architecture:** Reorganizar `.github/scripts/ai-code-review.js` internamente em três camadas explícitas de responsabilidade única sem alterar o escopo contratual de arquivos da Issue #21 nem adicionar dependências externas:
1. **Camada de Domínio Pura (Sem I/O):** funções puras exportadas (`extrairCaminhoDoBlocoDiff`, `dividirBlocosDiff`, `ehArquivoPrioritario`, `priorizarDiffParaReview`, `executarAnaliseHeuristica`, `montarComentarioReview`) responsáveis pelo parsing de cabeçalhos `^diff --git `, partição estável em dois grupos de prioridade, recorte em `limiteCaracteres`, regras heurísticas e formatação do parecer.
2. **Camada de Integração / Infraestrutura (Gateways):** funções isoladas para leitura do diff via Git CLI (`obterDiffPullRequest`), consulta à Gemini API (`getCandidateModels`, `callGemini`) aplicando `priorizarDiffParaReview` no envio ao LLM, e publicação de comentário no Pull Request via GitHub REST API (`publicarComentarioPr`), aceitando dependências injetáveis para testes determinísticos sem rede.
3. **Camada de Orquestração & Entrypoint CLI (`runReview` + `ehExecucaoDiretaCli`):** coordena coleta ➔ domínio ➔ publicação, executando automaticamente apenas quando invocado como script principal pelo Node CLI (e nunca ao ser importado pelo runner `node --test`).

**Tech Stack:** Node.js 22+ (ESM nativo sem `package.json` raiz), `node:test`, `node:assert/strict`, `node:child_process`, `node:path`, `node:url`, GitHub Actions (`.github/workflows/code-review.yml`).

**Spec:**
- [Issue #21 (`O2-02`) em `docs/tasks/ISSUES-ONDA-2.md`](../../tasks/ISSUES-ONDA-2.md#L69-L95)
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md`](../../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md#L217-L248) (§5.2 e critério `CT-O2-14`)
- [`docs/development/NOTAS-DE-REVISAO-E-MELHORIAS.md`](../../development/NOTAS-DE-REVISAO-E-MELHORIAS.md) (Backlog técnico de CI do PR #19)
- [`docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`](./2026-11-10-onda-2-plano-mestre.md#L208-L228) (Task 2 — `O2-02`)
- [`.github/scripts/ai-code-review.js`](../../../.github/scripts/ai-code-review.js) e [`.github/workflows/code-review.yml`](../../../.github/workflows/code-review.yml)

---

## Global Constraints

- **Escopo estrito de arquivos (`Onde Mexer`):** modificar apenas `.github/scripts/ai-code-review.js` e criar `.github/scripts/ai-code-review.test.mjs`. Não instalar dependências npm externas nem alterar `.github/workflows/code-review.yml` ou `.github/workflows/ci.yml`.
- **Branch de trabalho:** antes de escrever código na execução, criar uma branch dedicada a partir de `main` atualizada (`chore/issue-21-ci-priorizar-diff`), respeitando `MANUAL-DE-DESENVOLVIMENTO.md`.
- **Regras exatas de prioridade (`CT-O2-14` / O2-02):**
  - Limite padrão: `LIMITE_CARACTERES_DIFF = 50000`.
  - Prioridade 1 (código-fonte/testes): caminhos iniciados por `backend/`, `frontend-web/`, `mobile/`, `scripts/` ou `.github/`.
  - Prioridade 2 (documentação e demais arquivos): caminhos iniciados por `docs/` e qualquer outro caminho fora da Prioridade 1.
  - Preservar a ordem relativa original dos blocos dentro de cada grupo (partição estável).
- **Separação rigorosa em camadas e zero side-effects no `import`:** importar `.github/scripts/ai-code-review.js` em testes unitários jamais pode executar `execSync('git diff ...')`, `fetch(...)` ou `runReview()`.
- **Compatibilidade GitHub Actions & Windows/Linux:** manter execução direta via `node .github/scripts/ai-code-review.js` idêntica com `GITHUB_TOKEN` / `GEMINI_API_KEY` configurados ou ausentes, normalizando comparação de caminhos entre POSIX (`ubuntu-latest`) e Windows (`win32`).
- **Segurança:** nunca registrar `GEMINI_API_KEY` ou `GITHUB_TOKEN` em logs, mensagens de erro ou fixtures de teste.

---

## Review Focus

1. **Diff de `docs/` com 55.000+ caracteres antes de `backend/`, `frontend-web/` ou `mobile/`:** `priorizarDiffParaReview(diff, 50000)` deve posicionar todos os blocos prioritários antes de `docs/`, mantendo o código integralmente visível dentro do corte de `50000` caracteres.
2. **Conteúdo interno de hunk contendo `+diff --git ` ou ` diff --git ` (como em planos Markdown ou testes):** `dividirBlocosDiff` não deve quebrar no meio do corpo de um hunk; a quebra só pode ocorrer em cabeçalhos reais na coluna 0 (`^diff --git `).
3. **Cabeçalhos com aspas, espaços ou renomeação entre grupos (`diff --git "a/docs/rascunho.md" "b/mobile/Minha Tela.dart"`):** `extrairCaminhoDoBlocoDiff` deve priorizar o caminho de destino (`b/...`), remover aspas e escapes básicos de leitura, classificando corretamente como `mobile/` (Prioridade 1).
4. **Entradas limítrofes (`''`, `null`, `undefined`, texto sem `^diff --git `, `limiteCaracteres <= 0` ou bloco único maior que o limite):** não lançar exceção, retornar `''` para entrada vazia/`limiteCaracteres <= 0`, preservar ordem em blocos não-git se houver apenas preâmbulo dentro do limite, e garantir sempre `resultado.length <= limiteCaracteres`.
5. **Importação do módulo no `node --test` e degradação sem tokens no `runReview()`:** importar `.github/scripts/ai-code-review.js` não aciona `runReview()`; executar `runReview()` com dependências injetadas sem `GITHUB_TOKEN`/`GEMINI_API_KEY` conclui sem rede nem exceção emitindo o checklist heurístico no logger.

---

## File Structure

- **Modify:** [`.github/scripts/ai-code-review.js`](../../../.github/scripts/ai-code-review.js) — Reestruturado internamente em Camada de Domínio Pura (parsing/priorização/heurísticas/formatação), Camada de Infraestrutura (Git/Gemini/GitHub com injeção opcional) e Camada de Orquestração CLI (`runReview` + guarda `ehExecucaoDiretaCli`).
- **Create:** [`.github/scripts/ai-code-review.test.mjs`](../../../.github/scripts/ai-code-review.test.mjs) — Suíte unitária e de integração em memória usando `node:test` e `node:assert/strict` (zero chamadas reais de rede ou `git`).

---

### Task 1: Camada de Domínio Pura — Parsing de Cabeçalhos, Partição Estável e `priorizarDiffParaReview`

**Files:**
- Create: `.github/scripts/ai-code-review.test.mjs`
- Modify: `.github/scripts/ai-code-review.js`

**Interfaces:**
- Consumes: `diff` (`string`), `limiteCaracteres` (`number`, default `50000`).
- Produces (exports nomeados ESM em `.github/scripts/ai-code-review.js`):
  - `export const LIMITE_CARACTERES_DIFF = 50000;`
  - `export function extrairCaminhoDoBlocoDiff(bloco)` (`string -> string`)
  - `export function dividirBlocosDiff(diff)` (`string -> string[]`)
  - `export function ehArquivoPrioritario(caminho)` (`string -> boolean`)
  - `export function priorizarDiffParaReview(diff, limiteCaracteres = LIMITE_CARACTERES_DIFF)` (`(string, number?) -> string`)
  - `export function ehExecucaoDiretaCli(argv1, importMetaUrl)` (`(string | undefined, string) -> boolean`)

- [ ] **Step 1: Preparar branch e escrever os testes unitários que falham em `.github/scripts/ai-code-review.test.mjs`**

Garantir que está em uma branch criada a partir de `main` (`git checkout -b chore/issue-21-ci-priorizar-diff`). Criar `.github/scripts/ai-code-review.test.mjs` usando `node:test` e `node:assert/strict` com estes testes exatos:

```js
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  LIMITE_CARACTERES_DIFF,
  extrairCaminhoDoBlocoDiff,
  dividirBlocosDiff,
  ehArquivoPrioritario,
  priorizarDiffParaReview,
} from './ai-code-review.js';

function gerarBlocoDiff(caminho, tamanhoCorpo = 120, caminhoAnterior = caminho) {
  const cabecalho = `diff --git a/${caminhoAnterior} b/${caminho}\nindex 1111111..2222222 100644\n--- a/${caminhoAnterior}\n+++ b/${caminho}\n@@ -1,1 +1,1 @@\n`;
  return `${cabecalho}+${'x'.repeat(tamanhoCorpo)}\n`;
}

test('extrairCaminhoDoBlocoDiff extrai caminho padrao, com aspas/espacos e renomeacoes', () => {
  assert.equal(
    extrairCaminhoDoBlocoDiff(gerarBlocoDiff('backend/src/A.java', 10)),
    'backend/src/A.java',
  );
  assert.equal(
    extrairCaminhoDoBlocoDiff('diff --git "a/mobile/Minha Tela.dart" "b/mobile/Minha Tela.dart"\n+ok\n'),
    'mobile/Minha Tela.dart',
  );
  assert.equal(
    extrairCaminhoDoBlocoDiff(gerarBlocoDiff('mobile/lib/tela.dart', 10, 'docs/rascunho.md')),
    'mobile/lib/tela.dart',
  );
  assert.equal(extrairCaminhoDoBlocoDiff('texto sem cabecalho'), '');
});

test('dividirBlocosDiff separa somente em cabecalhos coluna-0 e ignora linhas de hunk com diff --git', () => {
  const blocoDocsComLiteral =
    'diff --git a/docs/plano.md b/docs/plano.md\n@@ -1,2 +1,3 @@\n+Exemplo:\n+diff --git a/fake/a.js b/fake/a.js\n linha final\n';
  const blocoBackend = gerarBlocoDiff('backend/src/Servico.java', 20);
  const blocos = dividirBlocosDiff(`${blocoDocsComLiteral}${blocoBackend}`);

  assert.equal(blocos.length, 2);
  assert.equal(blocos[0], blocoDocsComLiteral);
  assert.equal(blocos[1], blocoBackend);
});

test('ehArquivoPrioritario reconhece exatamente as cinco pastas prioritarias', () => {
  for (const caminho of [
    'backend/src/App.java',
    'frontend-web/src/App.tsx',
    'mobile/lib/main.dart',
    'scripts/db/seed.sql',
    '.github/scripts/ai-code-review.js',
  ]) {
    assert.equal(ehArquivoPrioritario(caminho), true);
  }
  for (const caminho of ['docs/plano.md', 'README.md', 'docs/backend/nota.md']) {
    assert.equal(ehArquivoPrioritario(caminho), false);
  }
});

test('priorizarDiffParaReview mantem backend e frontend-web intactos quando docs excede 55.000 chars', () => {
  const blocoDocsGrande = gerarBlocoDiff('docs/superpowers/plans/plano-extenso.md', 55500);
  const blocoBackend = gerarBlocoDiff('backend/src/CatalogoController.java', 800);
  const blocoWeb = gerarBlocoDiff('frontend-web/src/App.tsx', 600);
  const diffCompleto = `${blocoDocsGrande}${blocoBackend}${blocoWeb}`;

  const resultado = priorizarDiffParaReview(diffCompleto, LIMITE_CARACTERES_DIFF);

  assert.ok(resultado.length <= 50000);
  assert.ok(resultado.includes(blocoBackend));
  assert.ok(resultado.includes(blocoWeb));
  assert.ok(resultado.indexOf('backend/src/CatalogoController.java') < resultado.indexOf('frontend-web/src/App.tsx'));
  assert.ok(resultado.indexOf('frontend-web/src/App.tsx') < resultado.indexOf('docs/superpowers/plans/plano-extenso.md'));
});

test('priorizarDiffParaReview preserva ordem relativa dos grupos e respeita limites extremos', () => {
  const b1 = gerarBlocoDiff('README.md', 20);
  const b2 = gerarBlocoDiff('mobile/lib/a.dart', 20);
  const b3 = gerarBlocoDiff('docs/guia.md', 20);
  const b4 = gerarBlocoDiff('scripts/db/init.sql', 20);
  const reordenado = priorizarDiffParaReview(`${b1}${b2}${b3}${b4}`, 50000);

  const posMobile = reordenado.indexOf('mobile/lib/a.dart');
  const posScripts = reordenado.indexOf('scripts/db/init.sql');
  const posReadme = reordenado.indexOf('README.md');
  const posDocs = reordenado.indexOf('docs/guia.md');

  assert.ok(posMobile < posScripts);
  assert.ok(posScripts < posReadme);
  assert.ok(posReadme < posDocs);

  assert.equal(priorizarDiffParaReview('', 50000), '');
  assert.equal(priorizarDiffParaReview(null, 50000), '');
  assert.equal(priorizarDiffParaReview(b2, 0), '');
  assert.equal(priorizarDiffParaReview(b2, -10), '');
  assert.equal(priorizarDiffParaReview(gerarBlocoDiff('backend/a.java', 500), 100).length, 100);
});
```

- [ ] **Step 2: Rodar `node --test` para confirmar a falha esperada (RED)**

Run: `node --test .github/scripts/ai-code-review.test.mjs`  
Expected: FAIL (`SyntaxError` ou erro informando que `priorizarDiffParaReview` / funções não estão exportadas em `ai-code-review.js`, além de evitar que o import execute `runReview()`).

- [ ] **Step 3: Implementar as funções puras de domínio e a guarda de CLI em `.github/scripts/ai-code-review.js`**

Refatorar o topo/rodapé de `.github/scripts/ai-code-review.js`:
1. Importar `path` de `'node:path'` e `fileURLToPath` de `'node:url'`.
2. Definir `export const LIMITE_CARACTERES_DIFF = 50000;` e `const PREFIXOS_CODIGO_PRIORITARIOS = ['backend/', 'frontend-web/', 'mobile/', 'scripts/', '.github/'];`.
3. Implementar `extrairCaminhoDoBlocoDiff(bloco)`:
   - Ler a primeira linha começando com `diff --git `.
   - Tratar par `a/...` e `b/...` com ou sem aspas duplas (ex.: regexp para capturar os dois tokens respeitando `"..."` e removendo prefixo `b/` ou `a/`). Preferir o caminho de destino (`b/...`), com fallback para origem (`a/...`).
4. Implementar `dividirBlocosDiff(diff)`:
   - Se `typeof diff !== 'string' || diff.length === 0`, retornar `[]`.
   - Separar com regex ancorada em início de linha `diff.split(/(?=^diff --git )/m).filter((parte) => parte.length > 0)`.
5. Implementar `ehArquivoPrioritario(caminho)`:
   - Retornar `typeof caminho === 'string' && PREFIXOS_CODIGO_PRIORITARIOS.some((prefixo) => caminho.startsWith(prefixo))`.
6. Implementar `priorizarDiffParaReview(diff, limiteCaracteres = LIMITE_CARACTERES_DIFF)`:
   - Se `typeof diff !== 'string' || diff.length === 0 || !Number.isFinite(limiteCaracteres) || limiteCaracteres <= 0`, retornar `''`.
   - Separar blocos via `dividirBlocosDiff(diff)`. Se nenhum bloco começar com `diff --git `, aplicar `diff.slice(0, limiteCaracteres)`.
   - Particionar estavelmente em `blocosPrioritarios` (`ehArquivoPrioritario(extrairCaminhoDoBlocoDiff(bloco))`) e `blocosSecundarios` (`!prioritario`), concatenar `[...blocosPrioritarios, ...blocosSecundarios].join('')` e retornar `.slice(0, limiteCaracteres)`.
7. Substituir `diff.slice(0, 50000)` dentro de `callGemini` por `priorizarDiffParaReview(diff, LIMITE_CARACTERES_DIFF)`.
8. Implementar `export function ehExecucaoDiretaCli(argv1, importMetaUrl)` normalizando `path.resolve(...)` (em `process.platform === 'win32'`, comparar em `.toLowerCase()`), e substituir a chamada solta `runReview();` na última linha por `if (ehExecucaoDiretaCli(process.argv[1], import.meta.url)) { runReview(); }`.

- [ ] **Step 4: Rodar `node --test` para verificar aprovação da Task 1 (GREEN)**

Run: `node --test .github/scripts/ai-code-review.test.mjs`  
Expected: PASS em todos os 5 casos sem disparar `git diff` nem chamadas HTTP reais durante o teste.

- [ ] **Step 5: Commit atômico da Task 1**

```bash
git add .github/scripts/ai-code-review.js .github/scripts/ai-code-review.test.mjs
git commit -m "feat(ci): implementa priorizarDiffParaReview com camada de dominio pura e testes"
```

---

### Task 2: Separação em Camadas (`Domínio`, `Infraestrutura`, `Orquestração`) e Testes de Integração em Memória no `callGemini` / `runReview`

**Files:**
- Modify: `.github/scripts/ai-code-review.js`
- Modify: `.github/scripts/ai-code-review.test.mjs`

**Interfaces:**
- Consumes: `priorizarDiffParaReview`, `LIMITE_CARACTERES_DIFF` (Task 1).
- Produces (exports adicionais testáveis, mantendo API de CLI zero-args intacta):
  - `export function executarAnaliseHeuristica(diff)` (`string -> Array<{ nivel: string, mensagem: string }>`)
  - `export function montarComentarioReview({ geminiAnalysis, feedbackItems })` (`string`)
  - `export function obterDiffPullRequest(execSyncImpl = execSync)` (`string`)
  - `export async function callGemini(diff, options = {})` (`{ apiKey?, fetchImpl?, logger? } -> Promise<string | null>`)
  - `export async function publicarComentarioPr(reviewBody, options = {})` (`{ token?, prNumber?, repo?, fetchImpl?, logger? } -> Promise<boolean>`)
  - `export async function runReview(deps = {})` (`{ env?, execSyncImpl?, fetchImpl?, logger? } -> Promise<string>`)

- [ ] **Step 1: Adicionar testes falhando em `.github/scripts/ai-code-review.test.mjs` para as camadas de Domínio (heurísticas), Infra (`callGemini`) e Orquestração (`runReview`)**

Adicionar asserções cobrindo os cenários:
1. `executarAnaliseHeuristica`: identifica ausência de testes (`⚠️ Atenção (TDD)`), presença de `Test.java` / `.test.tsx` / `test.dart` (`✅ Testes (TDD)`), uso de `: any`, `@Autowired private`, `<div onClick>` e `StatelessWidget` sem `const `.
2. `callGemini`: quando `diff` possui `55.000` chars em `docs/` seguidos de `backend/src/X.java`, com `fetchImpl` mockado (retornando lista de modelos + resposta de parecer) e `apiKey: 'fake-key'`, verifica que o `body.contents[0].parts[0].text` enviado ao Gemini contém integralmente `backend/src/X.java` e recorte de diff `<= 50000` caracteres, e que a chave não vaza no parecer retornado nem em logs.
3. `runReview`:
   - Cenário sem tokens (`env: {}`): retorna markdown com checklist heurístico, **não** chama `fetchImpl` (`0` chamadas), usa `execSyncImpl` injetado e **não** lança exceção.
   - Cenário completo com `GITHUB_TOKEN`, `GEMINI_API_KEY`, `PR_NUMBER: '21'`, `GITHUB_REPOSITORY: 'GabrielVacirca/informaju-mvp'`: verifica invocação à Gemini API seguida de `POST` para `https://api.github.com/repos/GabrielVacirca/informaju-mvp/issues/21/comments` com `Authorization: Bearer ...` e parecer contendo a análise do Gemini + seção heurística.

- [ ] **Step 2: Rodar `node --test` para confirmar falha esperada (RED)**

Run: `node --test .github/scripts/ai-code-review.test.mjs`  
Expected: FAIL (`executarAnaliseHeuristica`, `montarComentarioReview`, `runReview` não exportados ou assinatura sem suporte a injeção).

- [ ] **Step 3: Organizar `.github/scripts/ai-code-review.js` nas 3 camadas preservando 100% do comportamento de produção**

Estruturar `.github/scripts/ai-code-review.js` com cabeçalhos claros de seção:
1. **Camada de Domínio Pura:** `LIMITE_CARACTERES_DIFF`, `extrairCaminhoDoBlocoDiff`, `dividirBlocosDiff`, `ehArquivoPrioritario`, `priorizarDiffParaReview`, `executarAnaliseHeuristica(diff)`, `montarComentarioReview({ geminiAnalysis, feedbackItems })` — sem qualquer dependência de `process.env`, `fetch` ou `child_process`.
2. **Camada de Infraestrutura / Gateways:** `obterDiffPullRequest(execSyncImpl, logger)`, `getCandidateModels(apiKey, fetchImpl, logger)`, `callGemini(diff, options)`, `publicarComentarioPr(reviewBody, options)`. Em `callGemini`, aplicar `const diffPriorizado = priorizarDiffParaReview(diff, LIMITE_CARACTERES_DIFF);` antes de montar o prompt enviado ao modelo.
3. **Camada de Orquestração & Entrypoint CLI:** `runReview(deps = {})` recebendo dependências opcionais com defaults para ambiente real (`process.env`, `execSync`, `fetch`, `console`), retornando `reviewBody` para verificabilidade em teste, invocada apenas quando `ehExecucaoDiretaCli(process.argv[1], import.meta.url)` for verdadeira.

- [ ] **Step 4: Rodar `node --test` para verificar aprovação de toda a suíte (GREEN)**

Run: `node --test .github/scripts/ai-code-review.test.mjs`  
Expected: PASS em todos os testes de domínio, infraestrutura simulada e orquestração.

- [ ] **Step 5: Commit atômico da Task 2**

```bash
git add .github/scripts/ai-code-review.js .github/scripts/ai-code-review.test.mjs
git commit -m "refactor(ci): estrutura ai-code-review em camadas e integra priorizacao ao runReview"
```

---

### Task 3: Verificação Ponta a Ponta e Conformidade com Contrato/PR Checklist

**Files:**
- Verify: `.github/scripts/ai-code-review.js`, `.github/scripts/ai-code-review.test.mjs`

- [ ] **Step 1: Executar suíte completa de testes Node.js**

Run: `node --test .github/scripts/ai-code-review.test.mjs`  
Expected: PASS (100% dos testes passando, `0` falhas).

- [ ] **Step 2: Validar execução direta CLI sem tokens (simulação local segura sem efeitos colaterais no GitHub)**

Run: `node .github/scripts/ai-code-review.js` (em terminal sem `GITHUB_TOKEN`/`GEMINI_API_KEY`)  
Expected: Exit code `0`, exibindo parecer heurístico formatado no console e confirmando que o script roda diretamente no Node 22+ sem erros de importação ESM nem chamadas externas indevidas.

- [ ] **Step 3: Verificar `git diff main...HEAD` e critérios da Issue #21 / `CT-O2-14`**

Confirmar:
- Apenas `.github/scripts/ai-code-review.js`, `.github/scripts/ai-code-review.test.mjs` e o arquivo de plano modificado/marcado foram tocados (nenhum arquivo fora de `Onde Mexer`).
- Todos os critérios de aceite de Issue #21 e `CT-O2-14` atendidos e testados.
- Pronto para abertura de PR vinculando `Closes #21` e marcando **Gabriel Vacirca** como revisor.
