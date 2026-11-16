# Issue #34: Web — Cards de Canais, Horários, Links `tel:` e Ausência Conhecida (`O3-02`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar na aplicação Web (React 19 / TypeScript) os cards estruturados e acessíveis de canais de atendimento (`F09` / `MVP-07`) com horários, badges de agendamento (`F10` / `MVP-08`), links de chamada direta `href="tel:..."`, links para canais digitais seguros e a renderização permanente da seção "Onde buscar atendimento?" com cartão de ausência conhecida (`RN-05`), garantindo conformidade WCAG AA e ergonomia 50+.

**Architecture:** A aplicação Web consome os novos atributos opcionais do bloco `ATENDIMENTO` do contrato da Onda 3 (`CanalTipo`, `horario`, `exigeAgendamento`, `contato`), validando e sanitizando telefones com um utilitário puro defensivo (`telefone.ts`) que gera URIs `tel:+55...` seguras. A renderização é encapsulada no novo componente acessível `CardCanalAtendimento.tsx`, que organiza visual e semanticamente os canais por modalidade (`PRESENCIAL`, `TELEFONICO`, `DIGITAL`) com badges calmas de agendamento (`Ordem de chegada` vs `Exige agendamento prévio`). A seção `<h2>Onde buscar atendimento?</h2>` em `BlocosConteudo.tsx` torna-se permanente no DOM, exibindo o cartão neutro acolhedor de ausência conhecida quando vazia ou sem dados confirmados (`RN-05`).

**Tech Stack:** React 19, TypeScript, Vite, Tailwind CSS v4, Lucide React (`MapPin`, `Phone`, `Globe`, `Clock`, `Calendar`, `Users`, `CheckCircle2`, `Info`, `ExternalLink`), Vitest, React Testing Library, jsdom.

