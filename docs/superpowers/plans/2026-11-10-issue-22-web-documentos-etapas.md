# [Issue #22] Frontend Web: Documentos, Requisitos e Etapas — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar os critérios da Onda 2 para Documentos/Requisitos (`F05`/`MVP-04`) e Etapas (`F06`/`MVP-05`) na aplicação Web em React 19, exibindo badges de natureza acessíveis, fonte oficial por item com links seguros, aviso de confirmação oficial e estado neutro de ausência conhecida (`RN-05`).

**Architecture:** Módulo puro de sanitização de URL (`urlOficial.ts`) para validação estrita de links externos sem credenciais; extensão dos tipos do domínio (`types/service.ts`) para suportar `natureza`, `requerConfirmacaoOficial`, `situacao` e `referenciaIds`; evolução do componente `BlocosConteudo.tsx` para renderizar badges empilhados verticalmente, resolução desduplicada de referências, caixas informativas calmas e cartões de ausência mantendo cabeçalhos semânticos; integração e sanitização em `DetalheServicoPage.tsx` e `SecaoFontesOficiais.tsx`.

**Tech Stack:** React 19, TypeScript 5.7+, Tailwind CSS 3.4+, Vitest 3.0+, Testing Library, Lucide React (`CheckCircle2`, `Lightbulb`, `Info`, `ExternalLink`).

