# Plano de Melhorias — PR #19 (Issue #12 Mobile Detalhes & Resiliência 50+)

> **For agentic workers:** Executar tarefa por tarefa via TDD (`red-green-refactor`) e verificar cada etapa antes de avançar. Passos usam checkbox (`- [x]`) para rastreamento.

**Goal:** Endereçar todos os pontos válidos de melhoria do Code Review Pedagógico do PR #19 e as lacunas identificadas na auditoria contra o contrato ADR-021, ADR-017 e `HANDOFF-ONDA-1.md`: imutabilidade real em DTOs, padronização de datas com `package:intl` sem duplicação, escala de texto até 200% em telas estreitas (320dp) sem cortes ou overflows, preservação explícita de scroll com `PageStorageKey`, tratamento de múltiplas fontes com falha, estado neutro `SEM_TENTATIVA` e HTTP 429.

**Architecture:**
1. **`core/formatters/data_formatter.dart`:** Helper central apoiado em `package:intl` (`DateFormat('dd/MM/yyyy', 'pt_BR')`) com inicialização segura para uso em app e testes isolados.
2. **Camada `data/` (`models/` e `datasources/`):** Listas realmente imutáveis (`List.unmodifiable`), getter `referenciasComFalha`, eliminação de duplicação no `CatalogoApiClient` e tratamento explícito de HTTP 429 com suporte opcional a `Retry-After`.
3. **Camada `ui/` (Detalhes e Busca conectada):** Substituição de alturas fixas em botões (`SizedBox(height: ...)` -> `ConstrainedBox(minHeight: ...)`), adaptação em largura estreita + escala 200%, remoção da seta duplicada no botão de retorno, estado neutro `SEM_TENTATIVA`, botões distinguíveis por referência com orientação de navegador externo, e `PageStorageKey` + `ScrollController` para preservação comprovada de rolagem na busca.

**Tech Stack:** Flutter 3.29+ / Dart 3.7+, `http: ^1.3.0`, `intl: ^0.20.2`, `flutter_test`.

**Spec & Review Reference:**
- Parecer do Bot de Code Review Pedagógico no PR #19 (`gh pr view 19 --comments`)
- [docs/design/HANDOFF-ONDA-1.md](../../design/HANDOFF-ONDA-1.md) (Tipografia, escala 200%, retorno, múltiplas referências, 429)
- [docs/design/REVISAO-DETALHES-ONDA-1.md](../../design/REVISAO-DETALHES-ONDA-1.md) (Estados `SEM_TENTATIVA`, múltiplas falhas ADR-017, ações distinguíveis)
- [docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md](../../development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md) (ADR-021)

---

## Avaliação Técnica dos Apontamentos do PR #19

1. **Ordenação e Imutabilidade nos DTOs (`bloco_publicado.dart` e correlatos):** Procedente. O código ordenava uma lista mutável no `factory`; envolver as coleções em `List.unmodifiable` garante imutabilidade real em runtime.
2. **Manipulação de Datas (`_formatarData` vs `package:intl`):** Procedente e reforçado: além de adotar `intl`, havia duplicação literal de `_formatarData` em `AvisoFonteBanner` e `SecaoFontesOficiais`. Centralizar em `DataFormatter` com inicialização segura de `pt_BR` resolve os dois problemas.
3. **Acessibilidade 50+ e Escala 200%:** Procedente com achados reais no código: botões em `DetalhesServicoScreen`, `FeedbackDetalhes`, `SecaoFontesOficiais`, `CardServico`, `CampoBusca`, `FeedbackBusca` e `PaginacaoBusca` usavam `SizedBox(height: ...)` fixo (que corta texto em 200%), além de `Row`s sem `Flexible`/`Wrap` em `CabecalhoAcesso`, `PaginacaoBusca` e `SecaoExplicacao`.
4. **Botão Voltar, Seta Duplicada e `PageStorageKey`:** Procedente. `BuscaServicosScreen` não tinha `PageStorageKey` no `SingleChildScrollView` nem teste de preservação de offset de scroll; `DetalhesServicoScreen` exibia `Icon(Icons.arrow_back)` somado a `'← Voltar aos resultados'` (seta dupla).
5. **Alerta de "Diff Truncado" do Plano Anterior (`2026-11-09-issue-12-mobile-detalhes.md`):** Falso positivo causado pelo corte de 50 KB em `.github/scripts/ai-code-review.js` (`diff.slice(0, 50000)`). O plano anterior possui 2.404 linhas e está íntegro no repositório (apenas corrigiremos 2 caracteres de escape na seção de conclusão).

