# Feature 01: Tela de Busca de Serviços Públicos no Mobile com Flutter (Issue #9) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar a tela mobile acessível de busca e listagem de serviços públicos em Flutter 3.29+ / Dart 3.7+ para o público 50+ em Aracaju, consumindo o endpoint real `GET /api/v1/servicos` e reproduzindo fielmente a identidade visual Acesso e os design tokens consolidados no handoff da Onda 1.

**Architecture:** Camada de apresentação em Flutter seguindo separação limpa de responsabilidades: `core/theme.dart` (design tokens WCAG AA do Handoff v1.1.0), `data/models/` (DTOs imutáveis da busca conforme ADR-021), `data/datasources/` (`CatalogoApiClient` com `http.Client` desacoplado para chamadas seguras e testáveis), `ui/widgets/` (componentes acessíveis isolados com alvos de toque >= 48dp) e `ui/screens/` (`BuscaServicosScreen` como tela principal com controle de estados: inicial, carregando, lista, sem correspondência e erro).

**Tech Stack:** Flutter 3.29+, Dart 3.7+, package `http` (^1.3.0), Material 3 com tokens customizados do InformAju, `flutter_test`.

**Spec:**
- [docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md](../../features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md) (Seção 5 - Raia Frontend Mobile)
- [docs/design/HANDOFF-ONDA-1.md](../../design/HANDOFF-ONDA-1.md) (Handoff UI/UX v1.1.0 da Onda 1)
- [docs/design/handoff/tokens-onda-1.json](../../design/handoff/tokens-onda-1.json) (Design tokens oficiais)
- [docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md](../../development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md) (ADR-021, Seção 3.1)
- [.agent/skills/acessibilidade-50-mais/SKILL.md](../../../.agent/skills/acessibilidade-50-mais/SKILL.md) (Diretrizes de acessibilidade 50+)

## Global Constraints

- Plataforma e Versões: Flutter >= 3.29.0 e Dart >= 3.7.0 no diretório `mobile/`.
- Paleta Oficial Acesso: Teal Primário `#0B6B6B`, Teal Escuro `#084F4F`, Teal Suave `#E6F3F1`, Coral `#FF7A5C`, Texto Primário `#1F2933`, Texto Secundário `#46534F`, Superfície `#F7FAF9`, Fundo Neutro `#F0F3F2`, Borda de Campo `#7B8985` e Divisórias `#D7DEDC`.
- Tipografia e Legibilidade 50+: Título mobile 28sp (peso 700), Título de card 22-24sp (peso 600), Corpo 18sp (peso 400, entrelinha 1.5-1.6), Legenda/Aracaju 16sp.
- Alvos de Toque Inegociáveis: Todo botão, campo e card interativo deve possuir área mínima de toque de 48x48dp (campo e botão principal de busca com altura mínima de 56dp).
- Empilhamento Mobile: No mobile, o campo de busca e o botão "Buscar" ficam empilhados verticalmente com separação de 12dp.
- Sem Rolagem Infinita: Paginação acessível com botões visíveis "Página Anterior" e "Próxima Página", e texto indicador "Página X de Y".
- Anti-Jargão e Acolhimento: Proibido exibir códigos técnicos (404, 500, SocketException). Mensagens humanas e acolhedoras para erro e busca vazia.
- Contrato da API: Consumir `GET /api/v1/servicos?termo={termo}&pagina={pagina}&tamanhoPagina={tamanhoPagina}` com envelope padronizado (`data` como lista e `meta` como objeto de paginação).

## Review Focus

1. **Termo vazio ou apenas espaços em branco:** O usuário pressiona "Buscar" sem digitar nada ou apenas espaços. A interface deve barrar localmente o envio, exibindo alerta textual amigável sem chamar a API e sem disparar erro HTTP 422.
2. **Falha de conexão / timeout do backend:** O aplicativo deve capturar exceções de rede e exibir o componente de feedback de erro amigável com botão "Tentar novamente", sem travar a interface.
3. **Busca sem correspondência (`situacao: SEM_CORRESPONDENCIA` com `data: []`):** Deve renderizar mensagem acolhedora orientando o usuário a tentar palavras mais simples, sem exibir contador seco "0 serviços" ou listas quebradas.
4. **Limites de paginação (página 1 e última página):** O botão "Página anterior" deve estar estritamente desabilitado na página 1; o botão "Próxima página" deve estar estritamente desabilitado quando `hasProxima == false`.
5. **Escala de acessibilidade do sistema (fontes ampliadas pelo SO):** O layout deve usar containers flexíveis e scroll para evitar qualquer erro de overflow (`RenderFlex overflowed`).

