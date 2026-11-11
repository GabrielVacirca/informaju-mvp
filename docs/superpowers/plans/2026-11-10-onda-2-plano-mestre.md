# Onda 2 — Preparar e Agir (Release 1: F05, F06, F13) — Plano Mestre de Implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status do Plano:** Planejamento aprovado por Gabriel Vacirca em 10/11/2026; Tasks 1 (`Issue #20` / PR #27), 2 (`Issue #21` / PR #26), 3 (`Issue #22` / PR #28) e Web de `O2-05` (`Issue #24` / PR #29) concluídas e mescladas na `main`. Em execução: trilha Mobile (**#23** liberada e **#25** aguardando #23, detalhadas em `docs/tasks/ISSUES-ONDA-2.md`).

**Goal:** Concluir as funcionalidades da **Onda 2 — Preparar e Agir** (`F05`/`MVP-04`, `F06`/`MVP-05` e `F13`/`MVP-06`) e fechar a abertura real de links externos no Mobile (`F07`/`MVP-03`) juntamente com o polimento técnico de rastreabilidade (`MDC`) e revisão automatizada (CI), encerrando a **Release 1** do Roadmap do InformAju em Backend, Web e Mobile com 100% de aderência à acessibilidade 50+.

**Architecture:** Evolução retrocompatível da API REST `GET /api/v1/servicos/{servicoId}` (ADR-021) adicionando `natureza` e `requerConfirmacaoOficial` em `ItemPublicadoDto` e `situacao` / `referenciaIds` em `BlocoPublicadoDto`, com desserialização defensiva por campo em `ConteudoDetalheParser` e filtro HTTP `RequestTraceFilter` (`OncePerRequestFilter` + SLF4J `MDC`). No Web (React 19), adiciona roteamento estável `/servicos/{servicoId}` via History API + compartilhamento via Web Share / Clipboard e renderização enriquecida dos blocos. No Mobile (Flutter 3.29+), adiciona tokens de contraste derivados, serviços injetáveis para `share_plus` e `url_launcher`, badges/avisos acessíveis e suíte automatizada com `meetsGuideline(...)` e `320dp @ 200%`.

**Tech Stack:** Java 21 LTS, Spring Boot 3.4.3, JUnit 5 / MockMvc; Node.js 22 (script CI); React 19, TypeScript ~5.7, Vite 6, Tailwind CSS 4, Lucide React, Vitest 3, Testing Library; Flutter >= 3.29.0, Dart >= 3.7.0, `http: ^1.3.0`, `intl: ^0.20.3`, `share_plus`, `url_launcher`, `flutter_test`.

**Spec:**
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md`](../../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md) (v0.1.1 — Contrato retrocompatível ADR-021 e `CT-O2-01`..`CT-O2-15`)
- [`docs/design/HANDOFF-ONDA-2.md`](../../design/HANDOFF-ONDA-2.md) (v0.1.1 — Handoff visual, copy 50+, tokens Acesso e auditoria a11y)
- [`docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md`](../../features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md) (Playbook `F05`/`MVP-04` e `F06`/`MVP-05`)
- [`docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md`](../../features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md) (Playbook `F13`/`MVP-06` e fechamento `F07`/`MVP-03`)
- [`fontes-originais/Projeto MVP 4 Periodo/Docs/Roadmap/InformAju_Roadmap_do_Produto_v1.0.pdf`](../../../fontes-originais/Projeto%20MVP%204%20Periodo/Docs/Roadmap/InformAju_Roadmap_do_Produto_v1.0.pdf) (Release 1: `F02, F04, F07, F05, F06, F13`)
- [`.agent/skills/acessibilidade-50-mais/SKILL.md`](../../../.agent/skills/acessibilidade-50-mais/SKILL.md)

---

## Global Constraints

- **Nenhuma alteração no código de produto antes da aprovação formal do pacote da Onda 2 e abertura das Issues para os devs (Onda 1 já encerrada com merge do PR #19 em `main`).**
- **Arquitetura Modular (ADR-018):** `catalogo` lê apenas versões publicadas; zero dependência do módulo `orientacaoia`/IA na Onda 2.
- **Paleta Acesso v1.1.0 + Alto Contraste:**
  - `#0B6B6B` (`primaryTeal`), `#084F4F` (`primaryDark`), `#E6F3F1` (`primarySoft`/`badgeBackground`), `#F0F3F2` (`neutralSurface`), `#FFF0EB` (`alertBackground`), `#1F2933` (`textDark`), `#46534F` (`textSecondary`), `#D7DEDC` (`divider`), `#7B8985` (`fieldBorder`).
  - Tokens derivados obrigatórios: `#9A2F19` (`alertForeground`) e `#C4492E` (`alertOutline`). **`#FF7A5C` (`coral`) é proibido como cor de texto, ícone ou borda funcional isolada** (contraste 2.31:1 sobre `#FFF0EB`), sendo reservado apenas à barra lateral decorativa de 4px/4dp.
