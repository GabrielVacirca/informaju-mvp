# Issue #41: Mobile — Controles de Tamanho de Texto, Destaque de Data e Descoberta Assistida em Flutter (`O4-03`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar no aplicativo Mobile em Flutter (`mobile/`) o seletor acessível de escala tipográfica (`A-`, `A`, `A+`) persistido via `shared_preferences` (`MVP-10`), o badge acolhedor de data de atualização e frescor nos cards e nos detalhes do serviço (`MVP-09`), e a descoberta assistida por necessidade em linguagem natural consumindo `POST /api/v1/servicos/busca-necessidade` com transparência de IA e suporte a `FALLBACK_TEXTUAL` (`MVP-11`).

**Architecture:** Evolução incremental em camadas desacopladas, preservando 100% de retrocompatibilidade com os 97 testes Flutter das Ondas 1–3:
1. **Camada de Dados (`mobile/lib/data/`):** Novos modelos imutáveis (`OrigemBuscaNecessidade`, `ServicoRecomendado`, `NecessidadeBuscaResponse`), extensão retrocompatível de `ServicoResumo` e `DetalheServico` com `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao`, e novo método `buscarPorNecessidade` em `CatalogoApiClient` desembrulhando `ApiResponse<NecessidadeBuscaResponse>`.
2. **Camada de Tema e Estado (`mobile/lib/core/theme/` e `mobile/lib/core/formatters/`):** `EscalaTextoNotifier` (`ChangeNotifier`) + `EscalaTextoScope` (`InheritedNotifier`) com persistência defensiva em `shared_preferences` (chave `'informaju_escala_fonte'`) e aplicação global via `MediaQuery.copyWith(textScaler: ...)` em `InformAjuApp`, além de `DataFormatter.formatarDataPorExtenso` via `package:intl`.
3. **Camada de UI (`mobile/lib/ui/`):** Widgets focados e reutilizáveis — `SeletorFonteWidget` (alvos $\ge 56\text{dp}$ integrado em `CabecalhoAcesso`), `BadgeDataAtualizacao` (integrado em `CardServico`, `SecaoExplicacao` e cards recomendados) e `PainelBuscaNecessidade` (integrado em `BuscaServicosScreen` com alternância entre busca por palavra-chave e relato de necessidade preservando estado ao navegar para `DetalhesServicoScreen`).

**Tech Stack:** Flutter 3.29+ (ambiente atual 3.41.6), Dart 3.7+, `http: ^1.3.0`, `intl: ^0.20.3`, `shared_preferences: ^2.3.5`, `flutter_test`, `flutter analyze`.

