# Onda 3 — Acessar o Atendimento (Release 2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar o suporte estruturado e acessível a canais, locais, horários e agendamento de atendimento (`F09` / `MVP-07` e `F10` / `MVP-08`), fechando a **Onda 3** em Backend, Frontend Web e Frontend Mobile com 100% de acessibilidade 50+ (WCAG AA).

**Architecture:** Evolução retrocompatível do bloco `ATENDIMENTO` do endpoint `GET /api/v1/servicos/{servicoId}` com enums de modalidade de canal (`CanalTipo`), horários e agendamento, validação defensiva de telefones com esquema `tel:` e links digitais, e renderização de cards acessíveis nos clientes Web (React 19) e Mobile (Flutter) com suporte permanente à seção de atendimento e tratamento de ausência conhecida (`RN-05`).

**Tech Stack:** Java 21 / Spring Boot 4.1.1 (Maven, MockMvc, Jackson, SLF4J), React 19 / TypeScript / Vite / Tailwind CSS (Vitest, Testing Library), Flutter 3.29+ / Dart 3.7+ (`url_launcher`, `share_plus`, flutter_test), PostgreSQL 18.6 (`pg_trgm`).

**Spec:**
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md`](../../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md)
- [`docs/design/HANDOFF-ONDA-3.md`](../../design/HANDOFF-ONDA-3.md)
- [`docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`](../../features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md)

---

## Global Constraints

- **Retrocompatibilidade estrita (ADR-021):** novos campos em `ItemPublicadoDto` e modelos clientes são opcionais; snapshots antigos sem esses campos devem ser desserializados sem erro.
- **Anti-alucinação e Rastreabilidade (RN-06):** nenhum canal, telefone, link ou endereço pode ser publicado ou renderizado sem estar vinculado a uma fonte oficial confirmada (`referenciaIds`).
- **Resiliência e Ausência Conhecida (RN-05):** a seção `<h2>Onde buscar atendimento?</h2>` passa a ser sempre renderizada; se vazia ou sem dados confirmados, exibe cartão neutro acolhedor.
- **Ergonomia e Acessibilidade 50+:** alvos de toque $\ge 48\text{px}$ (Web) e $\ge 56\text{dp}$ (Mobile); contraste de texto $\ge 4.5:1$; suporte a 320dp de largura com fonte a 200%; proibir `MergeSemantics` em torno de botões de ação; cabeçalhos com `Semantics(header: true)`.

---

## Review Focus

1. **Injeção de Esquema ou Protocolo Inválido:** Garantir que strings arbitrárias em `contato` de canais telefônicos nunca gerem URIs perigosas como `javascript:` ou números com caracteres maliciosos; apenas números válidos brasileiros geram link `tel:+55...`.
2. **Degradação de Enums Desconhecidos:** Valores desconhecidos em `canalTipo` no JSON do banco não podem disparar `JacksonException` que zere a resposta da API; devem degradar graciosamente para `null`.
3. **Resiliência a Zoom 200% em 320dp:** Os cards de canais com badges e botões de chamada/link não podem quebrar o layout nem estourar as margens horizontais da tela em telas pequenas com fonte ampliada.
4. **Preservação de Navegação e Foco:** O acionamento de discagem (`tel:`) ou cópia de endereço não pode desestabilizar o scroll ou a árvore de foco da tela de detalhes.
5. **Consistência de Dados do Seed:** O seed `03-seed-cras-detalhes.sql` deve conter dados factuais e confirmados do CRAS em Aracaju (horário 07h às 16h, sem números inventados).

---

## Task Decomposition

### Task 1: [Backend] Contrato Onda 3 — `CanalTipo`, DTOs, `TelefoneValidador`, Parser e Seed

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/dto/CanalTipo.java`
- Create: `backend/src/main/java/com/informaju/catalogo/service/TelefoneValidador.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/ItemPublicadoDto.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java`
- Modify: `scripts/db/03-seed-cras-detalhes.sql`
- Test: `backend/src/test/java/com/informaju/catalogo/service/TelefoneValidadorTest.java` (novo)
- Test: `backend/src/test/java/com/informaju/catalogo/service/ConteudoDetalheParserTest.java`
- Test: `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java`