- **Tipografia & Alvos 50+:** texto de leitura >= `16px/16sp` (incluindo linha `Fonte: ...` e `SnackBar`), entrelinha >= `1.5`, alvos táteis >= `48 × 48 px/dp` com >= `8px/8dp` entre links vizinhos, zero altura fixa, sem `IntrinsicHeight` em containers expansíveis no Flutter e compatível com `320 px/dp` a `200%`.
- **Semântica & Leitores de Tela:**
  - Web: foco programático no `h1` ao abrir `/servicos/{servicoId}` direto; foco em `#ir-search-web` ao ir para busca de acesso direto; `<div role="status" aria-live="polite">` persistente no DOM; `(abre outro site em nova aba)` dentro do `<a>`.
  - Mobile: `Semantics(header: true)` nos títulos; links por item fora de `MergeSemantics`; `liveRegion: false` nos cards estáticos de etapa/ausência; `ElevatedButtonThemeData` com `Size(48, 56)` (nunca `double.infinity`).
- **Privacidade & Veracidade (RN-01, RN-05, RN-10):** zero dados pessoais ou termos buscados no texto compartilhado; URLs validadas estritamente (`http`/`https`, host não vazio, sem `userInfo`); zero criação de dados públicos fictícios.

---

## Review Focus

1. **Desserialização de `natureza` / `situacao` desconhecidos no `ConteudoDetalheParser`:** Um valor desconhecido no JSON do banco **nunca** pode causar `JacksonException` global que devolva `referencias: []` e `blocos: []` (violaria `RN-01`). Deve degradar apenas o campo desconhecido (`natureza -> null`; `situacao -> inferFromItens`).
2. **Contradições `situacao` × `itens`, `ordem < 1`, blocos duplicados e URLs inválidas:** Testar explicitamente `COM_ITENS` com `itens: []`, `SEM_DADOS_CONFIRMADOS` com `[item1]`, `ordem: 0`, dois blocos `DOCUMENTOS_REQUISITOS` e URLs como `javascript:alert(1)` ou `https://user:pass@exemplo.gov.br` (degradando URL inválida para `null`).
3. **Acesso direto Web a `/servicos/{id}` com parâmetros externos e IDs inválidos:** Testar `/servicos/srv-cras-aracaju-01?fbclid=123`, `/servicos/%E0%A4%A` (URI malformada), `/servicos/@invalido!` (HTTP 400 vs 404), `/servicos/` vazio e retorno sem `history.back()` quando `!cameFromSearch`, além da limpeza de `ultimoCardFocadoRef` após focar o card.
4. **Compartilhamento Web/Mobile sob falhas e cancelamentos:** Testar `AbortError` silencioso e `navigator.share` síncrono (sem `await` prévio), ausência de URL duplicada no `navigator.share`, falha dupla `share` + `clipboard`, e no Mobile `ShareResultStatus.dismissed` (sem acionar fallback `Clipboard`), `ShareResultStatus.unavailable`, `launchUrl` retornando `false` / lançando `PlatformException`, e proibição de `localhost`/`10.0.2.2` na URL compartilhada.
5. **Acessibilidade 50+ em largura `320dp` com fonte `200%` e `meetsGuideline`:** Testar número de etapa de 2 dígitos (`10`) + badge `Recomendação` + aviso de confirmação oficial + link longo de fonte + cartão de ausência conhecida + botão *"Compartilhar orientação"*, validando `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` e ausência de `MergeSemantics` envolvendo o botão do item.

---

## Mapa de Dependências e Quebra de Issues (Onda 2)

```mermaid
flowchart TD
    M19["Marco Concluído: Merge do PR #19 (Onda 1) na main"] --> O201["O2-01 (Backend): Contrato Onda 2 + RequestTraceFilter/MDC"]
    M19 --> O202["O2-02 (CI): Priorização de código no ai-code-review.js"]
    O201 --> O203["O2-03 (Web): Documentos, Requisitos e Etapas (F05/F06)"]
    O201 --> O204["O2-04 (Mobile): Documentos, Requisitos e Etapas (F05/F06)"]
    O203 --> O205["O2-05 (Web): Rota /servicos/:id e Compartilhar (F13)"]
    O204 --> O206["O2-06 (Mobile): Compartilhar + url_launcher real (F13/F07)"]

    classDef backend fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px;
    classDef ci fill:#f3e8ff,stroke:#7e22ce,stroke-width:2px;
    classDef web fill:#fef3c7,stroke:#d97706,stroke-width:2px;
    classDef mobile fill:#e0e7ff,stroke:#4338ca,stroke-width:2px;
    class O201 backend;
    class O202 ci;
    class O203,O205 web;
    class O204,O206 mobile;
```

