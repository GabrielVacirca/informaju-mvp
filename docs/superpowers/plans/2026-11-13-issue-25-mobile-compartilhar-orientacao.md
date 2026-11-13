# Issue #25: Compartilhar Orientação e Abertura Real de Links no Mobile Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar o compartilhamento seguro de orientações via `share_plus` (com fallback para `Clipboard`) e a abertura de links oficiais externos via `url_launcher` no aplicativo Mobile (Flutter), completando as funcionalidades `F13`/`MVP-06` e `F07`/`MVP-03` para a Release 1 da Onda 2.

**Architecture:** Abstrações de serviço injetáveis e testáveis (`UrlValidador`, `AbridorLinkExterno`, `CompartilhamentoFormatter`, `CompartilhadorOrientacao`) desacopladas de plugins nativos da plataforma, integradas em `DetalhesServicoScreen` com botão in-flow acessível de 56dp posicionado abaixo do cabeçalho/explicação, tratamento de erros HTTP 400/404 e SnackBar de 6s para falhas de link.

**Tech Stack:** Flutter 3.29+ / Dart 3.7+, `share_plus: ^10.1.4`, `url_launcher: ^6.3.1`, `intl: ^0.20.3`, `http: ^1.3.0`, `flutter_test`.

**Spec:** [GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md) (§4), [PROPOSTA-CONTRATOS-ONDA-2.md](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md) (§4.2, `CT-O2-07`, `CT-O2-08`, `CT-O2-11`, `CT-O2-12`, `CT-O2-15`), [HANDOFF-ONDA-2.md](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/design/HANDOFF-ONDA-2.md) (§2.1) e [2026-11-10-onda-2-plano-mestre.md](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md) (Task 6).

## Global Constraints

- **SDK Floors:** Flutter SDK >= 3.29.0 e Dart SDK >= 3.7.0 < 4.0.0.
- **Privacidade e Segurança (RN-10):** Zero termos de busca pessoal, dados do usuário ou URLs de homologação/locais (`localhost` ou `10.0.2.2`) no texto compartilhado.
- **Acessibilidade 50+ (WCAG AA):** Botão *"Compartilhar orientação"* in-flow de largura total com altura mínima de 56dp, texto legível (>= 18sp em destaque), contraste >= 4.5:1 e foco dedicado sem causar rolagem horizontal em 320dp com escala de texto em 200%.
- **Resiliência a Falhas:** Cancelamento de compartilhamento (`ShareResultStatus.dismissed`) não deve acionar fallback do `Clipboard`; links inválidos ou falhas de abertura de app externo devem acionar SnackBar acolhedor (duração de 6s com botão Fechar).
- **Tratamento de Erros HTTP:** Mapear HTTP 400 (`REQUISICAO_INVALIDA`) além de 404 (`SERVICO_NAO_DISPONIVEL`) para `_EstadoDetalhes.naoEncontrado`.

## Review Focus

1. **Tentativa de injeção ou credenciais em URLs oficiais:** URLs com `userInfo` (`https://user:pass@site.gov.br`) ou esquemas não-web (`javascript:`, `file:`, `ftp:`) devem ser estritamente rejeitadas por `UrlValidador`.
2. **Origem Web local ou inválida no Mobile:** Se `--dart-define=INFORMAJU_WEB_ORIGIN` não for informada ou apontar para `localhost` / `10.0.2.2`, a linha `Ver mais detalhes no InformAju` deve ser omitida sem quebrar a formatação.
3. **Comportamento em cancelamento da Share Sheet:** Quando o usuário dispensar o diálogo nativo (`ShareResultStatus.dismissed`), nada deve ser copiado silenciosamente para a área de transferência.
4. **Proteção contra toque duplo no botão de compartilhar:** Múltiplos toques rápidos não devem disparar chamadas concorrentes a `Share.share` enquanto uma operação estiver em curso.
5. **Responsividade extrema e Guidelines WCAG:** Em 320dp com `TextScaler.linear(2.0)`, o botão e o SnackBar devem renderizar sem overflow e cumprir `meetsGuideline(androidTapTargetGuideline)`, `iOSTapTargetGuideline` e `labeledTapTargetGuideline`.

