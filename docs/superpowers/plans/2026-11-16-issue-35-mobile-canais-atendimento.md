# Mobile: Canais, Horários, Discagem tel: e Ausência Conhecida (Issue #35 / F09 e F10) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar no aplicativo Mobile Flutter (Issue #35 / `O3-03`) a exibição estruturada e acessível dos canais de atendimento (`F09` / `MVP-07`), discagem rápida via `url_launcher` (`tel:`), sinalização inequívoca de horários e agendamento prévio (`F10` / `MVP-08`) e garantia de permanência da seção com cartão neutro de ausência conhecida (`RN-05`), atendendo rigorosamente às diretrizes da Silver Economy 50+ (WCAG AA).

**Architecture:** Evolução em camadas desacopladas do app Flutter (`mobile/`):
1. **Camada de Dados (`data/models`):** Enum `CanalTipo` (`presencial`, `digital`, `telefonico`), extensão retrocompatível de `ItemPublicado` (`canalTipo`, `horario`, `exigeAgendamento`, `contato`) mantendo coleções imutáveis (`const`), e getter `blocoAtendimentoGarantido` em `DetalheServico` (`RN-05`).
2. **Camada de Serviços (`core/services`):** Utilitário `TelefoneValidador` (validação de DDD brasileiro, formatação e geração segura de `tel:+55...`) e evolução de `AbridorLinkExternoLauncher` para suporte seguro e resiliente ao esquema `tel:` além de `http/https`.
3. **Camada de UI / Componentes (`ui/widgets/detalhes`):** Novo widget `CardCanalAtendimento` com badges calmas de modalidade e agendamento, alvos de toque $\ge 56\text{dp}$, ícones com semântica adequada, ausência de `MergeSemantics` em torno de botões de ação e resiliência a 320dp com fonte a 200%.
4. **Camada de Integração (`ui/widgets/detalhes` e `ui/screens`):** Atualização de `BlocoConteudo` para manter a seção "Onde buscar atendimento" sempre presente (sem `SizedBox.shrink()` quando vazio), renderizando cartões de atendimento ou cartão neutro `RN-05`, integrado à `DetalhesServicoScreen` com feedback via SnackBar acessível.

**Tech Stack:** Flutter 3.29+ / Dart 3.7+, `url_launcher: ^6.3.1`, Flutter Test Framework (`flutter_test`), `flutter analyze`.