---

## File Structure

```text
mobile/
├── assets/
│   └── images/
│       └── informaju-horizontal.png           # Logo oficial Acesso v1.1.0
├── lib/
│   ├── core/
│   │   └── theme.dart                         # Tokens oficiais do Handoff v1.1.0 e ThemeData
│   ├── data/
│   │   ├── datasources/
│   │   │   └── catalogo_api_client.dart       # Cliente HTTP com suporte a injeção e timeouts
│   │   └── models/
│   │       ├── orgao_resumo.dart              # Model: orgaoId, nome, esfera
│   │       ├── servico_resumo.dart            # Model: servicoId, nome, explicacaoBreve, orgao...
│   │       ├── meta_busca.dart                # Model: pagina, totalPaginas, hasProxima, situacao...
│   │       └── resultado_busca.dart           # Envelope: List<ServicoResumo> data, MetaBusca meta
│   ├── ui/
│   │   ├── screens/
│   │   │   └── busca_servicos_screen.dart     # Tela principal de busca e coordenação de estados
│   │   └── widgets/
│   │       ├── cabecalho_acesso.dart          # Logo 164dp e contexto "Aracaju / SE"
│   │       ├── campo_busca.dart               # Input 56dp + botão empilhado 56dp com validação
│   │       ├── card_servico.dart              # Card com alto contraste, título 24sp e ação 48dp
│   │       ├── feedback_busca.dart            # Componentes visuais para loading, vazio e erro
│   │       └── paginacao_busca.dart           # Controles de página anterior/próxima acessíveis
│   └── main.dart                              # Inicialização com AppTheme e rota inicial
├── test/
│   ├── core/
│   │   └── theme_test.dart                    # Testes de tokens de cor e alvos mínimos
│   ├── data/
│   │   ├── datasources/
│   │   │   └── catalogo_api_client_test.dart  # Testes com mock HTTP (200, 422, timeout, offline)
│   │   └── models/
│   │       └── servico_resumo_test.dart       # Testes de parsing JSON dos contratos ADR-021
│   ├── ui/
│   │   ├── screens/
│   │   │   └── busca_servicos_screen_test.dart# Testes de integração de tela e transições de estado
│   │   └── widgets/
│   │       ├── cabecalho_acesso_test.dart     # Teste do cabeçalho com logo
│   │       ├── campo_busca_test.dart          # Testes de digitação, validação de vazio e clique
│   │       ├── card_servico_test.dart         # Teste de renderização do card e toques
│   │       ├── feedback_busca_test.dart       # Teste dos estados vazio, erro e carregando
│   │       └── paginacao_busca_test.dart      # Teste dos botões e desativação nos limites
│   └── widget_test.dart                       # Teste geral de fumaça atualizado
└── pubspec.yaml                               # Declaração do diretório assets/images/
```

---

## Tasks

### Task 1: Design Tokens e Tema Acesso 50+ (`AppTheme`)

**Files:**
- Modify: `mobile/lib/core/theme.dart`
- Create: `mobile/test/core/theme_test.dart`

**Interfaces:**
- Consumes: Design tokens de `docs/design/handoff/tokens-onda-1.json`.
- Produces: Classe `AppTheme` com cores estáticas (`primaryTeal`, `primaryDark`, `primarySoft`, `coral`, `textDark`, `textSecondary`, `surface`, `paper`, `divider`, `fieldBorder`, `neutralSurface`), estilos tipográficos e `ThemeData get lightTheme`.

- [ ] **Step 1: Escrever teste de verificação do tema em `mobile/test/core/theme_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';

void main() {
  test('AppTheme deve definir as cores exatas do Handoff Acesso v1.1.0', () {
    expect(AppTheme.primaryTeal, const Color(0xFF0B6B6B));
    expect(AppTheme.primaryDark, const Color(0xFF084F4F));
    expect(AppTheme.primarySoft, const Color(0xFFE6F3F1));
    expect(AppTheme.coral, const Color(0xFFFF7A5C));
    expect(AppTheme.textDark, const Color(0xFF1F2933));
    expect(AppTheme.textSecondary, const Color(0xFF46534F));
    expect(AppTheme.surface, const Color(0xFFF7FAF9));
    expect(AppTheme.paper, const Color(0xFFFFFFFF));
    expect(AppTheme.divider, const Color(0xFFD7DEDC));
    expect(AppTheme.fieldBorder, const Color(0xFF7B8985));
  });

  test('AppTheme lightTheme deve ter alvos mínimos e tipografia acessível 50+', () {
    final theme = AppTheme.lightTheme;
    expect(theme.scaffoldBackgroundColor, AppTheme.surface);
    expect(theme.textTheme.headlineLarge?.fontSize, 28.0);
    expect(theme.textTheme.headlineLarge?.fontWeight, FontWeight.bold);
    expect(theme.textTheme.headlineMedium?.fontSize, 24.0);
    expect(theme.textTheme.bodyLarge?.fontSize, 18.0);
    expect(theme.textTheme.bodyMedium?.fontSize, 16.0);
  });
}
```