---

### Task 1: Setup de Dependências e Configuração do Pacote

**Files:**
- Modify: `mobile/pubspec.yaml`

**Interfaces:**
- Consumes: Flutter SDK 3.29+, Dart 3.7+
- Produces: `package:share_plus`, `package:url_launcher` disponíveis no projeto.

- [ ] **Step 1: Adicionar dependências `share_plus` e `url_launcher` em `mobile/pubspec.yaml`**
- [ ] **Step 2: Executar instalação das dependências**
  Run: `cd mobile && flutter pub get`
  Expected: Exit code 0, `pubspec.lock` atualizado sem conflitos de versão.
- [ ] **Step 3: Verificar análise estática pós-instalação**
  Run: `cd mobile && flutter analyze`
  Expected: No issues found!
- [ ] **Step 4: Commit da Task 1**
  ```bash
  git add mobile/pubspec.yaml mobile/pubspec.lock
  git commit -m "chore(mobile): adicionar dependencias share_plus e url_launcher"
  ```

---

### Task 2: Validador de URLs e Abridor de Links Externos

**Files:**
- Create: `mobile/lib/core/services/url_validador.dart`
- Create: `mobile/lib/core/services/abridor_link_externo.dart`
- Test: `mobile/test/core/services/url_validador_test.dart`
- Test: `mobile/test/core/services/abridor_link_externo_test.dart`

**Interfaces:**
- Consumes: Dart `Uri`, `package:url_launcher`
- Produces:
  - `class UrlValidador { static Uri? validarHttpHttps(String? url); }`
  - `abstract class AbridorLinkExterno { Future<bool> abrir(String url); }`
  - `class AbridorLinkExternoLauncher implements AbridorLinkExterno { const AbridorLinkExternoLauncher(); }`

- [ ] **Step 1: Escrever testes unitários que falham para `UrlValidador`**
  Arquivo: `mobile/test/core/services/url_validador_test.dart`
  Cobrir: aceitação de `http://aracaju.se.gov.br` e `https://aracaju.se.gov.br/cras`; rejeição de `null`, vazio, `ftp:`, `javascript:`, esquemas desconhecidos, URLs com `userInfo` (`https://admin:123@gov.br`) e hosts sem ponto ou inválidos.
- [ ] **Step 2: Executar teste de `UrlValidador` para confirmar falha**
  Run: `cd mobile && flutter test test/core/services/url_validador_test.dart`
  Expected: FAIL (arquivo não existe).
- [ ] **Step 3: Implementar `UrlValidador` em `mobile/lib/core/services/url_validador.dart`**
  Validar esquema estrito `http`/`https`, host não vazio contendo `.`, e `userInfo.isEmpty`.
- [ ] **Step 4: Executar teste de `UrlValidador` para confirmar aprovação**
  Run: `cd mobile && flutter test test/core/services/url_validador_test.dart`
  Expected: PASS.
- [ ] **Step 5: Escrever testes unitários que falham para `AbridorLinkExternoLauncher`**
  Arquivo: `mobile/test/core/services/abridor_link_externo_test.dart`
  Cobrir: rejeição de URLs inválidas retornando `false` sem invocar launcher; tratamento de exceções de plataforma retornando `false`.
- [ ] **Step 6: Implementar `AbridorLinkExterno` e `AbridorLinkExternoLauncher` em `mobile/lib/core/services/abridor_link_externo.dart`**
  Utilizar `UrlValidador.validarHttpHttps(url)` e `launchUrl(uri, mode: LaunchMode.externalApplication)` com tratamento seguro de exceções.
- [ ] **Step 7: Executar testes de `AbridorLinkExterno`**
  Run: `cd mobile && flutter test test/core/services/abridor_link_externo_test.dart`
  Expected: PASS.