---

### Task 1: Padronizar Formatação de Datas com `package:intl` (`DataFormatter`)

**Files:**
- Modify: `mobile/pubspec.yaml`, `mobile/pubspec.lock`
- Create: `mobile/lib/core/formatters/data_formatter.dart`
- Modify: `mobile/lib/main.dart`
- Test: `mobile/test/core/formatters/data_formatter_test.dart`

**Interfaces:**
- Produces: `DataFormatter.inicializar()` (`Future<void>`) e `DataFormatter.formatarDataCurta(String iso)` (`String`).

- [x] **Step 1: Adicionar `package:intl` ao projeto Flutter**
  - Executar: `cd mobile; flutter pub add intl`
  - Esperado: `intl` adicionado ao `pubspec.yaml` e `pubspec.lock` atualizado com exit code 0.

- [x] **Step 2: Escrever o teste unitário que falha (`data_formatter_test.dart`)**
  - Testar formatação de ISO completo UTC (`'2026-10-14T10:00:00Z'` -> `'14/10/2026'`), data simples ISO (`'2026-10-01'` -> `'01/10/2026'`), string vazia (`''` -> `''`) e texto não parseável (`'14/10/2026'` -> `'14/10/2026'`), sem exigir setup manual externo.

- [x] **Step 3: Rodar teste para confirmar falha esperada**
  - Executar: `cd mobile; flutter test test/core/formatters/data_formatter_test.dart`
  - Esperado: FAIL (arquivo `data_formatter.dart` ainda não existe).

- [x] **Step 4: Implementar `DataFormatter` e inicializar em `main.dart`**
  - Em `data_formatter.dart`: garantir inicialização segura de símbolos `pt_BR` via `initializeDateFormatting('pt_BR')` (checando `!DateFormat.localeExists('pt_BR')`), `DateTime.tryParse(valor.trim())`, e `DateFormat('dd/MM/yyyy', 'pt_BR').format(data.isUtc ? data.toLocal() : data)`.
  - Em `main.dart`: tornar `main()` `Future<void>` assíncrono chamando `await DataFormatter.inicializar();` antes de `runApp(...)`.

- [x] **Step 5: Rodar teste unitário e verificar aprovação**
  - Executar: `cd mobile; flutter test test/core/formatters/data_formatter_test.dart`
  - Esperado: PASS.

---

### Task 2: Imutabilidade Real nas Listas dos DTOs e Suporte a Múltiplas Fontes com Falha

**Files:**
- Modify: `mobile/lib/data/models/bloco_publicado.dart`
- Modify: `mobile/lib/data/models/referencia_publica.dart`
- Modify: `mobile/lib/data/models/detalhe_servico.dart`
- Modify: `mobile/lib/data/models/resultado_busca.dart`
- Test: `mobile/test/data/models/detalhe_servico_test.dart`

**Interfaces:**
- Produces: listas `List.unmodifiable` nos `fromJson` e getter `List<ReferenciaPublica> get referenciasComFalha` em `DetalheServico` (preservando `referenciaComFalha` ou atualizando consumidores na Task 4).

- [x] **Step 1: Expandir testes em `detalhe_servico_test.dart` (TDD Red)**
  - Adicionar casos: ordenação de `BlocoPublicado` quando `ordem` chega `[3, 1, 2]`, verificação de `throwsUnsupportedError` ao tentar `.add(...)`/`.clear()` em `detalhe.referencias`, `detalhe.blocos`, `bloco.itens`, `item.referenciaIds`, `ref.camposSustentados`, e retorno de múltiplas referências em `detalhe.referenciasComFalha`.

- [x] **Step 2: Rodar testes para confirmar falha esperada**
  - Executar: `cd mobile; flutter test test/data/models/detalhe_servico_test.dart`
  - Esperado: FAIL.

- [x] **Step 3: Aplicar `List.unmodifiable(...)` e `referenciasComFalha` nos DTOs**
  - Atualizar `ItemPublicado.fromJson`, `BlocoPublicado.fromJson`, `ReferenciaPublica.fromJson`, `DetalheServico.fromJson` e `ResultadoBusca.fromJson`.
  - Expor `List<ReferenciaPublica> get referenciasComFalha => List.unmodifiable(referencias.where((ref) => ref.verificacao.temFalha));` mantendo `referenciaComFalha` compatível com `.firstOrNull` / loop seguro.

- [x] **Step 4: Rodar testes dos modelos e verificar passagem**
  - Executar: `cd mobile; flutter test test/data/models/`
  - Esperado: PASS.

---