- [ ] **Step 2: Executar teste para verificar falha inicial**

Comando: `cd mobile; flutter test test/core/theme_test.dart`  
Resultado esperado: FAIL (constantes `primaryTeal`, `fieldBorder`, etc. não definidas no `theme.dart` atual).

- [ ] **Step 3: Implementar tokens e `lightTheme` em `mobile/lib/core/theme.dart`**

Atualizar `AppTheme` com as cores do handoff, tipografia com line-height ampliado (1.5 a 1.6), alvos de botão com `minimumSize: const Size(double.infinity, 56)` e estilos de `inputDecorationTheme` com `fieldBorder` e cantos arredondados de 6dp.

- [ ] **Step 4: Executar teste para verificar passagem**

Comando: `cd mobile; flutter test test/core/theme_test.dart`  
Resultado esperado: PASS (todos os testes verdes).

- [ ] **Step 5: Commit semântico**

```bash
git add mobile/lib/core/theme.dart mobile/test/core/theme_test.dart
git commit -m "feat(mobile): atualiza AppTheme com tokens oficiais Acesso v1.1.0 e acessibilidade 50+"
```

---

### Task 2: Configuração de Assets e Widget de Cabeçalho (`CabecalhoAcesso`)

**Files:**
- Create: `mobile/assets/images/informaju-horizontal.png` (cópia de `docs/design/identidade/acesso-v1.0.0/png/informaju-horizontal.png`)
- Modify: `mobile/pubspec.yaml`
- Create: `mobile/lib/ui/widgets/cabecalho_acesso.dart`
- Create: `mobile/test/ui/widgets/cabecalho_acesso_test.dart`

**Interfaces:**
- Consumes: Arquivo PNG da identidade visual aprovada por Gabriel.
- Produces: Widget `CabecalhoAcesso` que exibe a logo com largura de 164dp e o selo contextual "Aracaju / SE" com contraste nítido.

- [ ] **Step 1: Copiar o arquivo da logo e atualizar `mobile/pubspec.yaml`**

Copiar `docs/design/identidade/acesso-v1.0.0/png/informaju-horizontal.png` para `mobile/assets/images/informaju-horizontal.png`.  
Declarar a seção `assets:` no `pubspec.yaml`:
```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/images/
```

- [ ] **Step 2: Escrever teste de renderização em `mobile/test/ui/widgets/cabecalho_acesso_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/cabecalho_acesso.dart';

void main() {
  testWidgets('CabecalhoAcesso deve exibir a logo institucional e o contexto Aracaju / SE', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: CabecalhoAcesso()),
      ),
    );

    expect(find.byType(CabecalhoAcesso), findsOneWidget);
    expect(find.text('Aracaju / SE'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
```

- [ ] **Step 3: Executar teste para verificar falha inicial**

Comando: `cd mobile; flutter test test/ui/widgets/cabecalho_acesso_test.dart`  
Resultado esperado: FAIL (widget `CabecalhoAcesso` não encontrado).

- [ ] **Step 4: Implementar `CabecalhoAcesso` em `mobile/lib/ui/widgets/cabecalho_acesso.dart`**

Construir componente com `SafeArea`, padding superior e inferior de 16dp, `Row` alinhada com espaço entre os elementos ou empilhamento suave, `Image.asset('assets/images/informaju-horizontal.png', width: 164)` e indicador de localização em container com fundo `#F0F3F2`, texto "Aracaju / SE" em 16sp e peso 600 (`#46534F`).

- [ ] **Step 5: Executar teste para verificar passagem**

Comando: `cd mobile; flutter test test/ui/widgets/cabecalho_acesso_test.dart`  
Resultado esperado: PASS.

- [ ] **Step 6: Commit semântico**

```bash
git add mobile/assets/images/informaju-horizontal.png mobile/pubspec.yaml mobile/lib/ui/widgets/cabecalho_acesso.dart mobile/test/ui/widgets/cabecalho_acesso_test.dart
git commit -m "feat(mobile): adiciona asset da logo Acesso e componente CabecalhoAcesso"
```