- [ ] **Step 8: Commit da Task 2**
  ```bash
  git add mobile/lib/core/services/url_validador.dart mobile/lib/core/services/abridor_link_externo.dart mobile/test/core/services/url_validador_test.dart mobile/test/core/services/abridor_link_externo_test.dart
  git commit -m "feat(mobile): implementar validador de urls e abridor de links externos"
  ```

---

### Task 3: Formatador Canônico de Texto para Compartilhamento (RN-10)

**Files:**
- Create: `mobile/lib/core/services/compartilhamento_formatter.dart`
- Test: `mobile/test/core/services/compartilhamento_formatter_test.dart`

**Interfaces:**
- Consumes: `DetalheServico`, `DataFormatter`, `UrlValidador`
- Produces:
  - `class CompartilhamentoFormatter { static String formatar(DetalheServico detalhe, { String? webOrigin, bool incluirUrlNoTexto = true }); }`

- [ ] **Step 1: Escrever testes unitários que falham para `CompartilhamentoFormatter`**
  Arquivo: `mobile/test/core/services/compartilhamento_formatter_test.dart`
  Cobrir:
  - Formatação canônica completa com cabeçalho `InformAju — Orientação sobre serviço público`, `Serviço:` e `Órgão:`.
  - Resumo de `explicacao` truncado em fronteira de palavra em até ~220 caracteres com `…`.
  - Referência oficial principal com link sanitizado quando disponível.
  - Alerta resumido do ADR-017 quando houver referências com `ULTIMA_TENTATIVA_FALHOU`, citando os nomes e a data `dd/MM/yyyy`.
  - Omissão de link Web quando `webOrigin` não for fornecida, for inválida, ou apontar para `localhost` / `10.0.2.2`.
  - Inclusão de `{webOrigin}/servicos/{servicoId}` quando houver origem pública válida (`https://informaju.aracaju.se.gov.br`).
  - Nota de limites de orientação presente no encerramento.
  - Garantia estrita de **zero dados pessoais ou termos buscados** (`RN-10`).
- [ ] **Step 2: Executar teste de `CompartilhamentoFormatter` para confirmar falha**
  Run: `cd mobile && flutter test test/core/services/compartilhamento_formatter_test.dart`
  Expected: FAIL (arquivo não existe).
- [ ] **Step 3: Implementar `CompartilhamentoFormatter` em `mobile/lib/core/services/compartilhamento_formatter.dart`**
  Espelhar a lógica harmonizada de `frontend-web/src/utils/compartilharOrientacao.ts`, utilizando `DataFormatter.formatarTimestampIso` e `UrlValidador`.
- [ ] **Step 4: Executar testes de `CompartilhamentoFormatter` para confirmar aprovação**
  Run: `cd mobile && flutter test test/core/services/compartilhamento_formatter_test.dart`
  Expected: PASS.
- [ ] **Step 5: Commit da Task 3**
  ```bash
  git add mobile/lib/core/services/compartilhamento_formatter.dart mobile/test/core/services/compartilhamento_formatter_test.dart
  git commit -m "feat(mobile): implementar formatador canonico de texto para compartilhamento"
  ```

---

### Task 4: Serviço de Compartilhamento com Fallback para Clipboard

**Files:**
- Create: `mobile/lib/core/services/compartilhador_orientacao.dart`
- Test: `mobile/test/core/services/compartilhador_orientacao_test.dart`

**Interfaces:**
- Consumes: `package:share_plus`, `package:flutter/services.dart` (`Clipboard`)
- Produces:
  - `enum StatusCompartilhamento { compartilhado, copiado, cancelado, indisponivel }`
  - `class ResultadoCompartilhamento { final StatusCompartilhamento status; final String? mensagemFeedback; const ResultadoCompartilhamento({required this.status, this.mensagemFeedback}); }`
  - `abstract class CompartilhadorOrientacao { Future<ResultadoCompartilhamento> compartilhar(String texto, { String? assunto, Rect? sharePositionOrigin }); }`
  - `class CompartilhadorOrientacaoNativo implements CompartilhadorOrientacao { ... }`