| Ordem | Issue Planejada | Camada | Features (Roadmap / Backlog) | Depende de | Pode rodar em paralelo com |
| :---: | :--- | :---: | :--- | :--- | :--- |
| **1ª** | **O2-01** Contrato Onda 2 + Polimento Backend | Backend / SQL | `F05`/`MVP-04`, `F06`/`MVP-05`, Notas PR #14 | `main` (Onda 1 concluída) | **O2-02** |
| **1ª** | **O2-02** Recorte inteligente de diff no Bot CI | CI / GitHub | Notas PR #19 | `main` (Onda 1 concluída) | **O2-01** |
| **2ª** | **O2-03** Web Documentos, Requisitos e Etapas | Web (React 19) | `F05`/`MVP-04`, `F06`/`MVP-05` | **O2-01** | **O2-04** |
| **2ª** | **O2-04** Mobile Documentos, Requisitos e Etapas | Mobile (Flutter) | `F05`/`MVP-04`, `F06`/`MVP-05` | **O2-01** | **O2-03** |
| **3ª** | **O2-05** Web Rota Estável e Compartilhar | Web (React 19) | `F13`/`MVP-06` | **O2-03** | **O2-06** |
| **3ª** | **O2-06** Mobile Compartilhar e Abertura Real de Links | Mobile (Flutter) | `F13`/`MVP-06`, `F07`/`MVP-03` | **O2-04** | **O2-05** |

---

## File Structure

```text
backend/
├── src/main/java/com/informaju/
│   ├── common/
│   │   ├── filter/RequestTraceFilter.java               # [Create] OncePerRequestFilter (X-Request-Id + SLF4J MDC)
│   │   └── exception/GlobalExceptionHandler.java        # [Modify] Lê MDC/atributo sem duplicar geração
│   └── catalogo/
│       ├── controller/ServicoController.java            # [Modify] Remove geração duplicada de requestId; usa validação limpa
│       ├── dto/
│       │   ├── NaturezaItemPublicado.java               # [Create] Enum: OBRIGATORIO, RECOMENDACAO, OBSERVACAO
│       │   ├── SituacaoBlocoPublicado.java              # [Create] Enum: COM_ITENS, SEM_DADOS_CONFIRMADOS
│       │   ├── ItemPublicadoDto.java                    # [Modify] Adiciona natureza + requerConfirmacaoOficial + construtor 5-args
│       │   ├── BlocoPublicadoDto.java                   # [Modify] Adiciona situacao + referenciaIds + construtor 2-args
│       │   └── ReferenciaPublicaDto.java                # [Modify] Saneamento seguro de url na projeção
│       └── service/
│           ├── ConteudoDetalheParser.java               # [Modify] Parsing seguro por campo, invariantes e validação URL
│           ├── ServicoService.java                      # [Modify] Garante uso consistente de validações
│           └── UrlOficialValidador.java                 # [Create] Valida http/https sem userInfo e sem esquemas locais
└── src/test/java/com/informaju/
    ├── common/filter/RequestTraceFilterTest.java        # [Create] Testes de X-Request-Id + MDC
    └── catalogo/
        ├── service/ConteudoDetalheParserTest.java       # [Create] Testes de enum desconhecido, invariantes e URLs
        └── controller/ServicoControllerTest.java        # [Modify] Novos testes MockMvc Onda 2 + regressão

scripts/db/
└── 03-seed-cras-detalhes.sql                            # [Modify] Enriquece seed local com natureza/situacao/confirmação

.github/
├── scripts/ai-code-review.js                            # [Modify] Prioriza hunks de código antes de docs/ no recorte 50KB
└── scripts/ai-code-review.test.mjs                      # [Create] Teste unitário Node (`node --test`) para recorte de diff

frontend-web/src/
├── types/service.ts                                     # [Modify] NaturezaItemPublicado, SituacaoBlocoPublicado, campos opcionais
├── utils/
│   ├── urlOficial.ts                                    # [Create] Validador HTTP/HTTPS sem credenciais
│   ├── compartilharOrientacao.ts                        # [Create] URL pública, formatação RN-10, Web Share / Clipboard
│   └── compartilharOrientacao.test.ts                   # [Create] Testes unitários de formatação, AbortError e fallbacks
├── services/
│   ├── servicoService.ts                                # [Modify] Mapeia HTTP 400 REQUISICAO_INVALIDA -> ServicoNaoDisponivelError
│   └── servicoService.test.ts                           # [Modify] Adiciona teste de HTTP 400
├── components/
│   ├── Header.tsx                                       # [Modify] Navegação SPA no link '/' preservando Ctrl/Cmd+Click
│   └── detalhes/
│       ├── BlocosConteudo.tsx                           # [Modify] Badges, fonte por item, confirmação oficial, ausência RN-05
│       ├── BlocosConteudo.test.tsx                      # [Modify] Atualiza cenário blocos: [] e cobre todos os estados Onda 2
│       ├── SecaoFontesOficiais.tsx                      # [Modify] Usa validador urlOficial.ts
│       ├── BotaoCompartilharOrientacao.tsx              # [Create] Botão 48px+ + <div role="status" aria-live="polite">
│       └── BotaoCompartilharOrientacao.test.tsx         # [Create] Testes de acessibilidade e anúncios
├── pages/
│   ├── DetalheServicoPage.tsx                           # [Modify] Passa referencias aos blocos, integra compartilhar, document.title
│   └── DetalheServicoPage.test.tsx                      # [Modify] Cobre compartilhar, ausência e fluxo direto
├── App.tsx                                              # [Modify] Roteamento /servicos/:id, popstate, foco direto, live region global
└── App.test.tsx                                         # [Modify] Testes de rota direta, ?fbclid=, popstate e limpeza de foco

mobile/
├── pubspec.yaml                                         # [Modify] Adiciona share_plus e url_launcher (após gate)
├── lib/
│   ├── core/
│   │   ├── theme.dart                                   # [Modify] alertForeground, alertOutline, Size(48, 56), TextButtonTheme, focus
│   │   └── services/
│   │       ├── url_validador.dart                       # [Create] Validação estrita http/https sem userInfo
│   │       ├── abridor_link_externo.dart                # [Create] Abstração injetável sobre url_launcher
│   │       ├── compartilhamento_formatter.dart          # [Create] Formatação canônica RN-10 + INFORMAJU_WEB_ORIGIN
│   │       └── compartilhador_orientacao.dart           # [Create] Abstração injetável sobre share_plus + Clipboard
│   ├── data/
│   │   ├── datasources/catalogo_api_client.dart         # [Modify] Preserva statusCode 400/404 para mapeamento consistente
│   │   └── models/bloco_publicado.dart                  # [Modify] NaturezaItemPublicado, SituacaoBlocoPublicado, invariantes
│   └── ui/
│       ├── screens/detalhes_servico_screen.dart         # [Modify] 400->naoEncontrado, links reais, botão compartilhar, blocos sempre
│       └── widgets/detalhes/
│           ├── aviso_fonte_banner.dart                  # [Modify] Ícone em alertForeground, ClipRRect+Stack (sem IntrinsicHeight)
│           ├── bloco_conteudo.dart                      # [Modify] Badges, fonte por item, confirmação calma, ausência RN-05, sem MergeSemantics no link
│           ├── secao_explicacao.dart                    # [Modify] Semantics(header: true) nos títulos
│           └── secao_fontes_oficiais.dart               # [Modify] Semantics(header: true), Semantics(hint) no botão, linha >= 16sp
└── test/
    ├── core/
    │   ├── theme_test.dart                              # [Modify] Contraste de alertForeground / alertOutline
    │   └── services/
    │       ├── url_validador_test.dart                  # [Create] Testes de esquemas bloqueados e credenciais
    │       └── compartilhamento_formatter_test.dart     # [Create] Testes de resumo ~220 chars, ADR-017, RN-10 e origem
    ├── data/models/detalhe_servico_test.dart            # [Modify] Testes de natureza, situacao e invariantes
    └── ui/
        ├── widgets/detalhes/bloco_conteudo_test.dart    # [Modify] Badges, ausência, confirmação, no-MergeSemantics no botão, 320dp/200%
        └── screens/detalhes_servico_screen_test.dart    # [Modify] Fakes de link/share, dismissed vs unavailable, 400, meetsGuideline
```