**Spec:**
- `docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md` (v1.0.0 — especificação principal)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md` (v1.0.0 — contrato REST entregue no PR #42)
- `docs/design/HANDOFF-ONDA-4.md` (v0.1.0 — tokens visuais, hierarquia e semântica)
- `docs/tasks/ISSUES-ONDA-4.md` (§3 — Issue #41 `O4-03`)
- `.agent/skills/acessibilidade-50-mais/SKILL.md`

---

## Global Constraints

- **Reconciliação explícita de escala de fonte (`MVP-10`):** Adota-se a escala consolidada em `GUIA-FEATURE-06` v1.0.0 (§3.2 e §3.3) e entregue na Web (PR #43): três níveis `padrao` (`1.0x` / `'Padrão (100%)'`), `media` (`1.15x` / `'Médio (115%)'`) e `grande` (`1.30x` / `'Grande (130%)'`), persistidos sob a chave `'informaju_escala_fonte'` em `shared_preferences`. *(Observação para aprovação: `PROPOSTA-CONTRATOS-ONDA-4` §5 e `HANDOFF-ONDA-4` v0.1.0 traziam `100%/125%/150%`; manter `1.0x/1.15x/1.30x` garante paridade exata entre Web e Mobile.)*
- **Composição segura com o `TextScaler` do Sistema Operacional:** Em `InformAjuApp`, o fator escolhido pelo usuário compõe com o fator atual do SO via `(mediaQuery.textScaler.scale(1.0) * notifier.fatorEscala).clamp(1.0, 2.6)` em `TextScaler.linear(...)` — quando o SO está em `1.0`, aplica exatamente `1.0x` / `1.15x` / `1.30x`; quando o SO já usa fonte ampliada, nunca reduz a fonte do usuário.
- **Dependência externa única adicionada:** Apenas `shared_preferences: ^2.3.5` (explicitamente exigida em `GUIA-FEATURE-06` §3.3, `PROPOSTA-CONTRATOS-ONDA-4` §5 e `ISSUES-ONDA-4.md` §3). Nenhuma biblioteca de gerenciamento de estado adicional (`provider`/`riverpod`) — usar `ChangeNotifier` + `InheritedNotifier` do Flutter SDK.
- **Contrato real do Backend (PR #42 / `ServicoController.java`):** `POST /api/v1/servicos/busca-necessidade` recebe `{ "descricaoNecessidade": "..." }` (3 a 500 chars) e devolve HTTP 200 no envelope `{ "success": true, "data": { "termoOriginal", "termoInterpretado", "orientacaoGeral", "servicosRecomendados", "avisoTransparencia", "origem" }, "message", "timestamp" }`. Timeout do cliente para este endpoint: **10 segundos** (acomoda timeout interno de 4s da Gemini + fallback `pg_trgm`).
- **Retrocompatibilidade estrita (ADR-021):** `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` em `ServicoResumo` e `DetalheServico` (e opcionalmente em `ServicoRecomendado`) são anuláveis (`String?`, `int?`). `CabecalhoAcesso` renderiza `SeletorFonteWidget` apenas quando houver `EscalaTextoScope` ancestral (ou `notifier` injetado), preservando 100% dos 97 testes existentes.
- **Governança de IA e Transparência (RN-06 / ADR-029):** Exibir sempre o aviso de transparência no rodapé dos resultados de necessidade; quando `origem == OrigemBuscaNecessidade.fallbackTextual` (ou valor desconhecido degradado defensivamente para `fallbackTextual`), exibir faixa calma explícita indicando busca direta no catálogo oficial de Aracaju.
- **Acessibilidade 50+ e WCAG AA:**
  - Alvos de toque $\ge 56\text{dp}$ nos botões do `SeletorFonteWidget`, alternador de modo de busca, botão `"Buscar orientação"`, `"Tentar novamente"` e `"Ver detalhes do serviço"` nos cards recomendados (`CT-O4-10`).
  - Nunca usar `MergeSemantics` envolvendo cards que contenham botões interativos; usar `Semantics(header: true)` em cabeçalhos de seção e nomes de serviço; ícones decorativos com `excludeFromSemantics: true`.
  - Resiliência total em viewport estreita `320x640` com `TextScaler.linear(2.0)` sem `RenderFlex overflow` e atendendo `androidTapTargetGuideline` (`meetsGuideline`).
  - Zero jargão técnico em mensagens exibidas ao usuário.

---

## Review Focus

1. **`SharedPreferences` corrompido (ex.: `"gigante"`, `""`) ou lançando `Exception` de I/O na leitura/escrita:** `EscalaTextoNotifier` não pode lançar exceção na inicialização nem ao trocar escala; deve operar em memória com fallback silencioso para `NivelEscalaTexto.padrao` (Task 2).
2. **Erros HTTP 400/422, HTTP 429 (com e sem `Retry-After`), HTTP 500, `TimeoutException`, falha de rede ou envelope JSON com `success: false` / `data: null` em `POST /api/v1/servicos/busca-necessidade`:** `CatalogoApiClient.buscarPorNecessidade` deve lançar `CatalogoApiException` com mensagem acolhedora em português, e `PainelBuscaNecessidade` deve preservar o texto digitado e oferecer botão `"Tentar novamente"` de 56dp (Task 1, Task 5).
3. **Campos temporais ausentes, nulos, só espaços ou data ISO malformada (`dataAtualizacaoFormatada: null`, `publicadaEm: "data-invalida"`, `rotuloAtualizacao: "   "`):** `BadgeDataAtualizacao` não pode exibir texto quebrado nem ocupar espaço vertical vazio — deve renderizar `SizedBox.shrink()` (Task 4).
4. **Relato vazio, só espaços/pontuação (`"   "`, `"..."`), curto (< 3 caracteres alfanuméricos) ou acima de 500 caracteres:** `PainelBuscaNecessidade` deve bloquear o envio antes da chamada HTTP, exibir erro acessível de alto contraste (`AppTheme.alertForeground`) e manter o foco no campo (Task 5).
5. **Overflow e alvos de toque em tela `320x640` com zoom `200%` (`TextScaler.linear(2.0)`) e navegação Necessidade -> Detalhes -> Voltar:** `SeletorFonteWidget`, `BadgeDataAtualizacao`, `PainelBuscaNecessidade` e `BuscaServicosScreen` não podem causar `RenderFlex overflow`, devem passar em `meetsGuideline(androidTapTargetGuideline)` e preservar relato/recomendações ao retornar da tela de detalhes (Task 3, Task 4, Task 5, Task 6).

---

## File Structure

```text
mobile/
├── pubspec.yaml                                                     # [Modify] Adicionar shared_preferences: ^2.3.5
├── lib/
│   ├── main.dart                                                    # [Modify] Inicializar EscalaTextoNotifier, envolver com EscalaTextoScope e aplicar TextScaler no MaterialApp.builder
│   ├── core/
│   │   ├── theme.dart                                               # [Modify] Adicionar tokens visuais da Onda 4 (controlSurface, controlBorder, badgeNeutralBg, badgeNeutralText, orientacaoBorder)
│   │   ├── theme/
│   │   │   └── escala_texto_notifier.dart                           # [Create] NivelEscalaTexto, ArmazenamentoEscala, ArmazenamentoEscalaPrefs, EscalaTextoNotifier, EscalaTextoScope
│   │   └── formatters/
│   │       └── data_formatter.dart                                  # [Modify] Adicionar formatarDataPorExtenso(String? iso)
│   ├── data/
│   │   ├── models/
│   │   │   ├── necessidade_busca.dart                               # [Create] OrigemBuscaNecessidade, ServicoRecomendado, NecessidadeBuscaResponse
│   │   │   ├── servico_resumo.dart                                  # [Modify] Campos opcionais dataAtualizacaoFormatada, diasDesdeAtualizacao, rotuloAtualizacao
│   │   │   └── detalhe_servico.dart                                 # [Modify] Campos opcionais dataAtualizacaoFormatada, diasDesdeAtualizacao, rotuloAtualizacao
│   │   └── datasources/
│   │       └── catalogo_api_client.dart                             # [Modify] Método buscarPorNecessidade(String descricaoNecessidade) (POST + envelope + timeout 10s)
│   └── ui/
│       ├── widgets/
│       │   ├── common/
│       │   │   ├── seletor_fonte_widget.dart                        # [Create] Controles A- / A / A+ (>= 56dp), indicador textual, Semantics e layout Wrap 320dp
│       │   │   └── badge_data_atualizacao.dart                      # [Create] Ícone calendário decorativo + data formatada + pill de frescor
│       │   ├── busca/
│       │   │   └── painel_busca_necessidade.dart                    # [Create] Formulário multiline, validação, loading/erro, orientação IA, banner FALLBACK_TEXTUAL, cards e aviso de transparência
│       │   ├── cabecalho_acesso.dart                                # [Modify] Integrar SeletorFonteWidget quando EscalaTextoScope estiver na árvore
│       │   ├── card_servico.dart                                    # [Modify] Exibir BadgeDataAtualizacao no card de resultado
│       │   └── detalhes/
│       │       └── secao_explicacao.dart                            # [Modify] Exibir BadgeDataAtualizacao logo abaixo do órgão responsável
│       └── screens/
│           └── busca_servicos_screen.dart                           # [Modify] Alternância ModoBusca (palavraChave / necessidade), preservação de estado e navegação para DetalhesServicoScreen
└── test/
    ├── widget_test.dart                                             # [Modify] Smoke test + propagação real de escala no InformAjuApp (CT-O4-09)
    ├── core/
    │   ├── theme_test.dart                                          # [Modify] Verificar tokens Onda 4
    │   ├── theme/
    │   │   └── escala_texto_notifier_test.dart                      # [Create] Testes de estado, limites, persistência SharedPreferences, dados corrompidos e erro de I/O
    │   └── formatters/
    │       └── data_formatter_test.dart                             # [Modify] Testes de formatarDataPorExtenso (válido, nulo, vazio, inválido)
    ├── data/
    │   ├── models/
    │   │   ├── necessidade_busca_test.dart                          # [Create] Testes de OrigemBuscaNecessidade, ServicoRecomendado e NecessidadeBuscaResponse (incluindo imutabilidade)
    │   │   ├── servico_resumo_test.dart                             # [Modify] Testes dos novos campos temporais Onda 4 (presentes e ausentes)
    │   │   └── detalhe_servico_test.dart                            # [Modify] Testes dos novos campos temporais Onda 4 (presentes e ausentes)
    │   └── datasources/
    │       └── catalogo_api_client_test.dart                        # [Modify] Testes de buscarPorNecessidade (GEMINI_AI, FALLBACK_TEXTUAL, 400, 429, 500, timeout, envelope inválido)
    └── ui/
        ├── widgets/
        │   ├── common/
        │   │   ├── seletor_fonte_widget_test.dart                   # [Create] Testes de interação, limites, Semantics, alvos >= 56dp e 320dp @ 200% (CT-O4-09, CT-O4-10)
        │   │   └── badge_data_atualizacao_test.dart                 # [Create] Testes de data backend, fallback publicadaEm, rótulos, nulos/inválidos e 320dp @ 200%
        │   ├── busca/
        │   │   └── painel_busca_necessidade_test.dart               # [Create] Testes de validação, loading, IA, FALLBACK_TEXTUAL, lista vazia, erro/retry, badge de frescor e 320dp @ 200% (CT-O4-11)
        │   ├── cabecalho_acesso_test.dart                           # [Modify] Garantir retrocompatibilidade sem Scope e exibição do seletor com Scope
        │   ├── card_servico_test.dart                               # [Modify] Verificar BadgeDataAtualizacao no CardServico
        │   └── detalhes/
        │       └── secao_explicacao_test.dart                       # [Modify] Verificar BadgeDataAtualizacao abaixo do órgão
        └── screens/
            ├── busca_servicos_screen_test.dart                      # [Modify] Testes de alternância de modo, busca por necessidade, navegação para detalhes e preservação de estado
            └── detalhes_servico_screen_test.dart                    # [Modify] Verificar BadgeDataAtualizacao convivendo com AvisoFonteBanner (ADR-017)
