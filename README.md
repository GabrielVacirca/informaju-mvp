# InformAju - MVP Silver Economy 2026.2

Este repositório é a fonte de verdade independente de ferramenta para o projeto InformAju. Ele reúne os artefatos produzidos pela equipe, os materiais originais, a documentação consolidada e o contexto necessário para uma nova pessoa ou IA continuar o trabalho sem depender de um chat específico.

## Comece por aqui

1. Leia [AI-START-HERE.md](AI-START-HERE.md) para entender o estado atual e como continuar.
2. Leia [CONTEXT-MAP.md](CONTEXT-MAP.md) para localizar cada artefato.
3. Para o guia prático de desenvolvimento e fluxo do time, consulte [MANUAL-DE-DESENVOLVIMENTO.md](docs/development/MANUAL-DE-DESENVOLVIMENTO.md).
4. Para os playbooks específicos das Ondas 1, 2 e 3, consulte os guias em `docs/features/`:
   - [Guia da Feature 01: Busca de Serviços](docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md)
   - [Guia da Feature 02: Detalhes do Serviço](docs/features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md)
   - [Guia da Feature 03: Documentos, Requisitos e Etapas (Onda 2)](docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md)
   - [Guia da Feature 04: Compartilhar Orientação e Rota Estável (Onda 2)](docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md)
   - [Guia da Feature 05: Canais e Locais de Atendimento (Onda 3)](docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md)
5. Para desenvolvimento, use `docs/development/BASELINE-DE-DESENVOLVIMENTO.md` como referência funcional principal.
6. Para o contexto original do projeto, consulte `fontes-originais/Projeto MVP 4 Periodo/Docs/02-Contexto-e-Pesquisas/CONTEXTO_MASTER_PROJETO_MVP_SILVER_ECONOMY_2026_2.md`.

## Estado atual

- **Atualização de 17/11/2026 (Onda 4 Iniciada — Release 3):** Aberta a **Onda 4 — Acessibilidade e Descoberta por Necessidade (`MVP-09`, `MVP-10` e `MVP-11`)**:
  - Especificação técnica aprovada em `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md`, handoff visual em `docs/design/HANDOFF-ONDA-4.md` e plano mestre em `docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md`.
  - Abertas as issues no GitHub (Milestone `Onda 4 - Acessibilidade e IA 1`): **Issue #39** (`O4-01` Backend), **Issue #40** (`O4-02` Web) e **Issue #41** (`O4-03` Mobile).
  - Issue **#39** liberada para o desenvolvimento da API de busca por necessidade com Google Gemini (`gemini-2.5-flash` / ADR-029) e fallback para `pg_trgm`.