---

## Tarefas Executáveis (TDD Passo a Passo)

### Task 1 [Issue Planejada O2-01]: Backend — Evolução Retrocompatível do Contrato e `RequestTraceFilter` / `MDC`

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/dto/NaturezaItemPublicado.java`, `SituacaoBlocoPublicado.java`, `backend/src/main/java/com/informaju/catalogo/service/UrlOficialValidador.java`, `backend/src/main/java/com/informaju/common/filter/RequestTraceFilter.java`
- Modify: `ItemPublicadoDto.java`, `BlocoPublicadoDto.java`, `ReferenciaPublicaDto.java`, `ConteudoDetalheParser.java`, `ServicoController.java`, `GlobalExceptionHandler.java`, `scripts/db/03-seed-cras-detalhes.sql`
- Test: `backend/src/test/java/com/informaju/catalogo/service/ConteudoDetalheParserTest.java`, `backend/src/test/java/com/informaju/common/filter/RequestTraceFilterTest.java`, `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java`

**Interfaces:**
- Produces:
  - `NaturezaItemPublicado` (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`)
  - `SituacaoBlocoPublicado` (`COM_ITENS`, `SEM_DADOS_CONFIRMADOS`)
  - `ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial, NaturezaItemPublicado natureza, boolean requerConfirmacaoOficial)` + delegante 5-args
  - `BlocoPublicadoDto(TipoBlocoPublicado tipo, List<ItemPublicadoDto> itens, SituacaoBlocoPublicado situacao, List<String> referenciaIds)` + delegante 2-args
  - `UrlOficialValidador.validarOuNulo(String url)` (`String`)
  - `RequestTraceFilter` (define `MDC` `"requestId"` e atributo `"requestId"` no `HttpServletRequest`)

