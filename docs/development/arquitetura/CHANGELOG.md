# Changelog de Arquitetura

## [1.0.54] - 2026-11-24

### Abertura Oficial da Onda 5 (Release 4 / Fechamento do MVP): Linguagem Simples (`MVP-12`) e Categorias (`MVP-13`)

- **Especificação e Contratos da Última Onda do MVP:**
  - Criado `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md` (v1.0.0) definindo:
    - Evolução do catálogo com `categoria_slug`, `categoria_nome` e `categoria_descricao` (`scripts/db/05-add-categorias-servicos.sql`), endpoint `GET /api/v1/categorias` e filtro opcional retrocompatível `?categoria=` em `GET /api/v1/servicos`.
    - Novo endpoint `POST /api/v1/servicos/{servicoId}/linguagem-simples` com integração resiliente ao Gemini (`GEMINI_AI`), salvaguardas anti-alucinação, preenchimento exclusivo de `fontesOficiais` a partir do banco e fallback determinístico `FALLBACK_ESTRUTURADO`.
    - Critérios verificáveis `CT-O5-01` a `CT-O5-12`.
  - Criados `docs/design/HANDOFF-ONDA-5.md`, `docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md`, `docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md` e `docs/tasks/ISSUES-ONDA-5.md`.
  - Abertas no GitHub (Milestone `Onda 5 - Compreensao e IA 2` / Projeto 2 `InformAju - MVP`) as Issues:
    - [Issue #45](https://github.com/GabrielVacirca/informaju-mvp/issues/45): `[Onda 5 - Backend] Categorias de Servicos e Orientacao em Linguagem Simples com Gemini e Fallback` (`O5-01` — Marco Zero / Liberada).
    - [Issue #46](https://github.com/GabrielVacirca/informaju-mvp/issues/46): `[Onda 5 - Web] Exploracao por Categorias e Orientacao em Linguagem Simples em React 19` (`O5-02` — Aguardando #45).
    - [Issue #47](https://github.com/GabrielVacirca/informaju-mvp/issues/47): `[Onda 5 - Mobile] Exploracao por Categorias e Orientacao em Linguagem Simples em Flutter` (`O5-03` — Aguardando #45).
  - Atualizados `AGENTS.md`, `AI-START-HERE.md`, `README.md`, `CONTEXT-MAP.md`, `docs/tasks/todo.md`, `docs/tasks/plan.md` e `docs/development/MANUAL-DE-DESENVOLVIMENTO.md`.

## [1.0.53] - 2026-11-24

### Conclusão Integral da Onda 4 (Release 3) na `main`: Trilha Mobile (Issue #41 / PR #44)

- **Issue #41 Concluída ([Onda 4 - Mobile] Controles de Tamanho de Texto, Destaque de Data e Descoberta Assistida em Flutter — PR #44 / `0e15b42`):**
  - Implementados `EscalaTextoNotifier` + `EscalaTextoScope` com persistência em `shared_preferences` (`1.0x`/`1.15x`/`1.30x`), `SeletorFonteWidget` ($\ge 56\text{dp}$), `BadgeDataAtualizacao` e `PainelBuscaNecessidade` com `ModoBusca` preservando contexto ao navegar para detalhes e resiliência em `320x640 @ 2.6x`.
  - Suíte Mobile elevada de 97 para **`133/133` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
- **Fechamento da Release 3 (Onda 4):** Backend (`152/152` Maven), Web (`120/120` Vitest + build limpo), Mobile (`133/133` Flutter + analyze limpo) e CI (`9/9` Node) 100% integrados na `main`.

## [1.0.52] - 2026-11-23

### Trilha Web da Onda 4 (Release 3) na `main`: Controles A-/A+, Destaque de Data e Busca por Necessidade (Issue #40 / PR #43)

- **Issue #40 Concluída ([Onda 4 - Web] Controles de Tamanho de Texto (A-/A+), Destaque de Data e Busca por Necessidade — PR #43 / `7699235`):**
  - **Contratos TypeScript e Cliente HTTP (`frontend-web/src/types/service.ts`, `servicoService.ts`):**
    - Adicionados tipos estritos `OrigemBuscaNecessidade` (`'GEMINI_AI' | 'FALLBACK_TEXTUAL'`), `ServicoRecomendado`, `NecessidadeBuscaRequest` e `NecessidadeBuscaResponse`, além da extensão retrocompatível de `ResumoServico` e `DetalheServico` com `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao`.
    - Implementada a função `buscarPorNecessidade` consumindo `POST /api/v1/servicos/busca-necessidade` com tratamento defensivo de erro.
  - **Controle de Tamanho de Texto (`MVP-10` — `FonteContext.tsx` e `ControleFonte.tsx`):**
    - Criado `FonteProvider` / `useFonte` com três níveis (`padrao`: 100%, `media`: 115%, `grande`: 130%) aplicados na raiz e persistidos defensivamente em `localStorage`.
    - Criado `ControleFonte` integrado ao `Header.tsx` com botões `A-`, `A` e `A+`, alvos de toque $\ge 48\text{px}$, estado `aria-pressed`, desabilitação nos limites (`disabled` / `aria-disabled`) e anúncio dinâmico via `role="status"`.
  - **Destaque de Data e Frescor (`MVP-09` — `BadgeDataAtualizacao.tsx`):**
    - Exibição calma e legível de `dataAtualizacaoFormatada` e `rotuloAtualizacao` nos cards de resultado (`ServiceCard.tsx`) e no topo da tela de detalhes (`DetalheServicoPage.tsx`).
  - **Descoberta Assistida por Necessidade (`MVP-11` — `BuscaNecessidadePanel.tsx` e `App.tsx`):**
    - Alternância acessível na tela inicial entre *"Buscar por palavra-chave"* e *"Explicar minha necessidade"*, com preservação de modo, resultados e foco ao navegar para detalhes e retornar.
    - Campo de relato com contador (`0 / 500`), validação acessível sem chamada desnecessária à API (`role="alert"` + foco no campo), estado de carregamento (`aria-busy="true"`), orientação geral, cards recomendados com *"Por que foi sugerido:"*, aviso de transparência da IA (`avisoTransparencia`) e banner acolhedor quando `origem === 'FALLBACK_TEXTUAL'`.
  - **Verificação:** Suíte Frontend Web ampliada de 88 para **`120/120` testes Vitest verdes** (25 arquivos) e build de produção `tsc -b && vite build` 100% limpo.
- **Trilha Restante da Onda 4 (Release 3):**
  - Com Backend (#39 / PR #42) e Frontend Web (#40 / PR #43) integrados na `main`, resta a **Issue #41 (`O4-03` Mobile em Flutter)** e a validação final (`O4-04`) para fechamento da Release 3.

## [1.0.51] - 2026-11-20

### Marco Zero da Onda 4 (Release 3) na `main`: Backend Busca por Necessidade com Gemini e Fallback Resiliente (Issue #39 / PR #42)

- **Issue #39 Concluída ([Onda 4 - Backend] Endpoint de Busca por Necessidade com Gemini, Fallback Resiliente e Data de Atualização — PR #42 / `25b5d33`):**
  - **Endpoint `POST /api/v1/servicos/busca-necessidade`:** Criado em `ServicoController` com envelope `ApiResponse<NecessidadeBuscaResponse>`, header `Cache-Control: no-store` e validações de entrada (`3..500` caracteres, alias `textoNecessidade`).
  - **`GeminiApiClient` Resiliente:**
    - Credencial isolada exclusivamente no header `x-goog-api-key` (nunca em query string ou logs).
    - Modelo padrão configurado como **`gemini-3.5-flash-lite`** (configurável via `GEMINI_API_MODEL`), validado em teste real com resposta rápida (< 1s).
    - Configurado `responseSchema` oficial (`v1beta.Schema`), `maxOutputTokens: 4096`, `thinkingConfig` compatível (`thinkingLevel: LOW` para Gemini 3+/4+ e `thinkingBudget: 0` para `gemini-2.5-flash*`).
    - Parsing resiliente ignorando partes `thought: true`, concatenando múltiplas partes e tratando respostas truncadas com logs `WARN` estruturados.
  - **`DescobertaNecessidadeService`:**
    - Salvaguarda estrita anti-alucinação (`RN-06`): validação de cada `servicoId` retornado pela IA contra o catálogo local do banco, descartando IDs inexistentes.
    - Fallback silencioso para `pg_trgm` (`origem: "FALLBACK_TEXTUAL"`) em caso de timeout (> 4s), HTTP 429 ou ausência de chave.
    - Sanitização defensiva removendo tags `<script>` e `<style>` com seus conteúdos internos.
  - **Data de Atualização e Frescor (`MVP-09`):**
    - `DataAtualizacaoHelper` com formatação brasileira e rótulos acolhedores (`Atualizado recentemente`, `Informação verificada`, `Recomendamos confirmar com o órgão`).
    - `ResumoServicoDto` e `DetalheServicoDto` estendidos retrocompativelmente com `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao`.
  - **Ambiente Docker de Usabilidade:**
    - `backend/Dockerfile` e `frontend-web/Dockerfile` ajustados para compatibilidade com Alpine/Windows (`\r$`).
  - **Suíte Backend:** Elevada para **`152/152` testes Maven verdes** (32 novos testes criados).
- **Desbloqueio do Lote 2 da Onda 4 (Frentes de Cliente):**
  - **Issue #40 (`O4-02` Web):** Liberada para desenvolvimento (1ª Prioridade) — Controles `A-`/`A+`, destaque de data e busca por necessidade em React 19.
  - **Issue #41 (`O4-03` Mobile):** Liberada para desenvolvimento (Trilha paralela) — Controles de escala de fonte, destaque de data e descoberta assistida em Flutter.

## [1.0.50] - 2026-11-17

### Abertura Oficial da Onda 4 (Release 3): Acessibilidade e Descoberta por Necessidade (`MVP-09`, `MVP-10` e `MVP-11`)

- **Estruturação Arquitetural e Contratos da Onda 4:**
  - Criado `docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md` (v1.0.0) como manual prático de implementação da Feature 06 em Backend, Web e Mobile.
  - Criado `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md` (v0.1.0) especificando o endpoint `POST /api/v1/servicos/busca-necessidade`.
  - Definidas salvaguardas anti-alucinação rígidas (ADR-029): injeção de serviços oficiais cadastrados no prompt de sistema da IA, obrigatoriedade do modelo Gemini 2.5 Flash selecionar apenas IDs da lista oficial, validação programática de existência dos IDs no banco de dados e fallback silencioso e imediato para similaridade trigramática (`pg_trgm`) em caso de timeout, quota esgotada (HTTP 429), erro de conectividade ou retorno com IDs desconhecidos.
  - Especificado o status de resposta `origem`: `"IA_GEMINI"` vs `"FALLBACK_TEXTUAL"`, garantindo transparência ao usuário sem interrupção do serviço.
  - Estendidos os DTOs `ServicoResumoDto` e `ServicoDetalheDto` para expor `dataAtualizacao` (`LocalDate`) com badges calmas de frescor (`Confirmado em ...` / `Atualizado recentemente`).
  - Especificada a escala tipográfica acessível (`MVP-10`): controles de tamanho de texto (`A-`, `A padrão`, `A+`) com persistência em armazenamento local (`localStorage` / `SharedPreferences`) e sem perda de funcionalidade ou quebra de layout em viewports de 320px com 200% de zoom.
- **Handoff Visual & Design System (Acesso 50+):**
  - Criado `docs/design/HANDOFF-ONDA-4.md` (v0.1.0) com especificações de tokens tipográficos em Tailwind e Flutter, alvos de toque $\ge 48\text{px}$ na Web e $\ge 56\text{dp}$ no Mobile para o seletor de fonte, contraste mínimo WCAG AA (4.5:1 / 7:1) e design acolhedor do painel de descoberta por necessidade.
- **Planejamento de Engenharia & Abertura de Issues:**
  - Criado o plano mestre TDD em `docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md` com critérios de aceite `CT-O4-01` a `CT-O4-12`.
  - Criado o catálogo de issues em `docs/tasks/ISSUES-ONDA-4.md`.
  - Criada a label `ai` no GitHub e abertas as Issues no GitHub vinculadas ao Milestone #5 (`Onda 4 - Acessibilidade e IA 1`) e Projeto 2:
    - [Issue #39](https://github.com/GabrielVacirca/informaju-mvp/issues/39): `[Onda 4 - Backend] Endpoint de Busca por Necessidade com Gemini, Fallback Resiliente e Data de Atualizacao` (`O4-01` — Marco Zero / Liberada).
    - [Issue #40](https://github.com/GabrielVacirca/informaju-mvp/issues/40): `[Onda 4 - Web] Controles de Tamanho de Texto (A-/A+), Destaque de Data e Busca por Necessidade` (`O4-02` — Aguardando Backend).
    - [Issue #41](https://github.com/GabrielVacirca/informaju-mvp/issues/41): `[Onda 4 - Mobile] Controles de Tamanho de Texto, Destaque de Data e Descoberta Assistida em Flutter` (`O4-03` — Aguardando Backend).
- **Alinhamento do Repositório:**
  - Atualizados `AI-START-HERE.md`, `README.md`, `AGENTS.md`, `docs/tasks/todo.md`, `docs/tasks/plan.md` e `docs/development/MANUAL-DE-DESENVOLVIMENTO.md`.

## [1.0.49] - 2026-11-17

### Conclusão Integral da Onda 3 (Release 2) na `main`: Trilha Mobile (PR #38 / Issue #35) e Ambiente Docker Compose para Testes de Usabilidade Humana

- **Issue #35 Concluída ([Onda 3 - Mobile] Implementar widgets de canais, discador nativo via url_launcher e A11y 50+ — PR #38 / `fd1944f`):**
  - Implementado o enum `CanalTipo` (`presencial`, `digital`, `telefonico`) em `mobile/lib/data/models/bloco_publicado.dart` com parsing resiliente e case-insensitive, além da extensão de `ItemPublicado` com `canalTipo`, `horario`, `exigeAgendamento` e `contato`.
  - Criado o getter seguro `blocoAtendimentoGarantido` em `DetalheServico`, assegurando que a seção *"Onde buscar atendimento"* seja sempre renderizada mesmo quando ausente do payload (gerando bloco sintético `semDadosConfirmados` / `RN-05`).
  - Implementado `TelefoneValidador` em Dart com sanitização contra injeções, validação de DDD brasileiro e formatação `(XX) XXXX-XXXX` / `(XX) 9XXXX-XXXX`.
  - Atualizado `AbridorLinkExterno` para acionar o discador nativo do sistema operacional (`LaunchMode.externalApplication`) para URIs `tel:+55...` com feedback acessível em SnackBar.
  - Criado o widget acessível `CardCanalAtendimento`: alvos de toque $\ge 56\text{dp}$, badges calmas de atendimento e agendamento, sem `MergeSemantics` em volta de ações interativas, e suporte estrito a `meetsGuideline` em viewport de `320dp` com escala de fonte em `200%`.
  - Suíte de testes Mobile ampliada com 18 novos testes de widgets e serviços, alcançando **`97/97` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
- **Entrega Completa da Release 2 (Onda 3 — Acessar o Atendimento):**
  - Todas as 3 issues (#33, #34, #35) concluídas e integradas na `main`.
  - As 4 suítes de testes automatizados do projeto operam em 100% verde: Backend Maven (`120/120`), Frontend Web Vitest (`88/88`), Frontend Mobile Flutter (`97/97`) e CI Node (`9/9`), atendendo plenamente os critérios de conformidade `CT-O3-01` a `CT-O3-12` sem dependência de IA.
- **Configuração do Docker Compose para Testes de Usabilidade Humana:**
  - Criados `backend/Dockerfile` (Eclipse Temurin 21) e `frontend-web/Dockerfile` (Node 22 / Nginx com proxy reverso `/api/` e SPA fallback da History API).
  - Adicionado o profile `usabilidade` (e aliases `app`, `full`) no `docker-compose.yml`, permitindo subir todo o stack da aplicação em um comando: `docker compose --profile usabilidade up -d --build`.
  - Adicionado `scripts/db/04-seed-usabilidade-humana.sql` com 11 serviços reais da Prefeitura de Aracaju (Estacionamento Idoso SMTT, Passe Livre SEMFAS, Vacinação Idoso SMS, Farmácia Básica SMS, Isenção IPTU SEMFAZ, Centro de Convivência, Atendimento Domiciliar, CadÚnico, Iluminação Pública EMURB, Orientação Jurídica CREAS e Demonstração RN-05), viabilizando testes de busca ampla, paginação (> 10 itens) e canais de atendimento em qualquer navegador (`http://localhost:3000`) ou dispositivo móvel na rede local.
  - Expandido o CORS do Backend (`WebCorsConfig`) para faixas privadas de rede local (`10.*`, `192.168.*`, `172.16-31.*`), viabilizando testes em smartphones e tablets conectados ao Wi-Fi local sem bloqueios.

## [1.0.48] - 2026-11-16

### Trilha Web da Onda 3 na `main`: Cards de Canais, Horários, Links tel: e Ausência Conhecida (Issue #34 / PR #37)

- **Issue #34 Concluída ([Onda 3 - Web] Implementar cards de canais, horários, links tel: e ausência conhecida — PR #37 / `591efe3`):**
  - Implementada a tipagem estrita da Onda 3 em `frontend-web/src/types/service.ts`: tipo `CanalTipo` (`'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO'`) e extensão opcional retrocompatível de `ItemPublicado` com `canalTipo`, `horario`, `exigeAgendamento` e `contato`.
  - Criado o utilitário puro `frontend-web/src/utils/telefone.ts` (`apenasDigitos`, `ehTelefoneValido`, `formatarTelefone`, `gerarUriTel`) para sanitização, validação estrita de telefones brasileiros de 10 ou 11 dígitos com DDD válido (11 a 99), formatação canônica e geração de URIs seguras `tel:+55...`, descartando números malformados ou tentativas de injeção (`javascript:`, `data:`).
  - Criado o componente acessível `frontend-web/src/components/detalhes/CardCanalAtendimento.tsx`:
    - Renderiza canais por modalidade com ícones semânticos (`MapPin`, `Phone`, `Globe`), badges calmas de canal e agendamento (`Ordem de chegada` vs `Exige agendamento prévio`).
    - Links telefônicos `href="tel:..."` com alvo de toque $\ge 48\text{px}$ e acessibilidade para leitores de tela; em números inválidos degrada graciosamente para texto seguro sem link.
    - Links digitais externos seguros com `target="_blank" rel="noopener noreferrer"`, aviso acessível `sr-only` ("abre outro site em nova aba") e ícone decorativo `aria-hidden="true"`.
    - Resiliência em largura de 320px com escala de até 200% sem estouro horizontal.
  - Atualizado `frontend-web/src/components/detalhes/BlocosConteudo.tsx` tornando o cabeçalho `<h2>Onde buscar atendimento?</h2>` permanente no DOM, renderizando os cards de canais ou o cartão neutro acolhedor de ausência conhecida (`RN-05`) quando o bloco estiver vazio ou sem dados confirmados.
  - Suíte de testes do Frontend Web ampliada com 11 novos testes automatizados (`CardCanalAtendimento.test.tsx`, `telefone.test.ts`, `BlocosConteudo.test.tsx`), totalizando **`88/88` testes Vitest aprovados** em 21 arquivos e build `tsc -b && vite build` 100% limpo.
- **Trilha Restante do Lote 2:**
  - Com a conclusão das trilhas de Backend (#33) e Web (#34), resta para o encerramento das implementações da Onda 3 a **Issue #35 (`O3-03` Mobile em Flutter)**.

## [1.0.47] - 2026-11-15

### Marco Zero da Onda 3 na `main`: Backend Contrato Atendimento (F09/F10), TelefoneValidador e Seed CRAS (Issue #33 / PR #36)

- **Issue #33 Concluída ([Onda 3 - Backend] Evoluir contrato de atendimento (F09/F10), TelefoneValidador e seed — PR #36 / `a181c18`):**
  - Implementado o enum `CanalTipo` (`PRESENCIAL`, `DIGITAL`, `TELEFONICO`) em `com.informaju.catalogo.dto` com parsing estrito e case-insensitive, além de fallback seguro para `null` diante de valores desconhecidos.
  - Criado o componente de domínio `TelefoneValidador` (`com.informaju.catalogo.service`) para validação estrita de números telefônicos brasileiros (DDD 11 a 99, 10 ou 11 dígitos, descartando sequências idênticas inválidas), formatação legível `(XX) XXXX-XXXX` / `(XX) 9XXXX-XXXX` e geração de URI segura `tel:+55...` sanitizada contra caracteres maliciosos ou injeção.
  - Estendido `ItemPublicadoDto` com novos campos opcionais de atendimento (`canalTipo`, `horario`, `exigeAgendamento`, `contato`), preservando de forma 100% retrocompatível os construtores de 5 e 8 argumentos da Onda 2.
  - Evoluído `ConteudoDetalheParser` para extrair os novos campos do bloco `ATENDIMENTO` de forma defensiva e resiliente (por campo), sem quebrar itens legados ou blocos pré-existentes.
  - Atualizado `scripts/db/03-seed-cras-detalhes.sql` com os canais reais e oficiais de atendimento do CRAS Aracaju (`PRESENCIAL` no endereço físico com horários e sem agendamento, `TELEFONICO` com telefone fixo validado).
  - Suíte de testes do Backend expandida com 32 novos testes unitários e de integração MockMvc (`CanalTipoTest`, `TelefoneValidadorTest`, `ConteudoDetalheParserTest`, `ServicoControllerTest`), saltando de 87 para **`119/119` testes Maven verdes**.
- **Desbloqueio do Frontend (Onda 3):**
  - Desbloqueadas e liberadas para desenvolvimento paralelo as frentes de frontend da Onda 3: **Issue #34 (`O3-02` Web)** e **Issue #35 (`O3-03` Mobile)**.

## [1.0.46] - 2026-11-13

### Conclusão Integral da Onda 2 (Release 1): Trilha Mobile em Flutter (Issues #23 e #25 / PRs #31 e #32)

- **Issue #23 Concluída ([Onda 2 - Mobile] Documentos, Requisitos e Etapas — PR #31 / `9964b93`):**
  - Implementados os enums `NaturezaItemPublicado` (`obrigatorio`, `recomendacao`, `observacao`) e `SituacaoBlocoPublicado` (`comItens`, `semDadosConfirmados`) com parsing defensivo e coleções imutáveis (`List.unmodifiable`).
  - Atualizados os widgets `BlocoConteudo`, `SecaoFontesOficiais`, `SecaoExplicacao` e a tela `DetalhesServicoScreen` com badges de natureza, fonte oficial desduplicada por item, link seguro `Consultar fonte: ...`, caixa calma de confirmação oficial e cartão neutro de ausência conhecida (`RN-05`).
  - Aplicados tokens de acessibilidade e alto contraste em `theme.dart` (`alertForeground: #9A2F19`, `alertOutline: #C4492E`), `Semantics(header: true)` em cabeçalhos, substituição de `IntrinsicHeight` por `ClipRRect` + `Stack`/`Positioned`, e conformidade com `meetsGuideline` em layout `320dp` com escala a `200%`.
  - Suíte Mobile elevada para **`55/55` testes Flutter verdes**.
- **Issue #25 Concluída ([Onda 2 - Mobile] Compartilhar Orientação e Links Externos Reais — PR #32 / `14c183c`):**
  - Adicionadas dependências aprovadas `share_plus: ^10.1.4` e `url_launcher: ^6.3.1` em `mobile/pubspec.yaml`.
  - Criadas abstrações de serviço testáveis e injetáveis em `mobile/lib/core/services/`:
    - `UrlValidador`: sanitização estrita de esquema `http`/`https` com host válido e sem credenciais `userInfo`.
    - `AbridorLinkExterno`: abertura no navegador do aparelho via `LaunchMode.externalApplication` com retorno booleano e `SnackBar` acessível de 6s em caso de falha ou URL inválida.
    - `CompartilhamentoFormatter`: formatação canônica do texto compartilhado (`RN-10`, ADR-017) lendo `--dart-define=INFORMAJU_WEB_ORIGIN` e omitindo link se não houver origem pública válida (sem vazar dados pessoais ou termos de busca).
    - `CompartilhadorOrientacao`: integração com `Share.share` fornecendo `sharePositionOrigin` (suporte a iPad) e fallback seguro para `Clipboard.setData` em indisponibilidade ou erro (sem copiar quando o usuário dispensar a share sheet).
  - Atualizada `DetalhesServicoScreen` com botão in-flow em largura total *"Compartilhar orientação"* (`minHeight: 56dp`, proteção contra duplo toque `_compartilhando`, `FocusNode` descartado), abertura real de URLs oficiais via `AbridorLinkExterno` e tratamento amigável de HTTP 400.
  - Suíte Mobile expandida para **`79/79` testes Flutter verdes** e **`0` issues no `flutter analyze`**.
- **Fechamento da Release 1 do Catálogo:**
  - Todas as 6 issues da Onda 2 concluídas e mescladas na `main`.
  - Suítes de testes 100% verdes em todos os ecossistemas: Backend Maven (`87/87`), Frontend Web Vitest (`77/77`), Frontend Mobile Flutter (`79/79`) e CI Node (`9/9`), consolidando as funcionalidades `F02`, `F04`, `F07`, `F05`, `F06` e `F13` sem dependência de IA (`CT-O2-15`).

## [1.0.45] - 2026-11-11

### Fechamento da Trilha Web da Onda 2 (Rota Estável e Compartilhar Orientação — Issue #24 / PR #29) e Docker Compose Idempotente

- **Issue #24 Concluída ([Onda 2 - Web] Rota Estável `/servicos/{servicoId}` e Compartilhar Orientação — PR #29 / `f9800cb`):**
  - Implementado utilitário puro `frontend-web/src/utils/compartilharOrientacao.ts` (`construirUrlPublicaServico`, `formatarTextoCompartilhamento`, `compartilharOrientacao`) em estrita conformidade com `RN-10` e `HANDOFF-ONDA-2.md` (Web Share API sem `await` prévio, tratamento silencioso de `AbortError`, fallback para Clipboard sem vazar dados pessoais ou termos de busca).
  - Criado componente acessível `BotaoCompartilharOrientacao.tsx` com altura mínima `48px`, prevenção contra clique duplo e região `<div role="status" aria-live="polite">` mantida permanentemente no DOM.
  - Evoluídos `App.tsx`, `Header.tsx`, `DetalheServicoPage.tsx` e `servicoService.ts` com roteador SPA sobre `History API` (`/servicos/{servicoId}`, normalização de barra final, ignorando query params externos, `popstate`, `document.title` dinâmico, foco diferenciado entre acesso direto `#ir-search-web` e retorno ao card de origem, além de mapeamento de HTTP 400 e 404 para `ServicoNaoDisponivelError`).
  - Documentada nota técnica de implantação para SPA fallback (`try_files` / Custom Error Response 200 `/index.html`) em `docs/superpowers/plans/2026-11-11-issue-24-web-rota-estavel-compartilhar.md`.
  - Suíte Web verificada com **`77/77` testes Vitest aprovados** em `19` arquivos e `tsc -b && vite build` limpo.
- **Adaptação de Banco no `docker-compose.yml` (`db-sync`):**
  - Adicionado o serviço one-shot idempotente `db-sync` (`postgres:18-alpine`, dependente de `postgres` `service_healthy`, com `PGCLIENTENCODING: UTF8`) aplicando automaticamente todos os scripts em `scripts/db/*.sql` via `psql -v ON_ERROR_STOP=1`. Isso garante que `docker compose up -d` atualize tanto bancos novos quanto volumes `informaju_postgres_data` preexistentes com o schema e o seed `03-seed-cras-detalhes.sql` da Onda 2.

## [1.0.44] - 2026-11-10

### Avanço da Onda 2 na `main`: CI Bot, Contrato Backend F05/F06 + MDC e Web Documentos/Etapas (PRs #26, #27 e #28)

- **Issue #21 Concluída ([Onda 2 - CI] Priorizar código no recorte de diff do bot de Code Review — PR #26 / `c3a8c2b`):**
  - `.github/scripts/ai-code-review.js` reorganizado em três camadas (Domínio Puro, Infraestrutura/Gateways e Orquestração & Entrypoint CLI) com guarda `ehExecucaoDiretaCli` e sanitização de segredos (`sanitizarSegredo`).
  - `priorizarDiffParaReview` ordena blocos de `backend/`, `frontend-web/`, `mobile/`, `scripts/` e `.github/` antes de `docs/` e demais caminhos no recorte de `50000` caracteres enviado ao Gemini (`CT-O2-14`), validado por `9/9` testes em `.github/scripts/ai-code-review.test.mjs`.
- **Issue #20 Concluída ([Onda 2 - Backend] Evolução de Contrato F05/F06 e `RequestTraceFilter` — PR #27 / `9938559`):**
  - Adicionados `NaturezaItemPublicado` (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`) e `SituacaoBlocoPublicado` (`COM_ITENS`, `SEM_DADOS_CONFIRMADOS`), além da extensão retrocompatível de `ItemPublicadoDto` (preservando construtor de 5 argumentos) e `BlocoPublicadoDto` (preservando construtor de 2 argumentos).
  - Implementado `UrlOficialValidador` (aceita apenas `http`/`https` com host válido e sem `userInfo`) e evoluído `ConteudoDetalheParser` com fallback por campo (sem zerar `referencias`/`blocos` em enums desconhecidos) e normalização de invariantes de situação/ordem.
  - Adicionado `RequestTraceFilter extends OncePerRequestFilter` (`com.informaju.common.filter`) para resolução e propagação de `X-Request-Id` no atributo da requisição, cabeçalho de resposta e SLF4J `MDC` (com limpeza garantida em `finally`).
  - Atualizado `scripts/db/03-seed-cras-detalhes.sql` com `situacao`, `natureza`, `requerConfirmacaoOficial` e `urlOficial` oficiais para `srv-cras-aracaju-01`; suíte Maven verificada com `87/87` testes aprovados.
- **Issue #22 Concluída ([Onda 2 - Web] Documentos, Requisitos e Etapas — PR #28 / `ade9f1d`):**
  - Adicionado utilitário `frontend-web/src/utils/urlOficial.ts` (`sanitizarUrlOficial`) e estendidos os tipos em `frontend-web/src/types/service.ts` (`NaturezaItemPublicado`, `SituacaoBlocoPublicado`, campos opcionais em `ItemPublicado` e `BlocoPublicado`).
  - Evoluído `BlocosConteudo.tsx` para receber `referencias`, exibir badges de natureza (`Obrigatório` `#FFF0EB`/`#9A2F19`/`#C4492E`, `Recomendação` `#E6F3F1`/`#084F4F`/`#0B6B6B`, `Observação` `#F0F3F2`/`#1F2933`/`#7B8985`), linha desduplicada `Fonte: ...` por item, link seguro `Consultar fonte: ...` (`min-h-[48px]` + `sr-only`), caixa calma `Confirme antes de seguir` (`requerConfirmacaoOficial`) e cartões neutros `CartaoAusencia` (`RN-05`); `SecaoFontesOficiais.tsx` e `DetalheServicoPage.tsx` integrados à sanitização e passagem de referências.
  - Suíte Web verificada com `49/49` testes Vitest aprovados em `17` arquivos e `tsc -b && vite build` limpo; também incluiu simplificação de parâmetros wildcard em `mobile/lib/ui/screens/busca_servicos_screen.dart` (`46/46` testes Flutter verdes e `0` issues no `flutter analyze`).

## [1.0.43] - 2026-11-10

### Planejamento e Abertura das Issues #20 a #25 da Onda 2 (Preparar e Agir / Release 1)

- **Aprovação e Consolidação da Onda 2 na `main`:**
  - Contrato retrocompatível (`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` v0.1.1) definindo `NaturezaItemPublicado` (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`), `requerConfirmacaoOficial`, `SituacaoBlocoPublicado` (`COM_ITENS`, `SEM_DADOS_CONFIRMADOS`), `referenciaIds` em bloco, desserialização segura por campo (`ConteudoDetalheParser`), validação estrita de URLs (`http`/`https` sem `userInfo`), rota estável Web `/servicos/{servicoId}`, formato canônico de compartilhamento (`RN-10`) e critérios `CT-O2-01` a `CT-O2-15`.
  - Handoff visual & acessibilidade 50+ (`docs/design/HANDOFF-ONDA-2.md` v0.1.1) incorporando auditoria `flutter_a11y_agent` (tokens `#9A2F19`/`#C4492E`, remoção de `#FF7A5C` em texto/ícone, `Semantics(header: true)`, proibição de `MergeSemantics` em links e de `IntrinsicHeight`, caixa calma `#E6F3F1` para confirmação oficial, e verificações `meetsGuideline` + `320dp @ 200%`).
  - Playbooks por feature (`GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md`, `GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md`), plano TDD (`docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`) e mapa de prioridades em `docs/development/MANUAL-DE-DESENVOLVIMENTO.md`.
- **Issues Abertas no GitHub (Milestone `Onda 2 - Preparar e Agir`):**
  - **#20 (`O2-01`):** Backend Contrato Onda 2 (`F05`/`F06`) + `RequestTraceFilter` / SLF4J `MDC`.
  - **#21 (`O2-02`):** CI Bot de Code Review priorizando código-fonte antes de `docs/` no limite de 50 KB.
  - **#22 (`O2-03`):** Web Documentos, Requisitos e Etapas (`F05`/`MVP-04`, `F06`/`MVP-05`).
  - **#23 (`O2-04`):** Mobile Documentos, Requisitos e Etapas (`F05`/`MVP-04`, `F06`/`MVP-05`).
  - **#24 (`O2-05`):** Web Rota Estável `/servicos/{servicoId}` e Compartilhar Orientação (`F13`/`MVP-06`).
  - **#25 (`O2-06`):** Mobile Compartilhar Orientação e abertura real de links externos (`F13`/`MVP-06`, `F07`/`MVP-03`).

## [1.0.42] - 2026-11-10

### Conclusão Integral da Onda 1: Detalhes Mobile em Flutter (Issue #12 / PR #19)

- **Issue #12 Concluída ([Onda 1 - Mobile] Tela de Detalhes do Serviço em Flutter):**
  - Implementada em Flutter 3.29+ / Dart 3.7+ consumindo `GET /api/v1/servicos/{servicoId}` em conformidade estrita com ADR-021, ADR-017 e o Handoff Acesso v1.1.0 (`docs/design/HANDOFF-ONDA-1.md`).
  - Camada `data/`: DTOs imutáveis defensivos (`Aplicabilidade`, `VerificacaoFonte`, `ReferenciaPublica`, `BlocoPublicado`, `ItemPublicado`, `DetalheServico`) com coleções congeladas via `List.unmodifiable(...)`, ordenação determinística de itens por `ordem` e suporte a múltiplas referências com falha (`referenciasComFalha`).
  - Cliente HTTP unificado em `CatalogoApiClient` (`_executarGet<T>`) com sanitização de ID (`Uri.encodeComponent`), timeout de 5s, mapeamento anti-jargão para 404 (`SERVICO_NAO_DISPONIVEL`) e tratamento explícito de HTTP `429` respeitando `Retry-After` numérico quando informado.
  - Padronização de datas com `package:intl` (`DataFormatter.formatarDataCurta` em `pt_BR`, inicializado em `main.dart`) sem duplicação entre widgets.
  - Camada `ui/`: `AvisoFonteBanner` (ADR-017 com `Semantics(liveRegion: true)`), `SecaoExplicacao`, `BlocoConteudo` (omissão limpa de blocos vazios), `SecaoFontesOficiais` (estado neutro `SEM_TENTATIVA`, `Data na fonte`, botões distinguíveis `Consultar {nome}` com aviso `'Abre no navegador do aparelho.'`), `FeedbackDetalhes` e `DetalhesServicoScreen`.
  - Acessibilidade 50+ & UX de retorno: substituição de alturas fixas em botões por `ConstrainedBox(minHeight: 48/56)`, adaptação `Wrap`/`Flexible` verificada em `320dp` com fonte em `200%`, remoção de seta duplicada no retorno e preservação comprovada de termo, página, lista, posição de scroll (`PageStorageKey` + `ScrollController`) e foco no `CardServico` acionado.
  - Pull Request #19 validado com `flutter analyze` (`No issues found!`), `46/46` testes unitários/widgets aprovados, `4/4` checks verdes no GitHub Actions e mesclado na `main` (`2da86a2`) por Gabriel Vacirca.
- **Marco:** Com as Issues #7 a #12 implementadas e mescladas em Backend, Web e Mobile, todas as entregas da **Onda 1 (Primeiro Corte Vertical)** foram concluídas na `main`.

## [1.0.41] - 2026-11-09

### Conclusão dos Detalhes Web da Onda 1 (Issue #11 / PR #18)

- **Issue #11 Concluída ([Onda 1 - Web] Tela de Detalhes do Serviço Acessível em React 19):**
  - Implementada em React 19 / TypeScript / Vite / Tailwind CSS (`DetalheServicoPage`, `AvisoFonteIndisponivel`, `BlocosConteudo`, `SecaoFontesOficiais`, `servicoService.ts`).
  - Foco programático automático no título `h1` (`tabindex="-1"`), banner ADR-017 para fontes afetadas, blocos estruturados, card `#E6F3F1` com links externos seguros (`target="_blank" rel="noopener noreferrer"`), salvaguarda legal e retorno preservando termo, página e foco no card de origem.
  - Pull Request #18 aprovado no CI (`39` testes Vitest / Testing Library verdes) e mesclado na `main` por Gabriel Vacirca.

## [1.0.40] - 2026-11-08

### Conclusão das Telas de Busca Web e Mobile da Onda 1 (Issues #8 e #9)

- **Issue #9 Concluída ([Onda 1 - Mobile] Tela de Busca de Serviços em Flutter - PR #16):**
  - Implementada em Flutter 3.29+ / Dart 3.7+ (`BuscaServicosScreen`, `CabecalhoAcesso`, `CampoBusca`, `CardServico`, `PaginacaoBusca`, `FeedbackBusca`, `CatalogoApiClient` e configuração global `WebCorsConfig.java` no backend), aprovada no CI e mesclada na `main` por Gabriel Vacirca.
- **Issue #8 Concluída ([Onda 1 - Web] Tela de Busca de Serviços em React 19 - PR #17):**
  - Implementada em React 19 / TypeScript / Vite / Tailwind CSS (`Header`, `SearchBar`, `ServiceCard`, `ServiceList`, `Pagination`, `SearchFeedback`, `Footer`) com gestão declarativa de foco, `aria-live="polite"`, `25` testes Vitest verdes e `npm run build` aprovado; mesclada na `main` por Gabriel Vacirca.

## [1.0.39] - 2026-11-07

### Conclusão do Backend da Onda 1 e Consolidação de Design

- **Issue #7 Concluída ([Onda 1 - Backend] Busca de Serviços):**
  - Implementado o endpoint público `GET /api/v1/servicos` com ranking por relevância textual via trigramas PostgreSQL (`pg_trgm`), `TermoNormalizador` Unicode (NFD + Case Folding), paginação contratual (máx. 1000 páginas, 50 itens) e envelopes de metadados.
  - Pull Request #14 aprovado e mesclado na branch `main` por Gabriel Vacirca via *Squash and Merge*.
- **Issue #10 Concluída ([Onda 1 - Backend] Detalhes de Serviços):**
  - Implementado o endpoint público `GET /api/v1/servicos/{servicoId}` com projeção imutável de detalhes de serviços publicados, deserialização resiliente de blocos adicionais (requisitos, etapas, atendimento) e fontes oficiais via `ConteudoDetalheParser`.
  - Tratamento estrito de erros 400 (`REQUISICAO_INVALIDA` com parâmetros query proibidos), 404 (`SERVICO_NAO_DISPONIVEL`) e 500.
  - Implementada verificação de integridade de fontes oficiais conforme ADR-017 / ADR-021.
  - Refatorações de Code Review aplicadas: captura de exceção específica `JacksonException`, métodos fluentes na entidade `Servico` (`comDetalhes`), eliminação de duplicações de código (DRY) no controller (`validarParametrosPermitidos`, `validarSemParametrosQuery`, `resolverRequestId`, `responderSemCache`) e no service (`mapearOrgao`).
  - Formalizada na documentação técnica (ADR-021) a governança de schema dos snapshots JSON pelos DTOs de saída do contrato.
  - Pull Request #15 aprovado e mesclado na branch `main` por Gabriel Vacirca via *Squash and Merge*.
  - 100% dos 47 testes unitários e de integração passando verde no Maven Wrapper.
- **Pacote de Design & Handoff Consolidado:**
  - Handoff consolidado em `docs/design/HANDOFF-ONDA-1.md` com especificações visuais, contraste WCAG AAA para público 50+, touch targets >= 48px e fluxos completos de Busca e Detalhes.
  - Identidade visual Acesso (Opção A aprovada por Gabriel) documentada em `docs/design/identidade/acesso-v1.0.0/`.
  - Protótipo interativo web/mobile publicado em `docs/design/prototipo-interativo/`.
  - Guia de prompts por skill registrado em `docs/development/PROMPTS-AGENT-SKILLS.md`.
- **Próximas etapas:**
  - Desenvolvimento Frontend da Onda 1: Web React (Issues #8 e #11) e Mobile Flutter (Issues #9 e #12).

## [1.0.38] - 2026-10-22

### Conclusão das Tarefas 8 e 9 (Setup e Manual da Equipe)

- **Tarefa 8 Concluída:**
  - Setup do repositório no GitHub (`GabrielVacirca/informaju-mvp`), criação de 12 labels semânticas, 6 Milestones (Setup + Ondas 1 a 5) e Issues #1 a #12 correspondentes às fatias verticais da Onda 1 e infraestrutura.
  - Estruturação do Backend Monólito Modular (Java 21 / Spring Boot / Maven) com pacotes dos 6 módulos aprovados (ADR-018: `catalogo`, `fontes`, `atualizacao`, `governanca`, `acessos`, `orientacaoia`) e endpoint operacional `/api/v1/health`.
  - Estruturação do Frontend Web (React 19 / TypeScript / Vite / Tailwind CSS) com foco em acessibilidade 50+ (ADR-030).
  - Estruturação do Frontend Mobile (Flutter 3.29+ / Dart 3.7+) com arquitetura em camadas (`ui/`, `logic/`, `data/`) e testes de widget passando.
  - Criação do `docker-compose.yml` com PostgreSQL 18.6, script de inicialização ativando a extensão oficial `pg_trgm` e Adminer na porta 8081.
  - Pipeline de CI inicial configurada em `.github/workflows/ci.yml` para compilar e testar backend e web no GitHub Actions.
  - Catálogo de Agent Skills documentado em `.agent/skills/README.md` com seleção de Superpowers (TDD, planning, debugging, PR reviews), Vercel React Best Practices, Postgres Code Review e Trail of Bits.
- **Tarefa 9 Concluída:**
  - Manual de Desenvolvimento do InformAju criado em `docs/development/MANUAL-DE-DESENVOLVIMENTO.md` v1.0.0, com linguagem acessível para desenvolvedores iniciantes ("régua baixa / iniciantes se desafiando"), prevenção diária de branch drift, resolução de merge conflicts passo a passo no VS Code, receitas de bolo para backend/web/mobile e checklist de Pull Request.
- **Próximo passo:** Submissão do Checkpoint "Pronto para Desenvolver" para aprovação de Gabriel, liberando a equipe para iniciar a implementação da Onda 1.

## [1.0.37] - 2026-10-20

### Aprovado por Gabriel, decidindo pela equipe

- **Tarefa 7 concluída documentalmente:** aprovação em lote das escolhas técnicas restantes (ADR-027 a ADR-031) e atualização de `ESCOLHAS-TECNICAS-MVP.md` para v1.0.0.
- ADR-027: mecanismo durável de fila no PostgreSQL com processador Java/Spring no monólito, parâmetros do piloto (reserva 2min, 1 trabalho/instância, até 5 tentativas) e finalização protegida transacional.
- ADR-028: especificação técnica do conector "Acessar o CRAS" aprovada com base em `PROPOSTA-CONECTOR-CRAS.md` v0.1.0, com fingerprint de texto/links, separação contratual de falhas e salvaguardas de licença e dados locais.
- ADR-029: Google Gemini API (`gemini-2.5-flash` / Free Tier) via Spring AI para descoberta por necessidade (Onda 4) e simplificação (Onda 5), sem autoridade para publicar ou inventar serviços.
- ADR-030: React 19 + TypeScript + Vite + Tailwind CSS (Web); Flutter 3.29+ / Dart 3.7+ (Mobile); Apache Maven (Backend Java 21 / Spring Boot 4.1.1).
- ADR-031: extensão `pg_trgm` com índice GIN no PostgreSQL 18.6 para aceleração de busca literal por trecho; ambiente local via `docker-compose.yml`; nuvem do piloto em AWS Student (EC2 conteinerizada + S3/CloudFront) com Budget Alert a $0.
- Fases 1, 2 e 3 (Tarefas 1 a 7) concluídas documentalmente; próximas etapas: Tarefas 8 (setup do repositório/módulos) e 9 (Manual da equipe) antes do checkpoint "Pronto para Desenvolver".

## [1.0.36] - 2026-10-20

### Proposto, não aprovado

- `PROPOSTA-CONECTOR-CRAS.md` v0.1.0 redigida: especificação técnica documental do primeiro conector baseada no recorte do ADR-026 e na pesquisa CRAS v0.1.0.
- Delimita escopo do serviço, mapeamento para `ConteudoCandidataEntrada` e `EvidenciaCorrecao` do primeiro corte ([CI-02](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L135)).
- Licença CC BY-ND 3.0 do GOV.BR mantida como pendência de verificação institucional prévia; preservação de trechos literais na candidata não resolve reprodução/publicação, vedando transformações automáticas por IA.
- Bloco `ATENDIMENTO` mantido sem dados operacionais até validação oficial de fonte municipal, registrando apenas a competência da Semfas em `Aplicabilidade`.
- Frequência de 15 dias fixada como hipótese de piloto, sem vínculo com aviso por tempo; fingerprint estruturado cobre texto e links; distinção contratual estrita entre falha de transporte externa (aviso público ADR-017) e falha de validação/parsing interna (`FALHA_DE_VALIDACAO`, sem aviso público, CT-17).
- Sem código, sem chamadas ativas de rede, sem commit/push e sem agentes.

## [1.0.35] - 2026-10-20

### Aprovado por Gabriel, decidindo pela equipe

- ADR-026 registra aprovação explícita de **Acessar o CRAS** como primeiro recorte priorizado de conector, com ficha GOV.BR/MDS como fonte primária de estudo. Não aprova publicação, operação, reuso irrestrito ou dados locais de atendimento.

### Documentado para troca de conversa/modelo

- Pesquisa de fontes de 19/20 de outubro em `PESQUISA-PRIMEIRO-CONECTOR-CRAS.md` v0.1.0: comparação, evidências, datas, limitações de HTML municipal, condições de uso e especificação ainda pendente.
- `../../tasks/HANDOFF-2026-10-20.md` v0.1.0 reúne aprovações, propostas, pendências, estado do Git e ponto exato de parada. Registro técnico v0.4.2, catálogo inicial v0.2.0, plano v0.2.11 e guias/todo alinhados.
- Proposta de processamento durável v0.1.0 permanece NÃO aprovada; parecer da outra sessão não recebido nesta conversa. Próximo passo: especificação documental CRAS ou reconciliação separada do parecer se Gabriel o trouxer. Sem implementação, instalação, provisionamento, commit, push ou agentes automáticos; alterações preexistentes preservadas.

## [1.0.34] - 2026-10-16

### Proposto, não aprovado

- `PROPOSTA-PROCESSAMENTO-DURAVEL.md` v0.1.0 detalha a direção aprovada no ADR-025: estados, reserva/renovação/retomada, geração, finalização protegida, atomicidade por etapa/destino, parâmetros iniciais, pausas/retomada operacional e PD-01 a PD-12.
- Distingue processamento após o evento de coleta/conector ainda pendentes e não concede operação técnica por papel de conteúdo. Números, complemento interno de execução e mecanismo concreto continuam sujeitos à validação; nenhuma decisão aprovada foi alterada.
- Registro técnico v0.4.1 e guias apontam o pacote v0.1.0 disponível para validação; não fecham a Tarefa 7.
- Retomada após reinícios conferiu Git/ausência de arquivo antes de criar a proposta, sem repetir a pesquisa já concluída. Sem código, SQL executável, instalação, runtime, aprovação, commit, push ou subagentes. Alterações existentes preservadas.

## [1.0.33] - 2026-10-16

### Direção aprovada por Gabriel, decidindo pela equipe

- ADR-025: fila técnica durável no PostgreSQL com processador Java/Spring no monólito, sem broker externo no MVP. Registro de evento/intenção transacional, retomada por destino e deduplicação preservam os contratos; processador não publica nem substitui a revisão humana.
- A aprovação evita um serviço adicional de mensageria, não hospedagem/backend/banco ou custo total garantido zero. Reserva/retries/concorrência/intervalos/retenção/schema/SQL ainda precisam de pacote técnico e validação.
- Registro técnico v0.4.0, plano v0.2.10 e guias mantêm Tarefa 7 parcial. Próximo bloco: detalhar o mecanismo antes de implementar; demais escolhas e pronto-para-desenvolver pendentes. Alterações existentes preservadas, sem instalação, migração, provisionamento, código, teste de runtime, commit, push ou subagentes.

## [1.0.32] - 2026-10-15

### Aprovado por Gabriel, decidindo pela equipe

- ADR-024: pacote-base Temurin 21 LTS (referência `21.0.12.1+1`), Boot 4.1.1, Hibernate 7.4.5.Final pelo BOM, pgJDBC 42.7.14 como exceção justificada e PostgreSQL 18.6, após pesquisa oficial de versões/suporte e correções de segurança do driver.
- Registro técnico v0.3.0 e plano v0.2.9 distinguem aprovação documental de validação prática futura. Não afirmar que Gabriel já declarou entender os testes: ele aprovou o pacote e pediu esclarecimento da expressão.

### Pendências e próximos limites

- Comprovar compilação/conexão/persistência/transações/busca/segurança quando houver autorização e ambiente; não enfraquecer testes ou reverter driver silenciosamente. Próximo bloco recomendado: eventos/processamento durável, sem escolher mecanismo por inferência.
- Tarefa 7 parcial; frontend/build, IA, conector, hospedagem, índices/extensão e implantação residual continuam pendentes, assim como Manual/pronto-para-desenvolver. Sem instalação, implementação, provisionamento, testes de runtime, commit, push ou subagentes; alterações existentes preservadas.

## [1.0.31] - 2026-10-15

### Aprovado por Gabriel, decidindo pela equipe

- ADR-023: PostgreSQL como banco principal, após pesquisa de 14/10/2026 e aprovação explícita em 15/10/2026. Busca literal, arquitetura e controles preservados; versão, hospedagem, `pg_trgm`, índices e operação não aprovados por essa escolha.
- Registro técnico v0.2.0 e plano v0.2.8 refletem Flutter/PostgreSQL aprovados, com Tarefa 7 ainda parcial. Próximo bloco recomendado: compatibilidade de versões do backend/banco; sem presumir gratuidade total ou benchmarks.
- Alterações existentes preservadas; sem instalação, migração, implementação, provisionamento, commit, push ou subagentes.

## [1.0.30] - 2026-10-14

### Aprovado por Gabriel, decidindo pela equipe

- ADR-022: Flutter/Dart escolhido explicitamente para Mobile após comparação com React Native e conferência do edital; React Web e backend Java/Spring/Hibernate preservados. Versões, bibliotecas, builds e testes não foram aprovados por essa escolha.

### Registro parcial da Tarefa 7

- `ESCOLHAS-TECNICAS-MVP.md` v0.1.0 reúne Flutter aprovado, obrigações do edital, prioridade informada de gratuidade e hipóteses de nuvem/IA não confirmadas. Banco, eventos, IA, conector, hospedagem e implantação residual continuam pendentes; Tarefa 7 não concluída.
- Plano v0.2.7 e guias registram aprovação parcial sem fechar a Tarefa 7. Alterações existentes preservadas, inclusive arquivo de viabilidade não rastreado, sem leitura ou alteração fora do escopo. Sem implementação, instalação, provisionamento, commit, push ou subagentes.

## [1.0.29] - 2026-10-14

### Aprovado por Gabriel, decidindo pela equipe

- Checkpoint de arquitetura de referência v1.0.0: Gabriel aprovou expressamente o encerramento documental da proposta v0.1.0 após resumo de fluxos/critérios e recomendação de manter pendências/gates. Não é aprovação inferida da Tarefa 6.
- Plano v0.2.6 e tarefas registram Fases 1/2 concluídas documentalmente, com Tarefas 1 a 6 aprovadas; Tarefa 7 passa a próxima etapa, ainda sem escolhas aprovadas.

### Pendências preservadas

- Tecnologias, triagem completa, confirmação qualificada, implementação concreta/validação dos controles, outras ondas e contratos de IA, testes, Manual e pronto-para-desenvolver. IA real continua no MVP. Não houve implementação, commit, push ou revisão adicional; alterações existentes preservadas.

## [1.0.28] - 2026-10-14

### Aprovado por Gabriel, decidindo pela equipe

- ADR-021: aprovação explícita dos contratos v0.3.1 da Tarefa 6, com pendências mantidas; documento passa a v1.0.0 sem alteração do comportamento. REST/JSON, limites, formatos, CI-01 a CI-14 e CT-01 a CT-24 aprovados como desenho documental, sem afirmar runtime.
- Tarefa 6 concluída no plano v0.2.5 e no todo; reconciliação v0.2.2 distingue pareceres de aprovação humana posterior. Revisão iterativa encerrada, sem quarto ciclo automático.

### Preparado, não aprovado

- Checkpoint de arquitetura de referência v0.1.0: reúne bases aprovadas, fluxos de consulta/publicação, critérios e pendências com gates. Aprovação da Tarefa 6 autoriza sua preparação, não o encerramento; caixas do checkpoint continuam abertas.
- Triagem completa, confirmação qualificada, tecnologias, implementação concreta dos controles, desempenho/Unicode, contratos executáveis e testes seguem pendentes. IA real continua nas cinco ondas do MVP. Sem implementação, commit, push ou subagentes; alterações existentes preservadas.

## [1.0.27] - 2026-10-14

### Ajuste documental delimitado — ainda em proposta

- Contratos v0.3.1 corrigem o contraexemplo U+0345 do terceiro ciclo: entrada original só de marcas/espaços é recusada antes de NFD/case folding, além da validação final. CT-24 inclui U+0345. Mapeamento Mn → Ll confirmado nas tabelas oficiais Unicode 17.0.0, sem escolher versão de backend ou executar teste do produto.
- Reconciliação v0.2.1 distingue repetição dos achados antigos do complemento Unicode; não declara nova revisão integral dos outros cinco pontos nem aprovação da v0.3.1.
- Terceiro ciclo encerrado; próxima ação é decisão de Gabriel sobre pacote/ajuste delimitado/simplificação, sem quarto ciclo automático. Tarefa 6, triagem completa e checkpoint ainda pendentes. ADR-020 e modelo lógico v1.2.0 preservados; sem implementação, commit, push ou subagentes.

## [1.0.26] - 2026-10-13

### Correções documentais propostas — sem nova aprovação integral

- Contratos v0.3.0 corrigem seis lacunas conferidas no segundo parecer, por pedido de Gabriel: classificação vigente e substituição serializada; CI-10/11 de correção protegida com histórico obrigatório; snapshot completo CI-07; operações/IDs locais para itens novos; CI-12/13/14 de destinos e retomada parcial; limites bruto/normalizado da busca.
- Acrescentados CT-19 a CT-24 como cenários futuros de verificação; reconciliação v0.2.0 registra origem, achados e limites dos dois pareceres. V0.3.0 não foi revisada independentemente ou testada em runtime nesta sessão.
- ADR-020 e modelo lógico aprovado v1.2.0 preservados. Pedido de correção não foi convertido em aprovação da Tarefa 6, dos mecanismos novos, tecnologias ou checkpoint. Guias/tarefas atualizados, alterações anteriores preservadas; sem implementação, commit, push ou subagentes.

## [1.0.25] - 2026-10-13

### Aprovado por Gabriel, decidindo pela equipe

- ADR-020: comparar base pública analisada e exigir reanálise quando mudar; permitir evento de fonte para vários serviços com unicidade evento/serviço; bloquear publicação com classificação ausente/inválida; retornar 503 nos detalhes em falha interna de metadados, sem confundir com falha oficial.
- Modelo lógico v1.2.0 altera expressamente a cardinalidade da v1.1.0 e registra salvaguardas aprovadas, preservando o núcleo humano de publicação.

### Revisado, ainda em proposta

- Contratos v0.2.0: CI-08 de confirmação protegida separado da orquestração, recibo transacional proposto, CI-09 de classificação mínima, transformação de evidências, tratamento de coleta/validação/ambiguidade, teto proposto de página 1000 e cenários CT-13 a CT-18.
- Reconciliação do parecer em `REVISAO-CONTRATOS-PRIMEIRO-CORTE.md` v0.1.0. Parecer recebido de Gabriel sobre v0.1.0; não foi executado subagente nesta sessão, nem revisão independente da v0.2.0 ou testes de runtime.
- Tarefa 6 e checkpoint de arquitetura continuam pendentes de aprovação integral. Modelo aprovado não transforma propostas técnicas em decisões aprovadas. Guias atualizados sem apagar alterações existentes; nenhum código, commit ou push.

## [1.0.24] - 2026-10-13

### Proposto para validação

- Contratos do primeiro corte v0.1.0 (Tarefa 6): REST/JSON de pesquisa/detalhes, formatos de conteúdo e fontes, datas, paginação e erros; interfaces internas de verificação, candidata, correção, decisão humana e autorização vigente.
- Limites de confiança, coerência de versão, revisão exata, idempotência e critérios CT-01 a CT-12 registrados como desenho, não implementação. Refinamento de busca por trecho da expressão inteira explicitamente sujeito à validação.
- Nenhuma aprovação do pacote ou do checkpoint de arquitetura registrada. Triagem sensível, confirmação qualificada completa, tecnologias e verificação de runtime continuam pendentes; alterações anteriores preservadas.

## [1.0.23] - 2026-10-13

### Aprovado por Gabriel, decidindo pela equipe

- Pacote funcional da Tarefa 5 v0.1.0 aprovado explicitamente por Gabriel e registrado como especificação v1.0.0: consulta sem login, busca por nome/explicação, blocos adicionais já publicados, navegação, estados alternativos e critérios CV-01 a CV-12.
- Tarefa 5 concluída no nível funcional; plano v0.2.4 e guias apontam a Tarefa 6 como próxima etapa. IA real permanece obrigatória dentro das cinco ondas do MVP.

### Pendente

- Contratos da Tarefa 6, tecnologias, triagem detalhada e checkpoint de arquitetura de referência. Aprovação documental não afirma implementação, teste de runtime ou revisão independente; alterações anteriores preservadas.

## [1.0.22] - 2026-10-13

### Proposto para validação

- Primeiro corte vertical v0.1.0 (Tarefa 5): jornada Web/Mobile de pesquisa, detalhes e fonte oficial, estados alternativos, critérios de aceite e dependências do catálogo publicado.
- Consulta pública sem login, busca em nome/explicação e apresentação condicional de documentos/etapas/atendimento são propostas, não decisões aprovadas. IA real continua no escopo das cinco ondas do MVP, apenas fora deste corte.
- Nenhuma aprovação de especificação, contrato, tecnologia ou implementação registrada. Alterações pré-existentes do repositório preservadas; verificação nesta etapa é documental.

## [1.0.21] - 2026-10-13

### Aprovado

- Gabriel, decidindo pela equipe, confirmou o encerramento do checkpoint de governança, mantendo triagem detalhada e tecnologias pendentes. Checkpoint v1.0.0 e plano v0.2.3 registram a aprovação sem inventar reunião ou testes de software.

### Alinhado

- Modelo de domínio v0.1.3 remove pressuposição de PostgreSQL. Validação do catálogo v0.1.1 e nota de evolução no ADR-003 explicitam revisão humana de toda publicação; pesquisa e dados de serviços não foram revalidados.
- Mapa v1.0.2 e guias registram o checkpoint encerrado. Tarefa 5 passa a próxima etapa, ainda sem especificação aprovada. Tarefa 6, triagem detalhada, tecnologias e checkpoint de arquitetura de referência permanecem pendentes. Nenhuma implementação foi iniciada.

## [1.0.20] - 2026-10-13

### Confirmação de aprovação pela equipe

- Gabriel declarou explicitamente que decide pela equipe e confirmou a aprovação do mapa de módulos e dos ADR-018/019. Removida a exigência de validação coletiva adicional desses documentos, sem inventar reunião ou revisão independente.
- Mapa v1.0.1 e plano v0.2.2 registram esse alcance; Tarefa 4 concluída no nível de arquitetura. Alterações anteriores preservadas no histórico documental.

### Pendente

- Encerramento explícito do checkpoint de governança, primeiro corte vertical, contratos, tecnologias e checkpoint de arquitetura de referência. A aprovação dos módulos não aprova essas entregas nem inicia implementação.

## [1.0.19] - 2026-10-13

### Aprovado por Gabriel

- ADR-018: divisão dos seis módulos e dependências do mapa v0.2.0 validada explicitamente; documento passa a v1.0.0, preservando nome histórico e adiando contratos e tecnologias.
- ADR-019: revisão de edição própria permitida em mudanças rotineiras com evidência oficial clara, papéis explicitamente concedidos e auditoria; casos sensíveis ou ambíguos continuam exigindo confirmação qualificada.

### Pendente

- Gabriel decidiu realizar a revisão curta do checkpoint de governança com a equipe; reunião e aprovação coletiva não registradas. Checkpoint documental passa a v0.1.1, sem marcar critérios coletivos como concluídos.
- Plano v0.2.1 e guia de retomada distinguem aprovação individual do mapa e validação coletiva pendente. Primeiro corte vertical, contratos, triagem detalhada, tecnologias e checkpoint de arquitetura de referência continuam pendentes; nenhuma implementação foi iniciada.

## [1.0.18] - 2026-10-13

### Em análise

- Checkpoint documental da Fase 1 v0.1.0: separação de entidades e revisão humana conferidas; aprovação coletiva e alinhamento de redação antiga continuam pendentes.
- Mapa de capacidades/módulos v0.2.0 proposto para a Tarefa 4. A revisão adversarial e uma segunda opinião explicitaram atomicidade, autorização no comando de publicação, leitura interna separada, identidade de fonte e idempotência; autorrevisão ficou como decisão aberta. Limites entre fontes, catálogo, atualização, acessos, governança e orientação por IA ainda não foram aprovados; não há escolha de endpoints, banco ou fila.

## [1.0.17] - 2026-10-13

### Aprovado

- ADR-017 e especificação do aviso de possível desatualização v1.0.0: Gabriel aprovou o comportamento por falha registrada da fonte, preservando última versão pública, data e referência oficial.
- Tarefa 3 concluída no nível de arquitetura; checkpoint de governança permanece para revisão da equipe antes da Fase 2.
- Requisitos e regras v0.1.1 anotam que a pergunta sobre prazo de desatualização foi adiada, sem criar uma métrica arbitrária.

### Adiado conscientemente

- Nenhum limiar em dias ou segundo aviso por ausência prolongada de verificação foi definido. A equipe ainda não dispõe de dados para sustentar essa métrica; futura decisão exigirá evidência e revisão documentada.

## [1.0.16] - 2026-10-13

### Proposto para validação

- Proposta do aviso de possível desatualização v0.1.0: preserva o texto já aprovado e especifica gatilho pela última coleta da fonte vinculada, identificação da fonte afetada, retirada do aviso após coleta bem-sucedida e critérios de aceite para Web/Mobile. A Tarefa 3 permanece pendente de aprovação.

## [1.0.15] - 2026-10-13

### Aprovado

- ADR-016 e especificação de autorização/auditoria v1.0.0: Gabriel aprovou o pacote técnico apresentado na versão 0.7.0, incluindo prazos de convite, recuperação e sessão.
- Modelo lógico v1.1.0: múltiplos papéis, convite, correção com fonte, revisão exata da candidata e trilha de auditoria, preservando o núcleo de publicação v1.0.6.
- Tarefa 2 concluída no nível de arquitetura; Tarefa 3 é a próxima decisão da fase.

### Pendente

- Escolhas de implantação do ADR-016 (e-mail, banco, hash, retenção de logs, proteção adicional do administrador e substituição de Gabriel), triagem detalhada e aviso público de desatualização.

## [1.0.14] - 2026-10-13

### Proposto para validação

- Pacote técnico da Tarefa 2 na proposta de autorização e auditoria v0.7.0: convites, ativação e recuperação, sessão e matriz de papéis, histórico de correções/decisões e proteção contra edição concorrente.
- Critérios de aceite verificáveis e riscos residuais registrados. Nenhuma nova decisão foi marcada como aprovada; o modelo lógico aprovado ainda não foi alterado.

## [1.0.13] - 2026-10-13

### Aprovado

- ADR-015: contas internas só entram por convite de Gabriel, sem cadastro público ou concessão automática de papéis.

### Pendente

- Detalhar ativação, recuperação e provisionamento inicial de conta, além de esquema de papéis, sessões e auditoria.

## [1.0.12] - 2026-10-13

### Aprovado

- ADR-014: área interna de administração, correção e publicação disponível somente na aplicação Web no MVP; o Mobile permanece para consulta pública.

### Pendente

- Definir como contas internas são criadas; detalhar esquema de papéis, credenciais, sessão, histórico e concorrência de edições.

## [1.0.11] - 2026-10-13

### Aprovado

- ADR-013: comentário textual do editor é opcional na correção; fonte oficial e histórico do antes/depois permanecem obrigatórios.

### Pendente

- Histórico e concorrência de edições, esquema de papéis, credenciais e plataforma da área interna.

## [1.0.10] - 2026-10-13

### Aprovado

- ADR-012: cada correção de candidata precisa indicar fonte oficial comprobatória, inclusive quando reutilizar uma fonte já vinculada à candidata.

### Atualizado

- Modelo lógico 1.0.6 explicita a futura referência de fonte por correção; a versão publicada continua imutável.

### Pendente

- Decidir se a correção exige justificativa textual além da fonte; detalhar histórico e concorrência de edições.

## [1.0.9] - 2026-10-13

### Aprovado

- ADR-011: qualquer editor autorizado pode corrigir qualquer candidata da fila do MVP, sem atribuição obrigatória por caso.

### Atualizado

- Modelo lógico 1.0.5 explicita que não há relação de atribuição editor–candidata; autoria e evidência de cada correção continuam necessárias.

### Pendente

- Histórico e concorrência de edições, esquema de papéis, credenciais e sessão do login próprio.

## [1.0.8] - 2026-10-13

### Aprovado

- ADR-010: Gabriel é o único administrador inicial de conteúdo e concede/revoga os papéis internos de editor de candidata e revisor de conteúdo.
- Administração, correção e publicação são capacidades distintas; o papel administrativo não equivale a acesso irrestrito nem publica por si só.

### Pendente

- Esquema físico para múltiplos papéis, trilha de concessão/revogação, designação por caso e interface administrativa.

### Atualizado

- Modelo lógico 1.0.4 registra a extensão necessária para múltiplos papéis, preservando a validação anterior do núcleo de publicação.

## [1.0.7] - 2026-10-13

### Aprovado

- Correção de candidatas por integrante designado da equipe com conta interna e acesso restrito, sem acesso externo ou estrutura fixa de especialistas no MVP.
- Gabriel mantém a decisão final; falta de conhecimento ou evidência suficiente mantém a candidata pendente.

### Pendente

- Forma de designação e concessão/revogação da permissão de correção, histórico das edições e plataforma da área interna.

## [1.0.6] - 2026-10-13

### Aprovado

- ADR-009: a candidata pode passar por correção de stakeholder qualificado antes da decisão final de Gabriel; a correção não altera a versão pública.
- Conferência final breve baseada em fonte, campos alterados e evidência da correção, sem exigir que Gabriel seja especialista no assunto.

### Pendente

- Vínculo e acesso do stakeholder, registro de edições no modelo lógico e plataforma da área interna.

### Atualizado

- Modelo lógico 1.0.3 registra explicitamente a extensão ainda necessária para encaminhamento e histórico de correções, sem alterar o núcleo já validado.

## [1.0.5] - 2026-10-13

### Aprovado

- ADR-008: login próprio para contas internas e revisão de conteúdo em área da aplicação InformAju, sem edição operacional de arquivos no GitHub.

### Pendente

- Plataforma da área interna (Web ou Mobile) e alcance da edição de versões candidatas.

## [1.0.4] - 2026-10-13

### Aprovado

- ADR-007: Gabriel é o único revisor humano inicial de código e conteúdo; o modelo de IA auxilia a revisão do código, mas não aprova publicações do catálogo.

### Atualizado

- Contexto compartilhado para outras IAs alinhado ao repositório existente e ao estágio atual de autorização e auditoria.

## [1.0.3] - 2026-10-13

### Aprovado

- Gabriel pode atuar temporariamente como revisor de conteúdo e continuar responsável por conceder e revogar revisores, sem data de expiração automática definida.

### Proposto

- Representar gestão de revisores e revisão de conteúdo como permissões independentes antes do esquema físico.

## [1.0.2] - 2026-10-13

### Aprovado

- ADR-006: Gabriel, como PO, concede e revoga o papel de revisor de conteúdo nas contas internas do MVP.

### Proposto

- Controles mínimos de autorização por operação e trilha de auditoria para permissões e decisões de conteúdo; método de login e representação física ainda não escolhidos.

## [1.0.1] - 2026-10-13

### Aprovado

- ADR-005: revisor autorizado decide mudanças rotineiras com evidência oficial clara; casos sensíveis ou ambíguos aguardam confirmação especializada ou do órgão responsável antes da publicação.

### Pendente

- Critérios técnicos de triagem, desenho da fila e tratamento público de mudanças relevantes ainda em revisão.

## [1.0.0] - 2026-10-13

### Aprovado

- Modelo lógico de publicação validado por Gabriel, incluindo a primeira versão candidata de um serviço após coleta válida e revisão humana antes da publicação.

### Proposto

- Triagem operacional para reduzir a fila humana quando muitas fontes mudarem; critérios e alocação de especialistas ainda aguardam decisão da equipe.

## [0.6.1] - 2026-10-13

### Corrigido

- Especificação de publicação alinhada ao ADR-004: justificativa obrigatória apenas na rejeição; comentário opcional na publicação; criação automática de candidata sem pessoa executora.
- Modelo conceitual alinhado à revisão humana obrigatória, com inclusão inicial de serviço registrada como questão em aberto.
- Referência ao estado atual do repositório atualizada na especificação.

## [0.6.0] - 2026-10-03

### Adicionado

- Proposta de modelo lógico de publicação: versões, contas internas, revisão, transições, eventos e aviso de possível desatualização.
- Tarefa 1 do plano iniciada e encaminhada para validação da equipe.

## [0.5.2] - 2026-10-03

### Alterado

- Política de publicação detalhada com papel `REVISOR_DE_CONTEUDO`, texto de aviso de indisponibilidade e regra de justificativa para rejeições.

## [0.5.1] - 2026-10-03

### Alterado

- Política de publicação marcada como aprovada pela equipe.
- ADR-004 registrado: publicação com revisão humana autorizada.
- Plano e tarefas de consolidação arquitetural registrados antes da implementação.

## [0.5.0] - 2026-10-03

### Adicionado

- Especificação proposta da política de publicação do catálogo.
- Estados de versão, revisão humana autorizada, separação entre revisão de conteúdo e código, e tratamento de fonte indisponível.

## [0.4.2] - 2026-10-03

### Adicionado

- Manual de Desenvolvimento do InformAju registrado como entrega obrigatória antes do início da implementação pela equipe.

## [0.4.1] - 2026-10-03

### Corrigido

- Registrada a definição de arquitetura como prioridade atual da consolidação, com a política de publicação do catálogo como próximo tópico.

## [0.4.0] - 2026-10-03

### Adicionado

- Acordo de trabalho com IA e pacote de contexto compartilhável para a equipe.
- Ordem de precedência, limites de atuação, pacotes de contexto e fluxo de registro de sessões.
- Roteamento inicial das skills de engenharia por etapa de desenvolvimento.

## [0.3.0] - 2026-10-02

### Adicionado

- Catálogo separado de restrições de negócio e de restrições técnicas/de entrega.
- Critério de verificação para decisões futuras de produto, arquitetura e IA.

## [0.2.0] - 2026-10-02

### Adicionado

- Primeiro conjunto explícito de regras de negócio do catálogo, da IA e da atualização automatizada.
- Requisitos iniciais de acessibilidade, desempenho, confiabilidade, segurança, privacidade, rastreabilidade, observabilidade e manutenção.
- Pontos de validação para a política de publicação e a evolução do modelo de domínio.

## [0.1.0] - 2026-10-02

### Adicionado

- Primeiro modelo conceitual do domínio do InformAju.
- Separação entre catálogo público e pipeline de atualização.
- Entidades iniciais para serviço, versões, fontes, coletas, mudanças e publicação.

### Decisões incorporadas

- Catálogo regional validado para Aracaju.
- Atualização orientada a eventos a partir de fontes oficiais.
- Monólito modular com pipeline assíncrona.

### Fora de escopo nesta versão

- Campos físicos do PostgreSQL, índices e migrations.
- Autenticação, perfis de usuário e permissões detalhadas.
- Escolha de tecnologia de fila, cache ou provedor de IA.
- Integração específica com cada fonte externa.
