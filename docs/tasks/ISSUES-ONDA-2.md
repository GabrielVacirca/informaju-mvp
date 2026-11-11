# Issues Prontas para os Devs — Onda 2 (Preparar e Agir / Release 1)

**Milestone no GitHub:** `Onda 2 - Preparar e Agir` (Milestone #3)  
**Status na `main` (11/11/2026):** Issues **#20** (PR #27), **#21** (PR #26), **#22** (PR #28) e **#24** (PR #29) concluídas e fechadas; Issues **#23** e **#25** abertas em `A Fazer (Todo)` no projeto `InformAju - MVP`.  
**Ordem de referência:** Issues **#20 a #25** (Milestone `Onda 2 - Preparar e Agir`).  
**Base documental:**
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md) (v0.1.1)
- [`docs/design/HANDOFF-ONDA-2.md`](../design/HANDOFF-ONDA-2.md) (v0.1.1)
- [`docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md`](../features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md)
- [`docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md`](../features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md)
- [`docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`](../superpowers/plans/2026-11-10-onda-2-plano-mestre.md)

---

## Ordem de Execução e Paralelismo

1. **Lote 1 (Concluído na `main`):** [**Issue #20 (`O2-01` Backend)**](https://github.com/GabrielVacirca/informaju-mvp/issues/20) *(Concluída — PR #27, `9938559`)* e [**Issue #21 (`O2-02` CI)**](https://github.com/GabrielVacirca/informaju-mvp/issues/21) *(Concluída — PR #26, `c3a8c2b`)*.
2. **Lote 2 (Web concluída; Mobile liberada):** [**Issue #22 (`O2-03` Web Documentos/Etapas)**](https://github.com/GabrielVacirca/informaju-mvp/issues/22) *(Concluída — PR #28, `ade9f1d`)* e [**Issue #23 (`O2-04` Mobile Documentos/Etapas)**](https://github.com/GabrielVacirca/informaju-mvp/issues/23) *(A Fazer — desbloqueada por #20)*.
3. **Lote 3 (Web concluída; Mobile aguarda #23):** [**Issue #24 (`O2-05` Web Rota Estável & Compartilhar)**](https://github.com/GabrielVacirca/informaju-mvp/issues/24) *(Concluída — PR #29, `f9800cb`)*; [**Issue #25 (`O2-06` Mobile Compartilhar & Links Reais)**](https://github.com/GabrielVacirca/informaju-mvp/issues/25) *(Aguarda #23)*.

---

## 1. [Onda 2 - Backend] Evoluir contrato de detalhes (F05/F06) e adicionar RequestTraceFilter com MDC (`O2-01`)

- **Labels sugeridas:** `onda-2`, `backend`, `database`, `mastigada`
- **Milestone:** `Onda 2 - Preparar e Agir`
- **Prioridade:** 1ª (Marco Zero da Onda 2 — desbloqueia Web e Mobile; pode rodar em paralelo com `O2-02`)

```markdown
### Descrição
Evoluir de forma retrocompatível o endpoint `GET /api/v1/servicos/{servicoId}` (ADR-021) para atender aos critérios da Onda 2 (`F05`/`MVP-04` e `F06`/`MVP-05`) e aplicar o polimento técnico de rastreabilidade (`MDC`) mapeado no PR #14:
1. Permitir classificar itens como `OBRIGATORIO`, `RECOMENDACAO` ou `OBSERVACAO` (`natureza` opcional), sinalizar `requerConfirmacaoOficial` e representar blocos com `situacao` (`COM_ITENS` ou `SEM_DADOS_CONFIRMADOS`) e `referenciaIds` opcionais.
2. Garantir desserialização resiliente por campo em `ConteudoDetalheParser` para que valores desconhecidos nunca zerem `referencias` e `blocos` inteiros (`RN-01`), além de validar URLs (`http`/`https` sem `userInfo`).
3. Centralizar `X-Request-Id` e SLF4J `MDC` em um `OncePerRequestFilter` (`RequestTraceFilter`).

### Onde Mexer
- **Pastas/Arquivos afetados:**
  - `backend/src/main/java/com/informaju/common/filter/RequestTraceFilter.java` (novo)
  - `backend/src/main/java/com/informaju/common/exception/GlobalExceptionHandler.java`
  - `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
  - `backend/src/main/java/com/informaju/catalogo/dto/NaturezaItemPublicado.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/dto/SituacaoBlocoPublicado.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/dto/ItemPublicadoDto.java` (manter construtor delegante 5-args)
  - `backend/src/main/java/com/informaju/catalogo/dto/BlocoPublicadoDto.java` (manter construtor delegante 2-args)
  - `backend/src/main/java/com/informaju/catalogo/dto/ReferenciaPublicaDto.java`
  - `backend/src/main/java/com/informaju/catalogo/service/UrlOficialValidador.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java`
  - `scripts/db/03-seed-cras-detalhes.sql`
  - Testes: `ConteudoDetalheParserTest.java`, `RequestTraceFilterTest.java`, `ServicoControllerTest.java`

### Contrato / Especificação de Referência
- **ADR / Contrato:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (`CT-O2-01`, `CT-O2-02`, `CT-O2-13`)
- **Playbook & Plano TDD:** `docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md` e Task 1 de `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`

### Critérios de Aceite
- [ ] `ItemPublicadoDto` suporta `natureza` (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`, `null`) e `requerConfirmacaoOficial` (`boolean`, padrão `false`), preservando snapshots Onda 1 sem esses campos.
- [ ] `BlocoPublicadoDto` suporta `situacao` (`COM_ITENS` | `SEM_DADOS_CONFIRMADOS`) e `referenciaIds` opcional; normaliza contradições (`COM_ITENS` vazio -> `SEM_DADOS_CONFIRMADOS`; `SEM_DADOS_CONFIRMADOS` com itens -> `COM_ITENS`; `ordem < 1` -> `>= 1`; deduplica blocos repetidos).
- [ ] Valor desconhecido em `natureza` ou `situacao` no JSON degrada apenas o campo afetado sem lançar `JacksonException` que zere `referencias`/`blocos`.
- [ ] `UrlOficialValidador` aceita apenas `http`/`https` com host válido e sem `userInfo` (`javascript:`, `user:pass@`, etc. degradam para `null`).
- [ ] `RequestTraceFilter` propaga o mesmo `requestId` no `MDC` e nos envelopes `200`/`400`/`404`/`422`/`500`, limpando o `MDC` em `finally`.
- [ ] Seed `scripts/db/03-seed-cras-detalhes.sql` atualizado com `natureza`, `situacao` e `requerConfirmacaoOficial` coerentes sem inventar dados não validados.
- [ ] Todos os 47 testes da Onda 1 continuam verdes somados aos novos testes Onda 2.

### Como Testar Localmente
- **Comando:** `cd backend && mvn clean test --batch-mode` (ou `.\mvnw.cmd test` no Windows)
```

---

## 2. [Onda 2 - CI] Priorizar arquivos de código no recorte de diff do bot de Code Review (`O2-02`)

- **Labels sugeridas:** `onda-2`, `setup`, `mastigada`
- **Milestone:** `Onda 2 - Preparar e Agir`
- **Prioridade:** 1ª (Paralela com `O2-01`)

```markdown
### Descrição
Corrigir o limite `diff.slice(0, 50000)` em `.github/scripts/ai-code-review.js` (registrado nas notas do PR #19 em `docs/development/NOTAS-DE-REVISAO-E-MELHORIAS.md`), evitando que PRs com planos extensos em `docs/` trunquem o diff de código-fonte antes que o bot de revisão automatizada o analise.

### Onde Mexer
- **Pastas/Arquivos afetados:**
  - `.github/scripts/ai-code-review.js`
  - `.github/scripts/ai-code-review.test.mjs` (novo)

### Contrato / Especificação de Referência
- **Referência:** `docs/development/NOTAS-DE-REVISAO-E-MELHORIAS.md` e `CT-O2-14` em `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md`
- **Plano TDD:** Task 2 de `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`

### Critérios de Aceite
- [ ] Função `priorizarDiffParaReview(diff, limiteCaracteres)` separa o diff por blocos `^diff --git ` e ordena código-fonte/testes (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de `docs/` e demais arquivos antes de aplicar o corte de `50000` caracteres.
- [ ] Execução direta no GitHub Actions (`runReview()`) continua funcionando exatamente como antes quando `GITHUB_TOKEN` / `GEMINI_API_KEY` estão configurados ou ausentes.
- [ ] Teste automatizado com `node --test` comprova que um diff de 55.000+ chars em `docs/` não oculta alterações em `backend/` ou `frontend-web/`.

### Como Testar Localmente
- **Comando:** `node --test .github/scripts/ai-code-review.test.mjs`
```

---

## 3. [Onda 2 - Web] Exibir natureza, fonte por item, confirmação oficial e ausência em documentos/etapas (`O2-03`)

- **Labels sugeridas:** `onda-2`, `frontend-web`, `accessibility`, `mastigada`
- **Milestone:** `Onda 2 - Preparar e Agir`
- **Prioridade:** 2ª (Depende de `O2-01`; pode rodar em paralelo com `O2-04`)

```markdown
### Descrição
Evoluir a exibição de Documentos/Requisitos (`F05`/`MVP-04`) e Etapas (`F06`/`MVP-05`) na tela de detalhes Web em React 19 para:
- Distinguir itens obrigatórios, recomendações e observações (ícone + texto, nunca apenas cor);
- Mostrar a fonte oficial correspondente por item (`referenciaIds`) e link seguro único quando `urlOficial` existir;
- Sinalizar etapas/itens que dependem de confirmação no canal oficial (`requerConfirmacaoOficial`);
- Comunicar explicitamente quando não houver documentos ou etapas confirmados pela fonte oficial (`RN-05`), mantendo os títulos das seções sem inventar exigências.

### Onde Mexer
- **Pastas/Arquivos afetados:**
  - `frontend-web/src/types/service.ts`
  - `frontend-web/src/utils/urlOficial.ts` (novo)
  - `frontend-web/src/components/detalhes/BlocosConteudo.tsx`
  - `frontend-web/src/components/detalhes/SecaoFontesOficiais.tsx`
  - `frontend-web/src/pages/DetalheServicoPage.tsx`
  - Testes: `BlocosConteudo.test.tsx`, `SecaoFontesOficiais.test.tsx`, `DetalheServicoPage.test.tsx`

### Contrato / Especificação de Referência
- **Contrato & Handoff:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (`CT-O2-03` a `CT-O2-06`, `CT-O2-12`) e `docs/design/HANDOFF-ONDA-2.md` (§2.2 e §2.3)
- **Playbook & Plano TDD:** `docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md` (§4) e Task 3 de `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`

### Critérios de Aceite
- [ ] Badges (`Obrigatório` em `#FFF0EB`/`#9A2F19`/`#C4492E`, `Recomendação` em `#E6F3F1`/`#084F4F`/`#0B6B6B`, `Observação` em `#F0F3F2`/`#1F2933`/`#7B8985`) com ícone `aria-hidden="true"` + texto; itens `natureza: null` não recebem rótulo inventado.
- [ ] Linha `Fonte: ...` (`>= 16px`, `text-base`) desduplica referências válidas por `referenciaIds` (sem assumir `referencias[0]` quando vazio/sem correspondência).
- [ ] Link `Consultar fonte: ...` (`min-h-[48px]`, espaçamento `>= 8px`) só é renderizado quando `urlOficial` for HTTP/HTTPS válido sem credenciais, incluindo `(abre outro site em nova aba)` em `sr-only` dentro do `<a>`.
- [ ] Caixa informativa calma (`#E6F3F1` / `#0B6B6B` / `#1F2933`, distinta do alerta ADR-017) exibida quando `requerConfirmacaoOficial === true`.
- [ ] Quando `DOCUMENTOS_REQUISITOS` ou `ETAPAS` vier ausente ou `SEM_DADOS_CONFIRMADOS`, mantém `<h2>` e exibe cartão neutro `RN-05`; `Onde buscar atendimento?` continua omitido quando vazio.
- [ ] Testes Vitest atualizados e `npm run build` passando sem erros.

### Como Testar Localmente
- **Comando:** `cd frontend-web && npm test && npm run build`
```

---

## 4. [Onda 2 - Mobile] Exibir natureza, fonte por item, confirmação oficial e ausência em documentos/etapas (`O2-04`)

- **Labels sugeridas:** `onda-2`, `mobile`, `accessibility`, `mastigada`
- **Milestone:** `Onda 2 - Preparar e Agir`
- **Prioridade:** 2ª (Depende de `O2-01`; pode rodar em paralelo com `O2-03`)

```markdown
### Descrição
Evoluir a tela de Detalhes Mobile em Flutter (`F05`/`MVP-04` e `F06`/`MVP-05`) para exibir badges de natureza (`Obrigatório`, `Recomendação`, `Observação`), procedência da fonte por item, aviso de confirmação oficial e cartão explícito de ausência conhecida (`RN-05`), aplicando também as melhorias de contraste, `Semantics` e layout `320dp @ 200%` levantadas na auditoria 50+.

### Onde Mexer
- **Pastas/Arquivos afetados:**
  - `mobile/lib/core/theme.dart`
  - `mobile/lib/data/models/bloco_publicado.dart`
  - `mobile/lib/ui/widgets/detalhes/aviso_fonte_banner.dart`
  - `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`
  - `mobile/lib/ui/widgets/detalhes/secao_explicacao.dart`
  - `mobile/lib/ui/widgets/detalhes/secao_fontes_oficiais.dart`
  - `mobile/lib/ui/screens/detalhes_servico_screen.dart`
  - Testes: `theme_test.dart`, `detalhe_servico_test.dart`, `bloco_conteudo_test.dart`, `detalhes_servico_screen_test.dart`

### Contrato / Especificação de Referência
- **Contrato & Handoff:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (`CT-O2-03` a `CT-O2-06`, `CT-O2-12`) e `docs/design/HANDOFF-ONDA-2.md` (§1, §2.2, §2.3, §4)
- **Playbook & Plano TDD:** `docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md` (§5) e Task 4 de `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`

### Critérios de Aceite
- [ ] `BlocoPublicado` / `ItemPublicado` mantêm `const` e `List.unmodifiable`, com parsing seguro para `natureza`, `situacao`, `referenciaIds` e invariantes `situacao` × `itens`.
- [ ] `AppTheme` define `alertForeground` (`#9A2F19`) e `alertOutline` (`#C4492E`), corrige `ElevatedButtonThemeData.minimumSize` para `Size(48, 56)`, adiciona `TextButtonThemeData(minimumSize: Size(48, 48))` e `#FF7A5C` fica restrito a barra decorativa.
- [ ] `Semantics(header: true)` aplicado nos cabeçalhos; **nenhum `MergeSemantics`** envolvendo botão de link por item; cards estáticos de etapa/ausência com `liveRegion: false`; remoção de `IntrinsicHeight` (`ClipRRect` + `Stack`/`Positioned`).
- [ ] Removido o ícone genérico `Icons.check_circle_outline` de itens de documentos não obrigatórios; marcador de etapa usa `BorderRadius.circular(999)` no lugar de `BoxShape.circle`.
- [ ] `DetalhesServicoScreen` exibe sempre `DOCUMENTOS_REQUISITOS` e `ETAPAS` (cartão neutro quando ausente/vazio) e omite `ATENDIMENTO` vazio.
- [ ] `flutter analyze` com 0 issues e `flutter test` verde cobrindo `320dp @ 200%` e `meetsGuideline` (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`).

### Como Testar Localmente
- **Comando:** `cd mobile && flutter analyze && flutter test`
```

---

## 5. [Onda 2 - Web] Implementar rota estável `/servicos/{servicoId}` e botão Compartilhar Orientação (`O2-05`)

- **Labels sugeridas:** `onda-2`, `frontend-web`, `accessibility`, `mastigada`
- **Milestone:** `Onda 2 - Preparar e Agir`
- **Prioridade:** 3ª (Depende de `O2-03`; pode rodar em paralelo com `O2-06`)

```markdown
### Descrição
Implementar a funcionalidade `F13`/`MVP-06` (Compartilhar orientação) na aplicação Web com rota direta estável `/servicos/{servicoId}` via History API, botão acessível `"Compartilhar orientação"` (Web Share API + fallback Clipboard) e anúncio acessível para leitores de tela, garantindo privacidade (`RN-10`) e fechando a jornada navegável da Release 1 na Web.

### Onde Mexer
- **Pastas/Arquivos afetados:**
  - `frontend-web/src/utils/compartilharOrientacao.ts` (novo)
  - `frontend-web/src/utils/compartilharOrientacao.test.ts` (novo)
  - `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.tsx` (novo)
  - `frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.test.tsx` (novo)
  - `frontend-web/src/services/servicoService.ts` (+ `servicoService.test.ts`)
  - `frontend-web/src/components/Header.tsx`
  - `frontend-web/src/pages/DetalheServicoPage.tsx` (+ `DetalheServicoPage.test.tsx`)
  - `frontend-web/src/App.tsx` (+ `App.test.tsx`)

### Contrato / Especificação de Referência
- **Contrato & Handoff:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (§4.2, `CT-O2-07` a `CT-O2-10`, `CT-O2-15`) e `docs/design/HANDOFF-ONDA-2.md` (§2.1 e §3)
- **Playbook & Plano TDD:** `docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md` (§3) e Task 5 de `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`

### Critérios de Aceite
- [ ] Rota `/servicos/{servicoId}` carrega diretamente o detalhe (ignorando query params externos como `?fbclid=` / `?utm_`, tratando `decodeURIComponent` inválido, barra final opcional e rotas inválidas sem disparar 400 na API).
- [ ] HTTP 400 (`REQUISICAO_INVALIDA`) e 404 (`SERVICO_NAO_DISPONIVEL`) mapeiam para a tela amigável de serviço indisponível; em acesso direto (`!cameFromSearch`), botão de retorno exibe `"Ir para a busca de serviços"` e foca `#ir-search-web` via `pushState` (nunca `history.back()`).
- [ ] Sincronização com `popstate`, atualização de `document.title`, navegação SPA no logo do `Header` (preservando `Ctrl/Cmd+Click`), limpeza de `ultimoCardFocadoRef` após focar card e região `aria-live="polite"` global mantida montada.
- [ ] Botão `"Compartilhar orientação"` (`min-h-[48px]`) posicionado abaixo do cabeçalho do serviço (`h1`/órgão/aplicabilidade), chama `navigator.share` sem `await` prévio e sem URL duplicada no `text`, ignora `AbortError`, aciona fallback Clipboard em `try/catch` e atualiza `<div role="status" aria-live="polite">` persistente no DOM.
- [ ] Texto compartilhado inclui nome, órgão, resumo truncado (~220 chars), fonte/URL oficial válida, aviso ADR-017 com nome da fonte quando houver, link `/servicos/{id}` e **zero** dados pessoais ou termo buscado (`RN-10`).

### Como Testar Localmente
- **Comando:** `cd frontend-web && npm test && npm run build`
```

---

## 6. [Onda 2 - Mobile] Implementar Compartilhar Orientação e abertura real de links externos (`O2-06`)

- **Labels sugeridas:** `onda-2`, `mobile`, `accessibility`, `mastigada`
- **Milestone:** `Onda 2 - Preparar e Agir`
- **Prioridade:** 3ª (Depende de `O2-04`; pode rodar em paralelo com `O2-05`)

```markdown
### Descrição
Implementar a funcionalidade `F13`/`MVP-06` (Compartilhar orientação) no aplicativo Mobile Flutter utilizando `share_plus` com fallback de área de transferência (`Clipboard`), e substituir o `SnackBar` provisório de `_abrirLink` por abertura real no navegador externo via `url_launcher` (fechando o comportamento completo de `F07`/`MVP-03` no Mobile).

### Onde Mexer
- **Pastas/Arquivos afetados:**
  - `mobile/pubspec.yaml` (`share_plus` e `url_launcher`)
  - `mobile/lib/core/services/url_validador.dart` (novo)
  - `mobile/lib/core/services/abridor_link_externo.dart` (novo)
  - `mobile/lib/core/services/compartilhamento_formatter.dart` (novo)
  - `mobile/lib/core/services/compartilhador_orientacao.dart` (novo)
  - `mobile/lib/data/datasources/catalogo_api_client.dart`
  - `mobile/lib/ui/screens/detalhes_servico_screen.dart`
  - Testes: `url_validador_test.dart`, `compartilhamento_formatter_test.dart`, `detalhes_servico_screen_test.dart`

### Contrato / Especificação de Referência
- **Contrato & Handoff:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (§4.2, `CT-O2-07`, `CT-O2-08`, `CT-O2-11`, `CT-O2-12`, `CT-O2-15`) e `docs/design/HANDOFF-ONDA-2.md` (§2.1)
- **Playbook & Plano TDD:** `docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md` (§4) e Task 6 de `docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`

### Critérios de Aceite
- [ ] `UrlValidador` aceita somente `http`/`https` com host válido e sem `userInfo`.
- [ ] `AbridorLinkExterno` injetável executa `launchUrl` (`LaunchMode.externalApplication`) com retorno booleano e `SnackBar` acolhedor (`6s`, botão `Fechar`, texto >= `16sp`) em caso de falha ou URL inválida.
- [ ] `CompartilhamentoFormatter` gera o texto canônico (resumo ~220 chars, fonte/URL oficial válida, aviso ADR-017 com nome da fonte, zero dados pessoais), usando `--dart-define=INFORMAJU_WEB_ORIGIN` e omitindo o link Web se não houver origem pública válida (proibido `localhost` ou `10.0.2.2`).
- [ ] `CompartilhadorOrientacao` injetável aciona `share_plus` com `sharePositionOrigin` (suporte iPad), **não** copia para o `Clipboard` em `ShareResultStatus.dismissed` e aciona fallback `Clipboard` apenas em `unavailable` ou erro.
- [ ] Botão in-flow em largura total *"Compartilhar orientação"* (`minHeight: 56dp`, `FocusNode` próprio descartado em `dispose()`, trava contra duplo clique `_compartilhando`) posicionado abaixo do cabeçalho/explicação.
- [ ] HTTP `400` (`REQUISICAO_INVALIDA`) e `404` mapeiam para `_EstadoDetalhes.naoEncontrado`.
- [ ] `flutter analyze` com 0 issues e `flutter test` 100% verde (incluindo `320dp @ 200%` e `meetsGuideline`).

### Como Testar Localmente
- **Comando:** `cd mobile && flutter pub get && flutter analyze && flutter test`
```