```

---

## Pré-requisito de Baseline

Antes da Task 1, confirmar que o ambiente Flutter e os 97 testes atuais passam limpos:

```powershell
cd mobile; flutter analyze; flutter test
```
Expected: `No issues found!` e `All tests passed!` (97 testes).

---

## Task Decomposition

### Task 1: Modelos Dart da Onda 4 e Cliente HTTP `buscarPorNecessidade`

**Files:**
- Create: `mobile/lib/data/models/necessidade_busca.dart`
- Modify: `mobile/lib/data/models/servico_resumo.dart:1-49`
- Modify: `mobile/lib/data/models/detalhe_servico.dart:1-144`
- Modify: `mobile/lib/data/datasources/catalogo_api_client.dart:1-197`
- Create: `mobile/test/data/models/necessidade_busca_test.dart`
- Modify: `mobile/test/data/models/servico_resumo_test.dart`
- Modify: `mobile/test/data/models/detalhe_servico_test.dart`
- Modify: `mobile/test/data/datasources/catalogo_api_client_test.dart`

**Interfaces:**
- Consumes: `CatalogoApiException`, `_client`, `baseUrl`, `_resolverMensagem429` em `CatalogoApiClient`.
- Produces:
  - Em `mobile/lib/data/models/necessidade_busca.dart`:
    - `enum OrigemBuscaNecessidade { geminiAi, fallbackTextual; static OrigemBuscaNecessidade fromString(String? valor); String toApiString(); }`
    - `class ServicoRecomendado`: `const ServicoRecomendado({required String id, required String nome, required String explicacaoBreve, required String orgaoNome, required String orgaoEsfera, required String motivoRecomendacao, String? publicadaEm, String? dataAtualizacaoFormatada, int? diasDesdeAtualizacao, String? rotuloAtualizacao})`, `factory ServicoRecomendado.fromJson(Map<String, dynamic> json)`, `Map<String, dynamic> toJson()`.
    - `class NecessidadeBuscaResponse`: `const NecessidadeBuscaResponse({required String termoOriginal, required String termoInterpretado, required String orientacaoGeral, required List<ServicoRecomendado> servicosRecomendados, required String avisoTransparencia, required OrigemBuscaNecessidade origem})`, `bool get isFallbackTextual`, `factory NecessidadeBuscaResponse.fromJson(Map<String, dynamic> json)`, `Map<String, dynamic> toJson()`.
  - Em `mobile/lib/data/models/servico_resumo.dart` e `mobile/lib/data/models/detalhe_servico.dart`:
    - Campos opcionais retrocompatíveis: `final String? dataAtualizacaoFormatada;`, `final int? diasDesdeAtualizacao;`, `final String? rotuloAtualizacao;` (preservados em `fromJson` e `toJson`).
  - Em `mobile/lib/data/datasources/catalogo_api_client.dart`:
    - `Future<NecessidadeBuscaResponse> buscarPorNecessidade(String descricaoNecessidade)`

- [ ] **Step 1: Escrever testes que falham para os modelos e o cliente HTTP**

Criar `mobile/test/data/models/necessidade_busca_test.dart` testando:
```dart
test('OrigemBuscaNecessidade.fromString deve mapear GEMINI_AI e degradar desconhecido para fallbackTextual', () {
  expect(OrigemBuscaNecessidade.fromString('GEMINI_AI'), OrigemBuscaNecessidade.geminiAi);
  expect(OrigemBuscaNecessidade.fromString('gemini_ai'), OrigemBuscaNecessidade.geminiAi);
  expect(OrigemBuscaNecessidade.fromString('FALLBACK_TEXTUAL'), OrigemBuscaNecessidade.fallbackTextual);
  expect(OrigemBuscaNecessidade.fromString('OUTRA_COISA'), OrigemBuscaNecessidade.fallbackTextual);
  expect(OrigemBuscaNecessidade.fromString(null), OrigemBuscaNecessidade.fallbackTextual);
});

