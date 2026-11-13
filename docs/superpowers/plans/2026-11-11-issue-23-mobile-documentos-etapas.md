# [Onda 2 - Mobile] Exibir Natureza, Fonte por Item, Confirmação Oficial e Ausência em Documentos/Etapas (Issue #23) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Evoluir a tela de Detalhes do Serviço no aplicativo Mobile Flutter (`F05`/`MVP-04` e `F06`/`MVP-05`), exibindo badges acessíveis de natureza (`Obrigatório`, `Recomendação`, `Observação`), procedência e link de fontes oficiais por item, aviso de confirmação oficial direta no canal do órgão e cartões neutros de ausência conhecida (`RN-05`), com conformidade estrita às diretrizes de acessibilidade 50+ (WCAG AA).

**Architecture:** Arquitetura limpa em camadas (UI, Logic, Data) no Flutter 3.29+ / Dart 3.7+:
1. **Modelos DTOs Imutáveis (`mobile/lib/data/models/bloco_publicado.dart`):** Enums `NaturezaItemPublicado` e `SituacaoBlocoPublicado` com parsing defensivo (`fromString`), campos adicionais em `ItemPublicado` (`natureza`, `requerConfirmacaoOficial`) e `BlocoPublicado` (`situacao`, `referenciaIds`), preservando construtores `const`, listas imutáveis `List.unmodifiable` e retrocompatibilidade com snapshots Onda 1.
2. **Tokens de Alto Contraste e Tema Acessível (`mobile/lib/core/theme.dart`):** Tokens derivados `alertForeground` (`#9A2F19`, ~6.7:1) e `alertOutline` (`#C4492E`, ~4.9:1), mantendo `#FF7A5C` estritamente para barras decorativas; correção de `ElevatedButtonThemeData.minimumSize` para `Size(48, 56)` e adição de `TextButtonThemeData` com área mínima `48 × 48 dp`.
3. **Refatoração Semântica e Resiliência Estrutural (`aviso_fonte_banner.dart`, `secao_explicacao.dart`, `secao_fontes_oficiais.dart`):** Remoção de `IntrinsicHeight` (substituído por `ClipRRect` + `Stack`/`Positioned`), ícone de alerta em `alertForeground`, e inclusão de `Semantics(header: true)` nos títulos de seção e no nome do serviço.
4. **Widgets de Conteúdo Enriquecidos (`bloco_conteudo.dart`):** Badges por item com ícone e texto acima do corpo, marcador de etapa flexível `BorderRadius.circular(999)` resiliente a 2 dígitos em escala 200%, caixa calma de confirmação oficial (`#E6F3F1` / `#084F4F`, `liveRegion: false`), procedência de fonte desduplicada por item (`>= 16sp`), botão de link externo com alvo `>= 48dp` fora de qualquer `MergeSemantics`, e cartão neutro de ausência conhecida (`RN-05`).
5. **Orquestração na Tela de Detalhes (`detalhes_servico_screen.dart`):** Renderização obrigatória dos blocos de Documentos e Etapas (mesmo quando ausentes ou vazios, delegando o estado neutro ao widget), omitindo Atendimento quando vazio.

**Tech Stack:** Flutter >= 3.29.0, Dart >= 3.7.0, Material 3 com design tokens InformAju, `flutter_test`.

**Spec:**
- [`docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md`](../../features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md) (Seção 5 - Raia Frontend Mobile)
- [`docs/design/HANDOFF-ONDA-2.md`](../../design/HANDOFF-ONDA-2.md) (Seções 1, 2.2, 2.3 e 4)
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md`](../../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md) (`CT-O2-03` a `CT-O2-06`, `CT-O2-12`)
- [`.agent/skills/acessibilidade-50-mais/SKILL.md`](../../../.agent/skills/acessibilidade-50-mais/SKILL.md) (Diretrizes de acessibilidade 50+)
- [`docs/superpowers/plans/2026-11-10-onda-2-plano-mestre.md`](2026-11-10-onda-2-plano-mestre.md) (Task 4)

---

## Global Constraints

- **Diretório de trabalho exclusivo:** `mobile/`.
- **Framework & Versões:** Flutter >= 3.29.0 e Dart >= 3.7.0.
- **Paleta Acesso v1.1.0 e Tokens de Alto Contraste:**
  - Teal principal `#0B6B6B`, Teal escuro `#084F4F`, Teal suave `#E6F3F1`, Fundo neutro `#F0F3F2`, Fundo alerta `#FFF0EB`, Texto principal `#1F2933`, Texto secundário `#46534F`, Divisória `#D7DEDC`, Borda `#7B8985`.
  - Tokens derivados: `alertForeground = Color(0xFF9A2F19)` e `alertOutline = Color(0xFFC4492E)`.
  - **Proibição estrita de `#FF7A5C` (coral):** nunca utilizar como cor de texto, ícone ou contorno funcional isolado (contraste 2.31:1 sobre `#FFF0EB`), ficando restrito apenas à barra decorativa lateral de 4dp.
