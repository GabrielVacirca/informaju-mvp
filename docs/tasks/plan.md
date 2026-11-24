# Plano de Consolidação Arquitetural: Governança de Publicação

**Versão:** 1.0.0
**Status:** Tarefas 1 a 9 aprovadas; Ondas 1, 2, 3 e 4 100% concluídas na `main`; Onda 5 (Release 4 / Fechamento do MVP: `MVP-12` e `MVP-13`) aberta com Issues #45, #46 e #47 no GitHub (`Onda 5 - Compreensao e IA 2`).
**Atualizado em:** 24/11/2026
**Especificação de origem:** `development/arquitetura/ESPEC-POLITICA-DE-PUBLICACAO.md`

## Visão geral

Transformar a política de publicação aprovada em elementos claros de arquitetura: modelo lógico de dados, limite de autorização, responsabilidades dos módulos e primeiro corte vertical do catálogo. Este plano termina antes de criar código, banco ou interface.

## Decisões já aprovadas

- Toda versão de serviço exige revisão humana autorizada antes da publicação.
- Catálogo público, busca e IA usam exclusivamente versão publicada.
- A última versão continua disponível quando a fonte estiver indisponível, com aviso de possível desatualização.
- O agente especializado no GitHub revisa código; não aprova conteúdo público.

## Dependências

```text
política de publicação aprovada
        ↓
modelo lógico de versão, evento e autorização
        ↓
limites dos módulos do back-end
        ↓
contrato do primeiro corte vertical
        ↓
escolhas técnicas e setup do repositório
```

## Plano de trabalho

### Fase 1: Modelo lógico e governança

- [x] Tarefa 1 — Converter estados e transições em modelo lógico de dados.
- [x] Tarefa 2 — Definir a autorização mínima e a trilha de auditoria para revisão de conteúdo.
- [x] Tarefa 3 — Especificar o aviso público de possível desatualização.

### Checkpoint: Modelo e governança

- [x] O modelo diferencia versão, evento de mudança, decisão de revisão e pessoa autorizada.
- [x] Nenhuma regra permite publicação automática no MVP.
- [x] Gabriel, decidindo pela equipe, aprovou o encerramento com as pendências explicitamente registradas, sem aprovar triagem detalhada ou tecnologias.

### Fase 2: Componentes e primeiro corte vertical

- [x] Tarefa 4 — Delimitar módulos do monólito e responsabilidades entre catálogo, pipeline, IA e governança (aprovada por Gabriel, decidindo pela equipe).
- [x] Tarefa 5 — Especificar o primeiro corte vertical: pesquisar serviço, abrir detalhes e consultar fonte oficial (pacote aprovado por Gabriel, decidindo pela equipe; especificação v1.0.0).
- [x] Tarefa 6 — Definir os contratos de dados necessários entre back-end, Web e Mobile para esse corte (v0.3.1 aprovada por Gabriel, registrada como v1.0.0; ADR-021; pendências preservadas).

### Checkpoint: Arquitetura de referência

**Aprovação própria:** `development/arquitetura/CHECKPOINT-ARQUITETURA-DE-REFERENCIA.md` v1.0.0, encerramento documental aprovado explicitamente por Gabriel em 14/10/2026, mantendo pendências/gates. Não equivale a autorização de implementação.

- [x] O fluxo de uma mudança de fonte até a publicação está compreensível e rastreável no desenho documental aprovado.
- [x] O primeiro corte vertical possui critérios de aceite e dependências claras no desenho documental aprovado.
- [x] A equipe aprovou a arquitetura de referência por decisão explícita de Gabriel, mantendo pendências antes das escolhas técnicas.

### Fase 3: Preparação técnica

- [x] Tarefa 7 — Escolher tecnologias: banco (PostgreSQL 18.6 / pg_trgm), framework Mobile (Flutter), backend (Java 21 / Spring Boot 4.1.1 / Maven), IA (Gemini API), conector (CRAS), fila interna e nuvem do piloto (AWS Student / Docker) aprovados (ADR-022 a ADR-031).
- [x] Tarefa 8 — Preparar repositório, estrutura de projetos, ambiente, Git, testes e fluxo de revisão.
- [x] Tarefa 9 — Elaborar o Manual de Desenvolvimento do InformAju antes do início da implementação pela equipe.

### Checkpoint: Pronto para desenvolver

- [x] Repositório e ambiente definidos.
- [x] Primeiro corte vertical planejado em tarefas implementáveis.
- [x] Manual da equipe aprovado.