**Spec:**
- `docs/tasks/ISSUES-ONDA-3.md` (Issue #34 - `O3-02`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md` (§3.2, §4, §6: `CT-O3-05` a `CT-O3-08`, `CT-O3-12`)
- `docs/design/HANDOFF-ONDA-3.md` (§2, §3, §4, §5)
- `docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`
- `.agent/skills/acessibilidade-50-mais/SKILL.md`

---

## Global Constraints

- **Retrocompatibilidade estrita (ADR-021):** Novos campos em `ItemPublicado` (`canalTipo`, `horario`, `exigeAgendamento`, `contato`) são estritamente opcionais (`?` e `null`), preservando o parsing e renderização de serviços legados e testes das Ondas 1 e 2.
- **Rastreabilidade e Anti-Alucinação (RN-06):** Todo canal de atendimento deve resolver e apresentar suas fontes oficiais (`referenciaIds`), sem inventar telefones, endereços ou links.
- **Regra de Ausência Conhecida (RN-05):** A seção `<h2>Onde buscar atendimento?</h2>` passa a ser **sempre renderizada** no DOM; quando vazia ou `situacao === 'SEM_DADOS_CONFIRMADOS'`, exibe o cartão neutro padrão sem quebrar a tela.
- **Validação Defensiva de Telefones (CT-O3-03 / CT-O3-06):** Apenas números válidos de 10 dígitos (fixo) ou 11 dígitos (móvel) com DDD brasileiro geram link de chamada direta `<a href="tel:+55XXXXXXXXXXX">`; números malformados ou entradas com protocolos maliciosos (`javascript:`, `data:`) nunca geram links clicáveis e degradam graciosamente para texto comum.
- **Acessibilidade 50+ e WCAG AA:**
  - Alvos de toque $\ge 48\text{px}$ (`min-h-[48px]`) em botões de discagem e links externos.
  - Contraste de cores $\ge 4.5:1$ sobre fundos claros (texto `#1F2933` e `#084F4F` sobre `#FFFFFF` e `#E6F3F1`; alertas `#9A2F19` sobre `#FFF0EB`).
  - Semântica de cabeçalhos (`h3` para títulos dos canais) e ícones decorativos marcados com `aria-hidden="true"`.
  - Links digitais abrem em nova aba com `target="_blank" rel="noopener noreferrer"` e aviso acessível `sr-only` ("abre outro site em nova aba").
  - Resiliência visual em largura de `320px` e ampliação de fonte de até 200% sem estouro horizontal de tela.

---

## Review Focus

1. **Tentativa de injeção ou caracteres inválidos em canal telefônico (`contato: "javascript:alert(1)"` ou `"000-invalido"`):** O componente não pode gerar tag `<a>` com esquema `tel:` ou protocolo arbitrário; deve renderizar o texto como parágrafo neutro seguro (Task 1, Step 1; Task 2, Step 1).
2. **Item com `canalTipo` ausente ou desconhecido (`null` ou string não catalogada):** Não deve estourar erro de renderização nem quebrar a interface; deve exibir badge neutra e descrição legível (Task 2, Step 1).
3. **Badges de agendamento com valor `null` ou `undefined`:** O componente deve omitir a badge de agendamento silenciosamente, sem exibir `"undefined"` ou inventar que é ordem de chegada (Task 2, Step 1).
4. **Lista vazia ou ausência de bloco `ATENDIMENTO`:** A seção `<h2>Onde buscar atendimento?</h2>` deve permanecer montada exibindo o cartão neutro de ausência conhecida (`RN-05`), sem omitir o título da página nem gerar nós órfãos (Task 3, Step 1).
5. **Comportamento responsivo em viewport estreito (320px):** Os botões de ação e badges não podem ultrapassar as margens do card nem truncar palavras essenciais (Task 2, Step 1; Task 4, Step 1).

---

## File Structure

```text
frontend-web/src/
├── types/
│   ├── service.ts                         # [Modify] Adicionar CanalTipo e campos opcionais em ItemPublicado
│   └── service.test.ts                    # [Modify] Atualizar mocks com tipagem estrita da Onda 3
├── utils/
│   ├── telefone.ts                        # [Create] Validador, formatador e gerador de URI tel:+55
│   └── telefone.test.ts                   # [Create] Testes unitários do utilitário de telefonia
├── components/
│   └── detalhes/
│       ├── CardCanalAtendimento.tsx       # [Create] Card acessível para canais (Presencial, Telefone, Digital)
│       ├── CardCanalAtendimento.test.tsx  # [Create] Testes unitários dos cards e modalidades
│       ├── BlocosConteudo.tsx             # [Modify] Seção de atendimento permanente + CartaoAusencia
│       └── BlocosConteudo.test.tsx        # [Modify] Atualizar testes de ausência permanente e itens
└── pages/
    └── DetalheServicoPage.test.tsx        # [Verify] Garantir integração limpa com a página de detalhes
```

---

## Task Decomposition

### Task 1: [Web] Extensão de Tipos e Validador/Formatador Puro de Telefones (`service.ts`, `telefone.ts`)

**Files:**
- Modify: `frontend-web/src/types/service.ts:60-120`
- Create: `frontend-web/src/utils/telefone.ts`
- Test: `frontend-web/src/utils/telefone.test.ts`
- Test: `frontend-web/src/types/service.test.ts`

**Interfaces:**
- Consumes: nenhum utilitário externo (TypeScript puro e regex defensivo).
- Produces:
  - Em `service.ts`:
    - `export type CanalTipo = 'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO';`
    - Em `ItemPublicado`:
      - `canalTipo?: CanalTipo | null;`
      - `horario?: string | null;`
      - `exigeAgendamento?: boolean | null;`
      - `contato?: string | null;`
  - Em `telefone.ts`:
    - `export function apenasDigitos(telefone?: string | null): string`
    - `export function ehTelefoneValido(telefone?: string | null): boolean`
    - `export function formatarTelefone(telefone?: string | null): string`
    - `export function gerarUriTel(telefone?: string | null): string | null`

- [x] **Step 1: Escrever testes unitários em `frontend-web/src/utils/telefone.test.ts`**
- [x] **Step 2: Executar testes para verificar falha**
- [x] **Step 3: Implementar `CanalTipo` em `service.ts` e utilitário `telefone.ts`**
- [x] **Step 4: Executar testes para verificar passagem**
- [x] **Step 5: Commit**

```bash
git add frontend-web/src/types/service.ts frontend-web/src/utils/telefone.ts frontend-web/src/utils/telefone.test.ts
git commit -m "feat(web): adicionar CanalTipo nos contratos e utilitario defensivo de telefonia"
```

---

### Task 2: [Web] Componente Acessível `CardCanalAtendimento` (`CardCanalAtendimento.tsx`)

**Files:**
- Create: `frontend-web/src/components/detalhes/CardCanalAtendimento.tsx`
- Test: `frontend-web/src/components/detalhes/CardCanalAtendimento.test.tsx`

**Interfaces:**
- Consumes:
  - `ItemPublicado`, `ReferenciaPublica` de `frontend-web/src/types/service.ts`
  - `sanitizarUrlOficial` de `frontend-web/src/utils/urlOficial.ts`
  - `formatarTelefone`, `gerarUriTel`, `ehTelefoneValido` de `frontend-web/src/utils/telefone.ts`
  - Ícones de `lucide-react`: `MapPin`, `Phone`, `Globe`, `Clock`, `Calendar`, `Users`, `CheckCircle2`, `Info`, `ExternalLink`
- Produces:
  - `export interface CardCanalAtendimentoProps { item: ItemPublicado; referencias?: ReferenciaPublica[]; }`
  - `export const CardCanalAtendimento: React.FC<CardCanalAtendimentoProps>`

- [x] **Step 1: Escrever testes unitários em `CardCanalAtendimento.test.tsx`**
- [x] **Step 2: Executar testes para verificar falha**
- [x] **Step 3: Implementar `CardCanalAtendimento.tsx`**
- [x] **Step 4: Executar testes para verificar passagem**
- [x] **Step 5: Commit**

---

### Task 3: [Web] Seção Permanente de Atendimento e Ausência Conhecida em `BlocosConteudo` (`BlocosConteudo.tsx`)

**Files:**
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.tsx:140-200`
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`

**Interfaces:**
- Consumes:
  - `CardCanalAtendimento` de `./CardCanalAtendimento`
  - `CartaoAusencia` existente
- Produces:
  - Renderização garantida e permanente de `<h2>Onde buscar atendimento?</h2>` com cards ou cartão neutro `RN-05`.

- [x] **Step 1: Atualizar testes em `BlocosConteudo.test.tsx`**
- [x] **Step 2: Executar testes para verificar falha**
- [x] **Step 3: Modificar `BlocosConteudo.tsx`**
- [x] **Step 4: Executar testes para verificar passagem**
- [x] **Step 5: Commit**

---

### Task 4: [Web] Verificação de Integração, Build de Produção e Matriz de Conformidade (`CT-O3-05` a `CT-O3-08`)

**Files:**
- Test: `frontend-web/src/pages/DetalheServicoPage.test.tsx`
- Test: `frontend-web/src/App.test.tsx`
- Verify: Todas as suítes de teste e compilação de produção

**Steps:**
- [x] **Step 1: Atualizar mocks de teste se necessário em `DetalheServicoPage.test.tsx` e `App.test.tsx`**
- [x] **Step 2: Executar toda a suíte de testes do Frontend Web** (21 passed, 88 passed)
- [x] **Step 3: Executar build de produção TypeScript + Vite** (`tsc -b && vite build` clean em 7.4s)
- [x] **Step 4: Commit**

---

## Self-Review Checklist

1. **Spec Coverage:**
   - `CT-O3-05`: Seção sempre exibida com cartão neutro `RN-05` quando vazia $\rightarrow$ Coberto na **Task 3**.
   - `CT-O3-06`: Canais telefônicos com link acessível `href="tel:..."`, alvo $\ge 48\text{px}$ e leitor de tela anunciando "Ligar para..." $\rightarrow$ Coberto na **Task 1** e **Task 2**.
   - `CT-O3-07`: Canais digitais com link seguro, ícone externo e aviso acessível `sr-only` $\rightarrow$ Coberto na **Task 2**.
   - `CT-O3-08`: Horários e badges de agendamento (`Ordem de chegada` vs `Exige agendamento prévio`) com contraste WCAG AA $\rightarrow$ Coberto na **Task 2**.
   - `CT-O3-12`: Layout do bloco de atendimento em Web sem quebras visuais em telas de 320dp com fonte ampliada a 200% $\rightarrow$ Coberto na **Task 2** e **Task 4**.
2. **Review Focus:**
   - Telefone malformado ou com injeção não gera `tel:` $\rightarrow$ Coberto na Task 1 e Task 2.
   - `canalTipo` nulo degrada com elegância $\rightarrow$ Coberto na Task 2.
   - `exigeAgendamento` nulo omite a badge $\rightarrow$ Coberto na Task 2.
   - Seção permanente em lista vazia com cartão neutro $\rightarrow$ Coberto na Task 3.
   - Layout responsivo $\ge 48\text{px}$ e flex wrap $\rightarrow$ Coberto na Task 2.
3. **Type Consistency:**
   - `CanalTipo`: `'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO'`.
   - `ItemPublicado`: `canalTipo`, `horario`, `exigeAgendamento`, `contato`.
   - `CardCanalAtendimentoProps`: `item: ItemPublicado; referencias?: ReferenciaPublica[];`.
4. **Proportion:**
   - Plano enxuto, direto e acionável com TDD em 4 tarefas incrementais e commits frequentes.