- **Regras inegociáveis de Acessibilidade 50+:**
  - Semântica de cabeçalhos: `Semantics(header: true)` nos títulos do serviço, blocos e fontes.
  - Alvos de toque: todos os botões com área mínima `>= 48 × 48 dp` (`ConstrainedBox(minHeight: 48.0)` / `tapTargetSize: MaterialTapTargetSize.padded`).
  - Tipografia mínima: textos informativos e linha `Fonte: ...` com `fontSize >= 16sp` e `height >= 1.5`.
  - Layout flexível: zero caixas com altura fixa, sem `IntrinsicHeight` em containers com texto dinâmico, suportando tela `320dp` com escala de fonte em `200%` (`TextScaler.linear(2.0)`).
  - Isolamento de acessibilidade: **proibido `MergeSemantics`** que envolva o botão de link do item, para não engolir o alvo de toque no TalkBack/VoiceOver.
  - Caixas calmas e cartões estáticos: `liveRegion: false` para não disparar interrupções involuntárias em leitores de tela.
- **Transparência e Veracidade (RN-01, RN-05):** zero dados fictícios; cartões neutros explícitos quando a fonte não confirmar documentos ou etapas; desduplicação de fontes por item sem inventar procedência.

---

## Review Focus

1. **Desserialização resiliente e invariantes de `natureza` e `situacao`:** Um valor desconhecido no JSON (ex.: `"natureza": "OPTATIVO_NOVO"`) deve degradar para `null` sem quebrar o objeto; contradições como `COM_ITENS` com `itens: []` devem normalizar para `semDadosConfirmados`, e `SEM_DADOS_CONFIRMADOS` com itens deve priorizar `comItens`.
2. **Remoção de falso positivo visual nos documentos:** Documentos sem badge (`natureza == null`) ou com naturezas diferentes não podem exibir `Icons.check_circle_outline` (que confunde com obrigatório). O ícone genérico deve ser substituído por espaçamento limpo ou ícone neutro.
3. **Resiliência a 2 dígitos em escala 200% (320dp):** O marcador de etapas não pode usar `BoxShape.circle` (que infla verticalmente); deve usar pílula com `BorderRadius.circular(999)` para acomodar etapas como `10` sem estourar o layout.
4. **Isolamento de nós interativos (`MergeSemantics`):** O botão de link da fonte por item deve ser anunciado como elemento acionável independente na árvore de acessibilidade, sem ficar fundido no bloco de texto.
5. **Comportamento diferencial de ausência conhecida (`RN-05`):** Se `DOCUMENTOS_REQUISITOS` ou `ETAPAS` estiverem vazios ou ausentes, a seção **deve manter o título com cabeçalho semântico** e exibir o cartão neutro; já o bloco `ATENDIMENTO` vazio deve continuar omitido (`SizedBox.shrink()`).

---

## File Structure