### Task 3: Desduplicação e Tratamento Explícito de HTTP 429 (`Retry-After`) no `CatalogoApiClient`

**Files:**
- Modify: `mobile/lib/data/datasources/catalogo_api_client.dart`
- Test: `mobile/test/data/datasources/catalogo_api_client_test.dart`

**Interfaces:**
- Consumes: `http.Client`.
- Produces: helper privado `_executarGet<T>` unificado em `CatalogoApiClient` e mapeamento humano de HTTP `429` (com leitura segura de `Retry-After` numérico quando presente).

- [x] **Step 1: Adicionar testes para 429 (com e sem `Retry-After`) e erro de rede em `catalogo_api_client_test.dart`**
  - Testar `obterDetalhesServico` retornando `429` sem header -> `CatalogoApiException(statusCode: 429)` orientando aguardar sem inventar prazo.
  - Testar `obterDetalhesServico` retornando `429` com `Retry-After: 30` -> inclui orientação com `30 segundos`.
  - Testar `obterDetalhesServico` lançando `http.ClientException` / `SocketException` -> mensagem acolhedora sem termos técnicos expostos.

- [x] **Step 2: Rodar teste para confirmar falha esperada**
  - Executar: `cd mobile; flutter test test/data/datasources/catalogo_api_client_test.dart`
  - Esperado: FAIL.

- [x] **Step 3: Extrair `_executarGet` e implementar tratamento dedicado de 429**
  - Refatorar `buscarServicos` e `obterDetalhesServico` em `catalogo_api_client.dart` para compartilhar parsing de erros, timeout de 5s e exceções de rede sem duplicação.

- [x] **Step 4: Rodar testes de datasource**
  - Executar: `cd mobile; flutter test test/data/datasources/catalogo_api_client_test.dart`
  - Esperado: PASS.

---

### Task 4: Melhorias de Paridade Contratual, DRY e Escala 200% nos Widgets de Detalhes

**Files:**
- Modify: `mobile/lib/ui/widgets/detalhes/aviso_fonte_banner.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/secao_fontes_oficiais.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/secao_explicacao.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/feedback_detalhes.dart`
- Test: `mobile/test/ui/widgets/detalhes/aviso_fonte_banner_test.dart`, `secao_fontes_oficiais_test.dart`, `secao_explicacao_test.dart`, `feedback_detalhes_test.dart`

**Interfaces:**
- Consumes: `DataFormatter.formatarDataCurta`, `DetalheServico.referenciasComFalha`.
- Produces: widgets sem alturas fixas em texto/botões, suporte a múltiplas fontes afetadas, estado `SEM_TENTATIVA`, rótulos distinguíveis por fonte com indicação de navegador do aparelho.

- [x] **Step 1: Atualizar e expandir testes dos widgets de detalhes (TDD Red)**
  - `aviso_fonte_banner_test.dart`: testar lista com múltiplas fontes afetadas e renderização a `320px` + `TextScaler.linear(2.0)` sem exceção.
  - `secao_fontes_oficiais_test.dart`: testar estado `SEM_TENTATIVA` (`'Ainda não há consulta registrada a esta fonte.'`), botões distinguíveis (`'Consultar ${ref.nome}'`), aviso `'Abre no navegador do aparelho.'` e escala 200% em `320px`.
  - `secao_explicacao_test.dart` e `feedback_detalhes_test.dart`: testar omissão de `"Para quem é?"` vazio e escala 200% em `320px` sem `RenderFlex overflow` ou corte.

- [x] **Step 2: Rodar suíte de widgets de detalhes para confirmar falha**
  - Executar: `cd mobile; flutter test test/ui/widgets/detalhes/`
  - Esperado: FAIL.

- [x] **Step 3: Refatorar os 5 widgets de detalhes aplicando DRY, `DataFormatter` e `ConstrainedBox`**
  - Aplicar `DataFormatter.formatarDataCurta` em `AvisoFonteBanner` e `SecaoFontesOficiais`.
  - Suportar `List<ReferenciaPublica> referenciasAfetadas` em `AvisoFonteBanner`.
  - Adicionar `SEM_TENTATIVA`, botões `Consultar ${ref.nome}`, `'Abre no navegador do aparelho.'` e `ConstrainedBox(minHeight: 48.0)` em `SecaoFontesOficiais`.
  - Extrair `_buildCardTexto` e envolver badge em `Flexible` no `SecaoExplicacao`; extrair `_renderItemComIcone` no `BlocoConteudo`; trocar `SizedBox` fixos por `ConstrainedBox(minHeight: ...)` no `FeedbackDetalhes`.

