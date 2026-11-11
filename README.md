# InformAju - MVP Silver Economy 2026.2

Este repositório é a fonte de verdade independente de ferramenta para o projeto InformAju. Ele reúne os artefatos produzidos pela equipe, os materiais originais, a documentação consolidada e o contexto necessário para uma nova pessoa ou IA continuar o trabalho sem depender de um chat específico.

## Comece por aqui

1. Leia [AI-START-HERE.md](AI-START-HERE.md) para entender o estado atual e como continuar.
2. Leia [CONTEXT-MAP.md](CONTEXT-MAP.md) para localizar cada artefato.
3. Para o guia prático de desenvolvimento e fluxo do time, consulte [MANUAL-DE-DESENVOLVIMENTO.md](docs/development/MANUAL-DE-DESENVOLVIMENTO.md).
4. Para os playbooks específicos das Ondas 1 e 2, consulte os guias em `docs/features/`:
   - [Guia da Feature 01: Busca de Serviços](docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md)
   - [Guia da Feature 02: Detalhes do Serviço](docs/features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md)
   - [Guia da Feature 03: Documentos, Requisitos e Etapas (Onda 2)](docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md)
   - [Guia da Feature 04: Compartilhar Orientação e Rota Estável (Onda 2)](docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md)
5. Para desenvolvimento, use `docs/development/BASELINE-DE-DESENVOLVIMENTO.md` como referência funcional principal.
6. Para o contexto original do projeto, consulte `fontes-originais/Projeto MVP 4 Periodo/Docs/02-Contexto-e-Pesquisas/CONTEXTO_MASTER_PROJETO_MVP_SILVER_ECONOMY_2026_2.md`.

## Estado atual

- **Atualização de 11/11/2026 (Onda 2 — PRs #26, #27, #28 e #29 na `main`):** Concluídas as frentes de **CI**, **Backend** e **Frontend Web** da **Onda 2 — Preparar e Agir (Release 1)**, restando apenas a trilha Mobile (`#23` e `#25`):
  - **Bot de Code Review CI (Issue #21 / PR #26):** `.github/scripts/ai-code-review.js` estruturado em 3 camadas e priorizando arquivos de código (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de `docs/` no recorte de 50.000 caracteres (`CT-O2-14`), com `9/9` testes automatizados em `node --test`.
  - **Backend Contrato Onda 2 & Observabilidade (Issue #20 / PR #27):** Evolução retrocompatível de `GET /api/v1/servicos/{servicoId}` com `NaturezaItemPublicado`, `SituacaoBlocoPublicado`, parsing resiliente por campo em `ConteudoDetalheParser`, `UrlOficialValidador`, `RequestTraceFilter` (`X-Request-Id` + SLF4J `MDC`), atualização de `scripts/db/03-seed-cras-detalhes.sql` e `87/87` testes Maven verdes. O `docker-compose.yml` agora inclui o serviço idempotente `db-sync` para reaplicar automaticamente `scripts/db/*.sql` ao subir com `docker compose up -d`.
  - **Frontend Web Documentos/Etapas (Issue #22 / PR #28) e Rota Estável/Compartilhar (Issue #24 / PR #29):** Exibição de badges de natureza (`Obrigatório`, `Recomendação`, `Observação`), fonte oficial desduplicada por item, link seguro `Consultar fonte: ...`, caixa calma de confirmação oficial (`Confirme antes de seguir`), cartões neutros de ausência conhecida (`RN-05`), roteamento SPA `/servicos/{servicoId}` via History API (`popstate`, `document.title`, foco defensivo, tratamento de HTTP 400/404 e query strings externas) e botão *"Compartilhar orientação"* (`BotaoCompartilharOrientacao` com Web Share API, fallback Clipboard e `aria-live="polite"` persistente). Suíte Web com `77/77` testes Vitest (`19` arquivos) e `tsc -b && vite build` limpo (Mobile mantém `46/46` testes Flutter e `0` issues no `flutter analyze`).
  - **Próximas entregas da Onda 2:** Issues **#23** (Mobile Documentos/Etapas — liberada em `A Fazer (Todo)`) e **#25** (Mobile Compartilhar e abertura real de links externos — aguarda #23).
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