```text
mobile/
├── lib/
│   ├── core/
│   │   └── theme.dart                                # [Modify] Adiciona alertForeground, alertOutline, corrige minimumSize e adiciona TextButtonTheme
│   ├── data/
│   │   └── models/
│   │       ├── bloco_publicado.dart                  # [Modify] Enums NaturezaItemPublicado e SituacaoBlocoPublicado, campos adicionais e normalização
│   │       └── detalhe_servico.dart                  # [Modify] Helper para blocos padrão sintéticos caso nulos
│   └── ui/
│       ├── widgets/
│       │   └── detalhes/
│       │       ├── aviso_fonte_banner.dart           # [Modify] Substitui IntrinsicHeight por ClipRRect+Stack e usa alertForeground no ícone
│       │       ├── secao_explicacao.dart             # [Modify] Adiciona Semantics(header: true) no título e nos subtítulos
│       │       ├── secao_fontes_oficiais.dart        # [Modify] Adiciona Semantics(header: true) no título da seção
│       │       └── bloco_conteudo.dart               # [Modify] Badges, confirmação oficial, fonte por item, ausência conhecida e marcador de etapa
│       └── screens/
│           └── detalhes_servico_screen.dart          # [Modify] Sempre renderiza Documentos e Etapas com fallback RN-05; injeta referências e onAbrirLink
└── test/
    ├── core/
    │   └── theme_test.dart                           # [Modify] Valida tokens de alto contraste e temas de botões
    ├── data/
    │   └── models/
    │       └── detalhe_servico_test.dart             # [Modify] Valida parsing defensivo de natureza, situacao e invariantes
    └── ui/
        ├── widgets/
        │   └── detalhes/
        │       ├── aviso_fonte_banner_test.dart      # [Modify] Valida layout resiliente sem IntrinsicHeight e contraste do ícone
        │       └── bloco_conteudo_test.dart          # [Modify] Valida badges, caixa calma, fonte por item, ausência RN-05 e 320dp @ 200%
        └── screens/
            └── detalhes_servico_screen_test.dart     # [Modify] Valida exibição garantida de documentos/etapas ausentes com cartão neutro
```

---

## Task Structure

### Task 1: DTOs e Modelos Imutáveis de Blocos e Itens

**Files:**
- Modify: `mobile/lib/data/models/bloco_publicado.dart`
- Modify: `mobile/lib/data/models/detalhe_servico.dart`
- Test: `mobile/test/data/models/detalhe_servico_test.dart`

**Interfaces:**
- Consumes: JSON de `GET /api/v1/servicos/{servicoId}` com novos campos Onda 2 (`natureza`, `requerConfirmacaoOficial`, `situacao`, `referenciaIds`).
- Produces:
  - `enum NaturezaItemPublicado { obrigatorio, recomendacao, observacao }` com `fromString(String?)` e `toApiString()`
  - `enum SituacaoBlocoPublicado { comItens, semDadosConfirmados }` com `fromString(String?)` e `toApiString()`
  - `ItemPublicado(..., NaturezaItemPublicado? natureza, bool requerConfirmacaoOficial = false)`
  - `BlocoPublicado(..., SituacaoBlocoPublicado situacao, List<String> referenciaIds = const [])`

- [ ] **Step 1: Escrever testes unitários em `detalhe_servico_test.dart` para os novos campos e invariantes**

```dart
test('Deve deserializar novos campos da Onda 2 (natureza, situacao, requerConfirmacaoOficial)', () {
  final jsonItem = {
    'itemId': 'item-01',
    'ordem': 1,
    'texto': 'RG ou documento equivalente.',
    'referenciaIds': ['ref-01'],
    'urlOficial': 'https://aracaju.se.gov.br',
    'natureza': 'OBRIGATORIO',
    'requerConfirmacaoOficial': true,
  };
  final item = ItemPublicado.fromJson(jsonItem);
  expect(item.natureza, NaturezaItemPublicado.obrigatorio);
  expect(item.requerConfirmacaoOficial, isTrue);

  final jsonBloco = {
    'tipo': 'DOCUMENTOS_REQUISITOS',
    'situacao': 'COM_ITENS',
    'referenciaIds': ['ref-01'],
    'itens': [jsonItem],
  };
  final bloco = BlocoPublicado.fromJson(jsonBloco);
  expect(bloco.situacao, SituacaoBlocoPublicado.comItens);
  expect(bloco.referenciaIds, ['ref-01']);
});

test('Deve tratar defensivamente valores desconhecidos e normalizar contradicoes situacao x itens', () {
  // Natureza desconhecida degrada para null sem quebrar
  final itemDesconhecido = ItemPublicado.fromJson({'itemId': '1', 'ordem': 1, 'texto': 'X', 'natureza': 'INVALIDO'});
  expect(itemDesconhecido.natureza, isNull);
  expect(itemDesconhecido.requerConfirmacaoOficial, isFalse);

  // COM_ITENS sem itens normaliza para semDadosConfirmados
  final blocoComItensVazio = BlocoPublicado.fromJson({'tipo': 'ETAPAS', 'situacao': 'COM_ITENS', 'itens': []});
  expect(blocoComItensVazio.situacao, SituacaoBlocoPublicado.semDadosConfirmados);

  // SEM_DADOS_CONFIRMADOS com itens prioriza comItens
  final blocoSemDadosComItens = BlocoPublicado.fromJson({
    'tipo': 'DOCUMENTOS_REQUISITOS',
    'situacao': 'SEM_DADOS_CONFIRMADOS',
    'itens': [{'itemId': '1', 'ordem': 1, 'texto': 'Doc'}],
  });
  expect(blocoSemDadosComItens.situacao, SituacaoBlocoPublicado.comItens);

  // Snapshot legado sem situacao infere comItens se itens nao vazio
  final blocoLegado = BlocoPublicado.fromJson({
    'tipo': 'DOCUMENTOS_REQUISITOS',
    'itens': [{'itemId': '1', 'ordem': 1, 'texto': 'Doc'}],
  });
  expect(blocoLegado.situacao, SituacaoBlocoPublicado.comItens);
});
```