**Steps:**
- [ ] Criar teste unitário `TelefoneValidadorTest` cobrindo números válidos com DDD (fixo 8 dígitos, móvel 9 dígitos), números com pontuação, números inválidos, e geração de URI `tel:`.
- [ ] Implementar `CanalTipo` enum (`PRESENCIAL`, `DIGITAL`, `TELEFONICO`) com método `deString(String)`.
- [ ] Implementar `TelefoneValidador` com expressões regulares defensivas e sanitização.
- [ ] Estender `ItemPublicadoDto` com `canalTipo`, `horario`, `exigeAgendamento` e `contato`, mantendo os construtores delegantes legados.
- [ ] Atualizar `ConteudoDetalheParser` para extrair os novos campos e normalizar telefones quando `canalTipo == CanalTipo.TELEFONICO`.
- [ ] Atualizar `scripts/db/03-seed-cras-detalhes.sql` com canais reais do CRAS.
- [ ] Executar `cd backend && mvn clean test` e comprovar 100% de testes verdes.

---

### Task 2: [Frontend Web] Cards de Canais, Horários, Agendamento e Cartão de Ausência

**Files:**
- Create: `frontend-web/src/components/detalhes/CardCanalAtendimento.tsx`
- Create: `frontend-web/src/components/detalhes/CardCanalAtendimento.test.tsx`
- Modify: `frontend-web/src/types/service.ts`
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.tsx`
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`

**Steps:**
- [ ] Adicionar `CanalTipo` e campos opcionais em `ItemPublicado` em `service.ts`.
- [ ] Escrever teste TDD em `CardCanalAtendimento.test.tsx` cobrindo canal telefônico (`href="tel:..."`), canal digital (`target="_blank"`), canal presencial e badges de agendamento.
- [ ] Implementar `CardCanalAtendimento.tsx` com acessibilidade WCAG AA (alvos de toque $\ge 48\text{px}$, `aria-label` completo, ícones com `aria-hidden`).
- [ ] Atualizar `BlocosConteudo.tsx` para sempre exibir a seção `<h2>Onde buscar atendimento?</h2>`, usando `CardCanalAtendimento` para itens e `CartaoAusencia` quando não houver canais.
- [ ] Atualizar testes de `BlocosConteudo.test.tsx` e validar com `cd frontend-web && npm test && npm run build`.

---

### Task 3: [Frontend Mobile] Widgets de Canais, Abertura `tel:` via `url_launcher` e A11y 50+

**Files:**
- Modify: `mobile/lib/data/models/bloco_publicado.dart`
- Modify: `mobile/lib/core/services/abridor_link_externo.dart`
- Create: `mobile/lib/ui/widgets/detalhes/card_canal_atendimento.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`
- Modify: `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Test: `mobile/test/card_canal_atendimento_test.dart` (novo)
- Test: `mobile/test/bloco_conteudo_test.dart`
- Test: `mobile/test/detalhes_servico_screen_test.dart`

**Steps:**
- [ ] Adicionar enum `CanalTipo` e campos em `ItemPublicado` em `bloco_publicado.dart`.
- [ ] Estender `AbridorLinkExterno` para aceitar URIs com esquema `tel:` e `https:`.
- [ ] Escrever testes de widget em `card_canal_atendimento_test.dart` validando discagem, abertura digital, badges e layout `320dp @ 200%`.
- [ ] Implementar `CardCanalAtendimento` em Flutter com alvos mínimos de 56dp, contraste WCAG AA e `Semantics`.
- [ ] Atualizar `BlocoConteudo` e `DetalhesServicoScreen` para garantir renderização permanente de atendimento com fallback de ausência conhecida (`RN-05`).
- [ ] Validar com `cd mobile && flutter analyze && flutter test` (zero issues e 100% verde).

---

### Task 4: [Integração & Fechamento] Matriz de Conformidade Onda 3 (`CT-O3-01` a `CT-O3-12`)

**Files:**
- Testes ponta a ponta e auditoria documental

**Steps:**
- [ ] Validar todas as suítes de teste em todos os ecossistemas:
  - Backend: `cd backend && mvn clean test`
  - Frontend Web: `cd frontend-web && npm test && npm run build`
  - Frontend Mobile: `cd mobile && flutter analyze && flutter test`
  - CI Script: `node --test .github/scripts/ai-code-review.test.mjs`
- [ ] Confirmar que o fluxo da **Onda 3** funciona ponta a ponta sem dependência de IA (`CT-O3-12`).
- [ ] Atualizar as documentações de acompanhamento e changelog da arquitetura.