---

### Task 3: DTOs e Modelos de Dados da Busca (Contrato ADR-021)

**Files:**
- Create: `mobile/lib/data/models/orgao_resumo.dart`
- Create: `mobile/lib/data/models/servico_resumo.dart`
- Create: `mobile/lib/data/models/meta_busca.dart`
- Create: `mobile/lib/data/models/resultado_busca.dart`
- Create: `mobile/test/data/models/servico_resumo_test.dart`

**Interfaces:**
- Consumes: Especificação JSON do endpoint `GET /api/v1/servicos` (ADR-021 / Seção 3.1).
- Produces: Modelos `OrgaoResumo`, `ServicoResumo`, `MetaBusca`, `ResultadoBusca` com métodos `fromJson` e `toJson`.

- [ ] **Step 1: Escrever testes unitários em `mobile/test/data/models/servico_resumo_test.dart`**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/resultado_busca.dart';
import 'package:informaju_mobile/data/models/servico_resumo.dart';

void main() {
  test('Deve deserializar payload de sucesso com serviços e meta', () {
    final json = {
      "data": [
        {
          "servicoId": "srv-cras-01",
          "versaoPublicadaId": "ver-pub-01",
          "nome": "Atendimento no CRAS",
          "explicacaoBreve": "Apoio para famílias vulneráveis.",
          "orgao": {
            "orgaoId": "org-semfas",
            "nome": "Secretaria de Assistência Social",
            "esfera": "MUNICIPAL"
          },
          "publicadaEm": "2026-10-14T10:00:00Z"
        }
      ],
      "meta": {
        "requestId": "req-123",
        "pagina": 1,
        "tamanhoPagina": 20,
        "totalItens": 1,
        "totalPaginas": 1,
        "maxPagina": 1000,
        "hasLimiteNavegacao": false,
        "hasProxima": false,
        "situacao": "RESULTADOS"
      }
    };

    final resultado = ResultadoBusca.fromJson(json);
    expect(resultado.data.length, 1);
    final servico = resultado.data.first;
    expect(servico.servicoId, "srv-cras-01");
    expect(servico.nome, "Atendimento no CRAS");
    expect(servico.orgao.nome, "Secretaria de Assistência Social");
    expect(servico.orgao.esfera, "MUNICIPAL");
    expect(resultado.meta.situacao, "RESULTADOS");
    expect(resultado.meta.hasProxima, false);
  });

  test('Deve deserializar payload sem correspondência de busca', () {
    final json = {
      "data": [],
      "meta": {
        "requestId": "req-empty",
        "pagina": 1,
        "tamanhoPagina": 20,
        "totalItens": 0,
        "totalPaginas": 0,
        "maxPagina": 1000,
        "hasLimiteNavegacao": false,
        "hasProxima": false,
        "situacao": "SEM_CORRESPONDENCIA"
      }
    };

    final resultado = ResultadoBusca.fromJson(json);
    expect(resultado.data, isEmpty);
    expect(resultado.meta.situacao, "SEM_CORRESPONDENCIA");
    expect(resultado.meta.totalItens, 0);
  });
}
```

- [ ] **Step 2: Executar teste para verificar falha inicial**

Comando: `cd mobile; flutter test test/data/models/servico_resumo_test.dart`  
Resultado esperado: FAIL (classes não existem).

- [ ] **Step 3: Implementar os modelos `OrgaoResumo`, `ServicoResumo`, `MetaBusca` e `ResultadoBusca`**

Implementar classes imutáveis com construtores `const`, tipagem estrita de nulos e deserialização segura:
- `OrgaoResumo`: `orgaoId`, `nome`, `esfera`.
- `ServicoResumo`: `servicoId`, `versaoPublicadaId`, `nome`, `explicacaoBreve`, `orgao` (objeto), `publicadaEm`.
- `MetaBusca`: `requestId`, `pagina`, `tamanhoPagina`, `totalItens`, `totalPaginas`, `maxPagina`, `hasLimiteNavegacao`, `hasProxima`, `situacao`.
- `ResultadoBusca`: `List<ServicoResumo> data`, `MetaBusca meta`.

- [ ] **Step 4: Executar teste para verificar passagem**

Comando: `cd mobile; flutter test test/data/models/servico_resumo_test.dart`  
Resultado esperado: PASS.

- [ ] **Step 5: Commit semântico**

```bash
git add mobile/lib/data/models/ mobile/test/data/models/
git commit -m "feat(mobile): adiciona modelos de dados e deserializacao JSON da busca conforme ADR-021"
```

---

### Task 4: Cliente HTTP da API de Catálogo (`CatalogoApiClient`)

**Files:**
- Create: `mobile/lib/data/datasources/catalogo_api_client.dart`
- Create: `mobile/test/data/datasources/catalogo_api_client_test.dart`

**Interfaces:**
- Consumes: Package `http`, modelos `ResultadoBusca`.
- Produces: `CatalogoApiClient` com método `Future<ResultadoBusca> buscarServicos({required String termo, int pagina = 1, int tamanhoPagina = 20})`, lançando `CatalogoApiException` em caso de erro.

- [ ] **Step 1: Escrever testes unitários com MockClient em `mobile/test/data/datasources/catalogo_api_client_test.dart`**

```dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';