- [ ] **Step 2: Rodar o teste para confirmar falha**

Run: `cd mobile && flutter test test/data/models/detalhe_servico_test.dart`  
Expected: FAIL (`NaturezaItemPublicado` e `SituacaoBlocoPublicado` indefinidos).

- [ ] **Step 3: Implementar enums e atualizar `ItemPublicado` e `BlocoPublicado` em `bloco_publicado.dart`**

Adicionar enums `NaturezaItemPublicado` e `SituacaoBlocoPublicado`, atualizar classes mantendo construtores `const`, listas `List.unmodifiable` e lógica de normalização em `BlocoPublicado.fromJson`.

- [ ] **Step 4: Executar os testes para confirmar aprovação**

Run: `cd mobile && flutter test test/data/models/detalhe_servico_test.dart`  
Expected: PASS em todos os testes do arquivo.

- [ ] **Step 5: Commit da Task 1**

```bash
git add mobile/lib/data/models/bloco_publicado.dart mobile/lib/data/models/detalhe_servico.dart mobile/test/data/models/detalhe_servico_test.dart
git commit -m "feat(mobile): evoluir modelos de bloco e item para contrato Onda 2"
```

---

### Task 2: Tokens de Alto Contraste e Tema Acessível

**Files:**
- Modify: `mobile/lib/core/theme.dart`
- Modify: `mobile/test/core/theme_test.dart`

**Interfaces:**
- Consumes: Diretrizes de cores e contraste do `HANDOFF-ONDA-2.md` (§1).
- Produces:
  - `AppTheme.alertForeground` (`Color(0xFF9A2F19)`)
  - `AppTheme.alertOutline` (`Color(0xFFC4492E)`)
  - `AppTheme.lightTheme.elevatedButtonTheme` com `minimumSize: Size(48, 56)`
  - `AppTheme.lightTheme.textButtonTheme` com `minimumSize: Size(48, 48)` e `MaterialTapTargetSize.padded`

- [ ] **Step 1: Escrever testes unitários em `theme_test.dart`**

```dart
test('AppTheme deve definir os tokens derivados de alto contraste da Onda 2', () {
  expect(AppTheme.alertForeground, const Color(0xFF9A2F19));
  expect(AppTheme.alertOutline, const Color(0xFFC4492E));
});

test('AppTheme lightTheme deve definir temas de botoes com alvos acessiveis sem largura infinita fixa', () {
  final theme = AppTheme.lightTheme;
  final elevatedStyle = theme.elevatedButtonTheme.style;
  expect(elevatedStyle?.minimumSize?.resolve({}), const Size(48.0, 56.0));

  final textStyle = theme.textButtonTheme.style;
  expect(textStyle?.minimumSize?.resolve({}), const Size(48.0, 48.0));
  expect(textStyle?.tapTargetSize?.resolve({}), MaterialTapTargetSize.padded);
});
```

- [ ] **Step 2: Rodar teste para verificar falha**

Run: `cd mobile && flutter test test/core/theme_test.dart`  
Expected: FAIL (`alertForeground` indefinido ou falha nos temas de botões).

- [ ] **Step 3: Implementar tokens e temas em `theme.dart`**