- [x] **Step 4: Rodar testes dos widgets de detalhes**
  - Executar: `cd mobile; flutter test test/ui/widgets/detalhes/`
  - Esperado: PASS.

---

### Task 5: Acessibilidade 200% na Busca/Cabeçalho/Paginação, Botão Voltar Limpo e `PageStorageKey`

**Files:**
- Modify: `mobile/lib/ui/widgets/cabecalho_acesso.dart`, `paginacao_busca.dart`, `card_servico.dart`, `campo_busca.dart`, `feedback_busca.dart`
- Modify: `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Modify: `mobile/lib/ui/screens/busca_servicos_screen.dart`
- Test: `mobile/test/ui/screens/detalhes_servico_screen_test.dart`, `busca_servicos_screen_test.dart`, e testes de widgets afetados se aplicável.

**Interfaces:**
- Produces: telas resilientes em `320px` @ `200%` text scaling, botão de retorno sem seta dupla (`Icons.arrow_back` + `'Voltar aos resultados'` + `Semantics`), e preservação comprovada do offset de rolagem via `PageStorageKey`.

- [x] **Step 1: Atualizar e expandir testes de telas para escala 200% e preservação de scroll (TDD Red)**
  - Em `detalhes_servico_screen_test.dart`: atualizar busca pelo texto `'Voltar aos resultados'` (sem seta duplicada), testar múltiplas fontes com falha no banner e renderização completa em `320px` + `TextScaler.linear(2.0)`.
  - Em `busca_servicos_screen_test.dart`: adicionar teste com lista longa + paginação (página 2), rolar a tela (`offset > 0`), abrir `DetalhesServicoScreen`, retornar por `'Voltar aos resultados'` e verificar preservação de **termo**, **página 2**, **resultados** e **offset do scroll**, além de teste de `320px` + `TextScaler.linear(2.0)` sem `takeException()`.

- [x] **Step 2: Rodar testes das telas para confirmar falha**
  - Executar: `cd mobile; flutter test test/ui/screens/`
  - Esperado: FAIL.

- [x] **Step 3: Aplicar responsividade, `ConstrainedBox`, `PageStorageKey` e botão voltar limpo**
  - Trocar `SizedBox(height: ...)` fixos por `ConstrainedBox(minHeight: ...)` e adaptar `CabecalhoAcesso` e `PaginacaoBusca` com `Wrap` para larguras estreitas em `200%`.
  - Adicionar `Semantics(button: true, label: 'Ver detalhes do serviço: ${servico.nome}')` no botão do `CardServico`.
  - Em `DetalhesServicoScreen`: remover o caractere `'← '` duplicado do `TextButton.icon`, envolver com `Semantics` e `ConstrainedBox(minHeight: 48.0)`, passar `detalhe.referenciasComFalha` para `AvisoFonteBanner`.
  - Em `BuscaServicosScreen`: adicionar `ScrollController` gerenciado e `key: const PageStorageKey<String>('busca_servicos_scroll')` no `SingleChildScrollView`.

- [x] **Step 4: Rodar suíte completa de testes das telas e widgets**
  - Executar: `cd mobile; flutter test`
  - Esperado: PASS (100% dos testes passando).

---

### Task 6: Correção Documental Pontual, Verificação Final e Atualização do PR #19

**Files:**
- Modify: `docs/superpowers/plans/2026-11-09-issue-12-mobile-detalhes.md` (corrigir caracteres `\t`/`\f` na seção de conclusão)
- Modify: `docs/tasks/todo.md`, `AI-START-HERE.md`, `README.md`, `AGENTS.md` (atualizar contagem exata de testes se ampliada)
- Verify: `mobile/` (`flutter analyze` e `flutter test`), `git push` e checks do GitHub Actions no PR #19.

- [x] **Step 1: Executar `flutter analyze` e `flutter test` completos**
  - Esperado: `No issues found!` e 100% dos testes aprovados.

- [x] **Step 2: Atualizar checkboxes deste plano e corrigir typos de escape no plano anterior / contagem nos docs**

- [x] **Step 3: Commitar mudanças atômicas e enviar para o PR #19 (`git push`)**

- [x] **Step 4: Conferir `gh pr checks 19` e resposta de revisão no PR**
  - Garantir os 4 checks verdes após a atualização da branch.

---

## Verificação Final Executada (10/11/2026)

- `cd mobile; flutter analyze` -> `No issues found!`
- `cd mobile; flutter test` -> `46/46 All tests passed!`
- Commits atômicos enviados para o PR #19 (`feature/issue-12-mobile-detalhes`).