- [ ] **Step 1: Escrever testes que falham para `ConteudoDetalheParserTest` e `UrlOficialValidador`**
  - Cobrir: JSON legado Onda 1 sem `natureza`/`situacao`/`requerConfirmacaoOficial`; JSON com `natureza: "TIPO_DESCONHECIDO"` preservando `referencias` e `blocos` inteiros (sem wipeout); `situacao: "COM_ITENS"` com `itens: []` normalizando para `SEM_DADOS_CONFIRMADOS`; `situacao: "SEM_DADOS_CONFIRMADOS"` com itens não vazios priorizando `COM_ITENS`; `ordem: 0` ajustada para `1`; blocos duplicados deduplicados; URLs `javascript:alert(1)` e `https://user:pass@site.gov.br` convertidas para `null`.
- [ ] **Step 2: Rodar testes no Maven para confirmar falha esperada**
  - Run: `cd backend && mvn test -Dtest=ConteudoDetalheParserTest`
  - Expected: FAIL (tipos novos ainda não existem).
- [ ] **Step 3: Implementar enums, `UrlOficialValidador`, construtores delegantes dos DTOs e `ConteudoDetalheParser` seguro**
  - Em `ConteudoDetalheParser`, ler a árvore `JsonNode` (em vez de `readValue` direto para o record completo com falha global) ou usar desserializador seguro por enum para que **nenhum** valor desconhecido em `natureza`/`situacao` acione descarte de `referencias` e `blocos`.
  - Aplicar `UrlOficialValidador.validarOuNulo` tanto em `ItemPublicadoDto.urlOficial` quanto em `ReferenciaPublicaDto.url`.
- [ ] **Step 4: Escrever e validar testes do `RequestTraceFilterTest` e novos cenários em `ServicoControllerTest`**
  - Testar propagação de `X-Request-Id` customizado e geração automática quando ausente no `MDC` e na resposta JSON (200, 400 `PARAMETRO_DESCONHECIDO`, 404, 422 `TERMO_OBRIGATORIO`), garantindo limpeza do `MDC` após a requisição.
- [ ] **Step 5: Implementar `RequestTraceFilter` (`OncePerRequestFilter`), simplificar `ServicoController` / `GlobalExceptionHandler` e atualizar `scripts/db/03-seed-cras-detalhes.sql`**
  - No `03-seed-cras-detalhes.sql`, adicionar `situacao: "COM_ITENS"`, `natureza` (`OBRIGATORIO` / `RECOMENDACAO`) e `requerConfirmacaoOficial` coerentes mantendo apenas referências oficiais SEMFAS/GOV.BR.
- [ ] **Step 6: Rodar suíte completa do backend e verificar 100% verde**
  - Run: `cd backend && mvn clean test --batch-mode`
  - Expected: PASS em todos os testes (47 existentes + novos testes Onda 2).
- [ ] **Step 7: Commit da tarefa O2-01**
  - `git commit -m "feat(catalogo): evoluir contrato Onda 2 e adicionar RequestTraceFilter com MDC"`

---

### Task 2 [Issue Planejada O2-02]: CI — Priorização de Código-Fonte no Bot de Review

**Files:**
- Modify: `.github/scripts/ai-code-review.js`
- Create: `.github/scripts/ai-code-review.test.mjs`

**Interfaces:**
- Produces: função pura exportável `priorizarDiffParaReview(String diff, int limiteCaracteres)` (ou módulo auxiliar compatível com execução direta do CLI no GitHub Actions).

- [ ] **Step 1: Escrever teste automatizado (`node --test`) reproduzindo truncamento por `docs/`**
  - Montar diff sintético com 55.000 caracteres em `diff --git a/docs/...` seguido de 2.000 caracteres em `diff --git a/backend/src/...`, afirmando que a saída recortada contém integralmente o hunk de `backend/src/...`.
- [ ] **Step 2: Rodar teste para confirmar falha atual**
  - Run: `node --test .github/scripts/ai-code-review.test.mjs`
  - Expected: FAIL (`priorizarDiffParaReview` não existe).
- [ ] **Step 3: Implementar `priorizarDiffParaReview` em `.github/scripts/ai-code-review.js`**
  - Dividir o diff por cabeçalhos `^diff --git ` preservando ordem relativa dentro de dois grupos: prioridade 1 (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) e prioridade 2 (`docs/` e demais arquivos), aplicando o corte de `50000` caracteres após reordenar e garantindo que rodar como script principal no Actions continue chamando `runReview()`.
- [ ] **Step 4: Rodar teste Node e validar**
  - Run: `node --test .github/scripts/ai-code-review.test.mjs`
  - Expected: PASS.
- [ ] **Step 5: Commit da tarefa O2-02**
  - `git commit -m "chore(ci): priorizar arquivos de codigo no recorte de diff do bot de review"`

---

### Task 3 [Issue Planejada O2-03]: Frontend Web — Documentos, Requisitos e Etapas (`F05`/`MVP-04` e `F06`/`MVP-05`)

**Files:**
- Create: `frontend-web/src/utils/urlOficial.ts`
- Modify: `frontend-web/src/types/service.ts`, `frontend-web/src/components/detalhes/BlocosConteudo.tsx`, `frontend-web/src/components/detalhes/SecaoFontesOficiais.tsx`, `frontend-web/src/pages/DetalheServicoPage.tsx`
- Test: `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`, `frontend-web/src/pages/DetalheServicoPage.test.tsx`, `frontend-web/src/components/detalhes/SecaoFontesOficiais.test.tsx`