Adicionar `alertForeground = Color(0xFF9A2F19)` e `alertOutline = Color(0xFFC4492E)` à classe `AppTheme`. Atualizar `elevatedButtonTheme` para `Size(48, 56)` e configurar `textButtonTheme` com `Size(48, 48)` e `MaterialTapTargetSize.padded`.

- [ ] **Step 4: Executar os testes para confirmar aprovação**

Run: `cd mobile && flutter test test/core/theme_test.dart`  
Expected: PASS.

- [ ] **Step 5: Commit da Task 2**

```bash
git add mobile/lib/core/theme.dart mobile/test/core/theme_test.dart
git commit -m "feat(mobile): adicionar tokens de alto contraste e ajustar temas de botoes"
```

---

### Task 3: Refatoração Semântica e Resiliência dos Banners e Seções

**Files:**
- Modify: `mobile/lib/ui/widgets/detalhes/aviso_fonte_banner.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/secao_explicacao.dart`
- Modify: `mobile/lib/ui/widgets/detalhes/secao_fontes_oficiais.dart`
- Modify: `mobile/test/ui/widgets/detalhes/aviso_fonte_banner_test.dart`

**Interfaces:**
- Consumes: `AppTheme.alertForeground`, `AppTheme.alertBorder`.
- Produces:
  - `AvisoFonteBanner` sem `IntrinsicHeight` (usando `ClipRRect` + `Stack`/`Positioned`), com ícone em `alertForeground`.
  - `SecaoExplicacao` com `Semantics(header: true)` no título do serviço e nos cabeçalhos de bloco.
  - `SecaoFontesOficiais` com `Semantics(header: true)` em *"Fontes oficiais consultadas"*.

- [ ] **Step 1: Atualizar testes em `aviso_fonte_banner_test.dart` para validar contraste do ícone e ausência de IntrinsicHeight**

```dart
testWidgets('AvisoFonteBanner deve renderizar icone de alerta com alertForeground e sem IntrinsicHeight', (tester) async {
  // Configurar widget com referencia afetada
  // Verificar que não existe IntrinsicHeight na arvore do banner
  expect(find.byType(IntrinsicHeight), findsNothing);
  // Verificar icone com cor alertForeground
  final iconWidget = tester.widget<Icon>(find.byIcon(Icons.warning_amber_rounded));
  expect(iconWidget.color, AppTheme.alertForeground);
});
```

- [ ] **Step 2: Rodar teste para verificar falha**

Run: `cd mobile && flutter test test/ui/widgets/detalhes/aviso_fonte_banner_test.dart`  
Expected: FAIL (`IntrinsicHeight` ainda presente e/com cor errada).

- [ ] **Step 3: Implementar refatorações em `aviso_fonte_banner.dart`, `secao_explicacao.dart` e `secao_fontes_oficiais.dart`**

1. Em `aviso_fonte_banner.dart`: envolver o container em `Stack` com a barra lateral esquerda posicionada (`Positioned(left: 0, top: 0, bottom: 0, width: 4.0, child: Container(color: AppTheme.alertBorder))`), eliminando `IntrinsicHeight`. Definir ícone `color: AppTheme.alertForeground`.
2. Em `secao_explicacao.dart`: envolver `Text(detalhe.nome)` e os títulos de `_buildCardTexto` em `Semantics(header: true, child: ...)`.
3. Em `secao_fontes_oficiais.dart`: envolver o título `'Fontes oficiais consultadas'` em `Semantics(header: true, child: ...)`.

- [ ] **Step 4: Executar testes de widgets para confirmar aprovação**

Run: `cd mobile && flutter test test/ui/widgets/detalhes/aviso_fonte_banner_test.dart`  
Expected: PASS.

- [ ] **Step 5: Commit da Task 3**

```bash
git add mobile/lib/ui/widgets/detalhes/aviso_fonte_banner.dart mobile/lib/ui/widgets/detalhes/secao_explicacao.dart mobile/lib/ui/widgets/detalhes/secao_fontes_oficiais.dart mobile/test/ui/widgets/detalhes/aviso_fonte_banner_test.dart
git commit -m "refactor(mobile): eliminar IntrinsicHeight e adicionar Semantics header nas secoes"
```

---

### Task 4: Badges, Fonte por Item, Confirmação Oficial e Ausência Conhecida (`BlocoConteudo`)