void main() {
  test('buscarServicos deve retornar ResultadoBusca quando HTTP 200', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/api/v1/servicos');
      expect(request.url.queryParameters['termo'], 'cras');
      expect(request.url.queryParameters['pagina'], '1');
      return http.Response(
        jsonEncode({
          "data": [
            {
              "servicoId": "srv-01",
              "versaoPublicadaId": "ver-01",
              "nome": "CRAS Centro",
              "explicacaoBreve": "Atendimento social.",
              "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
              "publicadaEm": "2026-10-14T10:00:00Z"
            }
          ],
          "meta": {
            "requestId": "req-1",
            "pagina": 1,
            "tamanhoPagina": 20,
            "totalItens": 1,
            "totalPaginas": 1,
            "maxPagina": 1000,
            "hasLimiteNavegacao": false,
            "hasProxima": false,
            "situacao": "RESULTADOS"
          }
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
    final resultado = await client.buscarServicos(termo: 'cras');

    expect(resultado.data.length, 1);
    expect(resultado.data.first.nome, 'CRAS Centro');
  });

  test('buscarServicos deve lançar CatalogoApiException em caso de erro 422 ou rede', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({"error": {"code": "PARAMETRO_INVALIDO", "message": "Termo de busca vazio"}}),
        422,
        headers: {'content-type': 'application/json'},
      );
    });

    final client = CatalogoApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api/v1');
    expect(
      () => client.buscarServicos(termo: ''),
      throwsA(isA<CatalogoApiException>()),
    );
  });
}
```

- [ ] **Step 2: Executar teste para verificar falha inicial**

Comando: `cd mobile; flutter test test/data/datasources/catalogo_api_client_test.dart`  
Resultado esperado: FAIL (classe `CatalogoApiClient` não encontrada).

- [ ] **Step 3: Implementar `CatalogoApiClient` e `CatalogoApiException` em `mobile/lib/data/datasources/catalogo_api_client.dart`**

Implementar com:
- Construtor permitindo injeção opcional de `http.Client` (para testes) e `baseUrl` configurável (padrão `http://10.0.2.2:8080/api/v1`).
- Validação e montagem de URI com `Uri.parse('$baseUrl/servicos').replace(queryParameters: ...)`.
- Timeout de 5 segundos.
- Verificação do status code: 200 faz parse de `ResultadoBusca.fromJson`; status 4xx/5xx ou `Exception` de conexão lança `CatalogoApiException` com mensagem acolhedora.

- [ ] **Step 4: Executar teste para verificar passagem**

Comando: `cd mobile; flutter test test/data/datasources/catalogo_api_client_test.dart`  
Resultado esperado: PASS.

- [ ] **Step 5: Commit semântico**

```bash
git add mobile/lib/data/datasources/catalogo_api_client.dart mobile/test/data/datasources/catalogo_api_client_test.dart
git commit -m "feat(mobile): implementa CatalogoApiClient para consulta do endpoint GET /api/v1/servicos"
```

---

### Task 5: Componentes Visuais da Busca: Campo de Busca e Card de Serviço

**Files:**
- Create: `mobile/lib/ui/widgets/campo_busca.dart`
- Create: `mobile/lib/ui/widgets/card_servico.dart`
- Create: `mobile/test/ui/widgets/campo_busca_test.dart`
- Create: `mobile/test/ui/widgets/card_servico_test.dart`

**Interfaces:**
- Consumes: `AppTheme`, modelo `ServicoResumo`.
- Produces:
  - `CampoBusca`: Widget com rótulo, input de texto (56dp), texto de apoio e botão "Buscar" (56dp) empilhado verticalmente, com callback `onBuscar(String termo)` e validação de campo vazio.
  - `CardServico`: Widget de card de serviço com título (22-24sp), órgão (16sp), explicação breve (18sp) e botão "Ver detalhes do serviço" (>= 48dp) com callback `onVerDetalhes()`.