- [ ] **Step 1: Escrever testes unitários que falham para `CompartilhadorOrientacao`**
  Arquivo: `mobile/test/core/services/compartilhador_orientacao_test.dart`
  Cobrir:
  - Retorno `StatusCompartilhamento.compartilhado` quando `ShareResultStatus.success`.
  - Retorno `StatusCompartilhamento.cancelado` sem acionar cópia para área de transferência quando `ShareResultStatus.dismissed`.
  - Acionamento de fallback de `Clipboard` quando `ShareResultStatus.unavailable` ou erro de plataforma, retornando `StatusCompartilhamento.copiado` com mensagem `'Orientação copiada para a área de transferência.'`.
  - Retorno `StatusCompartilhamento.indisponivel` quando ambos falharem.
- [ ] **Step 2: Executar testes de `CompartilhadorOrientacao` para confirmar falha**
  Run: `cd mobile && flutter test test/core/services/compartilhador_orientacao_test.dart`
  Expected: FAIL.
- [ ] **Step 3: Implementar `compartilhador_orientacao.dart` em `mobile/lib/core/services/compartilhador_orientacao.dart`**
  Implementar classes de resultado, interface abstrata e implementação padrão nativa que interage com `Share.shareWithResult` e `Clipboard.setData`.
- [ ] **Step 4: Executar testes de `CompartilhadorOrientacao` para confirmar aprovação**
  Run: `cd mobile && flutter test test/core/services/compartilhador_orientacao_test.dart`
  Expected: PASS.
- [ ] **Step 5: Commit da Task 4**
  ```bash
  git add mobile/lib/core/services/compartilhador_orientacao.dart mobile/test/core/services/compartilhador_orientacao_test.dart
  git commit -m "feat(mobile): implementar servico de compartilhamento com fallback para clipboard"
  ```

---

### Task 5: Integração em DetalhesServicoScreen (Links Reais, HTTP 400 e Botão Compartilhar)

**Files:**
- Modify: `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Modify: `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes: `AbridorLinkExterno`, `CompartilhadorOrientacao`, `CompartilhamentoFormatter`, `DetalheServico`
- Produces:
  - `DetalhesServicoScreen({ super.key, required this.servicoId, this.apiClient, this.abridorLink, this.compartilhador });`

- [ ] **Step 1: Escrever testes de widget que falham para os novos comportamentos em `detalhes_servico_screen_test.dart`**
  Cobrir:
  - Mapeamento de HTTP 400 (`REQUISICAO_INVALIDA`) para `_EstadoDetalhes.naoEncontrado` com mensagem acolhedora de serviço indisponível e botão Voltar.
  - Abertura de link chamando `AbridorLinkExterno.abrir(url)`.
  - Exibição de `SnackBar` de erro (duração de 6s, botão Fechar) caso `abridorLink.abrir` retorne `false`.
  - Renderização do botão in-flow *"Compartilhar orientação"* posicionado logo abaixo da seção de explicação.
  - Altura mínima do botão de 56dp, largura total e rótulo acessível.
  - Disparo de `compartilhador.compartilhar` com texto canônico formatado por `CompartilhamentoFormatter` e `sharePositionOrigin` calculado a partir do `RenderBox` do botão.
  - Exibição de `SnackBar` acolhedor (`'Orientação copiada para a área de transferência.'`) quando o resultado for `StatusCompartilhamento.copiado`.
  - Ausência de `SnackBar` quando cancelado pelo usuário (`StatusCompartilhamento.cancelado`).
  - Bloqueio contra toque duplo simultâneo (`_compartilhando`).
- [ ] **Step 2: Executar testes de widget para confirmar falha esperada**
  Run: `cd mobile && flutter test test/ui/screens/detalhes_servico_screen_test.dart`
  Expected: FAIL.