test('NecessidadeBuscaResponse.fromJson deve desserializar payload GEMINI_AI e tornar lista imutável', () {
  final resp = NecessidadeBuscaResponse.fromJson({
    'termoOriginal': 'remédio de pressão',
    'termoInterpretado': 'medicamentos hipertensão',
    'orientacaoGeral': 'Procure a UBS do seu bairro.',
    'servicosRecomendados': [
      {
        'id': 'srv-farmacia-01',
        'nome': 'Farmácia Básica',
        'explicacaoBreve': 'Medicamentos gratuitos nas UBS.',
        'orgaoNome': 'SMS',
        'orgaoEsfera': 'MUNICIPAL',
        'motivoRecomendacao': 'Dispensação gratuita para hipertensão.',
        'dataAtualizacaoFormatada': '20 de outubro de 2026',
        'diasDesdeAtualizacao': 28,
        'rotuloAtualizacao': 'Atualizado recentemente',
      },
    ],
    'avisoTransparencia': 'Sugerido com apoio de IA.',
    'origem': 'GEMINI_AI',
  });
  expect(resp.origem, OrigemBuscaNecessidade.geminiAi);
  expect(resp.isFallbackTextual, isFalse);
  expect(resp.servicosRecomendados.single.id, 'srv-farmacia-01');
  expect(resp.servicosRecomendados.single.dataAtualizacaoFormatada, '20 de outubro de 2026');
  expect(() => resp.servicosRecomendados.clear(), throwsUnsupportedError);
});
```
Adicionar em `servico_resumo_test.dart` e `detalhe_servico_test.dart` testes verificando desserialização/serialização de `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` quando presentes e `null` quando ausentes.

Adicionar em `catalogo_api_client_test.dart` testes para `buscarPorNecessidade`:
- HTTP 200 com envelope `{success: true, data: {...}}` (`GEMINI_AI` e `FALLBACK_TEXTUAL`), validando método `POST`, path `/api/v1/servicos/busca-necessidade`, header `Content-Type` JSON e corpo `{"descricaoNecessidade": "..."}`.
- Entrada vazia (`"   "`) lança `CatalogoApiException` (`statusCode: 400`, `code: 'REQUISICAO_INVALIDA'`) sem efetuar chamada HTTP.
- HTTP 400 com `error.message` propaga mensagem amigável; HTTP 429 com `Retry-After` respeita mensagem de espera; HTTP 500 e envelope inválido (`success: false` ou `data: null`) lançam `CatalogoApiException` sem jargão técnico.

- [ ] **Step 2: Rodar os testes para confirmar que falham**

Run:
```powershell
cd mobile; flutter test test/data/models/necessidade_busca_test.dart test/data/models/servico_resumo_test.dart test/data/models/detalhe_servico_test.dart test/data/datasources/catalogo_api_client_test.dart
```
Expected: FAIL (arquivo `necessidade_busca.dart`, campos temporais e método `buscarPorNecessidade` ainda não existem).

- [ ] **Step 3: Implementar os modelos Dart e `CatalogoApiClient.buscarPorNecessidade`**

1. Criar `mobile/lib/data/models/necessidade_busca.dart` com `OrigemBuscaNecessidade`, `ServicoRecomendado` e `NecessidadeBuscaResponse` usando `List<ServicoRecomendado>.unmodifiable(...)` em `fromJson` e parsing defensivo (`as num?` -> `.toInt()`).
2. Atualizar `mobile/lib/data/models/servico_resumo.dart` e `mobile/lib/data/models/detalhe_servico.dart` adicionando `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` como opcionais no construtor `const`, `fromJson` e `toJson`.
3. Atualizar `mobile/lib/data/datasources/catalogo_api_client.dart` adicionando `buscarPorNecessidade(String descricaoNecessidade)` com timeout de 10s, envio de `POST` para `Uri.parse('$baseUrl/servicos/busca-necessidade')`, validação de `envelope['success'] == true && envelope['data'] is Map<String, dynamic>`, e tratamento dos status 400/422/429/5xx, `TimeoutException`, `SocketException` e `http.ClientException`.

- [ ] **Step 4: Rodar testes e análise estática para verificar que passam**

Run:
```powershell
cd mobile; flutter analyze; flutter test test/data/models/necessidade_busca_test.dart test/data/models/servico_resumo_test.dart test/data/models/detalhe_servico_test.dart test/data/datasources/catalogo_api_client_test.dart
```
Expected: `No issues found!` e `All tests passed!`.

- [ ] **Step 5: Commit**

```powershell
git add mobile/lib/data/models/necessidade_busca.dart mobile/lib/data/models/servico_resumo.dart mobile/lib/data/models/detalhe_servico.dart mobile/lib/data/datasources/catalogo_api_client.dart mobile/test/data/models/necessidade_busca_test.dart mobile/test/data/models/servico_resumo_test.dart mobile/test/data/models/detalhe_servico_test.dart mobile/test/data/datasources/catalogo_api_client_test.dart
git commit -m "feat(mobile): adicionar modelos da Onda 4 e buscarPorNecessidade no CatalogoApiClient"
```

---

### Task 2: Dependência `shared_preferences` e `EscalaTextoNotifier` / `EscalaTextoScope`

**Files:**
- Modify: `mobile/pubspec.yaml:10-17`
- Create: `mobile/lib/core/theme/escala_texto_notifier.dart`
- Create: `mobile/test/core/theme/escala_texto_notifier_test.dart`

**Interfaces:**
- Consumes: `package:shared_preferences/shared_preferences.dart`.
- Produces (em `mobile/lib/core/theme/escala_texto_notifier.dart`):
  - `const String chaveEscalaFonteStorage = 'informaju_escala_fonte';`
  - `enum NivelEscalaTexto { padrao(1.0, 100, 'Padrão (100%)', 'padrao'), media(1.15, 115, 'Médio (115%)', 'media'), grande(1.30, 130, 'Grande (130%)', 'grande'); final double fator; final int percentual; final String rotulo; final String chaveStorage; static NivelEscalaTexto fromStorage(String? valor); }`
  - `abstract class ArmazenamentoEscala { Future<String?> ler(String chave); Future<void> salvar(String chave, String valor); }`
  - `class ArmazenamentoEscalaPrefs implements ArmazenamentoEscala`
  - `class EscalaTextoNotifier extends ChangeNotifier`:
    - `EscalaTextoNotifier({ArmazenamentoEscala? armazenamento, NivelEscalaTexto nivelInicial = NivelEscalaTexto.padrao})`
    - `NivelEscalaTexto get nivel`
    - `double get fatorEscala`
    - `String get rotuloAtual`
    - `bool get podeDiminuir`
    - `bool get podeAumentar`
    - `Future<void> carregar()`
    - `Future<void> aumentar()`
    - `Future<void> diminuir()`
    - `Future<void> redefinir()`
    - `Future<void> definirNivel(NivelEscalaTexto novoNivel)`
  - `class EscalaTextoScope extends InheritedNotifier<EscalaTextoNotifier>`:
    - `const EscalaTextoScope({super.key, required EscalaTextoNotifier notifier, required super.child})`
    - `static EscalaTextoNotifier of(BuildContext context)`
    - `static EscalaTextoNotifier? maybeOf(BuildContext context)`

- [ ] **Step 1: Adicionar `shared_preferences: ^2.3.5` ao `mobile/pubspec.yaml` e resolver pacotes**

Run:
```powershell
cd mobile; flutter pub get
```
Expected: `Got dependencies!` com `shared_preferences` resolvido sem conflitos.

- [ ] **Step 2: Escrever testes unitários que falham em `escala_texto_notifier_test.dart`**

Criar `mobile/test/core/theme/escala_texto_notifier_test.dart` cobrindo:
```dart
test('deve iniciar em padrao (1.0x), avançar para media (1.15x) e grande (1.30x) respeitando limites', () async {
  SharedPreferences.setMockInitialValues({});
  final notifier = EscalaTextoNotifier();
  await notifier.carregar();

  expect(notifier.nivel, NivelEscalaTexto.padrao);
  expect(notifier.fatorEscala, 1.0);
  expect(notifier.podeDiminuir, isFalse);
  expect(notifier.podeAumentar, isTrue);

  await notifier.aumentar();
  expect(notifier.nivel, NivelEscalaTexto.media);
  expect(notifier.fatorEscala, 1.15);

  await notifier.aumentar();
  expect(notifier.nivel, NivelEscalaTexto.grande);
  expect(notifier.fatorEscala, 1.30);
  expect(notifier.podeAumentar, isFalse);

  await notifier.aumentar(); // não ultrapassa grande
  expect(notifier.nivel, NivelEscalaTexto.grande);

  await notifier.redefinir();
  expect(notifier.nivel, NivelEscalaTexto.padrao);
});

test('deve persistir preferência em SharedPreferences e restaurar em nova instância', () async {
  SharedPreferences.setMockInitialValues({});
  final primeiro = EscalaTextoNotifier();
  await primeiro.aumentar(); // media

  final segundo = EscalaTextoNotifier();
  await segundo.carregar();
  expect(segundo.nivel, NivelEscalaTexto.media);
  expect(segundo.fatorEscala, 1.15);
});