**Interfaces:**
- Consumes: `ItemPublicado` (`natureza?`, `requerConfirmacaoOficial?`), `BlocoPublicado` (`situacao?`, `referenciaIds?`)
- Produces:
  - `sanitizarUrlOficial(url: string | null | undefined): string | null`
  - `BlocosConteudo({ blocos: BlocoPublicado[], referencias?: ReferenciaPublica[] })`

- [ ] **Step 1: Atualizar e expandir testes em `BlocosConteudo.test.tsx` e `DetalheServicoPage.test.tsx`**
  - Cobrir: badges `Obrigatório`, `Recomendação`, `Observação` e ausência de badge para `null`; resolução desduplicada de `referenciaIds` (e mensagem padrão sem assumir `referencias[0]` quando vazio/desconhecido); link único `Consultar fonte: ...` com `(abre outro site em nova aba)` dentro do `<a>` apenas para `urlOficial` HTTP/HTTPS válida; caixa calma `#E6F3F1` de confirmação oficial para `requerConfirmacaoOficial: true` em etapa e documento; cabeçalhos `<h2>` mantidos com cartão neutro RN-05 quando `DOCUMENTOS_REQUISITOS` ou `ETAPAS` estiverem ausentes ou `SEM_DADOS_CONFIRMADOS`; `Onde buscar atendimento?` omitido quando vazio.
- [ ] **Step 2: Rodar Vitest para verificar falha esperada**
  - Run: `cd frontend-web && npm test -- src/components/detalhes/BlocosConteudo.test.tsx`
  - Expected: FAIL.
- [ ] **Step 3: Implementar `urlOficial.ts`, evoluir `types/service.ts`, `BlocosConteudo.tsx`, `SecaoFontesOficiais.tsx` e `DetalheServicoPage.tsx`**
  - Aplicar estritamente os tokens e copy de `HANDOFF-ONDA-2.md` (§2.2 e §2.3), com linha `Fonte: ...` em `text-base` (`>= 16px`), alvos `min-h-[48px]` e espaçamento `>= 8px` entre links.
- [ ] **Step 4: Rodar testes Web e build de produção**
  - Run: `cd frontend-web && npm test && npm run build`
  - Expected: PASS e build limpo.
- [ ] **Step 5: Commit da tarefa O2-03**
  - `git commit -m "feat(web): exibir natureza, fonte por item, confirmacao e ausencia em blocos"`

---

### Task 4 [Issue Planejada O2-04]: Frontend Mobile — Documentos, Requisitos e Etapas (`F05`/`MVP-04` e `F06`/`MVP-05`)

**Files:**
- Modify: `mobile/lib/core/theme.dart`, `mobile/lib/data/models/bloco_publicado.dart`, `mobile/lib/ui/widgets/detalhes/aviso_fonte_banner.dart`, `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`, `mobile/lib/ui/widgets/detalhes/secao_explicacao.dart`, `mobile/lib/ui/widgets/detalhes/secao_fontes_oficiais.dart`, `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Test: `mobile/test/core/theme_test.dart`, `mobile/test/data/models/detalhe_servico_test.dart`, `mobile/test/ui/widgets/detalhes/bloco_conteudo_test.dart`, `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes: payload evoluído de `GET /api/v1/servicos/{servicoId}`
- Produces:
  - `NaturezaItemPublicado` / `SituacaoBlocoPublicado` em `bloco_publicado.dart`
  - `AppTheme.alertForeground` (`#9A2F19`) e `AppTheme.alertOutline` (`#C4492E`)
  - `BlocoConteudo({ required BlocoPublicado bloco, List<ReferenciaPublica> referencias = const [], void Function(String url)? onAbrirLink })`