## Riscos e respostas

| Risco | Impacto | Resposta planejada |
|---|---|---|
| A autorização ficar vaga | Alto | Definir o mínimo no modelo lógico antes de desenhar qualquer tela administrativa. |
| Aviso de desatualização confundir o cidadão | Médio | Especificar texto e dados exibidos com linguagem simples antes da interface. |
| Misturar revisão de código com aprovação de conteúdo | Alto | Manter fluxos, permissões e evidências separados. |
| Volume de mudanças superar a capacidade de revisão | Alto | Filtrar mudanças técnicas, agrupar por serviço, priorizar por impacto e medir a fila em um piloto com poucas fontes. |
| Escolher tecnologia antes de fechar contratos | Médio | Adiar escolhas de biblioteca e infraestrutura até o modelo e os módulos estarem claros. |

## Decisões registradas após aprovação da especificação

- Contas internas com papel `REVISOR_DE_CONTEUDO` autorizam revisão e publicação.
- O aviso de possível desatualização exibe indisponibilidade da fonte, data disponível e orientação para confirmar no canal oficial.
- Rejeição exige justificativa; publicação preserva trilha automática de auditoria e comentário opcional.
- Um revisor autorizado pode concluir mudanças rotineiras com evidência clara; casos sensíveis ou ambíguos aguardam confirmação por pessoa com conhecimento do tema ou pelo órgão responsável (ADR-005).
- Gabriel, como PO, concede e revoga o papel `REVISOR_DE_CONTEUDO` nas contas internas do MVP (ADR-006).
- Gabriel também pode revisar e publicar temporariamente; as duas capacidades devem ser independentes para permitir revogar apenas a revisão (ADR-006).
- Na fase inicial, Gabriel é o único revisor humano de código e de conteúdo; a IA auxilia a análise do código, sem autoridade para publicar conteúdo (ADR-007).
- A revisão de conteúdo usa login próprio e área interna do InformAju; GitHub continua sendo o ambiente de revisão de código (ADR-008).
- A candidata pode ser corrigida por integrante da equipe com conta interna e papel restrito; Gabriel faz conferência final objetiva e decide a publicação no início do MVP (ADR-009).
- Gabriel é o único administrador inicial de conteúdo: concede e revoga os papéis de editor de candidata e revisor de conteúdo. Administrar, corrigir e publicar são capacidades independentes (ADR-010).
- Qualquer editor autorizado pode corrigir qualquer candidata da fila, sem atribuição individual obrigatória no MVP (ADR-011).
- Cada correção salva precisa de referência à fonte oficial que sustenta a mudança, para que a revisão final seja verificável (ADR-012).
- O comentário textual do editor é opcional, sem dispensar fonte e histórico; a rejeição continua exigindo justificativa (ADR-013).
- A área interna de administração, correção e decisão de conteúdo será Web somente no MVP; o Mobile não terá essas telas (ADR-014).
- Contas internas entram somente por convite de Gabriel; não há cadastro público (ADR-015).
- Login próprio, sessão no servidor, papéis verificados a cada operação, convite/recuperação, histórico e controle de revisão concorrente foram aprovados no ADR-016. A especificação é `PROPOSTA-AUTORIZACAO-AUDITORIA.md` v1.0.0 e o modelo lógico estendido é v1.1.0.
- O aviso por falha da fonte foi aprovado no ADR-017; não há limiar em dias para outro aviso por ausência prolongada de verificação, pois faltam dados para essa decisão.

## Próxima ação

