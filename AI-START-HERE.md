# Contexto operacional para qualquer IA ou integrante da equipe

## Objetivo

O InformAju é uma solução digital para ajudar pessoas com 50 anos ou mais, inicialmente em Aracaju, a encontrar, compreender e verificar informações sobre serviços públicos e governamentais.

O produto organiza o caminho até a fonte oficial. Ele não substitui órgãos públicos, não garante direitos e não trata IA como autoridade final.

## Leitura obrigatória antes de agir

1. `README.md`
2. `docs/development/BASELINE-DE-DESENVOLVIMENTO.md`
3. `docs/development/MANUAL-DE-DESENVOLVIMENTO.md`
4. `docs/development/CONTEXTO-PARA-IAS-E-ACORDO-DE-TRABALHO.md`
5. `docs/development/RESTRICOES-DE-NEGOCIO-E-TECNICAS.md`
6. `docs/development/arquitetura/README.md`
7. `docs/tasks/todo.md`

Consulte o edital original em `fontes-originais/Projeto MVP 4 Periodo/Docs/01-Edital/EDITAL Nº 02 - MVP SILVER ECONOMY 2026.2.pdf` sempre que houver dúvida sobre uma obrigação acadêmica ou tecnológica.

## Onde o projeto parou

**Ponto de parada atualizado — 25/11/2026 (Onda 5 e MVP 100% Concluídos na `main` com PRs #48, #49 e #50 + Homologação de Usabilidade Web/Android e Auditoria Playwright `O5-04`):**
- **Fechamento Integral da Onda 5 — Compreender e Explorar (Release 4 / Última Onda do MVP: `MVP-12` e `MVP-13`):**
  - **Issue #45 / PR #48 (`O5-01` Backend, merge `3a56995`):** Script `05-add-categorias-servicos.sql` (6 categorias para os 12 serviços de Aracaju), endpoint `GET /api/v1/categorias`, filtro `?categoria=` combinado ou isolado em `GET /api/v1/servicos` e endpoint `POST /api/v1/servicos/{servicoId}/linguagem-simples` com `GeminiApiClient` (`gemini-3.5-flash-lite`), salvaguarda anti-alucinação e `FALLBACK_ESTRUTURADO` (`179/179` testes Maven verdes).
  - **Issue #46 / PR #49 (`O5-02` Web, merge `9847785`):** Componentes `ListaCategorias.tsx` ($\ge 48\text{px}$, `aria-pressed`) e `OrientacaoLinguagemSimples.tsx` em React 19 / TypeScript com preservação de estado e fallback de área de transferência em rede local HTTP (`140/140` testes Vitest em 27 arquivos + build `tsc -b && vite build` limpo).
  - **Issue #47 / PR #50 (`O5-03` Mobile, merge `b279b40`):** Widgets `ListaCategoriasWidget` ($\ge 56\text{dp}$, `Semantics(selected)`) e `OrientacaoLinguagemSimplesCard` em Flutter 3.29+ com resiliência `320dp @ 200%`, sincronização de `CampoBusca`, resolução automática de IP de rede local em `CatalogoApiClient` e fallback DOM de cópia para conexões HTTP (`151/151` testes Flutter verdes + `0` issues no `flutter analyze`).
  - **Validação Ponta a Ponta, Usabilidade Humana e Auditoria de Links Oficiais (`O5-04`):** Testes de usabilidade realizados em computador e celular Android físico na rede Wi-Fi com IA Gemini ativa, seguidos por auditoria completa via MCP Playwright nos 12 serviços publicados e atualização das URLs oficiais das secretarias da Prefeitura de Aracaju (`SEMFAS`, `SMS`, `SMTT`, `SEMFAZ`, `EMURB`, `SEJESP`) nos seeds `03` e `04`, todas verificadas com `HTTP 200 OK`.
- **Resumo Geral de Qualidade do MVP (Ondas 1 a 5 Concluídas):**
  - **Backend (Java 21 / Spring Boot):** `179/179` testes verdes.
  - **Frontend Web (React 19 / TypeScript / Vite):** `140/140` testes verdes (27 arquivos) + build limpo.
  - **Frontend Mobile (Flutter / Dart):** `151/151` testes verdes + `0` issues no `flutter analyze`.
  - **CI Bot Pedagógico (Node.js):** `9/9` testes verdes.

**Registro anterior — 24/11/2026 (Onda 4 100% Concluída na `main` com PR #44; Onda 5 — Última Onda do MVP Aberta com Issues #45, #46 e #47 no GitHub):**
- **Fechamento Integral da Onda 4 (Release 3: `MVP-09`, `MVP-10` e `MVP-11`):**
  - **Issue #39 / PR #42 (`O4-01` Backend, merge `25b5d33`):** Endpoint `POST /api/v1/servicos/busca-necessidade` com `gemini-3.5-flash-lite`, fallback resiliente `pg_trgm`, salvaguarda anti-alucinação e campos de data formatada/frescor nos DTOs (`152/152` testes Maven).
  - **Issue #40 / PR #43 (`O4-02` Web, merge `7699235`):** `FonteContext` (`100%`/`115%`/`130%`), `ControleFonte` (`A-`/`A`/`A+` $\ge 48\text{px}$), `BadgeDataAtualizacao` e `BuscaNecessidadePanel` (`120/120` testes Vitest em 25 arquivos + build limpo).
  - **Issue #41 / PR #44 (`O4-03` Mobile, merge `0e15b42`):** `EscalaTextoNotifier` + `shared_preferences`, `SeletorFonteWidget` ($\ge 56\text{dp}$), `BadgeDataAtualizacao` e `PainelBuscaNecessidade` com `ModoBusca` e resiliência `320x640 @ 2.6x` (`133/133` testes Flutter + `0` issues no `flutter analyze`).
- **Onda 5 — Compreender e Explorar (Release 4 / Fechamento do MVP: `MVP-12` e `MVP-13`):**
  - Contratos: [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md`](docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md).
  - Handoff Visual e Acessibilidade 50+: [`docs/design/HANDOFF-ONDA-5.md`](docs/design/HANDOFF-ONDA-5.md).
  - Guia Prático da Feature 07: [`docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md`](docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md).
  - Plano Mestre TDD: [`docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md`](docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md).
  - Catálogo de Issues: [`docs/tasks/ISSUES-ONDA-5.md`](docs/tasks/ISSUES-ONDA-5.md).
  - **Issues abertas no GitHub (Milestone `Onda 5 - Compreensao e IA 2` / Projeto `InformAju - MVP`):**
    - **[Issue #45 (`O5-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/45):** Categorias + Linguagem Simples com Gemini e `FALLBACK_ESTRUTURADO`. *(🚀 LIBERADA PARA DESENVOLVIMENTO — 1ª Prioridade / Marco Zero)*
    - **[Issue #46 (`O5-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/46):** Exploração por Categorias e Orientação em Linguagem Simples em React 19. *(⏳ Aguardando #45)*
    - **[Issue #47 (`O5-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/47):** Exploração por Categorias e Orientação em Linguagem Simples em Flutter. *(⏳ Aguardando #45)*
- **Próximo Passo Imediato:** Desenvolvimento da **[Issue #45 (`O5-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/45)** pelo time, desbloqueando em seguida **#46 (Web)** e **#47 (Mobile)** em paralelo e o fechamento final (`O5-04`).

**Registro anterior — 23/11/2026 (Onda 4: Backend PR #42 e Frontend Web PR #43 Concluídos na `main`; Frente Mobile Liberada):** As duas primeiras entregas da **Onda 4 — Acessibilidade e Descoberta por Necessidade (Release 3: `MVP-09`, `MVP-10` e `MVP-11`)** foram concluídas e integradas na `main`:
- **Issue #39 / PR #42 (`O4-01` Backend, merge `25b5d33`):** Endpoint `POST /api/v1/servicos/busca-necessidade` com `gemini-3.5-flash-lite`, header `x-goog-api-key`, fallback resiliente para `pg_trgm`, salvaguarda estrita anti-alucinação no banco, e DTOs `ResumoServicoDto` e `DetalheServicoDto` estendidos com `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao`. Suíte Backend em **`152/152` testes Maven verdes**.
- **Issue #40 / PR #43 (`O4-02` Web, merge `7699235`):** Implementados em React 19 / TypeScript o `FonteContext` com escala `100%` / `115%` / `130%` persistida defensivamente em `localStorage`, o componente `ControleFonte` (`A-`, `A`, `A+` com alvos $\ge 48\text{px}$ e `role="status"` no `Header`), o `BadgeDataAtualizacao` em `ServiceCard` e `DetalheServicoPage`, e o `BuscaNecessidadePanel` integrado ao `App` com validação acessível (`role="alert"`), `aria-busy`, aviso de transparência da IA e banner calmo para `FALLBACK_TEXTUAL`. Suíte Web elevada para **`120/120` testes Vitest verdes** (25 arquivos) e build `tsc -b && vite build` limpo.
- **Trilha Restante da Onda 4 (Milestone `Onda 4 - Acessibilidade e IA 1`):**
  - **[Issue #41 (`O4-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/41):** Controles de tamanho de texto em Flutter, destaque de data e descoberta assistida. *(🚀 LIBERADA PARA DESENVOLVIMENTO — Próxima prioridade do time)*.
- **Base Documental de Apoio:**
  - Guia Prático da Feature 06 (Acessibilidade & IA): [`docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md`](docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md).
  - Contratos da Onda 4: [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md`](docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md).
  - Handoff Visual e Acessibilidade 50+: [`docs/design/HANDOFF-ONDA-4.md`](docs/design/HANDOFF-ONDA-4.md).
  - Plano Mestre de Implementação: [`docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md`](docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md).
- **Próximo Passo:** Desenvolvimento da **[Issue #41 (Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/41)** em Flutter e, na sequência, validação ponta a ponta (`O4-04`) para fechamento da Release 3.

**Registro anterior — 17/11/2026 (Onda 3 — 100% Concluída na `main`: PRs #36, #37 e #38 mesclados):** Todas as entregas da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)** foram finalizadas, revisadas e integradas ao tronco principal (`fd1944f`):
- **Issue #33 / PR #36 (`O3-01` — Backend Contrato Atendimento, merge `a181c18`):** Adicionado enum `CanalTipo` (`PRESENCIAL`, `DIGITAL`, `TELEFONICO`), campos opcionais retrocompatíveis em `ItemPublicadoDto` (`canalTipo`, `horario`, `exigeAgendamento`, `contato`), validador de telefones brasileiros `TelefoneValidador` com geração de URI `tel:+55...`, parsing resiliente por campo em `ConteudoDetalheParser` e atualização do seed `03-seed-cras-detalhes.sql`. Suíte Backend com **`120/120` testes Maven verdes** (incluindo testes de CORS expandidos para rede local).
- **Issue #34 / PR #37 (`O3-02` — Web Canais, Horários, Links tel: e Ausência Conhecida, merge `591efe3`):** Implementados em React 19 / TypeScript os cards acessíveis de atendimento (`F09`/`F10`) com modalidade, horários, agendamento, links diretos de chamada `tel:`, links externos seguros com aviso `sr-only` e seção de atendimento permanente com cartão neutro acolhedor de ausência conhecida (`RN-05`). Suíte Web com **`88/88` testes Vitest verdes** (21 arquivos) e build limpo.
- **Issue #35 / PR #38 (`O3-03` — Mobile Canais, Horários, Discador tel: e Ausência Conhecida, merge `fd1944f`):** Implementados em Flutter os widgets acessíveis `CardCanalAtendimento` com altura mínima de 56dp, acionamento do discador nativo com `url_launcher` (`LaunchMode.externalApplication`), links digitais seguros, resiliência em `320dp @ 200%` (`meetsGuideline`) e seção de atendimento permanente com `Semantics(header: true)` e cartão neutro `RN-05`. Suíte Mobile com **`97/97` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
- **Infraestrutura para Testes de Usabilidade Humana (Pessoas 50+):**
  - `docker-compose.yml` evoluído com perfis `app` / `usabilidade` / `full`, adicionando `backend/Dockerfile` (Eclipse Temurin 21) e `frontend-web/Dockerfile` (Node 22 / Nginx com proxy reverso e SPA fallback).
  - Adicionado `scripts/db/04-seed-usabilidade-humana.sql` com 11 serviços reais da administração municipal de Aracaju (Estacionamento Idoso SMTT, Passe Livre SEMFAS, Vacinação SMS, Farmácia Básica, Isenção IPTU SEMFAZ, Centro de Convivência, etc.), permitindo testes de busca rica, paginação com > 10 itens e canais da Onda 3 em qualquer navegador (`http://localhost:3000`) ou celular/tablet na rede local (`http://IP:3000`).
- **Situação das Issues da Onda 3 no Kanban (`InformAju - MVP`):**
  - **Concluído (Done / Closed - 100%):** [**Issue #33 (`O3-01` Backend)**](https://github.com/GabrielVacirca/informaju-mvp/issues/33) (PR #36), [**Issue #34 (`O3-02` Web)**](https://github.com/GabrielVacirca/informaju-mvp/issues/34) (PR #37) e [**Issue #35 (`O3-03` Mobile)**](https://github.com/GabrielVacirca/informaju-mvp/issues/35) (PR #38).

**Registro anterior — 16/11/2026 (Onda 3 — Trilha Web Concluída na `main` via PR #37 / Issue #34):** A segunda entrega da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)** foi concluída e mesclada na `main` por Gabriel Vacirca (`591efe3`):
- **Issue #34 / PR #37 (`O3-02` — Web Canais, Horários, Links tel: e Ausência Conhecida, merge `591efe3`):** Implementada na aplicação Web em React 19 / TypeScript a renderização dos cards acessíveis de canais de atendimento (`F09`) e informações de horários e agendamento (`F10`). Adicionados tipos estritos em `types/service.ts` (`CanalTipo`, `ItemPublicado` estendido opcionalmente), utilitário puro defensivo `utils/telefone.ts` com validação de DDD/formatação e geração de URI segura `tel:+55...`, componente `CardCanalAtendimento.tsx` com alvos de toque $\ge 48\text{px}$, badges calmas de modalidade e agendamento, links com anúncio `sr-only` e ícones `aria-hidden="true"`, e seção `<h2>Onde buscar atendimento?</h2>` mantida permanente no DOM com cartão neutro acolhedor de ausência conhecida (`RN-05`) quando vazia. Suíte Web elevada para **`88/88` testes Vitest verdes** em 21 arquivos e build `tsc -b && vite build` 100% limpo.
- **Situação das Issues da Onda 3 no Kanban (`InformAju - MVP`):**
  - **Concluído (Done / Closed):** [**Issue #33 (`O3-01` Backend)**](https://github.com/GabrielVacirca/informaju-mvp/issues/33) (PR #36) e [**Issue #34 (`O3-02` Web)**](https://github.com/GabrielVacirca/informaju-mvp/issues/34) (PR #37).
  - **Liberada em Aberto (Todo — Trilha Restante do Lote 2):** [**Issue #35 (`O3-03` Mobile)**](https://github.com/GabrielVacirca/informaju-mvp/issues/35).
- **Próximo Passo:** Desenvolvimento da frente Mobile da Onda 3: **Issue #35 (Mobile)** em Flutter, seguida pela validação final e fechamento da Onda 3 (`O3-04`).

**Registro anterior — 15/11/2026 (Onda 3 — Backend Concluído na `main` via PR #36 / Issue #33):** A primeira entrega da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)** foi concluída e mesclada na `main` por Gabriel Vacirca (`a181c18`):
- **Issue #33 / PR #36 (`O3-01` — Backend Contrato Atendimento, merge `a181c18`):** Adicionado enum `CanalTipo` (`PRESENCIAL`, `DIGITAL`, `TELEFONICO`) com método `deString`, estendido `ItemPublicadoDto` mantendo construtores legados (5 e 7 argumentos) e adicionando o construtor canônico de 11 parâmetros (`canalTipo`, `horario`, `exigeAgendamento`, `contato`), implementado `TelefoneValidador` com validação de DDD brasileiro e formatação `tel:+55...`, parsing resiliente por campo em `ConteudoDetalheParser` e atualização de `scripts/db/03-seed-cras-detalhes.sql` com canais oficiais confirmados do CRAS. Suíte Backend expandida de 87 para **`119/119` testes Maven verdes**.

**Registro anterior — 13/11/2026 (Onda 2 — Release 1 100% Concluída na `main`: PRs #26 a #32 mesclados):** Com a conclusão da trilha Mobile (PRs #31 e #32) mesclada na `main` por Gabriel Vacirca, todas as seis entregas da **Onda 2 — Preparar e Agir (Release 1)** estão finalizadas, revisadas e integradas ao tronco principal (`14c183c`):
- **Issue #20 / PR #27 (`O2-01` — Backend Contrato Onda 2 + `RequestTraceFilter`/`MDC`, merge `9938559`):** Adicionados `NaturezaItemPublicado` (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`), `SituacaoBlocoPublicado` (`COM_ITENS`, `SEM_DADOS_CONFIRMADOS`), extensão retrocompatível de DTOs, parsing defensivo por campo em `ConteudoDetalheParser`, sanitização estrita de URLs em `UrlOficialValidador`, filtro HTTP `RequestTraceFilter` (`X-Request-Id` + SLF4J `MDC`), seed atualizado em `scripts/db/03-seed-cras-detalhes.sql` e serviço idempotente `db-sync` no `docker-compose.yml`. Suíte Backend com **`87/87` testes Maven verdes**.
- **Issue #21 / PR #26 (`O2-02` — CI Bot de Code Review, merge `c3a8c2b`):** `.github/scripts/ai-code-review.js` reorganizado em 3 camadas e priorizando blocos de código (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de `docs/` no recorte de 50.000 caracteres (`CT-O2-14`), com **`9/9` testes em `.github/scripts/ai-code-review.test.mjs`**.
- **Issue #22 / PR #28 (`O2-03` — Frontend Web Documentos/Etapas, merge `ade9f1d`):** Estendidos tipos em `frontend-web/src/types/service.ts`, sanitizador `urlOficial.ts` e componentes com badges de natureza, fonte oficial desduplicada por item, link seguro `Consultar fonte`, caixa calma de confirmação oficial (`Confirme antes de seguir`) e cartões neutros de ausência conhecida (`RN-05`).
- **Issue #24 / PR #29 (`O2-05` — Frontend Web Rota Estável & Compartilhar, merge `f9800cb`):** Implementados `extrairRota` e roteamento SPA via History API em `App.tsx` (`popstate`, `document.title`, foco defensivo, ignorando query params externos), tratamento amigável de HTTP 400/404 em `servicoService.ts`, utilitário `compartilharOrientacao.ts` (`RN-10`) e `BotaoCompartilharOrientacao.tsx` (Web Share API, fallback Clipboard e `<div role="status" aria-live="polite">` persistente). Suíte Web com **`77/77` testes Vitest aprovados** (`19` arquivos) e build `tsc -b && vite build` limpo.
- **Issue #23 / PR #31 (`O2-04` — Frontend Mobile Documentos/Etapas, merge `9964b93`):** Implementados enums `NaturezaItemPublicado` e `SituacaoBlocoPublicado` em Flutter mantendo coleções imutáveis, badges de natureza (`Obrigatório`, `Recomendação`, `Observação`), fonte por item, botão seguro de link `Consultar fonte: ...`, caixa calma de confirmação oficial, cartões de ausência `RN-05`, tokens de alto contraste `#9A2F19`/`#C4492E`, `Semantics(header: true)` e resiliência visual em `320dp` com escala a `200%` (`meetsGuideline`). Suíte Mobile ampliada para **`55/55` testes verdes**.
- **Issue #25 / PR #32 (`O2-06` — Frontend Mobile Compartilhar Orientação e Links Reais, merge `14c183c`):** Inclusão oficial de `share_plus: ^10.1.4` e `url_launcher: ^6.3.1`, criação das abstrações testáveis injetáveis `UrlValidador`, `AbridorLinkExterno`, `CompartilhamentoFormatter` (`RN-10`, ADR-017 e `--dart-define=INFORMAJU_WEB_ORIGIN`) e `CompartilhadorOrientacao` (suporte a iPad via `sharePositionOrigin` e fallback para `Clipboard.setData`), botão in-flow 56dp *"Compartilhar orientação"*, abertura real de links externos no navegador com `SnackBar` acessível de retorno e mapeamento de HTTP 400 para tela de indisponibilidade. Suíte Mobile com **`79/79` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
- **Situação das Issues da Onda 2 no Kanban (`InformAju - MVP`):**
  - **Concluído (Done / Closed - 100%):** **#20** (`O2-01` Backend), **#21** (`O2-02` CI), **#22** (`O2-03` Web Docs/Etapas), **#23** (`O2-04` Mobile Docs/Etapas), **#24** (`O2-05` Web Rota/Compartilhar) e **#25** (`O2-06` Mobile Compartilhar/Links).
- **Encerramento da Release 1 & Início da Onda 3:** Fechamento completo da Release 1 do catálogo (`F02`, `F04`, `F07`, `F05`, `F06`, `F13`) sem qualquer dependência de IA (`CT-O2-15`). O planejamento da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)** foi estruturado e aprovado por Gabriel Vacirca (`PROPOSTA-CONTRATOS-ONDA-3.md`, `HANDOFF-ONDA-3.md`, `GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`, `2026-11-13-onda-3-plano-mestre.md` e `ISSUES-ONDA-3.md`), e as issues oficiais foram abertas no GitHub (Milestone `Onda 3 - Atendimento`): **#33** (`O3-01` Backend), **#34** (`O3-02` Web) e **#35** (`O3-03` Mobile). Próximo passo: início da implementação da fatia Backend da Onda 3 pela equipe na **Issue #33**.

**Registro anterior — 11/11/2026 (Onda 2 — CI, Backend e Frontend Web concluídos na `main`):**
- Concluídas as frentes de CI (Issue #21 / PR #26), Backend (Issue #20 / PR #27), Web Docs/Etapas (Issue #22 / PR #28) e Web Rota Estável & Compartilhar (Issue #24 / PR #29), além do serviço `db-sync` no `docker-compose.yml`. Trilha Mobile restante planejada nas issues #23 e #25.

**Registro anterior — 10/11/2026 (Onda 1 encerrada na `main` / Planejamento da Onda 2 consolidado):** Conclusão integral da Onda 1 (PRs #14 a #19 mesclados na `main`) e estruturação completa do planejamento da Onda 2 (`F05`/`MVP-04`, `F06`/`MVP-05`, `F13`/`MVP-06` — Release 1).
- **Issue #12 ([Onda 1 - Mobile] Tela de Detalhes do Serviço em Flutter):** Implementada em Flutter 3.29+ / Dart 3.7+ com arquitetura limpa em camadas (UI, Logic, Data), consumindo `GET /api/v1/servicos/{servicoId}` em conformidade com ADR-021 e ADR-017. Conta com DTOs imutáveis defensivos (`List.unmodifiable`), formatação centralizada com `package:intl`, cliente HTTP unificado com timeout de 5s e suporte a HTTP 429 (`Retry-After`), banner de alerta para múltiplas fontes com falha (fundo `#FFF0EB`, borda lateral `#FF7A5C`), estado neutro `SEM_TENTATIVA`, blocos estruturados sem alturas fixas (resiliente em 320dp com fonte a 200%), e retorno com `PageStorageKey` + foco restaurado no card de origem mantendo intactos termo, página, lista e posição do scroll. Suíte de 46 testes unitários e de widgets 100% verde com `flutter analyze` reportando 0 issues.
- **Situação das Issues da Onda 1 no Kanban (100% Concluída):**
  - **Issue #7 (Backend Busca):** Concluída (Done / Closed - PR #14 mesclado).
  - **Issue #10 (Backend Detalhes):** Concluída (Done / Closed - PR #15 mesclado).
  - **Issue #8 (Web Busca):** Concluída (Done / Closed - PR #17 mesclado).
  - **Issue #9 (Mobile Busca):** Concluída (Done / Closed - PR #16 mesclado).
  - **Issue #11 (Web Detalhes):** Concluída (Done / Closed - PR #18 mesclado).
  - **Issue #12 (Mobile Detalhes):** Concluída (Done / Closed - PR #19 mesclado na `main` em `2da86a2`).
- **Planejamento da Onda 2 — Preparar e Agir (Release 1):** Contratos retrocompatíveis (`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` v0.1.1), handoff visual e a11y 50+ (`docs/design/HANDOFF-ONDA-2.md` v0.1.1), playbooks (`docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md` e `GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md`), plano TDD (`docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`) e mapa no Manual (`docs/development/MANUAL-DE-DESENVOLVIMENTO.md`). Issues criadas originalmente no GitHub (Milestone `Onda 2 - Preparar e Agir`): **#20** (Backend `O2-01`), **#21** (CI `O2-02`), **#22** (Web Docs/Etapas `O2-03`), **#23** (Mobile Docs/Etapas `O2-04`), **#24** (Web Rota/Compartilhar `O2-05`) e **#25** (Mobile Compartilhar/Links `O2-06`).
- **Próximo Passo naquele marco:** Abertura e execução das Issues **#20 a #25** (Milestone `Onda 2 - Preparar e Agir`).

**Registro anterior — 09/11/2026:** Conclusão e integração na `main` da tela de Detalhes Web da Onda 1 (Primeiro Corte Vertical).
- **Issue #11 ([Onda 1 - Web] Tela de Detalhes do Serviço em React 19):** Implementada, aprovada no CI e mesclada na `main` via PR #18 por Gabriel Vacirca. A aplicação web consome `GET /api/v1/servicos/{servicoId}` com botão acessível de 48px+ (*"← Voltar aos resultados"*), foco programático automático no título `h1` (`tabindex="-1"`), alerta de fonte indisponível (ADR-017), blocos estruturados de documentos (`<ul>`), etapas (`<ol>`) e atendimento, card `#E6F3F1` com links oficiais externos seguros (`target="_blank" rel="noopener noreferrer"`) e salvaguarda legal, além de preservação total do estado/foco da busca de origem. Suite de 39 testes (Vitest + Testing Library) 100% verde.

**Registro anterior — 08/11/2026:** Conclusão e integração na `main` das telas de Busca da Onda 1 nas duas frentes de cliente: Web e Mobile.
- **Issue #8 ([Onda 1 - Web] Tela de Busca de Serviços em React 19):** Implementada, aprovada no CI e mesclada na `main` via PR #17 por Gabriel Vacirca. A aplicação web consome `GET /api/v1/servicos` com gestão declarativa de foco acessível (`useEffect`), anúncios para leitores de tela (`aria-live="polite"`), alvos de clique >= 48px, tipografia `Source Sans 3` e design tokens Acesso. Suite de 25 testes (Vitest + Testing Library) 100% verde.
- **Issue #9 ([Onda 1 - Mobile] Tela de Busca de Serviços em Flutter):** Implementada, aprovada no CI e mesclada na `main` via PR #16 por Gabriel Vacirca. O app Flutter consome a API REST com arquitetura limpa em camadas (UI, Logic, Data), widgets acessíveis e tipografia adaptada para o público 50+.

**Registro anterior — 07/11/2026:** Conclusão completa do Backend da Onda 1 (Primeiro Corte Vertical) e consolidação do pacote de design.
- **Issue #10 ([Onda 1 - Backend] Endpoint GET /api/v1/servicos/{servicoId}):** Implementada, aprovada após code review pedagógico no PR #15 e mesclada na `main` por Gabriel Vacirca via *Squash and Merge*. A API pública conta agora com a consulta pública detalhada completa de serviços publicados, com blocos imutáveis (documentos/requisitos, etapas, canais de atendimento), referências a fontes oficiais, verificação de fontes (ADR-017) e tratamento estrito de erros conforme ADR-021.
- **Refatorações & Qualidade de Código (PR #15):** Captura de exceção específica `JacksonException` no parser, método fluente na entidade `Servico`, eliminação de duplicação (DRY) no controller (`validarParametrosPermitidos`, `validarSemParametrosQuery`, `resolverRequestId`, `responderSemCache`) e no service (`mapearOrgao`), além de documentação da governança de schema dos snapshots JSON pelos DTOs de saída.
- **Suite de Testes Backend:** 47 testes unitários e de integração executados com 100% de sucesso (MockMvc, Services, Normalizador, Health).
- **Pacote de Design & Handoff:** Design system e protótipos da Onda 1 consolidados em [`docs/design/HANDOFF-ONDA-1.md`](docs/design/HANDOFF-ONDA-1.md), com protótipo interativo em `docs/design/prototipo-interativo/` e identidade visual Acesso.

**Registro anterior — 06/11/2026:** Gabriel aprovou o design de busca/listagem e detalhes Web/Mobile da Onda 1. O pacote consolidado está em [`docs/design/HANDOFF-ONDA-1.md`](docs/design/HANDOFF-ONDA-1.md), com visualizações para navegador, snapshots aprovados, logo Acesso (opção A escolhida por Gabriel), medidas e verificações. O kit está em `docs/design/identidade/acesso-v1.0.0/README.md`; as telas v1.1.0 trocam somente a logo e preservam os snapshots anteriores. Os exemplos não são catálogo publicado. Conteúdo real e testes com TalkBack/VoiceOver/pessoas 50+ continuam pendentes; a aprovação visual e a preparação do handoff não autorizam iniciar implementação. Aguardar a definição de Gabriel sobre a próxima fatia. O layout antigo da landing não rege estas telas; seus materiais permanecem preservados.

**Registro anterior — 05/11/2026:** Início e primeira entrega da **Onda 1 (Primeiro Corte Vertical)** concluída com sucesso!
- **Issue #7 ([Onda 1 - Backend] DDL inicial e endpoint GET /api/v1/servicos):** Implementada, aprovada pelo bot pedagógico no PR #14 e mesclada na `main` por Gabriel Vacirca via *Squash and Merge*. A API pública agora conta com o endpoint `GET /api/v1/servicos`, tabela `servicos` com índices GIN (`pg_trgm`), DTOs records imutáveis em Java 21, `TermoNormalizador` Unicode (NFD + Case Folding) e 100% de cobertura com testes MockMvc (TDD).
- **Suíte Oficial de Agent Skills:** Materializada integralmente na pasta `.agent/skills/` com os protocolos originais e completos de `obra/superpowers`, `vercel-labs` e `agent-skills`, além do guia de uso detalhado na Seção 10 do `MANUAL-DE-DESENVOLVIMENTO.md`.
- **Desbloqueio de Tarefas no Kanban:**
  - **Issue #7:** Concluída (Done).
  - **Issues #8 (Web Busca) e #9 (Mobile Busca):** **Desbloqueadas e prontas para desenvolvimento**, agora que o backend de busca está funcional e testado.
  - **Issue #10 (Backend Detalhes):** **Desbloqueada**, aproveitando a entidade `Servico` já existente no banco.
  - **Issues #11 (Web Detalhes) e #12 (Mobile Detalhes):** Aguardando a conclusão da #10.
- **Oportunidades de Refinamento:** Detalhes pedagógicos levantados pelo bot no PR #14 registrados em `docs/development/NOTAS-DE-REVISAO-E-MELHORIAS.md` para execução nas etapas de polimento técnico.

**Histórico consolidado anterior:**
O trabalho concluiu as Fases 1, 2 e 3 (Tarefas 1 a 9) com aprovação de Gabriel. O modelo lógico de publicação v1.2.0 está em `docs/development/arquitetura/MODELO-LOGICO-DE-PUBLICACAO.md`. Seu núcleo e a extensão de autorização/auditoria foram aprovados por Gabriel em 13/10/2026; o ADR-020 aprova o refinamento de cardinalidade evento/serviços e as salvaguardas de base pública e classificação. Os ADR-005 a ADR-016 registram a revisão humana, Gabriel como administrador e único revisor inicial, papéis independentes, login próprio, correção de candidata com fonte oficial, área interna somente Web, convites, credenciais e auditoria. O ADR-017 aprova o aviso público por falha de fonte em `docs/development/arquitetura/PROPOSTA-AVISO-DESATUALIZACAO.md` v1.0.0. Não há limiar em dias nem segundo aviso por tempo sem verificação: Gabriel adiou essa decisão por falta de dados. Tarefas 1 a 3 estão aprovadas no nível de arquitetura. `docs/development/arquitetura/CHECKPOINT-MODELO-GOVERNANCA.md` v1.0.0 registra o encerramento aprovado por Gabriel, decidindo pela equipe, com triagem detalhada e tecnologias mantidas como pendências. Redações históricas foram alinhadas; nenhuma reunião é afirmada como realizada.

Para a Tarefa 4, Gabriel aprovou a divisão e as dependências do mapa v0.2.0, registrado agora em `docs/development/arquitetura/PROPOSTA-MAPA-DE-MODULOS.md` v1.0.2 e ADR-018; o nome histórico foi preservado. O ADR-019 permite que um revisor aprove candidata que ele próprio editou em mudanças rotineiras com evidência oficial clara, auditoria e ambos os papéis explicitamente concedidos e vigentes; casos sensíveis ou ambíguos continuam exigindo confirmação qualificada. Isso não concede papel de editor automaticamente. Gabriel esclareceu explicitamente que decide pela equipe e confirmou a aprovação do mapa e dos ADR-018/019; não há validação coletiva adicional pendente para esses documentos. A Tarefa 4 está concluída no nível de arquitetura. Triagem e fila detalhadas seguem em proposta em `docs/development/arquitetura/PROPOSTA-TRIAGEM-REVISAO.md`. Não iniciar implementação antes do checkpoint de arquitetura de referência.

**Tarefa 5 aprovada:** Gabriel aprovou explicitamente o pacote funcional v0.1.0, agora registrado em `docs/development/arquitetura/PROPOSTA-PRIMEIRO-CORTE-VERTICAL.md` v1.0.0. Consulta sem login, busca em nome/explicação, blocos adicionais já publicados, navegação e critérios CV-01 a CV-12 estão aprovados pela equipe por decisão dele. IA continua prevista nas ondas 4/5 dentro do MVP; contratos, tecnologias e implementação não foram antecipados.

**Tarefa 6 aprovada:** Gabriel aprovou explicitamente os contratos v0.3.1 em 14/10/2026, mantendo as pendências; registrados como `docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md` v1.0.0 e ADR-021. Tarefas 1 a 6 concluídas no nível documental, com tipos/limites/mecanismos lógicos e critérios CT-01 a CT-24 aprovados, sem afirmar implementação/testes. Reconciliação dos pareceres em `docs/development/arquitetura/REVISAO-CONTRATOS-PRIMEIRO-CORTE.md` v0.2.2; terceiro ciclo encerrado, sem quarto automático. IA real continua nas cinco ondas do MVP; triagem completa, confirmação qualificada e tecnologias não são aprovadas por inferência.

**Checkpoint de arquitetura aprovado:** Gabriel respondeu explicitamente “aprovo” ao encerramento documental, mantendo pendências/gates, em 14/10/2026. Registrado em `docs/development/arquitetura/CHECKPOINT-ARQUITETURA-DE-REFERENCIA.md` v1.0.0; Fases 1/2 e Tarefas 1 a 6 concluídas documentalmente, sem inferir implementação ou testes.

**Tarefa 7 concluída:** Flutter/Dart (ADR-022), PostgreSQL (ADR-023), pacote-base (ADR-024), fila durável (ADR-025/027), conector CRAS (ADR-026/028), IA Gemini (ADR-029), React 19/Vite/Tailwind (ADR-030) e pg_trgm + AWS Student (ADR-031) aprovados por Gabriel pela equipe. Registro em `docs/development/arquitetura/ESCOLHAS-TECNICAS-MVP.md` v1.0.0.

**Marco histórico anterior (22/10/2026) — Checkpoint "Pronto para Desenvolver" (posteriormente aprovado em 05/11/2026):** Tarefas 8 e 9 concluídas; issues #1 a #12 abertas no fluxo da Onda 1.

## Decisões aprovadas

- Público prioritário: pessoas 50+ em Aracaju e familiares que as apoiam.
- Catálogo inicial: serviços úteis no contexto de Aracaju, com fontes oficiais verificáveis.
- Escopo MVP: busca, detalhes, fonte oficial, documentos, etapas, canais, atualização, acessibilidade de texto, busca por necessidade, linguagem simples e categorias; consulte a Baseline para a ordem por ondas.
- IA: apoio para descoberta e compreensão; não inventa direitos, documentos, prazos, locais ou procedimentos.
- Atualização: detecção automatizada de mudanças em fontes oficiais; toda alteração pública exige revisão humana por pessoa autorizada.
- Fonte indisponível: exibir a última informação publicada com aviso de possível desatualização e acesso ao canal oficial.
- Arquitetura: monólito modular orientado a eventos, não microserviços no MVP.
- Tecnologias do edital: React Web; React Native ou Flutter Mobile; Java, Spring Boot e Hibernate; banco relacional; IA real por API.

## Regras para uma IA colaborar

- Não inventar requisitos, decisões, dados públicos ou conteúdo do edital.
- Diferenciar decisão aprovada, proposta pendente e hipótese.
- Ler somente os documentos necessários à tarefa, mas sempre começar pela Baseline e pelas restrições quando houver mudança de produto ou arquitetura.
- Registrar decisões relevantes em documentação versionada antes de código.
- Para alterações de código, trabalhar em tarefas pequenas, testar, documentar e submeter a revisão humana.
- Não publicar conteúdo do catálogo, alterar fontes ou expor dados sem a governança definida pela equipe.

## Entregas já preservadas

- Documentação de produto, arquitetura, backlog e regras: `docs/development/`.
- Apresentação MVP Canvas e roteiros: `docs/apresentacao/`.
- Handoff visual e identidade: `docs/entrega/`.
- Edital, vídeos e registros originais da Lean Inception: `fontes-originais/`.
- Landing page e seus materiais: `fontes-originais/Projeto MVP 4 Periodo/Docs/Landing Page InformAju/`.