**Files:**
- Modify: `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`
- Modify: `mobile/test/ui/widgets/detalhes/bloco_conteudo_test.dart`

**Interfaces:**
- Consumes:
  - `BlocoPublicado bloco`
  - `List<ReferenciaPublica> referencias` (opcional, padrão `const []`)
  - `void Function(String url)? onAbrirLink`
- Produces:
  - Renderização completa de badges de natureza (`Obrigatório` `#FFF0EB`/`#9A2F19`, `Recomendação` `#E6F3F1`/`#084F4F`, `Observação` `#F0F3F2`/`#1F2933`).
  - Marcador de etapas com `BorderRadius.circular(999)` resiliente a escala 200%.
  - Caixa calma de confirmação oficial (`#E6F3F1`, `liveRegion: false`).
  - Linha `Fonte: ...` (`>= 16sp`) desduplicada por item e botão de link `>= 48dp` fora de `MergeSemantics`.
  - Cartão neutro de ausência conhecida (`RN-05`) com cabeçalho semântico mantido quando documentos/etapas estiverem vazios ou `semDadosConfirmados`.
  - Omissão de atendimento vazio.

- [ ] **Step 1: Escrever testes unitários e de acessibilidade em `bloco_conteudo_test.dart`**

```dart
testWidgets('BlocoConteudo deve renderizar badges de natureza sem icone generico de check', (tester) async {
  // Bloco com item obrigatorio e item recomendacao
  // Validar badge text "Obrigatório" e "Recomendação"
  // Validar que Icons.check_circle_outline nao e renderizado
});

testWidgets('BlocoConteudo deve renderizar caixa calma de confirmacao oficial', (tester) async {
  // Item com requerConfirmacaoOficial: true
  // Validar texto "Confirme antes de seguir" e ausencia de liveRegion
});

testWidgets('BlocoConteudo deve desduplicar fontes por item e renderizar botao de link fora de MergeSemantics', (tester) async {
  // Validar linha "Fonte: Portal SEMFAS"
  // Validar que botao Consultar fonte possui minHeight 48
  // Validar que nao esta envolto em MergeSemantics com o texto
});

testWidgets('BlocoConteudo deve exibir cartao neutro de ausencia conhecida para documentos e etapas', (tester) async {
  // Bloco de documentos com itens vazio ou semDadosConfirmados
  // Validar presenca do titulo "O que levar (Documentos necessários)" com header: true
  // Validar texto "Documentos e requisitos não confirmados pela fonte"
});

testWidgets('BlocoConteudo deve suportar 320dp com fonte a 200% sem overflow', (tester) async {
  tester.view.physicalSize = const Size(320 * 3, 640 * 3);
  tester.view.devicePixelRatio = 3.0;
  // Pump com TextScaler.linear(2.0)
  // Verificar ausência de overflow errors
});
```

- [ ] **Step 2: Rodar testes para confirmar falhas esperadas**

Run: `cd mobile && flutter test test/ui/widgets/detalhes/bloco_conteudo_test.dart`  
Expected: FAIL (novos comportamentos não implementados).

- [ ] **Step 3: Implementar as evoluções em `bloco_conteudo.dart`**

1. Atualizar construtor para receber `List<ReferenciaPublica> referencias` e `void Function(String url)? onAbrirLink`.
2. Tratar ausência conhecida: se `atendimento` vazio, retorna `SizedBox.shrink()`. Se `documentosRequisitos` ou `etapas` vazio ou `semDadosConfirmados`, renderiza cabeçalho com `Semantics(header: true)` e cartão neutro com `liveRegion: false`.
3. Para itens de documentos: remover `Icons.check_circle_outline` genérico; renderizar badge opcional empilhado acima do texto; caixa calma se `requerConfirmacaoOficial`; linha de fonte desduplicada por `referenciaIds` (`>= 16sp`); e botão de link fora de `MergeSemantics` quando `urlOficial` for válida.
4. Para itens de etapas: trocar `BoxShape.circle` por `BorderRadius.circular(999)` no marcador numerado; empilhar texto, caixa calma, fonte e link com as mesmas garantias.

- [ ] **Step 4: Executar testes de `bloco_conteudo_test.dart` para confirmar aprovação**