- [ ] **Step 1: Escrever testes para `CampoBusca` em `mobile/test/ui/widgets/campo_busca_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/campo_busca.dart';

void main() {
  testWidgets('CampoBusca deve validar campo vazio e disparar onBuscar quando preenchido', (tester) async {
    String? termoBuscado;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CampoBusca(
            onBuscar: (termo) => termoBuscado = termo,
          ),
        ),
      ),
    );

    expect(find.text('O que você está procurando?'), findsOneWidget);
    expect(find.text('Buscar'), findsOneWidget);

    // Clica em Buscar com campo vazio -> deve exibir mensagem de validação sem chamar callback
    await tester.tap(find.text('Buscar'));
    await tester.pump();
    expect(termoBuscado, isNull);
    expect(find.text('Por favor, digite o que você procura.'), findsOneWidget);

    // Digita "idoso" e clica em Buscar -> deve chamar callback
    await tester.enterText(find.byType(TextField), 'idoso');
    await tester.tap(find.text('Buscar'));
    await tester.pump();
    expect(termoBuscado, 'idoso');
  });
}
```

- [ ] **Step 2: Escrever testes para `CardServico` em `mobile/test/ui/widgets/card_servico_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/models/orgao_resumo.dart';
import 'package:informaju_mobile/data/models/servico_resumo.dart';
import 'package:informaju_mobile/ui/widgets/card_servico.dart';

void main() {
  testWidgets('CardServico deve exibir nome, orgao, explicacao e botao de acao', (tester) async {
    bool clicouDetalhes = false;
    final servico = ServicoResumo(
      servicoId: 'srv-01',
      versaoPublicadaId: 'ver-01',
      nome: 'Carteira da Pessoa Idosa',
      explicacaoBreve: 'Documento que garante gratuidade ou desconto em passagens.',
      orgao: const OrgaoResumo(orgaoId: 'semfas', nome: 'SEMFAS', esfera: 'MUNICIPAL'),
      publicadaEm: DateTime.parse('2026-10-14T10:00:00Z'),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CardServico(
            servico: servico,
            onVerDetalhes: () => clicouDetalhes = true,
          ),
        ),
      ),
    );

    expect(find.text('Carteira da Pessoa Idosa'), findsOneWidget);
    expect(find.textContaining('SEMFAS'), findsOneWidget);
    expect(find.text('Documento que garante gratuidade ou desconto em passagens.'), findsOneWidget);
    expect(find.text('Ver detalhes do serviço'), findsOneWidget);

    await tester.tap(find.text('Ver detalhes do serviço'));
    expect(clicouDetalhes, isTrue);
  });
}
```

- [ ] **Step 3: Executar testes para verificar falhas iniciais**

Comando: `cd mobile; flutter test test/ui/widgets/campo_busca_test.dart test/ui/widgets/card_servico_test.dart`  
Resultado esperado: FAIL (widgets inexistentes).

- [ ] **Step 4: Implementar `CampoBusca` e `CardServico`**

- `CampoBusca`: TextField com altura mínima 56dp, `hintText: 'Ex: CRAS, idoso, cesta básica...'`, botão "Buscar" empilhado abaixo (separação de 12dp), validação de texto não vazio e suporte a submissão via tecla Enter (`onSubmitted`).
- `CardServico`: Container com fundo branco `#FFFFFF`, borda `#D7DEDC`, cantos arredondados de 8dp, padding interno de 20dp, tipografia 50+ e botão "Ver detalhes do serviço" com fundo `#E6F3F1`, texto `#084F4F`, altura mínima de 48dp e feedback tátil acessível.

- [ ] **Step 5: Executar testes para verificar passagem**

Comando: `cd mobile; flutter test test/ui/widgets/campo_busca_test.dart test/ui/widgets/card_servico_test.dart`  
Resultado esperado: PASS.

- [ ] **Step 6: Commit semântico**

```bash
git add mobile/lib/ui/widgets/campo_busca.dart mobile/lib/ui/widgets/card_servico.dart mobile/test/ui/widgets/campo_busca_test.dart mobile/test/ui/widgets/card_servico_test.dart
git commit -m "feat(mobile): cria widgets acessíveis CampoBusca e CardServico para a Onda 1"
```

---

### Task 6: Componentes de Feedback Visual e Paginação Acessível

**Files:**
- Create: `mobile/lib/ui/widgets/feedback_busca.dart`
- Create: `mobile/lib/ui/widgets/paginacao_busca.dart`
- Create: `mobile/test/ui/widgets/feedback_busca_test.dart`
- Create: `mobile/test/ui/widgets/paginacao_busca_test.dart`

