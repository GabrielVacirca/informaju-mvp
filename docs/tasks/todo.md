# Tarefas: Consolidação Arquitetural

**Plano associado:** `plan.md`  
**Status:** Tarefas 1 a 9 concluídas; **Ondas 1, 2, 3, 4 e 5 (Releases 1 a 4 — Escopo Integral do MVP) 100% concluídas e homologadas na `main`** (PRs #14 a #50 + fechamento `O5-04`, totalizando 479 testes automatizados verdes).  
**Atualizado em:** 25/11/2026

## Tarefa 1: Modelo lógico de publicação

**Status:** aprovada por Gabriel em 13/10/2026

**Descrição:** evoluir o modelo conceitual para representar estados de versão, transições, eventos de mudança e histórico.

**Critérios de aceite:**

- [x] Estados da versão e do evento não se confundem.
- [x] Histórico de versões e publicação humana são representáveis.
- [x] O modelo não depende de publicação automática.

**Verificação:** revisão da equipe no diagrama e rastreio com a especificação aprovada.

**Dependências:** nenhuma.

**Arquivos produzidos:** `development/arquitetura/MODELO-LOGICO-DE-PUBLICACAO.md`.

**Escopo estimado:** pequeno.

**Observação operacional:** a regra de alocação foi aprovada para o MVP no ADR-005. A classificação precisa e o desenho da fila permanecem em proposta em `development/arquitetura/PROPOSTA-TRIAGEM-REVISAO.md`.

## Tarefa 2: Autorização e auditoria de conteúdo

**Status:** aprovada por Gabriel em 13/10/2026; especificação v1.0.0 e ADR-016

**Descrição:** definir o mínimo necessário para reconhecer quem pode revisar, publicar ou rejeitar uma versão e registrar essa decisão.

**Critérios de aceite:**

- [x] Gabriel, como PO, foi definido como responsável por conceder e revogar o papel de revisor.
- [x] Gabriel pode revisar e publicar temporariamente, sem perder a capacidade de administrar revisores quando encerrar essa atuação.
- [x] Gabriel é a única pessoa inicialmente autorizada a revisar e publicar conteúdo; IA não decide publicações.
- [x] Foi escolhido login próprio do InformAju e revisão de conteúdo pela interface interna do produto.
- [x] A área interna de conteúdo foi limitada à aplicação Web no MVP.
- [x] Contas internas serão criadas por convite de Gabriel, sem cadastro público.
- [x] Foi decidido que a candidata poderá ser encaminhada para correção especializada antes da decisão final de Gabriel.
- [x] A equipe define detalhes de credenciais, sessão e representação de permissões no nível lógico, deixando provedor e parâmetros de infraestrutura para a Tarefa 7.
- [x] A correção cabe a integrante da equipe com conta interna e acesso restrito no MVP.
- [x] Gabriel, como administrador de conteúdo, concede e revoga os papéis de editor de candidata e revisor de conteúdo.
- [x] Qualquer editor autorizado pode corrigir qualquer candidata; não haverá designação obrigatória por caso.
- [x] Cada correção salva exige fonte oficial comprobatória vinculada.
- [x] Definir esquema lógico de múltiplos papéis e interface para concessão/revogação; modelar histórico e concorrência das edições.
- [x] Comentário textual adicional à fonte é opcional em cada correção.
- [x] Publicação e rejeição podem ser atribuídas a uma pessoa e data.
- [x] A decisão preserva justificativa conforme regra aprovada.

**Registro:** o pacote técnico v0.7.0 foi aprovado e convertido na especificação v1.0.0, ADR-016 e modelo lógico v1.1.0. Os itens residuais de implantação estão documentados para a Tarefa 7; a Tarefa 3 é a próxima nesta fase.

**Verificação:** revisão da equipe contra ADR-004 e especificação de publicação.

**Dependências:** Tarefa 1.

**Arquivos produzidos:** `development/DECISOES-DE-ARQUITETURA.md` (ADR-006) e `development/arquitetura/PROPOSTA-AUTORIZACAO-AUDITORIA.md`.

**Escopo estimado:** pequeno.

## Tarefa 3: Aviso de possível desatualização

**Status:** aprovada por Gabriel em 13/10/2026; especificação v1.0.0 e ADR-017

**Descrição:** definir os dados e a linguagem que informarão a indisponibilidade de uma fonte sem retirar a última orientação válida.

**Critérios de aceite:**

- [x] O aviso explica a limitação sem afirmar que o serviço deixou de existir.
- [x] A data e a fonte continuam acessíveis.
- [x] O cenário é rastreável ao evento de falha.

**Verificação:** conferência documental contra a política de publicação e o ADR-017. A validação de legibilidade da interface com pessoas 50+ ocorrerá quando Web e Mobile existirem; não foi realizada nesta etapa.

**Dependências:** Tarefa 1.

**Arquivos produzidos:** `development/arquitetura/PROPOSTA-AVISO-DESATUALIZACAO.md` e `development/DECISOES-DE-ARQUITETURA.md` (ADR-017).

**Decisão adiada:** não há limiar em dias para um segundo aviso por ausência prolongada de verificação. A equipe não dispõe ainda de dados para defini-lo; isso não bloqueia o aviso por falha de fonte aprovado no ADR-017.

**Escopo estimado:** pequeno.

## Checkpoint: Modelo e governança

- [x] Tarefas 1 a 3 aprovadas pela equipe por decisão de Gabriel no encerramento do checkpoint.
- [x] Arquitetura ainda respeita revisão humana obrigatória (conferência documental, não teste de software).
- [x] Perguntas abertas resolvidas ou registradas para decisão posterior; limiar em dias explicitamente adiado no ADR-017.

**Conferência documental e aprovação:** `development/arquitetura/CHECKPOINT-MODELO-GOVERNANCA.md` v1.0.0. Gabriel confirmou o encerramento pela equipe, mantendo triagem detalhada e tecnologias pendentes. Redações históricas alinhadas sem mudar decisões vigentes; nenhuma reunião foi registrada como realizada.

## Tarefa 4: Limites dos módulos do monólito

**Status:** concluída no nível de arquitetura; divisão e dependências aprovadas por Gabriel, decidindo pela equipe, em 13/10/2026; registradas em v1.0.2 e ADR-018

**Aprovado pela equipe por decisão de Gabriel:** responsabilidades, direção das dependências e exclusividade do fluxo humano de publicação em `development/arquitetura/PROPOSTA-MAPA-DE-MODULOS.md`. Gabriel também aprovou a revisão de edição própria para mudanças rotineiras com evidência clara e auditoria; casos sensíveis ou ambíguos exigem confirmação qualificada (ADR-019). Nenhum papel é concedido automaticamente. Não há validação adicional dos integrantes pendente para esses documentos.

**Próximo avanço permitido:** especificar o primeiro corte vertical (Tarefa 5); contratos seguem na Tarefa 6, sem iniciar implementação de software antes do checkpoint de arquitetura de referência. A aprovação não registra reunião como realizada nem antecipa contratos ou tecnologias.

## Tarefa 5: Primeiro corte vertical do catálogo

**Status:** concluída no nível funcional; pacote v0.1.0 aprovado por Gabriel, decidindo pela equipe, em 13/10/2026; registrado como especificação v1.0.0

**Escopo:** pesquisar serviço por nome ou palavra-chave, abrir seus detalhes e consultar a fonte oficial, em Web e Mobile, somente com conteúdo publicado.

**Dependências:** checkpoint de governança encerrado e mapa de módulos aprovado.

**Resultado esperado:** especificação funcional com critérios de aceite e tratamento de ausência de resultados, falhas e aviso de fonte; contratos ficam para a Tarefa 6. Não criar código, dados reais de serviços ou escolhas de infraestrutura nesta etapa.

**Especificação aprovada:** `development/arquitetura/PROPOSTA-PRIMEIRO-CORTE-VERTICAL.md` v1.0.0. Consulta sem login, busca por nome/explicação, apresentação condicional de blocos já publicados e critérios CV-01 a CV-12 aprovados em lote. IA permanece obrigatória dentro das cinco ondas do MVP, fora apenas deste primeiro corte. Verificação documental; nenhuma implementação ou teste de runtime afirmado.

## Tarefa 6: Contratos do primeiro corte vertical

**Status:** concluída no nível documental; contratos v0.3.1 aprovados explicitamente por Gabriel, decidindo pela equipe, em 14/10/2026, mantendo pendências; registrados como v1.0.0 (ADR-021)

**Escopo:** definir entradas, saídas, identificadores, paginação, erros e operações públicas/internas necessárias ao corte aprovado, sem expor candidatas ou permitir publicação automática.

**Dependências:** especificação funcional v1.0.0 da Tarefa 5 e mapa de módulos v1.0.2.

**Limite:** tecnologias ficam para a Tarefa 7; a aprovação posterior do checkpoint de arquitetura é documental e não autoriza implementação.

**Especificação aprovada:** `development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md` v1.0.0. Aprovação explícita da v0.3.1 registrada no ADR-021 após três ciclos documentais, sem quarto ciclo automático. Reconciliação v0.2.1 permanece como histórico de revisão, não prova de runtime. Tipos, limites, mecanismos lógicos e CT-01 a CT-24 aprovados como contrato; implementação concreta, testes, triagem completa e confirmação qualificada continuam pendentes. Preparar o checkpoint foi autorizado; sua aprovação não.

## Checkpoint: Arquitetura de referência

**Status:** encerramento documental aprovado explicitamente por Gabriel pela equipe em 14/10/2026; registrado em `development/arquitetura/CHECKPOINT-ARQUITETURA-DE-REFERENCIA.md` v1.0.0

**Aprovado em lote:** os dois fluxos (consulta pública e fonte → candidata → decisão humana → publicada), responsabilidades/contratos e critérios do primeiro corte, mantendo pendências com seus gates. Aprovação permite seguir às escolhas técnicas da Tarefa 7, não implementar o produto. Tarefas 7 a 9 e checkpoint pronto-para-desenvolver seguem pendentes.

## Tarefa 7: Escolhas técnicas

**Status:** concluída no nível documental; ADR-022 a ADR-031 aprovados explicitamente por Gabriel pela equipe em 20/10/2026; registrado em `development/arquitetura/ESCOLHAS-TECNICAS-MVP.md` v1.0.0

**Escopo:** escolher banco relacional, framework Mobile, abordagem/provedor de IA, mecanismo de eventos e primeiro conector, além de versões/parâmetros necessários, respeitando edital, contratos e os gates do checkpoint.

**Decisões aprovadas:**
- [x] Frontend Web: React 19 com TypeScript, Vite e Tailwind CSS (ADR-030).
- [x] Frontend Mobile: Flutter 3.29+ com Dart 3.7+ (ADR-022 e ADR-030).
- [x] Backend Monólito: Eclipse Temurin 21 LTS (`21.0.12.1+1`), Spring Boot 4.1.1, Hibernate 7.4.5.Final, pgJDBC 42.7.14 e Apache Maven (ADR-024 e ADR-030).
- [x] Banco de dados: PostgreSQL 18.6 com extensão oficial `pg_trgm` e índice GIN na coluna de busca (ADR-023, ADR-024 e ADR-031).
- [x] Fila técnica: mecanismo durável no PostgreSQL processado em Java/Spring no monólito sem broker externo no MVP, com parâmetros do piloto e finalização protegida (ADR-025 e ADR-027 baseados em `PROPOSTA-PROCESSAMENTO-DURAVEL.md` v0.1.0).
- [x] Primeiro conector: especificação técnica de "Acessar o CRAS" aprovada com fingerprint de texto/links, separação de falhas e salvaguardas de licença e dados locais (ADR-026 e ADR-028 baseados em `PROPOSTA-CONECTOR-CRAS.md` v0.1.0).
- [x] IA do produto: Google Gemini API (`gemini-2.5-flash` / Free Tier) via Spring AI para Ondas 4 e 5, sem autoridade para publicar ou inventar serviços (ADR-029).
- [x] Infraestrutura e Hospedagem: Docker Compose local para paridade de desenvolvimento da equipe; nuvem do piloto em AWS Student (EC2 conteinerizada + S3/CloudFront) com Budget Alert a $0 (ADR-031).

**Próxima etapa permitida:** Tarefa 8 (setup do repositório, esqueleto de pastas e CI básico) e Tarefa 9 (Manual de Desenvolvimento da equipe), sem iniciar implementação do produto antes do checkpoint "Pronto para Desenvolver".

## Tarefa 8: Setup do repositório e infraestrutura inicial

**Status:** concluída em 22/10/2026

**Descrição:** preparar o repositório, esqueleto de pastas do monólito modular conforme mapa aprovado (ADR-018), configuração do build Maven, projeto Web (React 19 / TypeScript / Vite / Tailwind), projeto Mobile (Flutter 3.29+ / Dart 3.7+), `docker-compose.yml` (PostgreSQL 18.6 com `pg_trgm` + Adminer), pipeline CI básico no GitHub Actions e catálogo de Agent Skills.

**Critérios de aceite:**
- [x] Repositório oficial estruturado no GitHub (`GabrielVacirca/informaju-mvp`).
- [x] Labels, Milestones (Ondas 1 a 5) e Issues (#1 a #12) criados e organizados.
- [x] Backend Monólito Modular estruturado com Maven, Java 21, Spring Boot e subpacotes dos 6 módulos aprovados (ADR-018) + endpoint `/api/v1/health`.
- [x] Frontend Web inicializado com React 19, Vite, TypeScript, Tailwind CSS e acessibilidade 50+ (ADR-030).
- [x] Frontend Mobile estruturado com Flutter 3.29+ / Dart 3.7+, arquitetura em camadas (UI, Logic, Data) e testes de fumaça passando.
- [x] `docker-compose.yml` configurado com PostgreSQL 18.6, extensão `pg_trgm` ativada via script e Adminer na porta 8081.
- [x] Pipeline de CI (`.github/workflows/ci.yml`) configurado para compilar e testar backend e web.
- [x] Catálogo de Agent Skills documentado em `.agent/skills/README.md`.

## Tarefa 9: Manual de desenvolvimento da equipe

**Status:** concluída em 22/10/2026

**Descrição:** consolidar convenções de código, prevenção de branch drift, resolução de merge conflicts passo a passo no VS Code, fluxo de Git diário, receitas de bolo para backend/web/mobile, uso de Superpowers de IA e checklist de Pull Request no Manual de Desenvolvimento do InformAju.

**Arquivos produzidos:** `docs/development/MANUAL-DE-DESENVOLVIMENTO.md` v1.0.0.

## Checkpoint: Pronto para Desenvolver

**Status:** aprovado por Gabriel em 05/11/2026

**Objetivo:** Confirmar que a infraestrutura, módulos, documentação, issues e manual estão prontos para que a equipe inicie a implementação da Onda 1 (Primeiro Corte Vertical) de forma segura, mastigada e sem ambiguidades.
- [x] Tarefa 8 concluída (Repositório, monólito, web, mobile, docker-compose, CI).
- [x] Tarefa 9 concluída (Manual de Desenvolvimento didático e detalhado).
- [x] Aprovação formal do Checkpoint por Gabriel para autorizar o início do desenvolvimento de código de produto nas issues da Onda 1.

## Onda 1: Primeiro Corte Vertical (Implementação)

**Status:** Backend e Frontends concluídos; Onda 1 (Primeiro Corte Vertical) 100% finalizada.

### Entregas Backend:
- [x] **Issue #7 ([Onda 1 - Backend] Endpoint GET /api/v1/servicos):** Implementado com `pg_trgm`, busca normalizada, paginação e metadados. PR #14 aprovado e mesclado na `main` em 05/11/2026.
- [x] **Issue #10 ([Onda 1 - Backend] Endpoint GET /api/v1/servicos/{servicoId}):** Implementado com blocos imutáveis, referências a fontes oficiais, verificação de fontes (ADR-017) e tratamento estrito de contratos (ADR-021). PR #15 aprovado e mesclado na `main` em 07/11/2026.

### Entregas Design & Handoff:
- [x] Pacote de handoff visual consolidado em `docs/design/HANDOFF-ONDA-1.md` com protótipo interativo e identidade visual Acesso aprovada por Gabriel em 06/11/2026.

### Próximas Entregas Frontend:
- [x] **Issue #8 ([Onda 1 - Web] Implementar tela de busca acessível com consumo da API):** Implementado em React 19 / TypeScript / Tailwind CSS / Acessibilidade 50+. 25 testes unitários/integração 100% verdes. PR #17 aprovado no CI e mesclado na main em 08/11/2026.
- [x] **Issue #9 ([Onda 1 - Mobile] Implementar tela de busca em Flutter consumindo a API):** Implementado em Flutter 3.29+ / Dart 3.7+ com arquitetura em camadas e acessibilidade 50+. PR #16 aprovado no CI e mesclado na main em 08/11/2026.
- [x] **Issue #11 ([Onda 1 - Web] Implementar tela de detalhes do serviço com blocos e fontes):** Implementada em React 19 / TypeScript / Tailwind CSS / Acessibilidade 50+. 39 testes unitários/integração 100% verdes no Vitest, conformidade com ADR-021 e ADR-017. PR #18 aprovado no CI e mesclado na main em 09/11/2026.
- [x] **Issue #12 ([Onda 1 - Mobile] Implementar tela de detalhes do serviço em Flutter):** Implementada em Flutter 3.29+ / Dart 3.7+ com arquitetura em camadas, conformidade estrita com ADR-021 e ADR-017, `intl`, imutabilidade real (`List.unmodifiable`), acessibilidade 50+ (escala 200% em 320dp) e preservação total de contexto/scroll/foco ao voltar para a busca. 46 testes unitários e de widgets 100% verdes e 0 issues no `flutter analyze`.

## Onda 2: Preparar e Agir — Release 1 (100% Concluída na `main` — PRs #26 a #32)

**Plano associado:** `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`  
**Especificações & Guias:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (v0.1.1), `docs/design/HANDOFF-ONDA-2.md` (v0.1.1), `docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md`, `docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md`  
**Status:** 100% concluída na `main`. Todas as frentes de CI (**#21**), Backend (**#20**), Frontend Web (**#22**, **#24**) e Frontend Mobile (**#23**, **#25**) concluídas e mescladas via PRs #26, #27, #28, #29, #31 e #32; Release 1 totalmente integrada ao tronco principal.

### Pré-requisitos de Entrada:
- [x] Merge final do **PR #19 (Issue #12)** na `main` por Gabriel Vacirca (`2da86a2`).
- [x] Validação/aprovação da evolução de contrato (`PROPOSTA-CONTRATOS-ONDA-2.md` v0.1.1), do handoff visual (`HANDOFF-ONDA-2.md` v0.1.1) e do plano TDD (`2026-11-10-onda-2-plano-mestre.md`).
- [x] Abertura das 6 Issues da Onda 2 no GitHub (Milestone `Onda 2 - Preparar e Agir`: #20 a #25) para os devs.

### Tarefas / Issues Planejadas por Raia (Sugestão de Execução):
- [x] **Issue #20 / `O2-01` ([Onda 2 - Backend] Evolução de Contrato F05/F06 + `RequestTraceFilter` / `MDC`):** `NaturezaItemPublicado`, `SituacaoBlocoPublicado`, extensão retrocompatível de DTOs, parsing defensivo em `ConteudoDetalheParser`, `UrlOficialValidador`, `RequestTraceFilter` + `MDC` e atualização de `scripts/db/03-seed-cras-detalhes.sql` (+ serviço `db-sync` idempotente no `docker-compose.yml`). *(Concluída — PR #27 mesclado na `main` em `9938559`, 87/87 testes Maven verdes)*
- [x] **Issue #21 / `O2-02` ([Onda 2 - CI] Priorização de código-fonte no bot de review):** `.github/scripts/ai-code-review.js` estruturado em 3 camadas priorizando código-fonte antes de `docs/` no limite de 50.000 chars (`CT-O2-14`) + `9/9` testes Node. *(Concluída — PR #26 mesclado na `main` em `c3a8c2b`)*
- [x] **Issue #22 / `O2-03` ([Onda 2 - Web] Documentos, Requisitos e Etapas — `F05`/`MVP-04`, `F06`/`MVP-05`):** Badges de natureza, fonte oficial por item, link seguro `Consultar fonte: ...`, caixa calma de confirmação oficial e cartão explícito de ausência conhecida (`RN-05`). *(Concluída — PR #28 mesclado na `main` em `ade9f1d`; inclui ajuste menor em `mobile/lib/ui/screens/busca_servicos_screen.dart`)*
- [x] **Issue #23 / `O2-04` ([Onda 2 - Mobile] Documentos, Requisitos e Etapas — `F05`/`MVP-04`, `F06`/`MVP-05`):** Mesma evolução em Flutter com tokens de contraste `#9A2F19`/`#C4492E`, `Semantics(header: true)`, remoção de `IntrinsicHeight`/`MergeSemantics` em links e validação `320dp @ 200%` + `meetsGuideline`. *(Concluída — PR #31 mesclado na `main` em `9964b93`, 55/55 testes verdes)*
- [x] **Issue #24 / `O2-05` ([Onda 2 - Web] Rota Estável `/servicos/{servicoId}` e Compartilhar — `F13`/`MVP-06`):** Roteamento SPA via History API (`popstate`, query strings externas ignoradas, HTTP 400/404 amigável, `document.title`, foco defensivo) + botão *"Compartilhar orientação"* (Web Share / Clipboard + `aria-live="polite"` persistente + nota de SPA fallback). *(Concluída — PR #29 mesclado na `main` em `f9800cb`, 77/77 testes Vitest verdes e `tsc -b && vite build` limpo)*
- [x] **Issue #25 / `O2-06` ([Onda 2 - Mobile] Compartilhar Orientação e Abertura Real de Links — `F13`/`MVP-06`, `F07`/`MVP-03`):** Adição aprovada de `share_plus` e `url_launcher`, abstrações injetáveis testáveis (`UrlValidador`, `AbridorLinkExterno`, `CompartilhamentoFormatter`, `CompartilhadorOrientacao`), botão in-flow *"Compartilhar orientação"* (56dp) e abertura real de links externos no Mobile. *(Concluída — PR #32 mesclado na `main` em `14c183c`, 79/79 testes Flutter verdes e 0 issues no flutter analyze)*

### Checkpoint de Fechamento da Release 1:
- [x] Todas as suítes verdes (`mvn clean test` com 87/87, `npm test && npm run build` com 77/77 e build limpo, `flutter analyze && flutter test` com 79/79 e 0 issues, `node --test` com 9/9).
- [x] Fluxo ponta a ponta da **Release 1** (`F02, F04, F07, F05, F06, F13`) validado sem dependência de IA (`CT-O2-15`) e revisado por Gabriel Vacirca.

## Onda 3: Acessar o Atendimento — Release 2 (100% Concluída na `main` — PRs #36 a #38)

**Plano associado:** `docs/superpowers/plans/2026-11-13-onda-3-plano-mestre.md`  
**Especificações & Guias:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md` (v0.1.0), `docs/design/HANDOFF-ONDA-3.md` (v0.1.0), `docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`, `docs/tasks/ISSUES-ONDA-3.md`  
**Status:** 100% concluída na `main` (PRs #36, #37 e #38 mesclados). Todas as 4 suítes verdes (120 Backend, 88 Web, 97 Mobile, 9 CI); Release 2 totalmente entregue sem dependência de IA (`CT-O3-12`) e ambiente Docker de usabilidade humana configurado com 11 serviços reais de Aracaju.

### Pré-requisitos de Entrada:
- [x] Conclusão e fechamento integral da Release 1 na `main` (PRs #14 a #32).
- [x] Validação/aprovação da evolução de contrato (`PROPOSTA-CONTRATOS-ONDA-3.md`), do handoff visual (`HANDOFF-ONDA-3.md`) e do plano mestre (`2026-11-13-onda-3-plano-mestre.md`).
- [x] Abertura das Issues da Onda 3 no GitHub (Milestone `Onda 3 - Atendimento`: #33, #34, #35) para os devs.

### Tarefas / Issues Planejadas por Raia:
- [x] **Issue #33 / `O3-01` ([Onda 3 - Backend] Evoluir contrato de atendimento, TelefoneValidador e seed):** `CanalTipo`, campos de canal/horário/agendamento em `ItemPublicadoDto`, parsing defensivo, `TelefoneValidador` e atualização do seed `03-seed-cras-detalhes.sql`. *(Concluída — PR #36 mesclado na `main` em `a181c18`, 120/120 testes Maven verdes com CORS de rede local)*
- [x] **Issue #34 / `O3-02` ([Onda 3 - Web] Cards de canais, horários, links tel: e ausência conhecida):** Renderização de `CardCanalAtendimento`, links `tel:` e digitais, badges de agendamento e seção de atendimento permanente com `CartaoAusencia` (`RN-05`). *(Concluída — PR #37 mesclado na `main` em `591efe3`, 88/88 testes Vitest verdes e build limpo)*
- [x] **Issue #35 / `O3-03` ([Onda 3 - Mobile] Widgets de canais, discador nativo via url_launcher e A11y 50+):** `CardCanalAtendimento` em Flutter, discador nativo via `url_launcher` (`tel:`), alvos $\ge 56\text{dp}$, `320dp @ 200%`, `Semantics(header: true)` e cartão neutro de ausência (`RN-05`). *(Concluída — PR #38 mesclado na `main` em `fd1944f`, 97/97 testes Flutter verdes e 0 issues no flutter analyze)*
- [x] **Issue `O3-04` ([Onda 3 - Qualidade] Validação ponta a ponta e matriz de conformidade):** Testes ponta a ponta e conferência dos critérios `CT-O3-01` a `CT-O3-12` validados com sucesso; ambiente Docker de usabilidade humana configurado com `docker compose --profile usabilidade up -d --build`.

### Checkpoint de Fechamento da Release 2:
- [x] Todas as 4 suítes verdes (`mvn test` com 120/120, `npm test && npm run build` com 88/88 e build limpo, `flutter analyze && flutter test` com 97/97 e 0 issues, `node --test` com 9/9).
- [x] Fluxo ponta a ponta da **Release 2** (`F09`, `F10`) validado sem dependência de IA (`CT-O3-12`) e revisado por Gabriel Vacirca.
- [x] Ambiente Docker Compose configurado para testes de usabilidade humana com voluntários 50+.

## Onda 4: Acessibilidade e Descoberta por Necessidade — Release 3 (100% Concluída na `main` — PRs #42, #43 e #44)

**Plano associado:** `docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md`  
**Especificações & Guias:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md` (v1.0.0), `docs/design/HANDOFF-ONDA-4.md` (v0.1.0), `docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md` (v1.0.0), `docs/tasks/ISSUES-ONDA-4.md`  
**Status:** 100% concluída na `main` (PRs #42, #43 e #44 mesclados). Todas as 4 suítes verdes (152 Backend, 120 Web + build limpo, 133 Mobile + 0 issues analyze, 9 CI).

### Pré-requisitos de Entrada:
- [x] Conclusão integral da Release 2 na `main` (PRs #36, #37 e #38).
- [x] Especificação de contratos retrocompatíveis de busca por necessidade (`PROPOSTA-CONTRATOS-ONDA-4.md`).
- [x] Handoff visual para controles de escala tipográfica e destaque de frescor (`HANDOFF-ONDA-4.md`).
- [x] Abertura das Issues da Onda 4 no GitHub (#39 a #41) vinculadas ao Milestone #5 e Projeto 2.

### Tarefas / Issues Planejadas por Raia:
- [x] **Issue #39 / `O4-01` ([Onda 4 - Backend] Endpoint de Busca por Necessidade com Gemini, Fallback Resiliente e Data de Atualização):** Endpoint `POST /api/v1/servicos/busca-necessidade` com `ApiResponse<NecessidadeBuscaResponse>`, integração resiliente com Google Gemini (`gemini-3.5-flash-lite`), header `x-goog-api-key`, schema restrito, fallback silencioso para `pg_trgm`, salvaguarda estrita anti-alucinação no banco, campos de data formatada (`dataAtualizacaoFormatada`, `diasDesdeAtualizacao`, `rotuloAtualizacao`) em `ResumoServicoDto` e `DetalheServicoDto`, e Dockerfiles ajustados. *(Concluída — PR #42 mesclado na `main` em `25b5d33`, 152/152 testes Maven verdes).*
- [x] **Issue #40 / `O4-02` ([Onda 4 - Web] Controles de Tamanho de Texto (A-/A+), Destaque de Data e Busca por Necessidade):** `FonteContext` com escala `100%`/`115%`/`130%` persistida defensivamente em `localStorage`, `ControleFonte` (`A-`/`A`/`A+`, alvos $\ge 48\text{px}$, `role="status"`), `BadgeDataAtualizacao` nos cards e detalhes, e `BuscaNecessidadePanel` integrado ao `App` com validação acessível (`role="alert"`), `aria-busy`, aviso transparente da IA e banner calmo para `FALLBACK_TEXTUAL`. *(Concluída — PR #43 mesclado na `main` em `7699235`, 120/120 testes Vitest verdes em 25 arquivos e build limpo).*
- [x] **Issue #41 / `O4-03` ([Onda 4 - Mobile] Controles de Tamanho de Texto, Destaque de Data e Descoberta Assistida em Flutter):** `EscalaTextoNotifier` + `shared_preferences`, `SeletorFonteWidget` ($\ge 56\text{dp}$), `BadgeDataAtualizacao` e `PainelBuscaNecessidade` com `ModoBusca`, preservação de contexto e resiliência `320x640 @ 2.6x`. *(Concluída — PR #44 mesclado na `main` em `0e15b42`, 133/133 testes Flutter verdes e 0 issues no `flutter analyze`).*
- [x] **Issue `O4-04` ([Onda 4 - Qualidade] Validação Ponta a Ponta e Matriz de Conformidade CT-O4-01 a CT-O4-12):** Todas as 4 suítes verdes e revisão independente aplicada em Backend, Web e Mobile; Release 3 encerrada.

## Onda 5: Compreender e Explorar — Release 4 / Fechamento do MVP (100% Concluída na `main` — PRs #48, #49 e #50)

**Plano associado:** `docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md`  
**Especificações & Guias:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md` (v1.0.0), `docs/design/HANDOFF-ONDA-5.md` (v1.0.0), `docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md` (v1.0.0), `docs/tasks/ISSUES-ONDA-5.md`  
**Status:** 100% concluída na `main` (PRs #48, #49 e #50 mesclados + validação ponta a ponta `O5-04`). Todas as 4 suítes verdes (`179/179` Backend, `140/140` Web + build limpo, `151/151` Mobile + 0 issues analyze, `9/9` CI), testes de usabilidade Web/Android concluídos e links oficiais verificados via MCP Playwright.

### Tarefas / Issues Planejadas por Raia:
- [x] **[Issue #45](https://github.com/GabrielVacirca/informaju-mvp/issues/45) / `O5-01` ([Onda 5 - Backend] Categorias de Serviços e Orientação em Linguagem Simples com Gemini + Fallback):** Script `05-add-categorias-servicos.sql`, `GET /api/v1/categorias`, filtro `?categoria=` em `GET /api/v1/servicos`, `categoriaSlug`/`categoriaNome` nos DTOs e `POST /api/v1/servicos/{servicoId}/linguagem-simples` com Gemini e `FALLBACK_ESTRUTURADO`. *(Concluída — PR #48 mesclado na `main` em `3a56995`, 179/179 testes Maven verdes)*
- [x] **[Issue #46](https://github.com/GabrielVacirca/informaju-mvp/issues/46) / `O5-02` ([Onda 5 - Web] Exploração por Categorias e Orientação em Linguagem Simples em React 19):** `ListaCategorias` ($\ge 48\text{px}$, `aria-pressed`) e `OrientacaoLinguagemSimples` em `DetalheServicoPage`. *(Concluída — PR #49 mesclado na `main` em `9847785`, 140/140 testes Vitest verdes em 27 arquivos e build limpo)*
- [x] **[Issue #47](https://github.com/GabrielVacirca/informaju-mvp/issues/47) / `O5-03` ([Onda 5 - Mobile] Exploração por Categorias e Orientação em Linguagem Simples em Flutter):** `ListaCategoriasWidget` ($\ge 56\text{dp}$, `Semantics(selected)`) e `OrientacaoLinguagemSimplesCard` em `DetalhesServicoScreen`. *(Concluída — PR #50 mesclado na `main` em `b279b40`, 151/151 testes Flutter verdes e 0 issues no `flutter analyze`)*
- [x] **`O5-04` ([Onda 5 - Qualidade] Validação Ponta a Ponta e Fechamento do MVP):** Conferência `CT-O5-01` a `CT-O5-12`, testes de usabilidade Web + Android na rede Wi-Fi com IA Gemini ativa, auditoria de links oficiais via MCP Playwright e encerramento formal das 5 ondas do MVP.