**Spec:** [`docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md`](file:///c:/Users/Jorge%20Felipe/Documents/GitHub/informaju-mvp/docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md), [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md`](file:///c:/Users/Jorge%20Felipe/Documents/GitHub/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md) e [`docs/design/HANDOFF-ONDA-2.md`](file:///c:/Users/Jorge%20Felipe/Documents/GitHub/informaju-mvp/docs/design/HANDOFF-ONDA-2.md).

## Global Constraints

- **Tipografia e Contraste:** Textos informativos `>= 16px` (`text-base`), títulos de seção em `text-2xl font-semibold text-[#1F2933]`. Contraste WCAG AA `>= 4.5:1` para texto normal e `>= 3:1` para elementos gráficos/bordas.
- **Tokens de Cor Aprovados:**
  - `OBRIGATORIO`: Fundo `#FFF0EB`, borda `#C4492E`, texto+ícone `#9A2F19` (contraste ~6.7:1).
  - `RECOMENDACAO`: Fundo `#E6F3F1`, borda `#0B6B6B`, texto+ícone `#084F4F` (contraste 8.24:1).
  - `OBSERVACAO`: Fundo `#F0F3F2`, borda `#7B8985`, texto+ícone `#1F2933` (contraste 12.5:1).
  - Caixa de confirmação calma: Fundo `#E6F3F1`, borda `#0B6B6B`, texto `#1F2933`, ícone `#084F4F`.
  - Cartão de ausência (`RN-05`): Fundo `#F0F3F2`, borda `#7B8985` com barra lateral de `4px`, texto `#1F2933`.
- **Alvos de Toque:** Links externos e botões interativos com altura mínima `>= 48px` (`min-h-[48px]`) e espaçamento vertical `>= 8px` entre links vizinhos.
- **Acessibilidade 50+ / WCAG AA:** Ícones puramente visuais recebem `aria-hidden="true"`. Links externos abrem em nova aba com `target="_blank" rel="noopener noreferrer"` e texto acessível descritivo único contendo `<span className="sr-only"> (abre outro site em nova aba)</span>` dentro do `<a>`. Nenhum `liveRegion` ou alerta de tempo real em caixas calmas ou cartões estáticos.
- **Validação de Links:** Apenas esquemas `http` ou `https`, sem credenciais embutidas (`userInfo`), sem esquemas executáveis (`javascript:`, `data:`). Inválidas degradam para `null` (sem link clicável).
- **Invariantes de Ausência (`RN-05`):** `DOCUMENTOS_REQUISITOS` e `ETAPAS` mantêm `<h2>` e exibem cartão neutro quando ausentes ou vazios; `ATENDIMENTO` continua totalmente omitido quando vazio.

## Review Focus

1. **URL maliciosa ou com credenciais embutidas:** `https://user:pass@aracaju.se.gov.br` ou `javascript:alert(1)` fornecidas no payload são degradadas para `null` e não renderizam tag `<a>` clicável.
2. **`referenciaIds` órfãos ou vazios:** Item com `referenciaIds: ["ref-inexistente"]` ou `referenciaIds: []` exibe texto padrão `"Fonte: consulte as fontes oficiais do serviço abaixo"` sem quebrar nem tentar acessar índices inválidos.
3. **Item com `natureza: null`:** Não renderiza badge de natureza nem ícone decorativo, exibindo apenas o texto do item e sua procedência.
4. **Blocos `DOCUMENTOS_REQUISITOS` e `ETAPAS` ausentes ou com `situacao: 'SEM_DADOS_CONFIRMADOS'`:** Os títulos `<h2>O que levar?</h2>` e `<h2>Como buscar atendimento?</h2>` permanecem no DOM e exibem a mensagem acolhedora de ausência sem inventar dados, enquanto `ATENDIMENTO` permanece omitido.
5. **Aviso de nova aba para leitores de tela:** Tag `<a>` de consulta à fonte contém a descrição do site e o texto contextual `(abre outro site em nova aba)` em `sr-only` sem depender apenas de atributo `title`.

---

### Task 1: Utilitário de Sanitização e Validação de URLs Oficiais

**Files:**
- Create: `frontend-web/src/utils/urlOficial.ts`
- Test: `frontend-web/src/utils/urlOficial.test.ts`

**Interfaces:**
- Produces: `sanitizarUrlOficial(url: string | null | undefined): string | null`

- [ ] **Step 1: Escrever os testes que falham para `sanitizarUrlOficial`**

```typescript
// frontend-web/src/utils/urlOficial.test.ts
import { describe, it, expect } from 'vitest';
import { sanitizarUrlOficial } from './urlOficial';

describe('sanitizarUrlOficial', () => {
  it('deve aceitar URLs HTTP e HTTPS válidas', () => {
    expect(sanitizarUrlOficial('https://aracaju.se.gov.br/assistencia')).toBe('https://aracaju.se.gov.br/assistencia');
    expect(sanitizarUrlOficial('http://aracaju.se.gov.br/servico')).toBe('http://aracaju.se.gov.br/servico');
  });

  it('deve rejeitar URLs com credenciais embutidas (userInfo)', () => {
    expect(sanitizarUrlOficial('https://usuario:senha@aracaju.se.gov.br')).toBeNull();
    expect(sanitizarUrlOficial('http://admin@aracaju.se.gov.br')).toBeNull();
  });

  it('deve rejeitar esquemas executáveis ou perigosos', () => {
    expect(sanitizarUrlOficial('javascript:alert(1)')).toBeNull();
    expect(sanitizarUrlOficial('data:text/html,<script></script>')).toBeNull();
    expect(sanitizarUrlOficial('file:///etc/passwd')).toBeNull();
  });

  it('deve rejeitar URLs inválidas, relativas ou vazias', () => {
    expect(sanitizarUrlOficial('')).toBeNull();
    expect(sanitizarUrlOficial('   ')).toBeNull();
    expect(sanitizarUrlOficial('/caminho/relativo')).toBeNull();
    expect(sanitizarUrlOficial('não-e-url')).toBeNull();
    expect(sanitizarUrlOficial(null)).toBeNull();
    expect(sanitizarUrlOficial(undefined)).toBeNull();
  });
});
```

- [ ] **Step 2: Rodar teste para verificar falha esperada**

Run: `cd frontend-web && npx vitest run src/utils/urlOficial.test.ts`
Expected: FAIL com "sanitizarUrlOficial is not defined" ou módulo inexistente.

- [ ] **Step 3: Implementar `sanitizarUrlOficial` em `frontend-web/src/utils/urlOficial.ts`**

Implementar função pura validando com `try/catch` via `new URL(url.trim())`:
- Protocolo estritamente `'http:'` ou `'https:'`
- `parsed.username === '' && parsed.password === ''`
- `parsed.hostname` não vazio
- Retornar `parsed.href` no sucesso, `null` na falha.

- [ ] **Step 4: Rodar teste para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/utils/urlOficial.test.ts`
Expected: PASS com 4 testes aprovados.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/utils/urlOficial.ts frontend-web/src/utils/urlOficial.test.ts
git commit -m "feat(web): adicionar utilitario de sanitizacao de URL oficial"
```

---

### Task 2: Extensão de Tipos do Domínio para Suporte à Onda 2

**Files:**
- Modify: `frontend-web/src/types/service.ts:60-120`

**Interfaces:**
- Produces:
  - `NaturezaItemPublicado`: `'OBRIGATORIO' | 'RECOMENDACAO' | 'OBSERVACAO'`
  - `SituacaoBlocoPublicado`: `'COM_ITENS' | 'SEM_DADOS_CONFIRMADOS'`
  - `ItemPublicado`: adicionar `natureza?: NaturezaItemPublicado | null` e `requerConfirmacaoOficial?: boolean`
  - `BlocoPublicado`: adicionar `situacao?: SituacaoBlocoPublicado | null` e `referenciaIds?: string[] | null`

- [ ] **Step 1: Atualizar `frontend-web/src/types/service.ts` com os novos tipos contratuais**

Adicionar as novas tipagens mantendo retrocompatibilidade com código existente:
```typescript
export type NaturezaItemPublicado = 'OBRIGATORIO' | 'RECOMENDACAO' | 'OBSERVACAO';

export type SituacaoBlocoPublicado = 'COM_ITENS' | 'SEM_DADOS_CONFIRMADOS';

export interface ItemPublicado {
  itemId: string;
  ordem: number;
  texto: string;
  referenciaIds: string[];
  urlOficial: string | null;
  natureza?: NaturezaItemPublicado | null;
  requerConfirmacaoOficial?: boolean;
}

export interface BlocoPublicado {
  tipo: TipoBlocoPublicado;
  itens: ItemPublicado[];
  situacao?: SituacaoBlocoPublicado | null;
  referenciaIds?: string[] | null;
}
```

- [ ] **Step 2: Verificar checagem de tipos do TypeScript**

Run: `cd frontend-web && npx tsc --noEmit`
Expected: PASS com 0 erros de compilação.

- [ ] **Step 3: Commit**

```bash
git add frontend-web/src/types/service.ts
git commit -m "feat(web): adicionar tipos de natureza, situacao e confirmacao da Onda 2"
```

---

### Task 3: Evolução do Componente `BlocosConteudo` com Badges, Fontes e Ausência

**Files:**
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.tsx`
- Test: `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`

**Interfaces:**
- Consumes:
  - `BlocosConteudoProps`: `{ blocos: BlocoPublicado[]; referencias?: ReferenciaPublica[]; }`
  - `sanitizarUrlOficial(url)` de `../../utils/urlOficial`
- Produces:
  - Componente React acessível renderizando:
    - Seção "O que levar?" com badges (`Obrigatório`, `Recomendação`, `Observação`), procedência e link de fonte ou cartão de ausência (`RN-05`).
    - Seção "Como buscar atendimento?" com numeração `<ol>`, caixa de confirmação oficial, procedência e link de fonte ou cartão de ausência (`RN-05`).
    - Seção "Onde buscar atendimento?" omitida se vazia.

- [ ] **Step 1: Atualizar testes em `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`**

Expandir a suíte para cobrir todos os cenários da Onda 2:
1. Renderizar badges de natureza (`Obrigatório`, `Recomendação`, `Observação`) com ícones e classes de cores corretas. Itens com `natureza: null` não renderizam badge.
2. Vínculo de procedência desduplicado via `referenciaIds` (`Fonte: Portal SEMFAS`). Se vazio ou sem match, exibir `"Fonte: consulte as fontes oficiais do serviço abaixo"`.
3. Link seguro de fonte por item com `min-h-[48px]`, `target="_blank"`, `rel="noopener noreferrer"` e texto descritivo com aviso de nova aba em `<span className="sr-only">`. URL inválida (`javascript:`) não renderiza link clicável.
4. Caixa informativa calma quando `requerConfirmacaoOficial: true` com texto *"Confirme antes de seguir: esta orientação depende de confirmação direta no canal oficial do órgão..."*.
5. Estado explícito de ausência conhecida (`RN-05`): Quando `DOCUMENTOS_REQUISITOS` e `ETAPAS` estiverem vazios ou ausentes, manter `<h2>O que levar?</h2>` e `<h2>Como buscar atendimento?</h2>` e renderizar os respectivos cartões neutros com barra lateral.
6. Omissão de `ATENDIMENTO`: Se `ATENDIMENTO` estiver vazio ou ausente, **não** renderizar a seção nem título `Onde buscar atendimento?`.

- [ ] **Step 2: Rodar teste para verificar falha esperada**

Run: `cd frontend-web && npx vitest run src/components/detalhes/BlocosConteudo.test.tsx`
Expected: FAIL nos novos comportamentos esperados.

- [ ] **Step 3: Implementar `BlocosConteudo.tsx`**

Implementar em `frontend-web/src/components/detalhes/BlocosConteudo.tsx`:
1. Subcomponente `BadgeNatureza`: renderiza rótulo + ícone (`CheckCircle2`, `Lightbulb`, `Info`) com `aria-hidden="true"` e classes Tailwind conforme tabela de handoff.
2. Subcomponente `CaixaConfirmacaoOficial`: renderiza aviso calmo `#E6F3F1` com borda `#0B6B6B` e ícone `Info` quando `requerConfirmacaoOficial === true`.
3. Helper de resolução de fontes: busca referências por `referenciaIds`, remove duplicadas e formata procedência.
4. Renderização condicional do link de fonte sanitizado com `sanitizarUrlOficial(item.urlOficial)`.
5. Subcomponente `CartaoAusenciaConhecida`: fundo `#F0F3F2`, borda lateral `#7B8985` de 4px, ícone `Info` `#084F4F`, título em negrito e parágrafo descritivo.
6. Sempre avaliar presença de `DOCUMENTOS_REQUISITOS` e `ETAPAS`: se não houver bloco ou `itens.length === 0` ou `situacao === 'SEM_DADOS_CONFIRMADOS'`, renderizar `<h2>` com `CartaoAusenciaConhecida`.
7. `blocoAtendimento` continua sendo exibido somente se existir e tiver `itens.length > 0`.

- [ ] **Step 4: Rodar testes para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/components/detalhes/BlocosConteudo.test.tsx`
Expected: PASS com todos os testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/detalhes/BlocosConteudo.tsx frontend-web/src/components/detalhes/BlocosConteudo.test.tsx
git commit -m "feat(web): implementar badges, procedencia por item e cartoes de ausencia em BlocosConteudo"
```

---

### Task 4: Integração na Tela de Detalhes e Sanitização de Links em Fontes Oficiais

**Files:**
- Modify: `frontend-web/src/pages/DetalheServicoPage.tsx`
- Modify: `frontend-web/src/components/detalhes/SecaoFontesOficiais.tsx`
- Test: `frontend-web/src/pages/DetalheServicoPage.test.tsx`
- Test: `frontend-web/src/components/detalhes/SecaoFontesOficiais.test.tsx`

**Interfaces:**
- Consumes:
  - `BlocosConteudo` com `referencias={detalhe.referencias}`
  - `sanitizarUrlOficial` para links em `SecaoFontesOficiais`

- [ ] **Step 1: Escrever testes em `SecaoFontesOficiais.test.tsx` validando sanitização de link**

Criar ou estender `SecaoFontesOficiais.test.tsx`:
- Verificar que referência com URL válida renderiza link seguro com `target="_blank" rel="noopener noreferrer"`.
- Verificar que referência com URL insegura (`javascript:alert(1)`) não renderiza tag `<a>`, exibindo mensagem de link indisponível.

- [ ] **Step 2: Atualizar `SecaoFontesOficiais.tsx`**

Importar `sanitizarUrlOficial` e aplicar em `ref.url`. Se a URL sanitizada for nula, renderizar o texto alternativo *"Esta referência não tem um link disponível..."*.

- [ ] **Step 3: Atualizar `DetalheServicoPage.tsx` e `DetalheServicoPage.test.tsx`**

- Em `DetalheServicoPage.tsx`: repassar `referencias={detalhe.referencias}` para `<BlocosConteudo />`.
- Em `DetalheServicoPage.test.tsx`: atualizar mocks e adicionar testes validando que os blocos recebem e renderizam as referências corretamente.

- [ ] **Step 4: Rodar testes para verificar aprovação**

Run: `cd frontend-web && npx vitest run src/pages/DetalheServicoPage.test.tsx src/components/detalhes/SecaoFontesOficiais.test.tsx`
Expected: PASS com todos os testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/pages/DetalheServicoPage.tsx frontend-web/src/components/detalhes/SecaoFontesOficiais.tsx frontend-web/src/pages/DetalheServicoPage.test.tsx frontend-web/src/components/detalhes/SecaoFontesOficiais.test.tsx
git commit -m "feat(web): integrar referencias oficiais aos blocos e sanitizar links externos"
```

---

### Task 5: Validação da Suíte Completa e Build Web

**Files:**
- Test: Toda a suíte de testes de `frontend-web`

- [ ] **Step 1: Rodar suíte completa de testes no Vitest**

Run: `cd frontend-web && npx.cmd vitest run`
Expected: PASS (100% dos testes verdes).

- [ ] **Step 2: Executar build de produção do Vite**

Run: `cd frontend-web && npx.cmd vite build`
Expected: Build limpo sem erros de tipagem, compilação ou acessibilidade.

- [ ] **Step 3: Commit final da Issue #22**

```bash
git commit --allow-empty -m "chore(web): consolidar verificacoes e build da Issue #22 (O2-03)"
```