**Interfaces:**
- Consumes: `AppTheme`.
- Produces:
  - `FeedbackBusca`: Renderiza estados especiais: carregamento humanizado, busca sem resultados ("SEM_CORRESPONDENCIA") e erro amigável com botão "Tentar novamente".
  - `PaginacaoBusca`: Barra acessível com "Página anterior", indicador "Página X de Y" e "Próxima página" com desativação nos limites.

- [ ] **Step 1: Escrever testes para `FeedbackBusca` em `mobile/test/ui/widgets/feedback_busca_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/feedback_busca.dart';

void main() {
  testWidgets('FeedbackBusca deve renderizar estado de carregando', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: FeedbackBusca.carregando()),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Buscando serviços, por favor aguarde...'), findsOneWidget);
  });

  testWidgets('FeedbackBusca deve renderizar estado sem correspondência', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: FeedbackBusca.semResultados(termo: 'inexistente')),
      ),
    );

    expect(find.textContaining('Não encontramos nenhum serviço com esse nome'), findsOneWidget);
    expect(find.textContaining('inexistente'), findsOneWidget);
  });

  testWidgets('FeedbackBusca deve renderizar estado de erro com botao de tentar novamente', (tester) async {
    bool tentouNovamente = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: FeedbackBusca.erro(
            onTentarNovamente: () => tentouNovamente = true,
          ),
        ),
      ),
    );

    expect(find.text('Tentar novamente'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    expect(tentouNovamente, isTrue);
  });
}
```

- [ ] **Step 2: Escrever testes para `PaginacaoBusca` em `mobile/test/ui/widgets/paginacao_busca_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/paginacao_busca.dart';

void main() {
  testWidgets('PaginacaoBusca deve desabilitar botao anterior na primeira pagina', (tester) async {
    int? paginaChamada;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: PaginacaoBusca(
            paginaAtual: 1,
            totalPaginas: 3,
            hasProxima: true,
            onMudarPagina: (p) => paginaChamada = p,
          ),
        ),
      ),
    );

    expect(find.text('Página 1 de 3'), findsOneWidget);

    // Botão anterior desabilitado -> toque não chama callback
    await tester.tap(find.text('Anterior'));
    expect(paginaChamada, isNull);

    // Botão próxima habilitado -> toque avança para página 2
    await tester.tap(find.text('Próxima'));
    expect(paginaChamada, 2);
  });
}
```

- [ ] **Step 3: Executar testes para verificar falhas iniciais**

Comando: `cd mobile; flutter test test/ui/widgets/feedback_busca_test.dart test/ui/widgets/paginacao_busca_test.dart`  
Resultado esperado: FAIL.

- [ ] **Step 4: Implementar `FeedbackBusca` e `PaginacaoBusca`**

- `FeedbackBusca`: Construtores nomeados `.carregando()`, `.semResultados({required String termo})`, `.erro({required VoidCallback onTentarNovamente, String? mensagem})`. Cores do handoff: fundo `#F0F3F2`, texto acolhedor, alvos de clique de pelo menos 48dp.
- `PaginacaoBusca`: Linha de paginação com botões `OutlinedButton` com altura mínima de 48dp, borda `#7B8985`, texto `16-18sp`, indicador central "Página X de Y" e estados desabilitados quando `paginaAtual <= 1` ou `!hasProxima`.

- [ ] **Step 5: Executar testes para verificar passagem**

Comando: `cd mobile; flutter test test/ui/widgets/feedback_busca_test.dart test/ui/widgets/paginacao_busca_test.dart`  
Resultado esperado: PASS.

- [ ] **Step 6: Commit semântico**

```bash
git add mobile/lib/ui/widgets/feedback_busca.dart mobile/lib/ui/widgets/paginacao_busca.dart mobile/test/ui/widgets/feedback_busca_test.dart mobile/test/ui/widgets/paginacao_busca_test.dart
git commit -m "feat(mobile): cria widgets de FeedbackBusca acolhedor e PaginacaoBusca acessível"
```

---

### Task 7: Tela Principal de Busca (`BuscaServicosScreen`) e Integração no `main.dart`

**Files:**
- Create: `mobile/lib/ui/screens/busca_servicos_screen.dart`
- Modify: `mobile/lib/main.dart`
- Create: `mobile/test/ui/screens/busca_servicos_screen_test.dart`
- Modify: `mobile/test/widget_test.dart`