Run: `cd mobile && flutter test test/ui/widgets/detalhes/bloco_conteudo_test.dart`  
Expected: PASS em todos os casos (badges, fontes, confirmação, ausência e escala 200%).

- [ ] **Step 5: Commit da Task 4**

```bash
git add mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart mobile/test/ui/widgets/detalhes/bloco_conteudo_test.dart
git commit -m "feat(mobile): implementar badges, confirmacao oficial e ausencia conhecida em BlocoConteudo"
```

---

### Task 5: Integração na Tela de Detalhes (`DetalhesServicoScreen`) e Verificação Completa da Suíte

**Files:**
- Modify: `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Modify: `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes: `BlocoConteudo` com suporte a ausência conhecida, badges e referências.
- Produces:
  - `DetalhesServicoScreen` garantindo sempre a exibição dos blocos de Documentos e Etapas com fallback para `SituacaoBlocoPublicado.semDadosConfirmados`.
  - Repasse consistente de `detalhe.referencias` e `_abrirLink`.

- [ ] **Step 1: Atualizar testes em `detalhes_servico_screen_test.dart`**

Adicionar teste garantindo que serviço sem blocos ou com blocos vazios exibe as seções de documentos e etapas com os cartões explicativos de ausência, além de passar referências e testar conformidade com diretrizes de acessibilidade:

```dart
testWidgets('DetalhesServicoScreen deve exibir secoes de documentos e etapas mesmo sem itens retornados (RN-05)', (tester) async {
  // Configurar mock com blocos vazios
  // Validar presenca de "O que levar (Documentos necessários)"
  // Validar presenca do cartao neutro RN-05
  // Validar presenca de "Como buscar atendimento (Passo a passo)"
  // Validar presenca do cartao neutro RN-05
});
```

- [ ] **Step 2: Rodar testes para confirmar falha**

Run: `cd mobile && flutter test test/ui/screens/detalhes_servico_screen_test.dart`  
Expected: FAIL (seções ainda eram omitidas quando `blocoDocumentos == null` ou vazio).

- [ ] **Step 3: Atualizar `detalhes_servico_screen.dart`**

Em `_buildCorpo()`, substituir a verificação condicional estrita de documentos e etapas:
```dart
// Bloco de Documentos / Requisitos (sempre renderizado)
BlocoConteudo(
  bloco: detalhe.blocoDocumentos ??
      const BlocoPublicado(
        tipo: TipoBlocoPublicado.documentosRequisitos,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      ),
  referencias: detalhe.referencias,
  onAbrirLink: _abrirLink,
),
const SizedBox(height: 20.0),

// Bloco de Etapas / Passo a Passo (sempre renderizado)
BlocoConteudo(
  bloco: detalhe.blocoEtapas ??
      const BlocoPublicado(
        tipo: TipoBlocoPublicado.etapas,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      ),
  referencias: detalhe.referencias,
  onAbrirLink: _abrirLink,
),
const SizedBox(height: 20.0),

// Bloco de Atendimento (renderizado apenas se houver itens)
if (detalhe.blocoAtendimento != null && detalhe.blocoAtendimento!.itens.isNotEmpty) ...[
  BlocoConteudo(
    bloco: detalhe.blocoAtendimento!,
    referencias: detalhe.referencias,
    onAbrirLink: _abrirLink,
  ),
  const SizedBox(height: 20.0),
],
```

- [ ] **Step 4: Executar suíte completa de testes mobile e verificação de integridade**

Run: `cd mobile && flutter test`  
Expected: 100% dos testes aprovados.

- [ ] **Step 5: Commit da Task 5**

```bash
git add mobile/lib/ui/screens/detalhes_servico_screen.dart mobile/test/ui/screens/detalhes_servico_screen_test.dart
git commit -m "feat(mobile): integrar blocos Onda 2 com garantia de exibicao e ausencia RN-05"
```

---

## Verificação e Comandos de Validação

Para cada etapa e na validação final da branch:
```bash
# 1. Análise estática de código (zero warnings / zero issues)
cd mobile && flutter analyze

# 2. Execução da suíte completa de testes unitários e de widgets
cd mobile && flutter test

# 3. Teste focado em tela estreita e escala máxima (320dp @ 200%)
cd mobile && flutter test test/ui/widgets/detalhes/bloco_conteudo_test.dart
```