test('deve degradar defensivamente para padrao quando valor persistido estiver corrompido ou armazenamento lançar erro', () async {
  SharedPreferences.setMockInitialValues({chaveEscalaFonteStorage: 'gigante'});
  final corrompido = EscalaTextoNotifier();
  await corrompido.carregar();
  expect(corrompido.nivel, NivelEscalaTexto.padrao);

  final comFalha = EscalaTextoNotifier(armazenamento: _ArmazenamentoComErroFake());
  await comFalha.carregar();
  expect(comFalha.nivel, NivelEscalaTexto.padrao);
  await comFalha.aumentar();
  expect(comFalha.nivel, NivelEscalaTexto.media);
});
```

- [ ] **Step 3: Rodar teste para confirmar que falha**

Run:
```powershell
cd mobile; flutter test test/core/theme/escala_texto_notifier_test.dart
```
Expected: FAIL (`escala_texto_notifier.dart` ainda não existe).

- [ ] **Step 4: Implementar `mobile/lib/core/theme/escala_texto_notifier.dart`**

Implementar `NivelEscalaTexto`, `ArmazenamentoEscala`, `ArmazenamentoEscalaPrefs` (usando `SharedPreferences.getInstance()`), `EscalaTextoNotifier` (capturando qualquer exceção de leitura/escrita silenciosamente para operar em memória sem crash) e `EscalaTextoScope`.

- [ ] **Step 5: Rodar teste e análise estática para verificar que passam**

Run:
```powershell
cd mobile; flutter analyze; flutter test test/core/theme/escala_texto_notifier_test.dart
```
Expected: `No issues found!` e `All tests passed!`.

- [ ] **Step 6: Commit**

```powershell
git add mobile/pubspec.yaml mobile/pubspec.lock mobile/lib/core/theme/escala_texto_notifier.dart mobile/test/core/theme/escala_texto_notifier_test.dart
git commit -m "feat(mobile): implementar EscalaTextoNotifier com persistência em shared_preferences"
```

---

### Task 3: Tokens Onda 4, `SeletorFonteWidget` e Integração em `CabecalhoAcesso` e `InformAjuApp` (`CT-O4-09`, `CT-O4-10`)

**Files:**
- Modify: `mobile/lib/core/theme.dart:25-30`
- Create: `mobile/lib/ui/widgets/common/seletor_fonte_widget.dart`
- Modify: `mobile/lib/ui/widgets/cabecalho_acesso.dart:1-58`
- Modify: `mobile/lib/main.dart:1-24`
- Modify: `mobile/test/core/theme_test.dart`
- Create: `mobile/test/ui/widgets/common/seletor_fonte_widget_test.dart`
- Modify: `mobile/test/ui/widgets/cabecalho_acesso_test.dart`
- Modify: `mobile/test/widget_test.dart`

**Interfaces:**
- Consumes: `EscalaTextoNotifier`, `EscalaTextoScope`, `NivelEscalaTexto` (Task 2).
- Produces:
  - Em `mobile/lib/core/theme.dart`:
    - `static const Color controlSurface = Color(0xFFF0F4F8);`
    - `static const Color controlBorder = Color(0xFFCBD5E1);`
    - `static const Color badgeNeutralBg = Color(0xFFF1F5F9);`
    - `static const Color badgeNeutralText = Color(0xFF334155);`
    - `static const Color orientacaoBorder = Color(0xFF0D6E6E);`
  - Em `mobile/lib/ui/widgets/common/seletor_fonte_widget.dart`:
    - `class SeletorFonteWidget extends StatelessWidget { const SeletorFonteWidget({super.key, this.notifier}); final EscalaTextoNotifier? notifier; }`
  - Em `mobile/lib/ui/widgets/cabecalho_acesso.dart`:
    - `const CabecalhoAcesso({super.key, this.exibirSeletorFonte = true});`
  - Em `mobile/lib/main.dart`:
    - `class InformAjuApp extends StatefulWidget { const InformAjuApp({super.key, this.escalaNotifier, this.apiClient}); final EscalaTextoNotifier? escalaNotifier; final CatalogoApiClient? apiClient; }`

- [ ] **Step 1: Escrever testes que falham para tokens, `SeletorFonteWidget`, `CabecalhoAcesso` e `InformAjuApp`**

1. Em `mobile/test/core/theme_test.dart`: validar os 5 novos tokens da Onda 4.
2. Criar `mobile/test/ui/widgets/common/seletor_fonte_widget_test.dart` cobrindo `CT-O4-09` e `CT-O4-10`:
   ```dart
   testWidgets('SeletorFonteWidget deve exibir A-, A e A+ com alvos >= 56dp e alterar escala', (tester) async {
     SharedPreferences.setMockInitialValues({});
     final notifier = EscalaTextoNotifier();
     final handle = tester.ensureSemantics();

     await tester.pumpWidget(
       EscalaTextoScope(
         notifier: notifier,
         child: MaterialApp(
           theme: AppTheme.lightTheme,
           home: const Scaffold(body: SeletorFonteWidget()),
         ),
       ),
     );

     expect(find.textContaining('Padrão (100%)'), findsOneWidget);
     for (final label in ['A-', 'A', 'A+']) {
       final size = tester.getSize(find.widgetWithText(OutlinedButton, label));
       expect(size.width, greaterThanOrEqualTo(56.0));
       expect(size.height, greaterThanOrEqualTo(56.0));
     }
     await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

     await tester.tap(find.text('A+'));
     await tester.pumpAndSettle();
     expect(notifier.nivel, NivelEscalaTexto.media);
     expect(find.textContaining('Médio (115%)'), findsOneWidget);

     await tester.tap(find.text('A+'));
     await tester.pumpAndSettle();
     expect(notifier.nivel, NivelEscalaTexto.grande);
     expect(find.textContaining('Grande (130%)'), findsOneWidget);

     await tester.tap(find.text('A'));
     await tester.pumpAndSettle();
     expect(notifier.nivel, NivelEscalaTexto.padrao);

     handle.dispose();
   });

   testWidgets('SeletorFonteWidget deve ser resiliente sem overflow em 320x640 com fonte a 200%', (tester) async {
     final notifier = EscalaTextoNotifier(nivelInicial: NivelEscalaTexto.grande);
     await tester.pumpWidget(
       EscalaTextoScope(
         notifier: notifier,
         child: const MaterialApp(
           home: MediaQuery(
             data: MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
             child: Scaffold(body: SingleChildScrollView(child: SeletorFonteWidget())),
           ),
         ),
       ),
     );
     expect(tester.takeException(), isNull);
   });
   ```
3. Em `mobile/test/ui/widgets/cabecalho_acesso_test.dart`: manter teste existente (sem `EscalaTextoScope` não renderiza `SeletorFonteWidget`) e adicionar teste verificando que com `EscalaTextoScope` o cabeçalho exibe `SeletorFonteWidget` sem overflow em `320x640 @ 200%`.
4. Em `mobile/test/widget_test.dart`: adicionar teste comprovando que tocar em `A+` dentro de `InformAjuApp` altera efetivamente `MediaQuery.textScalerOf(context).scale(16.0)` de `16.0` para `18.4` (`1.15x`) e `20.8` (`1.30x`) (`CT-O4-09`).

- [ ] **Step 2: Rodar os testes para confirmar que falham**

Run:
```powershell
cd mobile; flutter test test/core/theme_test.dart test/ui/widgets/common/seletor_fonte_widget_test.dart test/ui/widgets/cabecalho_acesso_test.dart test/widget_test.dart
```
Expected: FAIL (tokens, `SeletorFonteWidget` e parâmetros novos ainda não existem).

- [ ] **Step 3: Implementar tokens, `SeletorFonteWidget`, integração em `CabecalhoAcesso` e `InformAjuApp`**

1. Adicionar tokens Onda 4 em `mobile/lib/core/theme.dart`.
2. Criar `mobile/lib/ui/widgets/common/seletor_fonte_widget.dart`:
   - Usa `notifier ?? EscalaTextoScope.maybeOf(context)`; se nulo, retorna `SizedBox.shrink()`.
   - Layout em `Wrap(spacing: 8.0, runSpacing: 8.0, crossAxisAlignment: WrapCrossAlignment.center)` com indicador `'Tamanho do texto: ${ativo.rotuloAtual}'` envolvido em `Semantics(liveRegion: true)` e 3 `OutlinedButton` (`A-`, `A`, `A+`) com `minimumSize: const Size(56, 56)`.
   - Botão `A-` desabilitado quando `!ativo.podeDiminuir` (`semanticsLabel: 'Diminuir tamanho do texto'`).
   - Botão `A` com `Semantics(selected: ativo.nivel == NivelEscalaTexto.padrao, button: true, label: 'Restaurar tamanho padrão do texto')`, fundo `AppTheme.primaryDark` e texto branco quando selecionado.
   - Botão `A+` desabilitado quando `!ativo.podeAumentar` (`semanticsLabel: 'Aumentar tamanho do texto'`).
3. Atualizar `mobile/lib/ui/widgets/cabecalho_acesso.dart` para renderizar `SeletorFonteWidget()` abaixo da faixa Logo + `Aracaju / SE` quando `exibirSeletorFonte && EscalaTextoScope.maybeOf(context) != null`.
4. Atualizar `mobile/lib/main.dart`: `main()` inicializa `EscalaTextoNotifier` e chama `await escalaNotifier.carregar()`; `InformAjuApp` mantém/recebe `EscalaTextoNotifier`, envolve o `MaterialApp` em `EscalaTextoScope` e usa `MaterialApp.builder` com `ListenableBuilder` para aplicar `MediaQuery.copyWith(textScaler: TextScaler.linear((mediaQuery.textScaler.scale(1.0) * notifier.fatorEscala).clamp(1.0, 2.6)))`.

- [ ] **Step 4: Rodar testes e análise estática para verificar que passam**

Run:
```powershell
cd mobile; flutter analyze; flutter test test/core/theme_test.dart test/ui/widgets/common/seletor_fonte_widget_test.dart test/ui/widgets/cabecalho_acesso_test.dart test/widget_test.dart
```
Expected: `No issues found!` e `All tests passed!`.

- [ ] **Step 5: Commit**

```powershell
git add mobile/lib/core/theme.dart mobile/lib/ui/widgets/common/seletor_fonte_widget.dart mobile/lib/ui/widgets/cabecalho_acesso.dart mobile/lib/main.dart mobile/test/core/theme_test.dart mobile/test/ui/widgets/common/seletor_fonte_widget_test.dart mobile/test/ui/widgets/cabecalho_acesso_test.dart mobile/test/widget_test.dart
git commit -m "feat(mobile): adicionar SeletorFonteWidget (>= 56dp) e escala tipográfica global no app"
```

---

### Task 4: `DataFormatter.formatarDataPorExtenso`, `BadgeDataAtualizacao` e Integração em `CardServico` e `SecaoExplicacao` (`MVP-09`)

**Files:**
- Modify: `mobile/lib/core/formatters/data_formatter.dart:1-41`
- Create: `mobile/lib/ui/widgets/common/badge_data_atualizacao.dart`
- Modify: `mobile/lib/ui/widgets/card_servico.dart:50-95`
- Modify: `mobile/lib/ui/widgets/detalhes/secao_explicacao.dart:40-65`
- Modify: `mobile/test/core/formatters/data_formatter_test.dart`
- Create: `mobile/test/ui/widgets/common/badge_data_atualizacao_test.dart`
- Modify: `mobile/test/ui/widgets/card_servico_test.dart`
- Modify: `mobile/test/ui/widgets/detalhes/secao_explicacao_test.dart`

**Interfaces:**
- Consumes: `ServicoResumo` e `DetalheServico` estendidos na Task 1; tokens `badgeNeutralBg`, `badgeNeutralText`, `controlBorder`, `alertBackground`, `alertForeground`, `alertBorder` (Task 3).
- Produces:
  - Em `mobile/lib/core/formatters/data_formatter.dart`:
    - `static String formatarDataPorExtenso(String? iso)` (ex.: `'2026-10-20T14:00:00Z'` -> `'20 de outubro de 2026'`; retorna `''` para nulo, vazio ou data inválida).
  - Em `mobile/lib/ui/widgets/common/badge_data_atualizacao.dart`:
    - `class BadgeDataAtualizacao extends StatelessWidget { const BadgeDataAtualizacao({super.key, this.dataAtualizacaoFormatada, this.rotuloAtualizacao, this.publicadaEm}); final String? dataAtualizacaoFormatada; final String? rotuloAtualizacao; final String? publicadaEm; }`

- [ ] **Step 1: Escrever testes que falham para `formatarDataPorExtenso`, `BadgeDataAtualizacao`, `CardServico` e `SecaoExplicacao`**

1. Em `mobile/test/core/formatters/data_formatter_test.dart`: testar `formatarDataPorExtenso` com timestamp ISO UTC (`'2026-10-20T14:00:00Z'` -> `'20 de outubro de 2026'`), data simples (`'2026-10-01'` -> `'1 de outubro de 2026'`), `null`, `''` e `'data-invalida'` (todos retornando `''`).
2. Criar `mobile/test/ui/widgets/common/badge_data_atualizacao_test.dart` cobrindo:
   - Exibição de `'Informação verificada em 20 de outubro de 2026'` e pill `'Atualizado recentemente'` quando `dataAtualizacaoFormatada` e `rotuloAtualizacao` vêm preenchidos.
   - Fallback para `publicadaEm` quando `dataAtualizacaoFormatada` é `null`.
   - Estilo de atenção (`AppTheme.alertBackground` / `AppTheme.alertForeground`) quando `rotuloAtualizacao == 'Recomendamos confirmar com o órgão'`.
   - Retorno de `SizedBox.shrink()` (nenhum `Text` renderizado) quando todos os campos são nulos, vazios ou `publicadaEm` é inválido (`'data-invalida'`).
   - Resiliência sem overflow em `320x640` com `TextScaler.linear(2.0)`.
3. Em `mobile/test/ui/widgets/card_servico_test.dart`: adicionar teste verificando que `CardServico` exibe `BadgeDataAtualizacao` com data formatada e rótulo de frescor.
4. Em `mobile/test/ui/widgets/detalhes/secao_explicacao_test.dart`: adicionar teste verificando que `SecaoExplicacao` exibe `BadgeDataAtualizacao` logo abaixo do órgão responsável.

- [ ] **Step 2: Rodar os testes para confirmar que falham**

Run:
```powershell
cd mobile; flutter test test/core/formatters/data_formatter_test.dart test/ui/widgets/common/badge_data_atualizacao_test.dart test/ui/widgets/card_servico_test.dart test/ui/widgets/detalhes/secao_explicacao_test.dart
```
Expected: FAIL (`formatarDataPorExtenso` e `BadgeDataAtualizacao` ainda não existem).

- [ ] **Step 3: Implementar `formatarDataPorExtenso`, `BadgeDataAtualizacao` e integrar em `CardServico` e `SecaoExplicacao`**

1. Adicionar `DataFormatter.formatarDataPorExtenso(String? iso)` usando `DateFormat("d 'de' MMMM 'de' yyyy", 'pt_BR')` (retornando `''` se `DateTime.tryParse` retornar `null`).
2. Criar `mobile/lib/ui/widgets/common/badge_data_atualizacao.dart`:
   - Resolve `dataLimpa = (dataAtualizacaoFormatada?.trim().isNotEmpty == true) ? dataAtualizacaoFormatada!.trim() : DataFormatter.formatarDataPorExtenso(publicadaEm)`.
   - Resolve `rotuloLimpo = rotuloAtualizacao?.trim() ?? ''`.
   - Se `dataLimpa.isEmpty && rotuloLimpo.isEmpty`, retorna `const SizedBox.shrink()`.
   - Renderiza em `Wrap(spacing: 8.0, runSpacing: 6.0, crossAxisAlignment: WrapCrossAlignment.center)` com `Icon(Icons.calendar_today_outlined, size: 18.0, color: AppTheme.primaryDark)` dentro de `ExcludeSemantics` + `Flexible(child: Text('Informação verificada em $dataLimpa', ...))`, e pill de `rotuloLimpo` com alto contraste (alerta coral para `'Recomendamos confirmar com o órgão'`, neutro `#F1F5F9`/`#334155` nos demais casos).