**Interfaces:**
- Consumes: `CabecalhoAcesso`, `CampoBusca`, `CardServico`, `FeedbackBusca`, `PaginacaoBusca`, `CatalogoApiClient`.
- Produces: Tela completa `BuscaServicosScreen` como tela inicial do app InformAju.

- [ ] **Step 1: Escrever teste de integração de tela em `mobile/test/ui/screens/busca_servicos_screen_test.dart`**

```dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/ui/screens/busca_servicos_screen.dart';

void main() {
  testWidgets('BuscaServicosScreen deve buscar servicos e exibir lista com cards', (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          "data": [
            {
              "servicoId": "srv-cras-01",
              "versaoPublicadaId": "ver-01",
              "nome": "Atendimento Social no CRAS",
              "explicacaoBreve": "Acolhimento para famílias vulneráveis.",
              "orgao": {"orgaoId": "semfas", "nome": "SEMFAS", "esfera": "MUNICIPAL"},
              "publicadaEm": "2026-10-14T10:00:00Z"
            }
          ],
          "meta": {
            "requestId": "req-1",
            "pagina": 1,
            "tamanhoPagina": 20,
            "totalItens": 1,
            "totalPaginas": 1,
            "maxPagina": 1000,
            "hasLimiteNavegacao": false,
            "hasProxima": false,
            "situacao": "RESULTADOS"
          }
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final apiClient = CatalogoApiClient(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BuscaServicosScreen(apiClient: apiClient),
      ),
    );

    expect(find.text('Encontre serviços públicos em Aracaju'), findsOneWidget);
    expect(find.text('Consulta pública e gratuita. Não precisa de cadastro.'), findsOneWidget);

    // Realiza busca
    await tester.enterText(find.byType(TextField), 'cras');
    await tester.tap(find.text('Buscar'));
    await tester.pump(); // inicia loading
    await tester.pumpAndSettle(); // finaliza requisição

    expect(find.text('Atendimento Social no CRAS'), findsOneWidget);
    expect(find.text('Ver detalhes do serviço'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Executar teste para verificar falha inicial**

Comando: `cd mobile; flutter test test/ui/screens/busca_servicos_screen_test.dart`  
Resultado esperado: FAIL.

- [ ] **Step 3: Implementar `BuscaServicosScreen` e integrar no `main.dart`**

- `BuscaServicosScreen`:
  - `CabecalhoAcesso` no topo.
  - Título 28sp: "Encontre serviços públicos em Aracaju".
  - Subtítulo 18sp e aviso de consulta gratuita sem cadastro.
  - `CampoBusca`.
  - Exibição condicional de acordo com o estado (`_estado`: Inicial, Carregando, Resultados, SemCorrespondencia, Erro).
  - Contador acessível quando houver resultados: "Encontramos X serviços para sua busca".
  - Lista de `CardServico` com ação de toque "Ver detalhes do serviço" (que exibe SnackBar informativa ou modal acolhedor preparando a rota da Issue #12).
  - `PaginacaoBusca` na parte inferior quando `totalPaginas > 1`.
- `mobile/lib/main.dart`:
  - Configura `theme: AppTheme.lightTheme` e define `home: const BuscaServicosScreen()`.
- Atualizar `mobile/test/widget_test.dart` para verificar a tela inicial real com a identidade visual Acesso.

- [ ] **Step 4: Executar todos os testes de widget e tela**

Comando: `cd mobile; flutter test`  
Resultado esperado: PASS (todos os testes verdes).

- [ ] **Step 5: Commit semântico**

```bash
git add mobile/lib/ui/screens/busca_servicos_screen.dart mobile/lib/main.dart mobile/test/ui/screens/busca_servicos_screen_test.dart mobile/test/widget_test.dart
git commit -m "feat(mobile): implementa BuscaServicosScreen e integra rota inicial no main.dart"
```

---

### Task 8: Análise Estática, Acessibilidade e Verificação Final

**Files:**
- Verify: Todo o repositório `mobile/`

**Interfaces:**
- Consumes: Regras de lint em `analysis_options.yaml` e suíte completa de testes.
- Produces: Base de código limpa, sem warnings de lint e com 100% de testes aprovados.

- [ ] **Step 1: Executar análise estática com `flutter analyze`**

Comando: `cd mobile; flutter analyze`  
Resultado esperado: `No issues found!`.

- [ ] **Step 2: Executar suite completa de testes com `flutter test`**

Comando: `cd mobile; flutter test`  
Resultado esperado: `All tests passed!`.

- [ ] **Step 3: Limpeza de arquivos de rascunho e commit final**

Garantir que nenhum arquivo temporário permaneceu pendente e documentar a conclusão dos testes.