**Atualização de 24/11/2026 (Onda 4 — 100% Concluída na `main` via PR #44 / Issue #41; Onda 5 — Última Onda do MVP Aberta):**
- **Issue #41 (`O4-03` Mobile) concluída e mesclada na `main` (`0e15b42`):**
  - Implementados `EscalaTextoNotifier` + `shared_preferences`, `SeletorFonteWidget` ($\ge 56\text{dp}$), `BadgeDataAtualizacao`, `PainelBuscaNecessidade` com `ModoBusca` e resiliência `320x640 @ 2.6x`.
  - Suíte Mobile ampliada de 97 para **`133/133` testes Flutter verdes** e **`0` issues no `flutter analyze`**, fechando 100% da **Onda 4 (Release 3)**.
- **Onda 5 — Compreender e Explorar (Release 4 / Fechamento do MVP: `MVP-12` e `MVP-13`):**
  - Documentação consolidada: [`PROPOSTA-CONTRATOS-ONDA-5.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md), [`HANDOFF-ONDA-5.md`](../design/HANDOFF-ONDA-5.md), [`GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md`](../features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md), [`2026-11-24-onda-5-plano-mestre.md`](../superpowers/plans/2026-11-24-onda-5-plano-mestre.md) e [`ISSUES-ONDA-5.md`](ISSUES-ONDA-5.md).
  - **Issues abertas no GitHub Projects (Milestone `Onda 5 - Compreensao e IA 2`):**
    - [ ] [Issue #45 (`O5-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/45): Categorias de Serviços e Orientação em Linguagem Simples com Gemini e Fallback. *(🚀 Liberada — 1ª Prioridade / Marco Zero)*
    - [ ] [Issue #46 (`O5-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/46): Exploração por Categorias e Orientação em Linguagem Simples em React 19. *(⏳ Aguardando Issue #45)*
    - [ ] [Issue #47 (`O5-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/47): Exploração por Categorias e Orientação em Linguagem Simples em Flutter. *(⏳ Aguardando Issue #45)*
- **Próximo Passo:** Desenvolvimento do Marco Zero Backend na **[Issue #45](https://github.com/GabrielVacirca/informaju-mvp/issues/45)** pela equipe, seguido em paralelo por **#46 (Web)** e **#47 (Mobile)** e validação final (`O5-04`).

**Registro anterior — 23/11/2026 (Onda 4 — Trilha Web Concluída na `main` via PR #43 / Issue #40):**
- **Issue #40 (`O4-02` Web) concluída e mesclada na `main` (`7699235`):**
  - Implementados `FonteContext` (escala `100%`/`115%`/`130%` com persistência defensiva em `localStorage`), `ControleFonte` (`A-`/`A`/`A+` com alvos $\ge 48\text{px}$ no `Header`), `BadgeDataAtualizacao` (em `ServiceCard` e `DetalheServicoPage`), cliente `buscarPorNecessidade` e painel `BuscaNecessidadePanel` integrado ao `App` com validação acessível (`role="alert"`), `aria-busy`, aviso transparente da IA e banner calmo para `FALLBACK_TEXTUAL`.
  - Suíte Web ampliada de 88 para **`120/120` testes Vitest verdes** (25 arquivos) e build `tsc -b && vite build` 100% limpo.
- **Situação das Frentes da Onda 4 (Milestone `Onda 4 - Acessibilidade e IA 1`):**
  - [x] [**Issue #39 (`O4-01` Backend)**](https://github.com/GabrielVacirca/informaju-mvp/issues/39): Concluída via PR #42 (`152/152` testes Maven).
  - [x] [**Issue #40 (`O4-02` Web)**](https://github.com/GabrielVacirca/informaju-mvp/issues/40): Concluída via PR #43 (`120/120` testes Vitest + build limpo).
  - [ ] [**Issue #41 (`O4-03` Mobile)**](https://github.com/GabrielVacirca/informaju-mvp/issues/41): Controles de tamanho de texto, destaque de data e descoberta assistida em Flutter. *(🚀 LIBERADA PARA DESENVOLVIMENTO — Próxima prioridade da equipe)*
- **Próximo Passo:** Implementação da **[Issue #41 (Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/41)** em Flutter e posterior validação ponta a ponta (`O4-04`) para fechamento da Release 3.

**Registro anterior — 20/11/2026 (Onda 4 — Marco Zero Backend Concluído na `main` via PR #42 / Issue #39):**
- **Issue #39 (`O4-01` Backend) concluída e mesclada na `main` (`25b5d33`):**
  - Implementado `POST /api/v1/servicos/busca-necessidade` com envelope `ApiResponse<NecessidadeBuscaResponse>` e header `Cache-Control: no-store`.
  - Integração com a Google Gemini API (`gemini-3.5-flash-lite`), header `x-goog-api-key`, schema restrito, timeout de 4s, fallback automático para `pg_trgm` (`origem: "FALLBACK_TEXTUAL"`) e salvaguarda estrita anti-alucinação contra o banco.
  - Campos de data formatada e frescor (`dataAtualizacaoFormatada`, `diasDesdeAtualizacao`, `rotuloAtualizacao`) adicionados a `ResumoServicoDto` e `DetalheServicoDto`.
  - Suíte Backend ampliada de 120 para **`152/152` testes Maven verdes**.
- **Frentes de Cliente Desbloqueadas no Milestone `Onda 4 - Acessibilidade e IA 1`:**
  - [ ] [**Issue #40 (`O4-02` Web)**](https://github.com/GabrielVacirca/informaju-mvp/issues/40): Controles de tamanho de texto (A-/A+), destaque de data e painel de busca por necessidade em React 19. *(🚀 LIBERADA PARA DESENVOLVIMENTO — 1ª Prioridade da equipe)*
  - [ ] [**Issue #41 (`O4-03` Mobile)**](https://github.com/GabrielVacirca/informaju-mvp/issues/41): Controles de tamanho de texto, destaque de data e descoberta assistida em Flutter. *(🚀 LIBERADA PARA DESENVOLVIMENTO — Trilha Mobile Paralela)*
- **Próximo Passo:** Implementação da **[Issue #40 (Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/40)** em React 19 / TypeScript / Tailwind CSS / Vitest.

**Registro anterior — 17/11/2026 (Onda 4 — Início Oficial da Release 3: Issues #39 a #41 abertas):**
- **Onda 4 (Release 3: `MVP-09`, `MVP-10` e `MVP-11`) estruturada documentalmente:**
  - Guia prático da feature: [`GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md`](../features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md) (v1.0.0)
  - Contrato retrocompatível: [`PROPOSTA-CONTRATOS-ONDA-4.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md) (v0.1.0)
  - Handoff visual & acessibilidade 50+: [`HANDOFF-ONDA-4.md`](../design/HANDOFF-ONDA-4.md) (v0.1.0)
  - Plano mestre de implementação TDD: [`2026-11-17-onda-4-plano-mestre.md`](../superpowers/plans/2026-11-17-onda-4-plano-mestre.md)
  - Templates mastigados de issues: [`ISSUES-ONDA-4.md`](ISSUES-ONDA-4.md)
- **Issues abertas no GitHub Projects (Milestone #5 `Onda 4 - Acessibilidade e IA 1`):**
  - [ ] [Issue #39 (`O4-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/39): Endpoint de Busca por Necessidade com Gemini, Fallback Resiliente `pg_trgm` e Data de Atualização. *(Liberada para desenvolvimento — 1ª Prioridade / Marco Zero)*
  - [ ] [Issue #40 (`O4-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/40): Controles de Tamanho de Texto (A-/A+), Destaque de Data e Busca por Necessidade. *(Aguardando `O4-01`)*
  - [ ] [Issue #41 (`O4-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/41): Controles de Tamanho de Texto, Destaque de Data e Descoberta Assistida em Flutter. *(Aguardando `O4-01`)*
- **Próximo Passo:** Desenvolvimento do Marco Zero no Backend ([Issue #39](https://github.com/GabrielVacirca/informaju-mvp/issues/39)).

**Registro anterior — 17/11/2026 (Onda 3 — 100% Concluída na `main`: PRs #36, #37 e #38 mesclados):**
- **Todas as 3 entregas da Onda 3 (Release 2: `F09` e `F10`) estão concluídas e integradas:**
  - [x] [Issue #33 (`O3-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/33): Concluída e mesclada via PR #36 (`120/120` testes Maven verdes com CORS para rede local).
  - [x] [Issue #34 (`O3-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/34): Concluída e mesclada via PR #37 (`88/88` testes Vitest verdes e build limpo).
  - [x] [Issue #35 (`O3-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/35): Concluída e mesclada via PR #38 (`97/97` testes Flutter verdes e 0 issues no analyze).
  - [x] [Validação `O3-04` e Ambiente de Usabilidade]: Configurado `docker compose --profile usabilidade up -d --build` com 11 serviços reais da capital sergipana (`04-seed-usabilidade-humana.sql`), permitindo validação ponta a ponta por pessoas 50+ em `http://localhost:3000` ou smartphone na rede local.

**Registro anterior — 16/11/2026 (Onda 3 — Trilha Web Concluída na `main` via PR #37 / Issue #34):**
- **Issue #34 (`O3-02` Web) concluída e mesclada na `main`:** PR #37 (commit `591efe3`), elevando a suíte Frontend Web para `88/88` testes Vitest verdes em 21 arquivos e build de produção 100% limpo.
- **Situação das frentes da Onda 3 (Milestone `Onda 3 - Atendimento`):**
  - [x] [Issue #33 (`O3-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/33): Concluída e mesclada via PR #36 (`119/119` testes Maven).
  - [x] [Issue #34 (`O3-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/34): Concluída e mesclada via PR #37 (`88/88` testes Vitest).
  - [ ] [Issue #35 (`O3-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/35): Widgets de canais, discador nativo via `url_launcher` (`tel:`), alvos $\ge 56\text{dp}$ e acessibilidade 50+ (`320dp @ 200%`). *(Liberada para desenvolvimento)*
- **Próximo Passo:** Desenvolvimento da raia Mobile em Flutter ([Issue #35](https://github.com/GabrielVacirca/informaju-mvp/issues/35)) e subsequente validação ponta a ponta (`O3-04`) para fechamento da Onda 3.

**Registro anterior — 15/11/2026 (Onda 3 — Backend Concluído na `main` via PR #36 / Issue #33):**
- **Issue #33 (`O3-01` Backend) concluída e mesclada na `main`:** PR #36 (commit `a181c18`), elevando a suíte Backend para `119/119` testes Maven verdes.
- **Frentes de cliente desbloqueadas no Milestone `Onda 3 - Atendimento`:**
  - [Issue #34 (`O3-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/34): Cards de canais, horários, links `tel:` e cartão de ausência (`RN-05`).
  - [Issue #35 (`O3-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/35): Widgets de canais, discador nativo via `url_launcher` (`tel:`), alvos $\ge 56\text{dp}$ e acessibilidade 50+ (`320dp @ 200%`).
- **Próximo Passo:** Desenvolvimento das raias de cliente (Web e Mobile) em paralelo pela equipe.

**Registro anterior — 13/11/2026 (Onda 3 — Planejamento consolidado e aprovado):**
- **Release 1 100% entregue** na `main` (PRs #14 a #32).
- **Onda 3 (Release 2: `F09` e `F10`) estruturada documentalmente:**
  - Contrato: [`PROPOSTA-CONTRATOS-ONDA-3.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md) (v0.1.0)
  - Handoff visual & acessibilidade 50+: [`HANDOFF-ONDA-3.md`](../design/HANDOFF-ONDA-3.md) (v0.1.0)
  - Playbook da feature: [`GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`](../features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md)
  - Plano mestre de implementação: [`2026-11-13-onda-3-plano-mestre.md`](../superpowers/plans/2026-11-13-onda-3-plano-mestre.md)
  - Issues abertas no GitHub (Milestone `Onda 3 - Atendimento`): [Issue #33 (`O3-01`)](https://github.com/GabrielVacirca/informaju-mvp/issues/33), [Issue #34 (`O3-02`)](https://github.com/GabrielVacirca/informaju-mvp/issues/34) e [Issue #35 (`O3-03`)](https://github.com/GabrielVacirca/informaju-mvp/issues/35) em [`ISSUES-ONDA-3.md`](ISSUES-ONDA-3.md).

**Registro anterior — 13/11/2026 (Fechamento da Onda 2):**
- Concluídas e mescladas na `main` todas as 6 issues da Onda 2 (PRs #26 a #32), com todas as suítes verdes (87/87 Maven, 77/77 Vitest, 79/79 Flutter e 9/9 Node).

**Registro anterior — 11/11/2026 (Onda 2 — CI, Backend e Web concluídos na `main`):**
- PRs #26 (`#21` CI), #27 (`#20` Backend), #28 (`#22` Web) e #29 (`#24` Web) integrados ao tronco principal; trilha Mobile planejada nas issues #23 e #25.

**Registro histórico — 22/10/2026:**
- **Tarefa 8 Concluída:** Repositório GitHub (`GabrielVacirca/informaju-mvp`) estruturado com labels, milestones e issues #1 a #12; monólito modular Spring Boot (Java 21 / Maven); projeto Web (React 19 / TypeScript / Vite / Tailwind); projeto Mobile (Flutter 3.29+ / Dart 3.7+); `docker-compose.yml` (PostgreSQL 18.6 com extensão `pg_trgm` + Adminer); pipeline CI no GitHub Actions; e catálogo de Agent Skills em `.agent/skills/`.
- **Tarefa 9 Concluída:** Manual de Desenvolvimento do InformAju criado em `docs/development/MANUAL-DE-DESENVOLVIMENTO.md` v1.0.0, com didática simplificada para iniciantes, prevenção de branch drift, resolução de merge conflicts passo a passo no VS Code, receitas de bolo e uso de IA com Superpowers.
- **Checkpoint "Pronto para Desenvolver":** Aguardando validação formal de Gabriel para liberar a implementação das issues da Onda 1 (Primeiro Corte Vertical) pela equipe.