3. Integrar `BadgeDataAtualizacao` em `CardServico` (abaixo da explicação breve, antes do botão) e em `SecaoExplicacao` (logo abaixo do órgão responsável).

- [ ] **Step 4: Rodar testes e análise estática para verificar que passam**

Run:
```powershell
cd mobile; flutter analyze; flutter test test/core/formatters/data_formatter_test.dart test/ui/widgets/common/badge_data_atualizacao_test.dart test/ui/widgets/card_servico_test.dart test/ui/widgets/detalhes/secao_explicacao_test.dart
```
Expected: `No issues found!` e `All tests passed!`.

- [ ] **Step 5: Commit**

```powershell
git add mobile/lib/core/formatters/data_formatter.dart mobile/lib/ui/widgets/common/badge_data_atualizacao.dart mobile/lib/ui/widgets/card_servico.dart mobile/lib/ui/widgets/detalhes/secao_explicacao.dart mobile/test/core/formatters/data_formatter_test.dart mobile/test/ui/widgets/common/badge_data_atualizacao_test.dart mobile/test/ui/widgets/card_servico_test.dart mobile/test/ui/widgets/detalhes/secao_explicacao_test.dart
git commit -m "feat(mobile): adicionar BadgeDataAtualizacao no CardServico e SecaoExplicacao"
```