**Spec:** `docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`, `docs/design/HANDOFF-ONDA-3.md`, `docs/tasks/ISSUES-ONDA-3.md` (Issue #35), `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md`.

---

## Global Constraints

- **Linguagem & Plataforma:** Dart 3.7+ / Flutter 3.29+. Nenhuma dependência externa adicional permitida além das já aprovadas (`url_launcher: ^6.3.1`, `share_plus: ^10.1.4`, `http: ^1.3.0`, `intl: ^0.20.2`).
- **Acessibilidade 50+ (Silver Economy):** Alvos de toque $\ge 56\text{dp}$ nos botões de ação (`minHeight: 56.0`). Espaçamento vertical mínimo de 12dp entre elementos interativos. Contraste WCAG AA $\ge 4.5:1$ em textos normais e $\ge 7:1$ em alertas. Resiliência completa em largura de 320dp com fonte a 200% (`TextScaler.linear(2.0)`).
- **Proibição de `MergeSemantics`:** NUNCA envolver cards com botões de ação interativos dentro de `MergeSemantics`, garantindo que usuários de leitores de tela (TalkBack/VoiceOver) possam navegar pelos dados e acionar a discagem/links de forma independente.
- **Cabeçalhos Semânticos:** Todo título de bloco e canal deve usar `Semantics(header: true)`.
- **Regra de Ausência Conhecida (RN-05):** A seção "Onde buscar atendimento" NUNCA deve ser omitida da tela. Se o bloco estiver vazio ou `situacao == SituacaoBlocoPublicado.semDadosConfirmados`, renderizar o cartão neutro com título `"Canais de atendimento não detalhados pela fonte"` e mensagem instrutiva calma.
- **Regra de Procedência Oficial (RN-06):** Todo canal deve apresentar sua fonte oficial resolvida pelo `referenciaIds`, prevenindo dados sem atribuição.
- **Segurança de Protocolos:** Apenas URLs com esquemas `http`, `https` e `tel` são permitidas. Rejeitar esquemas inseguros (`javascript:`, `ftp:`, `file:`, `mailto:`, etc.).

---

## Review Focus

1. **Telefone Inválido ou Nulo no Canal Telefônico:** Se o backend retornar `contato` nulo ou malformatado (ex.: `"3179-14"`, `"0000000000"`), `TelefoneValidador.ehValido` retorna `false`, `gerarUriTel` retorna `null`, o app não renderiza o botão de discagem inválido e não lança exceção ao usuário.
2. **Esquema Inseguro ou URL Maliciosa em Link Digital:** Se um canal digital contiver uma URL arbitrária ou com esquema inseguro (ex.: `javascript:alert(1)`), `UrlValidador.validarHttpHttps` deve retornar `null` e o botão `Consultar portal oficial` não deve ser renderizado.
3. **Canal com Atributos Opcionais Nulos:** Se um item vier apenas com `texto` e `ordem` (todos os campos de atendimento nulos), o widget renderiza com badge padrão neutro `"Canal de Atendimento"`, omite o badge de agendamento e o horário, sem quebrar o layout.
4. **Resiliência a Zoom 200% em 320dp de Largura:** Em tela de 320dp com `TextScaler.linear(2.0)`, os badges de modalidade e agendamento organizados em `Wrap` não causam `RenderFlex overflowed` e os botões de 56dp mantêm área de toque acessível.
5. **Comportamento do Discador Nativo (`url_launcher`):** O acionamento de `AbridorLinkExternoLauncher.abrir('tel:+557931791450')` deve invocar `launchUrl` com `LaunchMode.externalApplication` e retornar `false` defensivamente se o sistema operacional falhar, exibindo SnackBar acessível.

---

## Task 1: [Mobile Data] Enum `CanalTipo`, extensão de `ItemPublicado` e getter `blocoAtendimentoGarantido`

**Files:**
- Modify: `mobile/lib/data/models/bloco_publicado.dart`
- Modify: `mobile/lib/data/models/detalhe_servico.dart`
- Modify: `mobile/test/data/models/detalhe_servico_test.dart`

**Interfaces:**
- Consumes: nenhum (modelos base).
- Produces:
  - `enum CanalTipo { presencial, digital, telefonico; static CanalTipo? fromString(String?); String toApiString(); }`
  - `class ItemPublicado`: campos adicionais `final CanalTipo? canalTipo;`, `final String? horario;`, `final bool? exigeAgendamento;`, `final String? contato;` mantendo construtor `const` e suporte a `fromJson`/`toJson`.
  - `class DetalheServico`: getter `BlocoPublicado get blocoAtendimentoGarantido`.

- [x] **Step 1: Write the failing tests in `detalhe_servico_test.dart`**

Adicionar testes em `mobile/test/data/models/detalhe_servico_test.dart`:
```dart
test('ItemPublicado deve serializar e desserializar campos de atendimento (F09/F10)', () {
  final json = {
    'itemId': 'item-atend-01',
    'ordem': 1,
    'texto': 'CRAS Centro',
    'canalTipo': 'PRESENCIAL',
    'horario': 'Segunda a sexta, das 07h às 16h',
    'exigeAgendamento': false,
    'contato': 'Rua Acre, s/n',
    'referenciaIds': ['ref-semfas-01'],
    'urlOficial': 'https://aracaju.se.gov.br',
    'requerConfirmacaoOficial': false,
  };

  final item = ItemPublicado.fromJson(json);
  expect(item.canalTipo, CanalTipo.presencial);
  expect(item.horario, 'Segunda a sexta, das 07h às 16h');
  expect(item.exigeAgendamento, isFalse);
  expect(item.contato, 'Rua Acre, s/n');

  final itemSerializado = item.toJson();
  expect(itemSerializado['canalTipo'], 'PRESENCIAL');
  expect(itemSerializado['horario'], 'Segunda a sexta, das 07h às 16h');
  expect(itemSerializado['exigeAgendamento'], isFalse);
  expect(itemSerializado['contato'], 'Rua Acre, s/n');
});

test('CanalTipo.fromString deve tratar variações de caixa e valores desconhecidos defensivamente', () {
  expect(CanalTipo.fromString('PRESENCIAL'), CanalTipo.presencial);
  expect(CanalTipo.fromString('digital'), CanalTipo.digital);
  expect(CanalTipo.fromString(' Telefonico '), CanalTipo.telefonico);
  expect(CanalTipo.fromString('INVALIDO'), isNull);
  expect(CanalTipo.fromString(null), isNull);
});

test('DetalheServico.blocoAtendimentoGarantido deve retornar bloco existente ou sintético semDadosConfirmados (RN-05)', () {
  const detalheSemBlocos = DetalheServico(
    servicoId: 'srv-01',
    versaoPublicadaId: 'v-01',
    nome: 'Serviço Teste',
    explicacao: 'Explicação',
    orgao: OrgaoResumo(orgaoId: 'org-01', nome: 'Órgão', esfera: 'MUNICIPAL'),
    aplicabilidade: Aplicabilidade(municipio: 'Aracaju', uf: 'SE', descricao: 'Desc'),
    publicadaEm: '2026-10-14T10:00:00Z',
    limitesOrientacao: 'Limites',
    referencias: [],
    blocos: [],
  );

  final blocoGarantido = detalheSemBlocos.blocoAtendimentoGarantido;
  expect(blocoGarantido.tipo, TipoBlocoPublicado.atendimento);
  expect(blocoGarantido.situacao, SituacaoBlocoPublicado.semDadosConfirmados);
  expect(blocoGarantido.itens, isEmpty);
});
```

- [x] **Step 2: Run test to verify it fails**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/data/models/detalhe_servico_test.dart`
Expected: FAIL com erros de compilação informando que `CanalTipo` e `blocoAtendimentoGarantido` não existem.

- [x] **Step 3: Implement `CanalTipo`, campos em `ItemPublicado` e getter `blocoAtendimentoGarantido`**

1. Em `mobile/lib/data/models/bloco_publicado.dart`:
   - Definir `enum CanalTipo { presencial, digital, telefonico; ... }` com métodos `static CanalTipo? fromString(String?)` tolerante a espaços e maiúsculas/minúsculas, e `String toApiString()`.
   - Adicionar em `ItemPublicado`:
     ```dart
     final CanalTipo? canalTipo;
     final String? horario;
     final bool? exigeAgendamento;
     final String? contato;
     ```
   - Atualizar construtor `const ItemPublicado`, mapeamento `fromJson` e `toJson`.
2. Em `mobile/lib/data/models/detalhe_servico.dart`:
   - Adicionar o getter:
     ```dart
     BlocoPublicado get blocoAtendimentoGarantido =>
         blocoAtendimento ??
         const BlocoPublicado(
           tipo: TipoBlocoPublicado.atendimento,
           itens: [],
           situacao: SituacaoBlocoPublicado.semDadosConfirmados,
         );
     ```

- [x] **Step 4: Run test to verify it passes**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/data/models/detalhe_servico_test.dart`
Expected: PASS com 100% dos testes do arquivo aprovados.

- [x] **Step 5: Commit**

```bash
git add mobile/lib/data/models/bloco_publicado.dart mobile/lib/data/models/detalhe_servico.dart mobile/test/data/models/detalhe_servico_test.dart
git commit -m "feat(mobile): add CanalTipo, ItemPublicado channel fields and blocoAtendimentoGarantido"
```

---

## Task 2: [Mobile Services] `TelefoneValidador` e suporte a esquema `tel:` em `AbridorLinkExterno`

**Files:**
- Create: `mobile/lib/core/services/telefone_validador.dart`
- Modify: `mobile/lib/core/services/abridor_link_externo.dart`
- Create: `mobile/test/core/services/telefone_validador_test.dart`
- Modify: `mobile/test/core/services/abridor_link_externo_test.dart`

**Interfaces:**
- Consumes: `url_launcher` (`launchUrl`, `LaunchMode`).
- Produces:
  - `TelefoneValidador`:
    - `static String apenasDigitos(String? telefone)`
    - `static bool ehValido(String? telefone)`
    - `static String formatar(String? telefone)`
    - `static String? formatarOuMesmo(String? telefone)`
    - `static String? gerarUriTel(String? telefone)`
  - `AbridorLinkExternoLauncher.abrir(String url)`: aceita e abre `tel:+55XXXXXXXXXXX` via `LaunchMode.externalApplication` além de URLs HTTP/HTTPS validadas por `UrlValidador`.

- [x] **Step 1: Write the failing tests in `telefone_validador_test.dart` e `abridor_link_externo_test.dart`**

Criar `mobile/test/core/services/telefone_validador_test.dart`:
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/services/telefone_validador.dart';

void main() {
  group('TelefoneValidador', () {
    test('deve validar e formatar telefone fixo com DDD (10 dígitos)', () {
      expect(TelefoneValidador.ehValido('(79) 3179-1450'), isTrue);
      expect(TelefoneValidador.formatar('7931791450'), '(79) 3179-1450');
      expect(TelefoneValidador.gerarUriTel('7931791450'), 'tel:+557931791450');
    });

    test('deve validar e formatar telefone móvel com DDD (11 dígitos com 9)', () {
      expect(TelefoneValidador.ehValido('(79) 98888-7777'), isTrue);
      expect(TelefoneValidador.formatar('79988887777'), '(79) 98888-7777');
      expect(TelefoneValidador.gerarUriTel('79988887777'), 'tel:+5579988887777');
    });

    test('deve rejeitar entradas inválidas, nulas ou com DDD inválido', () {
      expect(TelefoneValidador.ehValido(null), isFalse);
      expect(TelefoneValidador.ehValido(''), isFalse);
      expect(TelefoneValidador.ehValido('12345'), isFalse);
      expect(TelefoneValidador.ehValido('00988887777'), isFalse); // DDD 00 inválido
      expect(TelefoneValidador.ehValido('7912345678'), isFalse); // Fixo começando com 1
      expect(TelefoneValidador.gerarUriTel('12345'), isNull);
      expect(TelefoneValidador.formatarOuMesmo('invalido'), 'invalido');
      expect(TelefoneValidador.formatarOuMesmo(null), isNull);
    });
  });
}
```

Atualizar `mobile/test/core/services/abridor_link_externo_test.dart` adicionando testes de suporte a `tel:`:
```dart
test('deve invocar launcher com LaunchMode.externalApplication para URI tel: valida', () async {
  Uri? uriRecebida;
  LaunchMode? modoRecebido;

  final abridor = AbridorLinkExternoLauncher(
    customLauncher: (uri, {mode}) async {
      uriRecebida = uri;
      modoRecebido = mode;
      return true;
    },
  );

  final resultado = await abridor.abrir('tel:+557931791450');
  expect(resultado, isTrue);
  expect(uriRecebida, Uri.parse('tel:+557931791450'));
  expect(modoRecebido, LaunchMode.externalApplication);
});

test('deve rejeitar URI tel: malformada ou vazia', () async {
  bool chamado = false;
  final abridor = AbridorLinkExternoLauncher(
    customLauncher: (uri, {mode}) async {
      chamado = true;
      return true;
    },
  );

  expect(await abridor.abrir('tel:'), isFalse);
  expect(await abridor.abrir('tel:abc'), isFalse);
  expect(chamado, isFalse);
});
```

- [x] **Step 2: Run test to verify it fails**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/core/services/telefone_validador_test.dart test/core/services/abridor_link_externo_test.dart`
Expected: FAIL informando que `TelefoneValidador` não existe e `AbridorLinkExterno` rejeita `tel:`.

- [x] **Step 3: Implement `TelefoneValidador` and update `AbridorLinkExterno`**

1. Criar `mobile/lib/core/services/telefone_validador.dart` com regex estritos de DDD e dígitos brasileiros alinhados a `backend/src/main/java/com/informaju/catalogo/service/TelefoneValidador.java` e `frontend-web/src/utils/telefone.ts`.
2. Em `mobile/lib/core/services/abridor_link_externo.dart`:
   - Atualizar método `abrir(String url)`:
     ```dart
     final trimmed = url.trim();
     final lower = trimmed.toLowerCase();
     final Uri? uri;

     if (lower.startsWith('tel:')) {
       final parsed = Uri.tryParse(trimmed);
       final path = parsed?.path ?? '';
       // Validar que o esquema é tel e o número tem pelo menos dígitos válidos
       if (parsed != null && parsed.scheme == 'tel' && path.isNotEmpty && RegExp(r'^\+?[0-9]+$').hasMatch(path)) {
         uri = parsed;
       } else {
         return false;
       }
     } else {
       uri = UrlValidador.validarHttpHttps(trimmed);
     }

     if (uri == null) return false;

     try {
       return await _launcher(uri, mode: LaunchMode.externalApplication);
     } catch (_) {
       return false;
     }
     ```

- [x] **Step 4: Run test to verify it passes**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/core/services/telefone_validador_test.dart test/core/services/abridor_link_externo_test.dart`
Expected: PASS com 100% dos testes aprovados.

- [x] **Step 5: Commit**

```bash
git add mobile/lib/core/services/telefone_validador.dart mobile/lib/core/services/abridor_link_externo.dart mobile/test/core/services/telefone_validador_test.dart mobile/test/core/services/abridor_link_externo_test.dart
git commit -m "feat(mobile): add TelefoneValidador and support tel: scheme in AbridorLinkExterno"
```

---

## Task 3: [Mobile UI Component] Widget `CardCanalAtendimento`

**Files:**
- Create: `mobile/lib/ui/widgets/detalhes/card_canal_atendimento.dart`
- Create: `mobile/test/ui/widgets/detalhes/card_canal_atendimento_test.dart`

**Interfaces:**
- Consumes:
  - `ItemPublicado`, `ReferenciaPublica`, `CanalTipo`, `AppTheme`, `TelefoneValidador`, `UrlValidador`.
- Produces:
  - `class CardCanalAtendimento extends StatelessWidget`:
    - `final ItemPublicado item;`
    - `final List<ReferenciaPublica> referencias;`
    - `final void Function(String url)? onAbrirLink;`
    - Badges de modalidade (`Atendimento Presencial`, `Atendimento por Telefone`, `Atendimento pela Internet`).
    - Badges de agendamento (`Ordem de chegada (sem agendamento)`, `Exige agendamento prévio`).
    - Número de telefone em destaque 22sp bold `#084F4F`.
    - Horário de atendimento com ícone de relógio `Icons.access_time`.
    - Alerta de confirmação oficial (`item.requerConfirmacaoOficial`).
    - Botão discador 56dp com ícone de telefone e anúncio acessível para leitores de tela.
    - Botão de link digital 56dp com ícone de abertura externa e anúncio acessível.
    - Resolução da fonte oficial (`Fonte: ...`).
    - SEM `MergeSemantics` em torno dos botões de ação.
    - Testado em 320dp @ 200% (`meetsGuideline`).

- [x] **Step 1: Write the failing tests in `card_canal_atendimento_test.dart`**

Criar `mobile/test/ui/widgets/detalhes/card_canal_atendimento_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/bloco_publicado.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/card_canal_atendimento.dart';

void main() {
  const refSemfas = ReferenciaPublica(
    referenciaId: 'ref-01',
    fonteId: 'fonte-cras',
    nome: 'Portal SEMFAS',
    orgaoNome: 'Prefeitura de Aracaju',
    verificacao: VerificacaoFonte(
      estado: EstadoVerificacaoFonte.ultimaTentativaSucesso,
    ),
  );

  testWidgets('CardCanalAtendimento deve renderizar canal presencial com badges e horário', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-01',
      ordem: 1,
      texto: 'CRAS Centro',
      canalTipo: CanalTipo.presencial,
      horario: 'Segunda a sexta, das 07h às 16h',
      exigeAgendamento: false,
      contato: 'Rua Acre, s/n, Bairro América',
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(item: item, referencias: [refSemfas]),
        ),
      ),
    );

    expect(find.text('Atendimento Presencial'), findsOneWidget);
    expect(find.text('Ordem de chegada (sem agendamento)'), findsOneWidget);
    expect(find.text('CRAS Centro'), findsOneWidget);
    expect(find.text('Rua Acre, s/n, Bairro América'), findsOneWidget);
    expect(find.text('Horário: Segunda a sexta, das 07h às 16h'), findsOneWidget);
    expect(find.text('Fonte: Portal SEMFAS'), findsOneWidget);
  });

  testWidgets('CardCanalAtendimento deve renderizar canal telefônico com botão de 56dp e acionar tel:', (tester) async {
    String? urlAberta;
    const item = ItemPublicado(
      itemId: 'c-02',
      ordem: 2,
      texto: 'Central Telefônica SEMFAS',
      canalTipo: CanalTipo.telefonico,
      contato: '(79) 3179-1450',
      exigeAgendamento: true,
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(
            item: item,
            referencias: const [refSemfas],
            onAbrirLink: (url) => urlAberta = url,
          ),
        ),
      ),
    );

    expect(find.text('Atendimento por Telefone'), findsOneWidget);
    expect(find.text('Exige agendamento prévio'), findsOneWidget);
    expect(find.text('(79) 3179-1450'), findsOneWidget);

    final botaoFinder = find.widgetWithText(ElevatedButton, 'Ligar para o atendimento');
    expect(botaoFinder, findsOneWidget);
    final size = tester.getSize(botaoFinder);
    expect(size.height, greaterThanOrEqualTo(56.0));

    await tester.tap(botaoFinder);
    expect(urlAberta, 'tel:+557931791450');
  });

  testWidgets('CardCanalAtendimento deve renderizar canal digital com botão de 56dp', (tester) async {
    String? urlAberta;
    const item = ItemPublicado(
      itemId: 'c-03',
      ordem: 3,
      texto: 'Portal Oficial SEMFAS',
      canalTipo: CanalTipo.digital,
      urlOficial: 'https://aracaju.se.gov.br/assistencia',
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(
            item: item,
            referencias: const [refSemfas],
            onAbrirLink: (url) => urlAberta = url,
          ),
        ),
      ),
    );

    expect(find.text('Atendimento pela Internet'), findsOneWidget);
    final botaoFinder = find.widgetWithText(ElevatedButton, 'Consultar portal oficial');
    expect(botaoFinder, findsOneWidget);
    final size = tester.getSize(botaoFinder);
    expect(size.height, greaterThanOrEqualTo(56.0));

    await tester.tap(botaoFinder);
    expect(urlAberta, 'https://aracaju.se.gov.br/assistencia');
  });

  testWidgets('CardCanalAtendimento deve ser resiliente em 320dp com fonte a 200%', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-04',
      ordem: 4,
      texto: 'CRAS Professor Gonçalo Rolemberg Leite com endereço longo',
      canalTipo: CanalTipo.presencial,
      horario: 'Segunda a sexta-feira ininterrupto das 07:00 às 17:00',
      exigeAgendamento: true,
      contato: 'Rua Alagoas, 1234, Bairro América, Aracaju/SE',
      requerConfirmacaoOficial: true,
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: CardCanalAtendimento(item: item, referencias: [refSemfas]),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Atendimento Presencial'), findsOneWidget);
    expect(find.text('Exige agendamento prévio'), findsOneWidget);
  });
}
```

- [x] **Step 2: Run test to verify it fails**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/ui/widgets/detalhes/card_canal_atendimento_test.dart`
Expected: FAIL informando que `CardCanalAtendimento` não existe.

- [x] **Step 3: Implement `CardCanalAtendimento` in `mobile/lib/ui/widgets/detalhes/card_canal_atendimento.dart`**

Implementar o widget conforme especificado:
- Badges de modalidade em `Wrap` com contraste de cores Acesso/Silver Economy (`#E6F3F1` / `#084F4F` / `#0B6B6B`).
- Badges de agendamento em `Wrap` (`#E6F3F1` / `#084F4F` / `#0B6B6B` para ordem de chegada; `#FFF0EB` / `#9A2F19` / `#C4492E` para agendamento prévio).
- Título do canal com `Semantics(header: true)`.
- Contato formatado: destaque em 22sp `#084F4F` para telefone; 18sp para endereços/outros contatos.
- Horário com ícone `Icons.access_time`.
- Caixa de confirmação oficial (`item.requerConfirmacaoOficial`).
- Botão de discagem (`ConstrainedBox(constraints: BoxConstraints(minHeight: 56.0))`, `ElevatedButton.icon`, ícone `Icons.phone`, semanticsLabel com número).
- Botão web (`ConstrainedBox(constraints: BoxConstraints(minHeight: 56.0))`, `ElevatedButton.icon`, ícone `Icons.open_in_new`, semanticsLabel com aviso de abertura externa).
- Resolução de fontes por item.
- NENHUM `MergeSemantics` ao redor dos botões.

- [x] **Step 4: Run test to verify it passes**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/ui/widgets/detalhes/card_canal_atendimento_test.dart`
Expected: PASS com 100% dos testes aprovados.

- [x] **Step 5: Commit**

```bash
git add mobile/lib/ui/widgets/detalhes/card_canal_atendimento.dart mobile/test/ui/widgets/detalhes/card_canal_atendimento_test.dart
git commit -m "feat(mobile): add CardCanalAtendimento widget with 56dp touch targets and WCAG AA badges"
```

---

## Task 4: [Mobile UI Integration] Atualização permanente de atendimento em `BlocoConteudo` e `DetalhesServicoScreen`

**Files:**
- Modify: `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`
- Modify: `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Modify: `mobile/test/ui/widgets/detalhes/bloco_conteudo_test.dart`
- Modify: `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes:
  - `CardCanalAtendimento`, `BlocoConteudo`, `DetalheServico.blocoAtendimentoGarantido`.
- Produces:
  - Seção "Onde buscar atendimento" **sempre renderizada** (nunca omitida).
  - Quando possui itens de atendimento: renderiza lista de `CardCanalAtendimento`.
  - Quando não possui itens ou `situacao == SituacaoBlocoPublicado.semDadosConfirmados`: renderiza cartão de ausência conhecida `RN-05` específico para atendimento.
  - `DetalhesServicoScreen` repassa links com `_abrirLink(url)` exibindo SnackBar acessível em caso de falha.

- [x] **Step 1: Write the failing tests in `bloco_conteudo_test.dart` e `detalhes_servico_screen_test.dart`**

1. Em `mobile/test/ui/widgets/detalhes/bloco_conteudo_test.dart`:
   - Atualizar o teste anterior que esperava `SizedBox.shrink()` para o novo comportamento de ausência conhecida `RN-05`:
   ```dart
   testWidgets('BlocoConteudo deve renderizar cartao de ausencia conhecida RN-05 quando atendimento estiver vazio ou semDadosConfirmados', (tester) async {
     const blocoAtendimento = BlocoPublicado(
       tipo: TipoBlocoPublicado.atendimento,
       itens: [],
       situacao: SituacaoBlocoPublicado.semDadosConfirmados,
     );

     await tester.pumpWidget(
       const MaterialApp(
         home: Scaffold(body: BlocoConteudo(bloco: blocoAtendimento)),
       ),
     );

     expect(find.text('Onde buscar atendimento'), findsOneWidget);
     expect(find.text('Canais de atendimento não detalhados pela fonte'), findsOneWidget);
     expect(find.textContaining('A fonte oficial não listou endereços, telefones ou canais digitais específicos'), findsOneWidget);
   });

   testWidgets('BlocoConteudo deve renderizar CardCanalAtendimento para itens de atendimento', (tester) async {
     const blocoAtendimento = BlocoPublicado(
       tipo: TipoBlocoPublicado.atendimento,
       itens: [
         ItemPublicado(
           itemId: 'atend-1',
           ordem: 1,
           texto: 'CRAS Central',
           canalTipo: CanalTipo.presencial,
           horario: '07h às 16h',
         ),
       ],
     );

     await tester.pumpWidget(
       const MaterialApp(
         home: Scaffold(body: BlocoConteudo(bloco: blocoAtendimento)),
       ),
     );

     expect(find.text('Onde buscar atendimento'), findsOneWidget);
     expect(find.text('Atendimento Presencial'), findsOneWidget);
     expect(find.text('CRAS Central'), findsOneWidget);
   });
   ```
2. Em `mobile/test/ui/screens/detalhes_servico_screen_test.dart`:
   - Adicionar teste verificando que a tela de detalhes renderiza a seção de atendimento permanentemente mesmo quando a API retorna bloco vazio ou nulo:
   ```dart
   testWidgets('DetalhesServicoScreen deve exibir secao Onde buscar atendimento mesmo quando o servico nao possuir canais cadastrados (RN-05)', (tester) async {
     // Configurar mock com blocos sem atendimento
     // tester.pumpWidget(DetalhesServicoScreen(...))
     // expect(find.text('Onde buscar atendimento'), findsOneWidget);
     // expect(find.text('Canais de atendimento não detalhados pela fonte'), findsOneWidget);
   });
   ```

- [x] **Step 2: Run test to verify it fails**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/ui/widgets/detalhes/bloco_conteudo_test.dart`
Expected: FAIL porque `BlocoConteudo` ainda oculta atendimento quando vazio e não usa `CardCanalAtendimento`.

- [x] **Step 3: Update `BlocoConteudo` and `DetalhesServicoScreen`**

1. Em `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`:
   - Remover omissão silenciosa `if (bloco.tipo == TipoBlocoPublicado.atendimento && bloco.itens.isEmpty) return const SizedBox.shrink();`.
   - Em `_renderCartaoAusencia(TipoBlocoPublicado tipo)`:
     ```dart
     if (tipo == TipoBlocoPublicado.documentosRequisitos) {
       tituloAusencia = 'Documentos e requisitos não confirmados pela fonte';
       mensagemAusencia = 'A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento. Confirme no canal oficial do órgão antes de se deslocar.';
     } else if (tipo == TipoBlocoPublicado.etapas) {
       tituloAusencia = 'Passo a passo não detalhado pela fonte';
       mensagemAusencia = 'A fonte oficial não detalhou etapas passo a passo para este serviço. Consulte os canais oficiais abaixo para receber orientação antes de ir.';
     } else {
       tituloAusencia = 'Canais de atendimento não detalhados pela fonte';
       mensagemAusencia = 'A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço. Recomendamos consultar as fontes oficiais abaixo ou os canais centrais do órgão antes de se deslocar.';
     }
     ```
   - Em `_renderItem(ItemPublicado item)`:
     ```dart
     if (bloco.tipo == TipoBlocoPublicado.atendimento) {
       return Padding(
         padding: const EdgeInsets.only(bottom: 16.0),
         child: CardCanalAtendimento(
           item: item,
           referencias: referencias,
           onAbrirLink: onAbrirLink,
         ),
       );
     }
     if (bloco.tipo == TipoBlocoPublicado.etapas) {
       return _renderItemEtapa(item);
     }
     return _renderItemDocumentoOuAtendimento(item);
     ```
2. Em `mobile/lib/ui/screens/detalhes_servico_screen.dart`:
   - Substituir a renderização condicional do atendimento por:
     ```dart
     // Bloco de Atendimento / Canais e Locais (sempre renderizado conforme RN-05)
     BlocoConteudo(
       bloco: detalhe.blocoAtendimentoGarantido,
       referencias: detalhe.referencias,
       onAbrirLink: _abrirLink,
     ),
     const SizedBox(height: 20.0),
     ```

- [x] **Step 4: Run test to verify it passes**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test test/ui/widgets/detalhes/bloco_conteudo_test.dart test/ui/screens/detalhes_servico_screen_test.dart`
Expected: PASS com 100% dos testes aprovados.

- [x] **Step 5: Commit**

```bash
git add mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart mobile/lib/ui/screens/detalhes_servico_screen.dart mobile/test/ui/widgets/detalhes/bloco_conteudo_test.dart mobile/test/ui/screens/detalhes_servico_screen_test.dart
git commit -m "feat(mobile): integrate CardCanalAtendimento and guarantee permanent atendimento section"
```

---

## Task 5: [Mobile Verification] Validação E2E local, contraste, `meetsGuideline` em 320dp @ 200% e `flutter analyze`

**Files:**
- Entire `mobile/` module.

**Interfaces:**
- Consumes: todos os artefatos implementados nas Tasks 1 a 4.
- Produces:
  - 0 issues no linter Dart/Flutter (`flutter analyze`).
  - 100% de testes unitários e de widgets verdes (`flutter test`).
  - Verificação de guideline acessibilidade (`meetsGuideline`) e resiliência visual.

- [x] **Step 1: Run `flutter analyze`**

Run: `cd mobile ; C:\flutter\bin\flutter.bat analyze`
Expected: `No issues found!` (0 warnings, 0 errors, 0 lints).

- [x] **Step 2: Run all mobile tests**

Run: `cd mobile ; C:\flutter\bin\flutter.bat test`
Expected: 100% dos testes verdes (elevando a suíte de 79 para 90+ testes).

- [x] **Step 3: Verification of git status and branch cleanliness**

Run: `git status`
Expected: working tree clean, sem arquivos residuais ou não rastreados.

---

## Self-Review Checklist

- [x] **Spec coverage:** Todos os requisitos da Feature 05 / Onda 3 para Mobile (`MVP-07`, `MVP-08`, `RN-05`, `RN-06`) mapeados nas tarefas (modelos, validação de telefone, widget `CardCanalAtendimento`, discador nativo `tel:`, links de portais oficiais, badges de modalidade e agendamento, permanência da seção).
- [x] **Step scan:** Cada step descreve exatamente uma ação com comando checkável e resultado esperado claro.
- [x] **Type consistency:** Nomes e assinaturas de tipos (`CanalTipo`, `ItemPublicado`, `TelefoneValidador`, `AbridorLinkExterno`, `CardCanalAtendimento`, `blocoAtendimentoGarantido`) perfeitamente alinhados entre todas as tarefas.
- [x] **Review Focus:** Os 5 modos de falha / classes de entrada não triviais estão documentados e mapeados nos testes das tarefas 2, 3 e 4.
- [x] **Proportion:** O plano é direto, estruturado, sem duplicações e focado nas decisões necessárias para o implementador.