- **Atualização de 17/11/2026 (Onda 3 — 100% Concluída na `main` / PRs #36, #37 e #38):** Concluídas e mescladas na `main` todas as 3 entregas da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)**:
  - **Mobile Canais, Horários, Discador tel: e Ausência Conhecida (Issue #35 / PR #38):** Widgets acessíveis `CardCanalAtendimento` em Flutter com alvos mínimos de 56dp, discador nativo com `url_launcher` (`LaunchMode.externalApplication`), links digitais seguros, resiliência em 320dp a 200% de escala e seção de atendimento permanente com `RN-05`. Suíte Mobile ampliada para **`97/97` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
  - **Release 2 Entregue:** Backend (`120/120` testes Maven com CORS para rede local), Frontend Web (`88/88` testes Vitest em 21 arquivos), Frontend Mobile (`97/97` testes Flutter) e CI (`9/9` testes Node) 100% integrados na `main` (`fd1944f`).
  - **Ambiente de Testes de Usabilidade Humana (Docker Compose):** O `docker-compose.yml` agora oferece o profile `usabilidade` (`docker compose --profile usabilidade up -d --build`), compilando e subindo o stack completo (PostgreSQL com `pg_trgm`, Backend Spring Boot na 8080 e Frontend Web com Nginx na 3000) com o seed `scripts/db/04-seed-usabilidade-humana.sql` contendo 11 serviços reais de Aracaju para validação de busca textual, paginação e canais de atendimento.
- **Atualização de 16/11/2026 (Onda 3 — Trilha Web Concluída na `main` / PR #37):** Concluída e mesclada na `main` a segunda entrega da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)**:
  - **Frontend Web Cards de Canais, Horários, Links tel: e Ausência Conhecida (Issue #34 / PR #37):** Implementados em React 19 / TypeScript os cards acessíveis de atendimento (`F09`) com identificação clara de modalidade (`Presencial`, `Telefone`, `Internet`), badges de agendamento (`F10`), links diretos `href="tel:..."` validados com DDD brasileiro via `utils/telefone.ts`, links digitais seguros com `target="_blank" rel="noopener noreferrer"` e aviso `sr-only`, além da renderização permanente da seção *"Onde buscar atendimento?"* com cartão neutro acolhedor de ausência conhecida (`RN-05`). A suíte Web foi ampliada de 77 para **`88/88` testes Vitest verdes** (21 arquivos) e build de produção 100% limpo. Resta agora a trilha Mobile (**Issue #35**) para fechar a implementação da Onda 3.
- **Atualização de 15/11/2026 (Onda 3 — Backend Concluído na `main` / PR #36):** Concluída e mesclada na `main` a primeira entrega da **Onda 3 — Acessar o Atendimento (Release 2: `F09` e `F10`)**:
  - **Backend Contrato Atendimento, TelefoneValidador & Seed CRAS (Issue #33 / PR #36):** Implementado o enum `CanalTipo` (`PRESENCIAL`, `DIGITAL`, `TELEFONICO`), estendido `ItemPublicadoDto` com atributos opcionais retrocompatíveis (`canalTipo`, `horario`, `exigeAgendamento`, `contato`), criado `TelefoneValidador` com sanitização e link `tel:+55...`, adicionado parsing resiliente em `ConteudoDetalheParser` e atualizado o seed `scripts/db/03-seed-cras-detalhes.sql` com canais reais do CRAS. A suíte Backend foi ampliada de 87 para **`119/119` testes Maven verdes**, desbloqueando o desenvolvimento das frentes de cliente: **Issue #34 (Web)** e **Issue #35 (Mobile)**.
- **Atualização de 13/11/2026 (Onda 2 — Release 1 100% Concluída na `main` / PRs #26 a #32):** Concluídas e mescladas na `main` todas as 6 entregas da **Onda 2 — Preparar e Agir (Release 1)**:
  - **Mobile Documentos/Etapas (Issue #23 / PR #31):** Badges de natureza (`Obrigatório`, `Recomendação`, `Observação`), procedência oficial por item, link `Consultar fonte`, caixa calma de confirmação oficial e ausência conhecida (`RN-05`), tokens de contraste (`#9A2F19`/`#C4492E`), acessibilidade `Semantics(header: true)` e resiliência a 320dp com fonte a 200% (`55/55` testes Flutter verdes).
  - **Mobile Compartilhar Orientação e Links Externos Reais (Issue #25 / PR #32):** Adição de `share_plus` e `url_launcher`, abstrações testáveis injetáveis (`UrlValidador`, `AbridorLinkExterno`, `CompartilhamentoFormatter`, `CompartilhadorOrientacao`), botão in-flow 56dp *"Compartilhar orientação"*, abertura de URLs oficiais no navegador do aparelho com feedback acolhedor e tratamento de HTTP 400. Suíte Mobile com **`79/79` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
  - **Release 1 Entregue:** Backend (`87/87` testes Maven), Frontend Web (`77/77` testes Vitest em 19 arquivos + build limpo), Frontend Mobile (`79/79` testes Flutter + analyze limpo) e CI (`9/9` testes Node) 100% integrados na `main` (`14c183c`) sem dependência de IA.
- **Atualização de 11/11/2026 (Onda 2 — PRs #26, #27, #28 e #29 na `main`):** Concluídas as frentes de **CI**, **Backend** e **Frontend Web** da **Onda 2 — Preparar e Agir (Release 1)**:
  - **Bot de Code Review CI (Issue #21 / PR #26):** `.github/scripts/ai-code-review.js` estruturado em 3 camadas e priorizando arquivos de código (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de `docs/` no recorte de 50.000 caracteres (`CT-O2-14`), com `9/9` testes automatizados em `node --test`.
  - **Backend Contrato Onda 2 & Observabilidade (Issue #20 / PR #27):** Evolução retrocompatível de `GET /api/v1/servicos/{servicoId}` com `NaturezaItemPublicado`, `SituacaoBlocoPublicado`, parsing resiliente por campo em `ConteudoDetalheParser`, `UrlOficialValidador`, `RequestTraceFilter` (`X-Request-Id` + SLF4J `MDC`), atualização de `scripts/db/03-seed-cras-detalhes.sql` e `87/87` testes Maven verdes. O `docker-compose.yml` agora inclui o serviço idempotente `db-sync` para reaplicar automaticamente `scripts/db/*.sql` ao subir com `docker compose up -d`.
  - **Frontend Web Documentos/Etapas (Issue #22 / PR #28) e Rota Estável/Compartilhar (Issue #24 / PR #29):** Exibição de badges de natureza (`Obrigatório`, `Recomendação`, `Observação`), fonte oficial desduplicada por item, link seguro `Consultar fonte: ...`, caixa calma de confirmação oficial (`Confirme antes de seguir`), cartões neutros de ausência conhecida (`RN-05`), roteamento SPA `/servicos/{servicoId}` via History API (`popstate`, `document.title`, foco defensivo, tratamento de HTTP 400/404 e query strings externas) e botão *"Compartilhar orientação"* (`BotaoCompartilharOrientacao` com Web Share API, fallback Clipboard e `aria-live="polite"` persistente). Suíte Web com `77/77` testes Vitest (`19` arquivos) e `tsc -b && vite build` limpo.
- **Atualização de 10/11/2026 (Mobile Detalhes):** Concluída a implementação e aplicados os refinamentos do Code Review do PR #19 para a tela de Detalhes do Serviço no Mobile (Issue #12 em Flutter 3.29+ / Dart 3.7+), fechando integralmente todas as entregas da Onda 1 (Primeiro Corte Vertical). Apresenta DTOs com listas imutáveis (`List.unmodifiable`), padronização de datas com `package:intl`, suporte a múltiplas fontes afetadas (ADR-017), estado neutro `SEM_TENTATIVA`, tratamento de HTTP 429, layout resiliente a fonte 200% em 320dp e retorno preservando termo, página, lista, scroll (`PageStorageKey`) e foco no card de origem. Testada com 46 testes automatizados e 0 issues no `flutter analyze`.
- **Atualização de 09/11/2026 (Web Detalhes):** Concluída e mesclada na `main` a tela de Detalhes do Serviço na Web (Issue #11 / PR #18 em React 19 / TypeScript / Vite / Tailwind CSS). Apresenta blocos estruturados de requisitos, etapas e atendimento, aviso de fontes indisponíveis (ADR-017), referências a fontes oficiais com salvaguardas e preservação total de navegação/foco de volta à busca. Testada com 39 testes Vitest 100% verdes.
- **Atualização de 08/11/2026:** Concluídas e mescladas na `main` as implementações de busca da Onda 1: Frontend Web (Issue #8 / PR #17 em React 19) e Frontend Mobile (Issue #9 / PR #16 em Flutter). Ambas as soluções atendem aos contratos REST da ADR-021 e às diretrizes de acessibilidade 50+ (identidade visual Acesso v1.1.0).
- **Atualização de 07/11/2026:** Backend da Onda 1 (Primeiro Corte Vertical) concluído com sucesso e mesclado na branch `main`. Endpoints públicos `GET /api/v1/servicos` (Issue #7 / PR #14) e `GET /api/v1/servicos/{servicoId}` (Issue #10 / PR #15) 100% implementados, testados (47 testes unitários e de integração MockMvc) e validados. O pacote de design da Onda 1 está consolidado em `docs/design/HANDOFF-ONDA-1.md` com protótipo interativo e identidade visual Acesso.

## Estrutura do Projeto

- `backend/`: Monólito modular em Java 21 / Spring Boot com Maven e pacotes dos 6 módulos aprovados (ADR-018).
- `frontend-web/`: Aplicação Web em React 19 + TypeScript + Vite + Tailwind CSS com foco em acessibilidade 50+ (ADR-030).
- `mobile/`: Aplicativo Mobile em Flutter 3.29+ / Dart 3.7+ estruturado em camadas (UI, Logic, Data).
- `docker-compose.yml`: Ambiente local com PostgreSQL 18.6 (`pg_trgm`), sincronização automática de `scripts/db/*.sql` (`db-sync`) e Adminer (porta 8081).
- `.github/`: Pipeline de CI (`ci.yml`) e templates padronizados de issues para o time.
- `.agent/skills/`: Catálogo e guia de Agent Skills recomendadas (Superpowers, React best practices, etc.).
- `docs/`: Documentação oficial, ADRs, decisões de arquitetura e manual da equipe.
- `fontes-originais/`: Cópia preservada dos materiais iniciais do projeto.

## Privacidade

O repositório deve permanecer privado. Não inclua segredos, chaves de API, dados pessoais sensíveis ou credenciais em commits futuros.