---

### Task 5: Widget `PainelBuscaNecessidade` com IA, Fallback Resiliente e Transparência (`MVP-11`, `CT-O4-11`)

**Files:**
- Create: `mobile/lib/ui/widgets/busca/painel_busca_necessidade.dart`
- Create: `mobile/test/ui/widgets/busca/painel_busca_necessidade_test.dart`

**Interfaces:**
- Consumes: `CatalogoApiClient.buscarPorNecessidade`, `NecessidadeBuscaResponse`, `ServicoRecomendado`, `OrigemBuscaNecessidade` (Task 1); `BadgeDataAtualizacao` (Task 4); tokens Onda 4 (Task 3).
- Produces (em `mobile/lib/ui/widgets/busca/painel_busca_necessidade.dart`):
  - `class PainelBuscaNecessidade extends StatefulWidget`:
    ```dart
    const PainelBuscaNecessidade({
      super.key,
      required this.apiClient,
      required this.onSelecionarServico,
      this.relatoInicial = '',
      this.resultadoInicial,
      this.onEstadoAlterado,
    });
    final CatalogoApiClient apiClient;
    final ValueChanged<ServicoRecomendado> onSelecionarServico;
    final String relatoInicial;
    final NecessidadeBuscaResponse? resultadoInicial;
    final void Function(String relato, NecessidadeBuscaResponse? resultado)? onEstadoAlterado;
    ```

- [ ] **Step 1: Escrever testes de widget que falham em `painel_busca_necessidade_test.dart`**

Criar `mobile/test/ui/widgets/busca/painel_busca_necessidade_test.dart` cobrindo `CT-O4-11` e todos os estados:
1. **Validação local:** submeter vazio (`""`), espaços/pontuação (`"   ..."`) ou menos de 3 caracteres alfanuméricos (`"ab"`) exibe `'Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.'` sem chamar `apiClient`.
2. **Sucesso via `GEMINI_AI`:** digitar relato válido (`'Minha mãe precisa de remédio de pressão'`), tocar em `'Buscar orientação'` (verificando altura mínima $\ge 56\text{dp}$), exibir orientação geral, tarja `'Por que foi sugerido:'`, `BadgeDataAtualizacao` quando presente no serviço recomendado, aviso de transparência no rodapé, NÃO exibir banner de fallback textual, e acionar `onSelecionarServico` ao tocar em `'Ver detalhes do serviço'` (altura $\ge 56\text{dp}$).
3. **Sucesso via `FALLBACK_TEXTUAL`:** quando `origem == 'FALLBACK_TEXTUAL'`, exibir explicitamente o banner calmo `'Busca realizada diretamente no catálogo oficial de serviços de Aracaju.'`, os serviços retornados e o aviso de transparência.
4. **Lista vazia recomendada:** exibir mensagem acolhedora `'Não encontramos um serviço específico para essa descrição. Tente explicar com outras palavras ou use a busca por palavra-chave.'`.
5. **Erro de rede/servidor com retry:** exibir `'Não foi possível concluir a busca agora'`, preservar texto no `TextField` e reexecutar a busca ao tocar em `'Tentar novamente'` (altura $\ge 56\text{dp}$).
6. **Resiliência a 320dp @ 200%:** renderizar com `MediaQuery(size: Size(320, 640), textScaler: TextScaler.linear(2.0))` e resultado completo (`FALLBACK_TEXTUAL` + card com motivo e badge) verificando `tester.takeException() == null` e `meetsGuideline(androidTapTargetGuideline)`.