- [ ] **Step 1: Escrever testes falhando em `detalhe_servico_test.dart`, `theme_test.dart` e `bloco_conteudo_test.dart`**
  - Cobrir: parsing defensivo e invariantes `situacao`/`itens`; badges (`Obrigatório`, `Recomendação`, `Observação`, `null`) sem `Icons.check_circle_outline` genérico nos documentos; etapa `10` com pílula `BorderRadius.circular(999)` e caixa calma de confirmação (`liveRegion: false`); cartão neutro de ausência conhecida com `Semantics(header: true)`; remoção de `MergeSemantics` ao redor do botão de link do item; verificação `MediaQuery(size: Size(320, 640), textScaler: TextScaler.linear(2.0))` e `meetsGuideline` (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`).
- [ ] **Step 2: Rodar `flutter test` para confirmar falha esperada**
  - Run: `cd mobile && flutter test test/ui/widgets/detalhes/bloco_conteudo_test.dart`
  - Expected: FAIL.
- [ ] **Step 3: Atualizar `theme.dart`, `bloco_publicado.dart`, `aviso_fonte_banner.dart`, `secao_explicacao.dart`, `secao_fontes_oficiais.dart`, `bloco_conteudo.dart` e `detalhes_servico_screen.dart`**
  - Em `theme.dart`: `ElevatedButtonThemeData` com `Size(48, 56)` (não `double.infinity`), `TextButtonThemeData` com `Size(48, 48)` e `MaterialTapTargetSize.padded`, e `alertForeground`/`alertOutline`.
  - Em `aviso_fonte_banner.dart` e `bloco_conteudo.dart`: substituir `IntrinsicHeight` por `ClipRRect` + `Stack`/`Positioned` e remover `AppTheme.coral` dos ícones.
  - Em `detalhes_servico_screen.dart`: sempre renderizar `DOCUMENTOS_REQUISITOS` e `ETAPAS` (passando bloco vazio sintético `SEM_DADOS_CONFIRMADOS` quando `null`).
- [ ] **Step 4: Rodar `flutter analyze` e `flutter test`**
  - Run: `cd mobile && flutter analyze && flutter test`
  - Expected: `No issues found!` e 100% dos testes aprovados.
- [ ] **Step 5: Commit da tarefa O2-04**
  - `git commit -m "feat(mobile): evoluir documentos, etapas e acessibilidade 50+ da Onda 2"`

---

### Task 5 [Issue Planejada O2-05]: Frontend Web — Rota Estável `/servicos/{servicoId}` e Compartilhar Orientação (`F13`/`MVP-06`)

**Files:**
- Create: `frontend-web/src/utils/compartilharOrientacao.ts`, `frontend-web/src/utils/compartilharOrientacao.test.ts`, `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.tsx`, `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.test.tsx`
- Modify: `frontend-web/src/services/servicoService.ts`, `frontend-web/src/services/servicoService.test.ts`, `frontend-web/src/components/Header.tsx`, `frontend-web/src/pages/DetalheServicoPage.tsx`, `frontend-web/src/pages/DetalheServicoPage.test.tsx`, `frontend-web/src/App.tsx`, `frontend-web/src/App.test.tsx`

**Interfaces:**
- Consumes: `DetalheServico`, `sanitizarUrlOficial`
- Produces:
  - `formatarTextoCompartilhamento(detalhe, urlServico, incluirUrlNoTexto?)`
  - `compartilharOrientacao(detalhe, urlServico)`
  - `BotaoCompartilharOrientacao({ detalhe: DetalheServico })`
  - Roteamento SPA `/servicos/:servicoId` em `App.tsx`

- [ ] **Step 1: Escrever testes que falham para `compartilharOrientacao.test.ts`, `BotaoCompartilharOrientacao.test.tsx`, `servicoService.test.ts` (400) e `App.test.tsx` (rota direta + `popstate`)**
  - Cobrir: truncamento de `explicacao` (~220 chars), aviso ADR-017 com nome da fonte afetada, ausência de dados pessoais/termo buscado, `navigator.share` síncrono sem URL duplicada, `AbortError` silencioso, fallback `Clipboard` + `<div role="status" aria-live="polite">` persistente, HTTP 400 -> `ServicoNaoDisponivelError`, rota `/servicos/srv-cras-01?fbclid=xyz` abrindo direto sem enviar query param à API, `/servicos/%E0%A4%A` e `/servicos/` sem crash, botão `"Ir para a busca de serviços"` em entrada direta focando `#ir-search-web`, limpeza de `ultimoCardFocadoRef` após retornar da busca, `popstate` e atualização de `document.title`.
- [ ] **Step 2: Rodar Vitest para verificar falha esperada**
  - Run: `cd frontend-web && npm test`
  - Expected: FAIL nos novos arquivos/casos.
- [ ] **Step 3: Implementar `compartilharOrientacao.ts`, `BotaoCompartilharOrientacao.tsx`, ajustes em `servicoService.ts`, `Header.tsx`, `DetalheServicoPage.tsx` e `App.tsx`**
  - Posicionar `BotaoCompartilharOrientacao` logo após `<header>` de `DetalheServicoPage.tsx` (abaixo do `h1`, órgão e aplicabilidade).
- [ ] **Step 4: Rodar suíte completa Web (`npm test`, `npm run lint` se configurado, `npm run build`)**
  - Run: `cd frontend-web && npm test && npm run build`
  - Expected: PASS em todos os testes e build limpo.
- [ ] **Step 5: Commit da tarefa O2-05**
  - `git commit -m "feat(web): adicionar rota estavel /servicos/:id e compartilhar orientacao"`

---

### Task 6 [Issue Planejada O2-06]: Frontend Mobile — Compartilhar Orientação e Abertura Real de Links (`F13`/`MVP-06` + `F07`/`MVP-03`)

**Files:**
- Create: `mobile/lib/core/services/url_validador.dart`, `abridor_link_externo.dart`, `compartilhamento_formatter.dart`, `compartilhador_orientacao.dart`
- Modify: `mobile/pubspec.yaml`, `mobile/lib/data/datasources/catalogo_api_client.dart`, `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Test: `mobile/test/core/services/url_validador_test.dart`, `mobile/test/core/services/compartilhamento_formatter_test.dart`, `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes: `DetalheServico`, `HANDOFF-ONDA-2.md` §2.1
- Produces:
  - `UrlValidador.validarHttpHttps(String? url): Uri?`
  - `AbridorLinkExterno` (`Future<bool> abrir(String url)`)
  - `CompartilhamentoFormatter.formatar(DetalheServico detalhe, { String? webOrigin })`
  - `CompartilhadorOrientacao` (`Future<ResultadoCompartilhamento> compartilhar(String texto, { String? assunto, Rect? sharePositionOrigin })`)
  - `DetalhesServicoScreen({ ..., AbridorLinkExterno? abridorLink, CompartilhadorOrientacao? compartilhador })`

- [ ] **Step 1: Atualizar `mobile/pubspec.yaml` com `share_plus` e `url_launcher` (após aprovação do gate de dependências)**
  - Run: `cd mobile && flutter pub add share_plus url_launcher`
  - Expected: `pubspec.yaml` e `pubspec.lock` atualizados com sucesso.
- [ ] **Step 2: Escrever testes que falham para `url_validador_test.dart`, `compartilhamento_formatter_test.dart` e novos fluxos em `detalhes_servico_screen_test.dart`**
  - Cobrir: rejeição de `javascript:`, `ftp:`, `https://user:pass@site.gov.br`; `CompartilhamentoFormatter` rejeitando `localhost` e `10.0.2.2`, truncando resumo em ~220 chars, incluindo fonte afetada ADR-017 e zero dados pessoais; `DetalhesServicoScreen` abrindo link via fake `AbridorLinkExterno` e tratando retorno `false` com `SnackBar` (6s); botão in-flow *"Compartilhar orientação"* respeitando `dismissed` (sem copiar) vs `unavailable` (acionando fallback Clipboard), duplo clique bloqueado, HTTP 400 mapeado para tela de indisponível, `320dp @ 200%` e `meetsGuideline(...)`.
- [ ] **Step 3: Rodar `flutter test` para confirmar falha esperada**
  - Run: `cd mobile && flutter test test/core/services/compartilhamento_formatter_test.dart`
  - Expected: FAIL.
- [ ] **Step 4: Implementar `url_validador.dart`, `abridor_link_externo.dart`, `compartilhamento_formatter.dart`, `compartilhador_orientacao.dart`, ajuste HTTP 400 em `catalogo_api_client.dart` / `detalhes_servico_screen.dart` e botão in-flow**
- [ ] **Step 5: Rodar verificação completa Mobile**
  - Run: `cd mobile && flutter analyze && flutter test`
  - Expected: `No issues found!` e 100% dos testes aprovados.
- [ ] **Step 6: Commit da tarefa O2-06**
  - `git commit -m "feat(mobile): implementar compartilhar orientacao e abertura real de links"`

---

## Checkpoint Final de Fechamento da Onda 2 / Release 1

- [ ] **CI Verde:** `cd backend && mvn clean test --batch-mode`, `cd frontend-web && npm test && npm run build`, `cd mobile && flutter analyze && flutter test`, `node --test .github/scripts/ai-code-review.test.mjs`.
- [ ] **Teste integrado ponta a ponta (CT-O2-15):** busca ➔ detalhes ➔ documentos (obrigatório/recomendação + fonte + ausência) ➔ etapas (confirmação oficial + fonte) ➔ abrir fonte oficial ➔ compartilhar orientação ➔ voltar preservando busca e foco, sem chamar módulo de IA.
- [ ] **Revisão humana:** PRs da Onda 2 revisados e mesclados por Gabriel Vacirca; nota de deploy SPA fallback documentada para publicação Web; pendências de catálogo real / `AndroidManifest.xml` `<queries>` mantidas explícitas para a trilha seguinte (Onda 3 e pipeline interna).

---

## Self-Review

- **Spec coverage:** Todos os critérios `CT-O2-01` a `CT-O2-15` de `PROPOSTA-CONTRATOS-ONDA-2.md` e seções de `HANDOFF-ONDA-2.md` estão mapeados nas Tasks 1–6.
- **Step scan:** Nenhuma etapa usa placeholders vagos ("handle edge cases", "TBD"); cada tarefa tem arquivos exatos, assinaturas, asserções de teste e comando verificável.
- **Type consistency:** `NaturezaItemPublicado`, `SituacaoBlocoPublicado`, `RequestTraceFilter`, `sanitizarUrlOficial` / `UrlValidador`, `BotaoCompartilharOrientacao`, `AbridorLinkExterno`, `CompartilhadorOrientacao` e `CompartilhamentoFormatter` mantêm nomes consistentes entre contrato, handoff, guias e plano.
- **Review Focus:** Todos os 5 riscos da auditoria (wipeout do `JacksonException`, invariantes `situacao`/`itens`/URL, roteamento HTTP 400/404 + query params + foco, `AbortError`/`dismissed`/origem pública e acessibilidade `320dp @ 200%` + `meetsGuideline`) têm testes dedicados nas Tasks 1–6.