- [ ] **Step 3: Implementar as integrações em `mobile/lib/ui/screens/detalhes_servico_screen.dart`**
  - Adicionar parâmetros opcionais `abridorLink` e `compartilhador` no construtor de `DetalhesServicoScreen`.
  - Ajustar o tratamento de erro em `_carregarDetalhes`:
    ```dart
    if (e.statusCode == 404 || e.statusCode == 400) {
      _estado = _EstadoDetalhes.naoEncontrado;
    }
    ```
  - Substituir o corpo de `_abrirLink(String url)` para invocar `_abridorLink.abrir(url)` e disparar `SnackBar` acessível de 6s em caso de retorno `false`.
  - Adicionar método `_compartilharOrientacao()` com trava de duplo toque `_compartilhando`, cálculo do `sharePositionOrigin` via `context.findRenderObject()`, e feedback visual com `SnackBar` nos casos pertinentes.
  - Incluir no widget `_buildCorpo` o botão in-flow *"Compartilhar orientação"* logo após `SecaoExplicacao`, com `minHeight: 56.0`, ícone `Icons.share_outlined`, fonte `18sp` negrito e contraste superior a 4.5:1.
  - Descartar `_focusNodeCompartilhar` no `dispose()`.
- [ ] **Step 4: Executar testes de widget para confirmar aprovação**
  Run: `cd mobile && flutter test test/ui/screens/detalhes_servico_screen_test.dart`
  Expected: PASS.
- [ ] **Step 5: Commit da Task 5**
  ```bash
  git add mobile/lib/ui/screens/detalhes_servico_screen.dart mobile/test/ui/screens/detalhes_servico_screen_test.dart
  git commit -m "feat(mobile): integrar abertura real de links externos e botao compartilhar orientacao"
  ```

---

### Task 6: Verificação Completa, Acessibilidade 50+ e Checkpoint da Release 1

**Files:**
- Modify: `docs/tasks/todo.md`
- Modify: `docs/tasks/plan.md`

**Interfaces:**
- Consumes: Toda a suíte Mobile
- Produces: 100% de conformidade estática e dinâmica para Issue #25.

- [ ] **Step 1: Executar análise estática completa**
  Run: `cd mobile && flutter analyze`
  Expected: `No issues found! (ran in ...s)` com 0 warnings e 0 errors.
- [ ] **Step 2: Executar suíte completa de testes unitários e de widgets**
  Run: `cd mobile && flutter test`
  Expected: 100% dos testes passando sem falhas (incluindo cobertura de 320dp @ 200% e `meetsGuideline`).
- [ ] **Step 3: Atualizar rastreamento em `docs/tasks/todo.md` e `docs/tasks/plan.md`**
  Marcar a Issue #25 como concluída e pronta para PR e revisão de Gabriel Vacirca.
- [ ] **Step 4: Commit de finalização da Issue #25**
  ```bash
  git add docs/tasks/todo.md docs/tasks/plan.md
  git commit -m "docs: atualizar rastreamento da issue 25 mobile compartilhar orientacao"
  ```

---

## Self-Review

- **Spec coverage:** Todos os requisitos de `GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md` (§4), `CT-O2-07`, `CT-O2-08`, `CT-O2-11`, `CT-O2-12` e `CT-O2-15` de `PROPOSTA-CONTRATOS-ONDA-2.md` e `HANDOFF-ONDA-2.md` (§2.1) foram decompostos em 6 tarefas com caminhos exatos, contratos e testes.
- **Step scan:** Cada passo tem um comando verificável inequívoco no terminal (`flutter test`, `flutter analyze`).
- **Type consistency:** Assinaturas harmonizadas com o frontend Web (`CompartilhamentoFormatter`, `UrlValidador`, `AbridorLinkExterno`, `CompartilhadorOrientacao`, `StatusCompartilhamento`).
- **Review Focus:** Rejeição de credenciais em URLs, omissão de `localhost`/`10.0.2.2`, proteção contra cópia em `dismissed`, bloqueio de clique duplo e escala em 320dp @ 200% cobertos com testes específicos.
- **Proportion:** O plano é direto, conciso e focado estritamente na entrega da Issue #25.