- [ ] **Step 2: Rodar os testes para confirmar que falham**

Run:
```powershell
cd mobile; flutter test test/ui/widgets/busca/painel_busca_necessidade_test.dart
```
Expected: FAIL (`painel_busca_necessidade.dart` ainda não existe).

- [ ] **Step 3: Implementar `mobile/lib/ui/widgets/busca/painel_busca_necessidade.dart`**

Implementar seguindo estritamente o Handoff Onda 4 §2 e paridade com `BuscaNecessidadePanel.tsx`:
- Validação local com normalização de espaços e contagem `RegExp(r'[\p{L}\p{N}]', unicode: true).allMatches(limpo).length < 3`, limite `500` caracteres com contador `'${_controller.text.length} / 500 caracteres'`.
- Botão `'Buscar orientação'` (`ElevatedButton.icon`, `minHeight: 56.0`, `AppTheme.primaryDark`).
- Caixa calma de orientação (`AppTheme.primarySoft` + borda esquerda 4dp `AppTheme.orientacaoBorder`, título `Semantics(header: true)` `'Orientação sugerida para sua necessidade'`).
- Banner calmo condicional para `resultado.isFallbackTextual` (`AppTheme.controlSurface`, borda esquerda 4dp `AppTheme.primaryDark`, `Icons.info_outline` em `ExcludeSemantics`).
- Cards de `ServicoRecomendado` sem `MergeSemantics` envolvendo o botão de ação, exibindo `Semantics(header: true)` no nome, explicação breve, órgão, `BadgeDataAtualizacao` (usando campos opcionais quando fornecidos), bloco `'Por que foi sugerido: '` e botão de 56dp `'Ver detalhes do serviço'` (`semanticsLabel: 'Ver detalhes do serviço: ${servico.nome}'`).
- Rodapé obrigatório com aviso de transparência (`resultado.avisoTransparencia.trim().isNotEmpty ? resultado.avisoTransparencia : _avisoTransparenciaPadrao`).

- [ ] **Step 4: Rodar testes e análise estática para verificar que passam**

Run:
```powershell
cd mobile; flutter analyze; flutter test test/ui/widgets/busca/painel_busca_necessidade_test.dart
```
Expected: `No issues found!` e `All tests passed!`.

- [ ] **Step 5: Commit**

```powershell
git add mobile/lib/ui/widgets/busca/painel_busca_necessidade.dart mobile/test/ui/widgets/busca/painel_busca_necessidade_test.dart
git commit -m "feat(mobile): criar PainelBuscaNecessidade com transparência de IA e fallback resiliente"
```

---

### Task 6: Integração na `BuscaServicosScreen`, Fluxo Ponta a Ponta e Verificação Global

**Files:**
- Modify: `mobile/lib/ui/screens/busca_servicos_screen.dart:1-247`
- Modify: `mobile/test/ui/screens/busca_servicos_screen_test.dart`
- Modify: `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes: `PainelBuscaNecessidade` (Task 5), `ServicoRecomendado`, `NecessidadeBuscaResponse` (Task 1), `DetalhesServicoScreen`, `EscalaTextoScope` (Task 2).
- Produces:
  - Em `mobile/lib/ui/screens/busca_servicos_screen.dart`:
    - `enum ModoBusca { palavraChave, necessidade }`
    - Alternância acessível entre `'Pesquisar por palavra-chave'` e `'Explicar minha necessidade'` (alvos $\ge 56\text{dp}$, `Semantics(selected: ...)`), preservando `_relatoNecessidade` e `_resultadoNecessidade` ao trocar de aba e ao retornar de `DetalhesServicoScreen`.

- [ ] **Step 1: Escrever testes de integração de tela que falham**

1. Em `mobile/test/ui/screens/busca_servicos_screen_test.dart`:
   - Testar alternância para `'Explicar minha necessidade'`, envio de relato, exibição da orientação + serviço recomendado, navegação para `DetalhesServicoScreen` ao tocar em `'Ver detalhes do serviço'`, exibição do `BadgeDataAtualizacao` nos detalhes e preservação do relato e dos resultados ao tocar em `'Voltar aos resultados'`.
   - Testar resiliência de `BuscaServicosScreen` no modo `necessidade` com `EscalaTextoScope` em `320x640` a `200%` (`TextScaler.linear(2.0)`), verificando `tester.takeException() == null`.
2. Em `mobile/test/ui/screens/detalhes_servico_screen_test.dart`:
   - Testar que `DetalhesServicoScreen` exibe `BadgeDataAtualizacao` (`'Informação verificada em 20 de outubro de 2026'` + `'Atualizado recentemente'`) em conjunto com `AvisoFonteBanner` (ADR-017) sem conflito nem overflow em `320x640 @ 200%`.

- [ ] **Step 2: Rodar os testes de tela para confirmar que falham**

Run:
```powershell
cd mobile; flutter test test/ui/screens/busca_servicos_screen_test.dart test/ui/screens/detalhes_servico_screen_test.dart
```
Expected: FAIL (`'Explicar minha necessidade'` ainda não existe em `BuscaServicosScreen`).

- [ ] **Step 3: Integrar alternância de modo e `PainelBuscaNecessidade` em `BuscaServicosScreen`**

Atualizar `mobile/lib/ui/screens/busca_servicos_screen.dart`:
- Manter `_modoBusca = ModoBusca.palavraChave` como padrão inicial (garantindo 100% de compatibilidade com todos os testes das Ondas 1–3).
- Adicionar grupo de 2 botões em `Wrap` (altura mínima `56.0dp`, `Semantics(selected: ...)`): `'Pesquisar por palavra-chave'` e `'Explicar minha necessidade'`.
- Armazenar `_relatoNecessidade` e `_resultadoNecessidade` no State e passá-los a `PainelBuscaNecessidade`, abrindo `DetalhesServicoScreen(servicoId: servico.id, apiClient: _apiClient)` em `onSelecionarServico`.

- [ ] **Step 4: Rodar verificação completa (análise estática + toda a suíte Flutter)**

Run:
```powershell
cd mobile; flutter analyze; flutter test
```
Expected: `No issues found!` e `All tests passed!` (todos os 97 testes anteriores + todos os novos testes da Onda 4 verdes).

- [ ] **Step 5: Commit**

```powershell
git add mobile/lib/ui/screens/busca_servicos_screen.dart mobile/test/ui/screens/busca_servicos_screen_test.dart mobile/test/ui/screens/detalhes_servico_screen_test.dart
git commit -m "feat(mobile): integrar modo Explicar minha necessidade na BuscaServicosScreen"
```
