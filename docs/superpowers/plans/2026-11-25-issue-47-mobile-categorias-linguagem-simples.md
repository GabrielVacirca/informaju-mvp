# Issue #47: Mobile — Exploração por Categorias e Orientação em Linguagem Simples em Flutter (`O5-03`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar no aplicativo Mobile em Flutter 3.29+ / Dart 3.7+ a exploração e filtragem de serviços públicos por categorias cidadãs (`MVP-13`: `ListaCategoriasWidget` e integração com `GET /api/v1/categorias` e `GET /api/v1/servicos?categoria=`) e o painel sob demanda de orientação em linguagem simples (`MVP-12`: `OrientacaoLinguagemSimplesCard` consumindo `POST /api/v1/servicos/{servicoId}/linguagem-simples` com transparência de IA/fallback e links reais), concluindo a entrega Mobile da Onda 5 (Release 4 / Fechamento do MVP).

**Architecture:** Arquitetura limpa em 3 camadas do projeto Flutter (`data/models` e `data/datasources`, `core/theme` e `core/services`, `ui/widgets` e `ui/screens`). A camada de dados recebe os modelos imutáveis `CategoriaResumo` e `OrientacaoLinguagemSimples` (com `OrigemLinguagemSimples`, `FonteOficialSimples` e coleções `List.unmodifiable`), estende `ServicoResumo` e `DetalheServico` retrocompativelmente com `categoriaSlug` e `categoriaNome`, e adiciona `listarCategorias()`, o parâmetro opcional `categoria` em `buscarServicos(...)` e `obterOrientacaoLinguagemSimples(String servicoId)` em `CatalogoApiClient`. Na camada de interface, `ListaCategoriasWidget` é integrada à `BuscaServicosScreen` com carregamento assíncrono não bloqueante, alvos de toque $\ge 56\text{dp}$, `Semantics(selected: ...)` e preservação completa de contexto ao navegar para `DetalhesServicoScreen`; já `OrientacaoLinguagemSimplesCard` é integrado à `DetalhesServicoScreen` logo abaixo de `SecaoExplicacao`, acionando a simplificação sob demanda, distinguindo visualmente o resumo simplificado da fonte oficial e abrindo links oficiais via `AbridorLinkExterno`.

**Tech Stack:** Flutter 3.29+, Dart 3.7+, `package:http`, `flutter_test` (`WidgetTester`, `MockClient`, `meetsGuideline`).

**Spec:**
- Issue #47 (`[Onda 5 - Mobile] Exploracao por Categorias e Orientacao em Linguagem Simples em Flutter`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md` (v1.0.0 — Seções 2, 3, 4 e 5)
- `docs/design/HANDOFF-ONDA-5.md` (v1.0.0 — Seções 1 e 2)
- `docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md` (v1.0.0 — Seção 2.3)
- `docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md` (Lote 2 — `O5-03`)

## Global Constraints

- **Ergonomia e Acessibilidade 50+ (WCAG AA / `HANDOFF-ONDA-5.md`):** Todos os botões interativos novos (chips de categorias, botão *"Ver todas as categorias / Limpar filtro"*, botão *"Explicar em linguagem mais simples"*, botão *"Ocultar explicação simples"*, botão *"Tentar novamente"* e botões de fontes oficiais) DEVEM ter altura mínima de `56.0dp` (`ConstrainedBox(constraints: BoxConstraints(minHeight: 56.0))` + `minimumSize: Size(48.0, 56.0)`), sem alturas fixas que cortem texto e sem `TextOverflow.ellipsis` que esconda condições ou limites.
- **Resiliência em `320dp @ 200%` (`CT-O5-09` e `CT-O5-10`):** Tanto `ListaCategoriasWidget` / `BuscaServicosScreen` quanto `OrientacaoLinguagemSimplesCard` / `DetalhesServicoScreen` devem renderizar em viewport `Size(320, 640)` com `TextScaler.linear(2.0)` sem overflow horizontal ou vertical (`tester.takeException() == null`) e passar em `meetsGuideline(androidTapTargetGuideline)`.
- **Semântica Assistiva (TalkBack / VoiceOver):** Botões de categoria em `ListaCategoriasWidget` devem expor `Semantics(selected: selecionada)` diretamente no conteúdo do botão (mesmo padrão validado nos botões de modo da `BuscaServicosScreen`), cabeçalhos de seção devem usar `Semantics(header: true)` e estados de carregamento/erro devem usar `Semantics(liveRegion: true)`.
- **Retrocompatibilidade Estrita de Dados e Testes (`133/133` testes existentes):**
  - `ServicoResumo` e `DetalheServico` devem aceitar `categoriaSlug` e `categoriaNome` como parâmetros nomeados opcionais (`String?`), mantendo compatibilidade com todas as chamadas existentes.
  - `CatalogoApiClient.buscarServicos` deve manter `termo` com valor padrão `''` (ou opcional) e `categoria` opcional (`String? categoria`), enviando `'termo'` na query string quando não vazio (ou quando `categoria` não for informada) e `'categoria'` apenas quando não nulo e não vazio após `trim()`, de modo que todos os testes atuais que verificam `request.url.queryParameters['termo']` continuem passando inalterados.
  - O carregamento inicial de `listarCategorias()` em `BuscaServicosScreen.initState()` deve falhar silenciosamente (deixando a lista de categorias vazia se o mock de um teste legado retornar 404 ou JSON de busca sem o campo `categorias`), sem alterar `_estado` nem quebrar os testes existentes de `BuscaServicosScreen`.
- **Imutabilidade e Fidelidade à Fonte Oficial (`MVP-12` / ADR-029):** Todas as listas em `OrientacaoLinguagemSimples` (`passosPrincipais`, `documentosPrincipais`, `pontosDeAtencao`, `fontesOficiais`) e o retorno de `listarCategorias()` devem ser encapsulados com `List.unmodifiable`. Valores desconhecidos ou nulos de `origem` degradam defensivamente para `OrigemLinguagemSimples.fallbackEstruturado` (nunca fingir IA).

## Review Focus

1. **Testes legados de `BuscaServicosScreen` cujo `MockClient` retorna JSON de `ResultadoBusca` ou `HTTP 404` para qualquer rota desconhecida:** Quando `BuscaServicosScreen.initState()` chama `_apiClient.listarCategorias()`, se o `MockClient` retornar payload sem `data.categorias` ou retornar `404`, `listarCategorias()` e `BuscaServicosScreen` não podem lançar exceção não tratada nem mudar `_estado` para `_EstadoTela.erro` — a seção de categorias simplesmente não é exibida quando a lista estiver vazia (Task 1 e Task 2).
2. **Alternância e combinação entre Categoria e Palavra-chave (`CT-O5-02` e `CT-O5-09`):** Selecionar uma categoria com o campo de busca vazio deve buscar `GET /api/v1/servicos?categoria=<slug>&pagina=1&tamanhoPagina=20` sem enviar `termo` vazio; se o usuário digitar um termo enquanto uma categoria está selecionada (ou selecionar outra categoria com termo preenchido), ambos `termo` e `categoria` devem ser enviados, e limpar o filtro de categoria com termo vazio deve retornar a tela ao estado inicial limpo (Task 1 e Task 2).
3. **Preservação de contexto ao abrir detalhes de um serviço filtrado por categoria e voltar (`CT-O5-09`):** Ao tocar em *"Ver detalhes do serviço"* a partir de uma listagem filtrada por categoria e tocar em *"Voltar aos resultados"*, a categoria ativa (`SemanticsFlag.isSelected`), o banner *"Mostrando serviços de: ..."*, os cards carregados e a posição de rolagem (`PageStorageKey`) devem permanecer intactos (Task 2).
4. **Listas opcionais vazias e URLs ausentes/inválidas em `OrientacaoLinguagemSimplesCard` (`CT-O5-10` e `CT-O5-12`):** Se `passosPrincipais` ou `documentosPrincipais` vierem vazios, suas subseções não devem renderizar listas em branco; se uma fonte em `fontesOficiais` tiver `urlOficial` vazia ou sem esquema `http`/`https`, o card deve exibir o título e órgão da fonte sem botão quebrado, e quando houver URL válida deve acionar `onAbrirLink` (Task 3).
5. **Falha de rede ou HTTP 429/500 ao solicitar `"Explicar em linguagem mais simples"` e recolhimento do painel:** Se `obterOrientacaoLinguagemSimples` lançar `CatalogoApiException`, o card deve exibir mensagem acolhedora em `Semantics(liveRegion: true)` com botão *"Tentar novamente"* ($\ge 56\text{dp}$) sem desmontar o restante da `DetalhesServicoScreen`; após carregada a explicação, tocar em *"Ocultar explicação simples"* deve recolher o painel e permitir reabri-lo sem nova requisição HTTP desnecessária para o mesmo `servicoId` (Task 3).

---

## File Structure

```text
mobile/lib/
├── core/
│   └── theme.dart                                            # [Modify] Adicionar tokens warningSurface (#FFF8EB) e warningBorder (#D97706) do HANDOFF-ONDA-5
├── data/
│   ├── models/
│   │   ├── categoria_resumo.dart                             # [Create] Modelo imutável CategoriaResumo (slug, nome, descricao, totalServicos)
│   │   ├── orientacao_linguagem_simples.dart                 # [Create] Enum OrigemLinguagemSimples, FonteOficialSimples e OrientacaoLinguagemSimples imutável
│   │   ├── servico_resumo.dart                               # [Modify] Adicionar categoriaSlug e categoriaNome opcionais retrocompatíveis
│   │   └── detalhe_servico.dart                              # [Modify] Adicionar categoriaSlug e categoriaNome opcionais retrocompatíveis
│   └── datasources/
│       └── catalogo_api_client.dart                          # [Modify] Adicionar listarCategorias(), parâmetro opcional categoria em buscarServicos() e obterOrientacaoLinguagemSimples()
└── ui/
    ├── widgets/
    │   ├── busca/
    │   │   └── lista_categorias_widget.dart                  # [Create] Seção "Explorar por assunto" com chips >= 56dp, Semantics(selected) e banner de filtro ativo
    │   └── detalhes/
    │       └── orientacao_linguagem_simples_card.dart        # [Create] Botão "Explicar em linguagem mais simples" (56dp) + painel estruturado #E6F3F1 + pontos de atenção #FFF8EB + fontes oficiais
    └── screens/
        ├── busca_servicos_screen.dart                        # [Modify] Carregar categorias, integrar ListaCategoriasWidget, filtrar por categoria (isolada/combinada) e preservar estado
        └── detalhes_servico_screen.dart                      # [Modify] Integrar OrientacaoLinguagemSimplesCard abaixo de SecaoExplicacao

mobile/test/
├── data/
│   ├── models/
│   │   └── onda5_models_test.dart                            # [Create] Testes unitários de CategoriaResumo, OrientacaoLinguagemSimples, ServicoResumo e DetalheServico
│   └── datasources/
│       └── catalogo_api_client_test.dart                     # [Modify] Testes unitários de listarCategorias, buscarServicos com categoria e obterOrientacaoLinguagemSimples
└── ui/
    ├── widgets/
    │   ├── busca/
    │   │   └── lista_categorias_widget_test.dart             # [Create] Testes de widget de ListaCategoriasWidget (seleção, semântica, limpeza, 320dp @ 200%, meetsGuideline)
    │   └── detalhes/
    │       └── orientacao_linguagem_simples_card_test.dart   # [Create] Testes de widget de OrientacaoLinguagemSimplesCard (GEMINI_AI, FALLBACK_ESTRUTURADO, erro/retry, ocultar/reabrir, links, 320dp @ 200%)
    └── screens/
        ├── busca_servicos_screen_test.dart                   # [Modify] Testes ponta a ponta de filtro por categoria e preservação ao abrir detalhes e voltar (CT-O5-09)
        └── detalhes_servico_screen_test.dart                 # [Modify] Teste de integração de OrientacaoLinguagemSimplesCard na tela de detalhes (CT-O5-10)
```

---

### Task 1: Modelos de Dados da Onda 5 e Evolução do `CatalogoApiClient`

**Files:**
- Create: `mobile/lib/data/models/categoria_resumo.dart`
- Create: `mobile/lib/data/models/orientacao_linguagem_simples.dart`
- Modify: `mobile/lib/data/models/servico_resumo.dart`
- Modify: `mobile/lib/data/models/detalhe_servico.dart`
- Modify: `mobile/lib/data/datasources/catalogo_api_client.dart`
- Create: `mobile/test/data/models/onda5_models_test.dart`
- Modify: `mobile/test/data/datasources/catalogo_api_client_test.dart`

**Interfaces:**
- Produces:
  - `CategoriaResumo({required String slug, required String nome, required String descricao, required int totalServicos})` with `factory CategoriaResumo.fromJson(Map<String, dynamic> json)` and `Map<String, dynamic> toJson()`
  - `enum OrigemLinguagemSimples { geminiAi, fallbackEstruturado }` with `static OrigemLinguagemSimples fromString(String? valor)` and `String toApiString()`
  - `FonteOficialSimples({required String referenciaId, required String titulo, required String orgaoNome, required String urlOficial})` with `fromJson` / `toJson`
  - `OrientacaoLinguagemSimples({required String servicoId, required String servicoNome, required String resumoSimples, required String paraQuemServe, required List<String> passosPrincipais, required List<String> documentosPrincipais, required List<String> pontosDeAtencao, required List<FonteOficialSimples> fontesOficiais, required String avisoTransparencia, required OrigemLinguagemSimples origem})` with `bool get isFallbackEstruturado`, `fromJson` (wrapping all 4 lists in `List.unmodifiable`) and `toJson`
  - `ServicoResumo` and `DetalheServico` extended with `final String? categoriaSlug;` and `final String? categoriaNome;`
  - `Future<List<CategoriaResumo>> CatalogoApiClient.listarCategorias()`
  - `Future<ResultadoBusca> CatalogoApiClient.buscarServicos({String termo = '', String? categoria, int pagina = 1, int tamanhoPagina = 20})`
  - `Future<OrientacaoLinguagemSimples> CatalogoApiClient.obterOrientacaoLinguagemSimples(String servicoId)`

- [ ] **Step 1: Write the failing unit tests for Onda 5 models in `mobile/test/data/models/onda5_models_test.dart` and API client methods in `mobile/test/data/datasources/catalogo_api_client_test.dart`**

Create `mobile/test/data/models/onda5_models_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/categoria_resumo.dart';
import 'package:informaju_mobile/data/models/detalhe_servico.dart';
import 'package:informaju_mobile/data/models/orientacao_linguagem_simples.dart';
import 'package:informaju_mobile/data/models/servico_resumo.dart';

void main() {
  group('CategoriaResumo', () {
    test('deve fazer parse de JSON válido e serializar em toJson', () {
      final categoria = CategoriaResumo.fromJson({
        'slug': 'saude',
        'nome': 'Saúde',
        'descricao': 'Vacinas, remédios gratuitos e atendimento médico',
        'totalServicos': 3,
      });

      expect(categoria.slug, 'saude');
      expect(categoria.nome, 'Saúde');
      expect(categoria.descricao, 'Vacinas, remédios gratuitos e atendimento médico');
      expect(categoria.totalServicos, 3);
      expect(categoria.toJson()['totalServicos'], 3);
    });
  });

  group('OrientacaoLinguagemSimples', () {
    test('deve fazer parse de GEMINI_AI e garantir coleções imutáveis', () {
      final orientacao = OrientacaoLinguagemSimples.fromJson({
        'servicoId': 'srv-farmacia-basica-01',
        'servicoNome': 'Retirada de Medicamentos na Farmácia Básica',
        'resumoSimples': 'Você pode pegar remédios de graça na UBS.',
        'paraQuemServe': 'Para moradores de Aracaju com receita do SUS.',
        'passosPrincipais': ['Passe por consulta.', 'Vá à farmácia da UBS.'],
        'documentosPrincipais': ['RG e CPF', 'Cartão do SUS'],
        'pontosDeAtencao': ['Depende do estoque da unidade.'],
        'fontesOficiais': [
          {
            'referenciaId': 'ref-sms',
            'titulo': 'Assistência Farmacêutica',
            'orgaoNome': 'SMS',
            'urlOficial': 'https://www.aracaju.se.gov.br/saude/',
          },
        ],
        'avisoTransparencia': 'Simplificado com apoio de IA.',
        'origem': 'GEMINI_AI',
      });

      expect(orientacao.servicoId, 'srv-farmacia-basica-01');
      expect(orientacao.origem, OrigemLinguagemSimples.geminiAi);
      expect(orientacao.isFallbackEstruturado, isFalse);
      expect(orientacao.passosPrincipais, hasLength(2));
      expect(orientacao.documentosPrincipais, hasLength(2));
      expect(orientacao.pontosDeAtencao, hasLength(1));
      expect(orientacao.fontesOficiais.first.titulo, 'Assistência Farmacêutica');

      expect(() => orientacao.passosPrincipais.add('Novo'), throwsUnsupportedError);
      expect(() => orientacao.documentosPrincipais.add('Novo'), throwsUnsupportedError);
      expect(() => orientacao.pontosDeAtencao.add('Novo'), throwsUnsupportedError);
      expect(
        () => orientacao.fontesOficiais.add(
          const FonteOficialSimples(
            referenciaId: 'x',
            titulo: 'x',
            orgaoNome: 'x',
            urlOficial: '',
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('deve degradar origem desconhecida ou nula para fallbackEstruturado', () {
      final orientacao = OrientacaoLinguagemSimples.fromJson({
        'servicoId': 'srv-01',
        'servicoNome': 'Serviço 01',
        'resumoSimples': 'Resumo local.',
        'paraQuemServe': 'Público geral.',
        'origem': 'VALOR_DESCONHECIDO',
      });

      expect(orientacao.origem, OrigemLinguagemSimples.fallbackEstruturado);
      expect(orientacao.isFallbackEstruturado, isTrue);
      expect(orientacao.toJson()['origem'], 'FALLBACK_ESTRUTURADO');
    });
  });

  group('ServicoResumo e DetalheServico com categoria retrocompatível', () {
    test('deve ler categoriaSlug e categoriaNome quando presentes e manter null quando ausentes', () {
      final resumoComCategoria = ServicoResumo.fromJson({
        'servicoId': 'srv-01',
        'versaoPublicadaId': 'ver-01',
        'nome': 'Vacinação',
        'explicacaoBreve': 'Vacinas nas UBS.',
        'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
        'categoriaSlug': 'saude',
        'categoriaNome': 'Saúde',
      });

      expect(resumoComCategoria.categoriaSlug, 'saude');
      expect(resumoComCategoria.categoriaNome, 'Saúde');
      expect(resumoComCategoria.toJson()['categoriaSlug'], 'saude');

      final detalheComCategoria = DetalheServico.fromJson({
        'servicoId': 'srv-01',
        'versaoPublicadaId': 'ver-01',
        'nome': 'Vacinação',
        'explicacao': 'Vacinas nas UBS.',
        'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
        'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Todos'},
        'publicadaEm': '2026-10-20T10:00:00Z',
        'limitesOrientacao': 'Limites.',
        'categoriaSlug': 'saude',
        'categoriaNome': 'Saúde',
        'referencias': [],
        'blocos': [],
      });

      expect(detalheComCategoria.categoriaSlug, 'saude');
      expect(detalheComCategoria.categoriaNome, 'Saúde');
      expect(detalheComCategoria.toJson()['categoriaNome'], 'Saúde');
    });
  });
}
```

Add the following tests to the end of `main()` in `mobile/test/data/datasources/catalogo_api_client_test.dart`:

```dart
  group('Onda 5 — Categorias e Linguagem Simples no CatalogoApiClient', () {
    test('listarCategorias deve retornar lista imutável de CategoriaResumo em HTTP 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/categorias');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'categorias': [
                {
                  'slug': 'assistencia-social',
                  'nome': 'Assistência Social e Benefícios',
                  'descricao': 'CRAS e CadÚnico',
                  'totalServicos': 2,
                },
                {
                  'slug': 'saude',
                  'nome': 'Saúde',
                  'descricao': 'UBS e remédios',
                  'totalServicos': 3,
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      final categorias = await client.listarCategorias();

      expect(categorias, hasLength(2));
      expect(categorias.first.slug, 'assistencia-social');
      expect(categorias.last.totalServicos, 3);
    });

    test('buscarServicos com categoria e sem termo deve enviar apenas categoria na query string', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/v1/servicos');
        expect(request.url.queryParameters['categoria'], 'saude');
        expect(request.url.queryParameters.containsKey('termo'), isFalse);
        return http.Response(
          jsonEncode({
            'data': [],
            'meta': {
              'requestId': 'req-cat',
              'pagina': 1,
              'tamanhoPagina': 20,
              'totalItens': 0,
              'totalPaginas': 0,
              'maxPagina': 1000,
              'hasLimiteNavegacao': false,
              'hasProxima': false,
              'situacao': 'SEM_CORRESPONDENCIA',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      final res = await client.buscarServicos(categoria: 'saude');
      expect(res.meta.situacao, 'SEM_CORRESPONDENCIA');
    });

    test('buscarServicos com termo e categoria deve enviar ambos na query string', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters['termo'], 'vacina');
        expect(request.url.queryParameters['categoria'], 'saude');
        return http.Response(
          jsonEncode({
            'data': [],
            'meta': {
              'requestId': 'req-cat-termo',
              'pagina': 1,
              'tamanhoPagina': 20,
              'totalItens': 0,
              'totalPaginas': 0,
              'maxPagina': 1000,
              'hasLimiteNavegacao': false,
              'hasProxima': false,
              'situacao': 'RESULTADOS',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      await client.buscarServicos(termo: 'vacina', categoria: 'saude');
    });

    test('obterOrientacaoLinguagemSimples deve fazer POST e retornar OrientacaoLinguagemSimples', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.path,
          '/api/v1/servicos/srv-farmacia-01/linguagem-simples',
        );
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'servicoId': 'srv-farmacia-01',
              'servicoNome': 'Farmácia Básica',
              'resumoSimples': 'Pegue remédios gratuitos na UBS.',
              'paraQuemServe': 'Moradores de Aracaju com receita do SUS.',
              'passosPrincipais': ['Leve receita e documento à UBS.'],
              'documentosPrincipais': ['RG', 'Receita do SUS'],
              'pontosDeAtencao': ['Sujeito à disponibilidade no estoque.'],
              'fontesOficiais': [
                {
                  'referenciaId': 'ref-1',
                  'titulo': 'Portal SMS Aracaju',
                  'orgaoNome': 'SMS',
                  'urlOficial': 'https://www.aracaju.se.gov.br/saude',
                },
              ],
              'avisoTransparencia': 'Simplificado com apoio de IA.',
              'origem': 'GEMINI_AI',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final client = CatalogoApiClient(
        client: mockClient,
        baseUrl: 'http://localhost:8080/api/v1',
      );
      final orientacao = await client.obterOrientacaoLinguagemSimples('srv-farmacia-01');

      expect(orientacao.servicoId, 'srv-farmacia-01');
      expect(orientacao.resumoSimples, 'Pegue remédios gratuitos na UBS.');
      expect(orientacao.origem.toApiString(), 'GEMINI_AI');
      expect(orientacao.fontesOficiais, hasLength(1));
    });

    test('obterOrientacaoLinguagemSimples deve tratar erro 404 e ID vazio com CatalogoApiException', () async {
      final client = CatalogoApiClient(
        client: MockClient((_) async => http.Response('{}', 404)),
        baseUrl: 'http://localhost:8080/api/v1',
      );

      await expectLater(
        () => client.obterOrientacaoLinguagemSimples('   '),
        throwsA(
          isA<CatalogoApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );

      await expectLater(
        () => client.obterOrientacaoLinguagemSimples('srv-inexistente'),
        throwsA(
          isA<CatalogoApiException>().having((e) => e.statusCode, 'statusCode', 404),
        ),
      );
    });
  });
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `cd mobile; flutter test test/data/models/onda5_models_test.dart test/data/datasources/catalogo_api_client_test.dart`
Expected: FAIL with missing files `categoria_resumo.dart` and `orientacao_linguagem_simples.dart` and undefined methods on `CatalogoApiClient`.

- [ ] **Step 3: Implement `CategoriaResumo`, `OrientacaoLinguagemSimples`, extend `ServicoResumo` / `DetalheServico`, and update `CatalogoApiClient`**

1. Create `mobile/lib/data/models/categoria_resumo.dart` with immutable fields `slug`, `nome`, `descricao`, `totalServicos`, `fromJson` (defaulting strings to `''` and `totalServicos` via `(json['totalServicos'] as num?)?.toInt() ?? 0`) and `toJson()`.
2. Create `mobile/lib/data/models/orientacao_linguagem_simples.dart`:
   - `enum OrigemLinguagemSimples { geminiAi, fallbackEstruturado }` where `fromString(String? valor)` returns `geminiAi` only when `valor?.trim().toUpperCase() == 'GEMINI_AI'`, and `fallbackEstruturado` otherwise.
   - `class FonteOficialSimples` with `referenciaId`, `titulo`, `orgaoNome`, `urlOficial`.
   - `class OrientacaoLinguagemSimples` with `servicoId`, `servicoNome`, `resumoSimples`, `paraQuemServe`, `passosPrincipais`, `documentosPrincipais`, `pontosDeAtencao`, `fontesOficiais`, `avisoTransparencia`, `origem`, getter `bool get isFallbackEstruturado => origem == OrigemLinguagemSimples.fallbackEstruturado`, and `fromJson` wrapping all 4 lists in `List.unmodifiable`.
3. Update `mobile/lib/data/models/servico_resumo.dart` and `mobile/lib/data/models/detalhe_servico.dart`:
   - Add optional fields `final String? categoriaSlug;` and `final String? categoriaNome;` to constructors, `fromJson`, and `toJson` (omitting null entries in `toJson` with `if (categoriaSlug != null) 'categoriaSlug': categoriaSlug`).
4. Update `mobile/lib/data/datasources/catalogo_api_client.dart`:
   - Add `Future<List<CategoriaResumo>> listarCategorias()`: calls `_executarGet` on `Uri.parse('$baseUrl/categorias')`, extracts `body['data']?['categorias'] as List<dynamic>? ?? []`, maps items of type `Map<String, dynamic>` with `CategoriaResumo.fromJson`, and returns `List<CategoriaResumo>.unmodifiable(...)`.
   - Update `Future<ResultadoBusca> buscarServicos({String termo = '', String? categoria, int pagina = 1, int tamanhoPagina = 20})`:
     ```dart
     final categoriaNormalizada = categoria?.trim() ?? '';
     final queryParameters = <String, String>{
       if (termo.trim().isNotEmpty || categoriaNormalizada.isEmpty)
         'termo': termo,
       if (categoriaNormalizada.isNotEmpty) 'categoria': categoriaNormalizada,
       'pagina': pagina.toString(),
       'tamanhoPagina': tamanhoPagina.toString(),
     };
     ```
   - Add `Future<OrientacaoLinguagemSimples> obterOrientacaoLinguagemSimples(String servicoId)`:
     - Validates `idNormalizado = servicoId.trim()`; if empty, throws `CatalogoApiException` with `statusCode: 404`, `code: 'SERVICO_NAO_DISPONIVEL'`.
     - Executes `POST` to `Uri.parse('$baseUrl/servicos/${Uri.encodeComponent(idNormalizado)}/linguagem-simples')` with timeout `Duration(seconds: 10)` and header `'Accept': 'application/json'`.
     - Parses `decoded['data'] as Map<String, dynamic>` into `OrientacaoLinguagemSimples.fromJson`, handles `429` via `_resolverMensagem429`, `404` with `'As informações deste serviço não estão disponíveis para consulta no momento.'`, and network/timeout errors with the existing friendly messages.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `cd mobile; flutter test test/data/models/onda5_models_test.dart test/data/datasources/catalogo_api_client_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add mobile/lib/data/models/categoria_resumo.dart mobile/lib/data/models/orientacao_linguagem_simples.dart mobile/lib/data/models/servico_resumo.dart mobile/lib/data/models/detalhe_servico.dart mobile/lib/data/datasources/catalogo_api_client.dart mobile/test/data/models/onda5_models_test.dart mobile/test/data/datasources/catalogo_api_client_test.dart
git commit -m "feat(mobile): adicionar modelos e cliente HTTP de categorias e linguagem simples (Issue #47)"
```

---

### Task 2: `ListaCategoriasWidget` e Exploração por Categorias na `BuscaServicosScreen` (`MVP-13`)

**Files:**
- Create: `mobile/lib/ui/widgets/busca/lista_categorias_widget.dart`
- Modify: `mobile/lib/ui/screens/busca_servicos_screen.dart`
- Create: `mobile/test/ui/widgets/busca/lista_categorias_widget_test.dart`
- Modify: `mobile/test/ui/screens/busca_servicos_screen_test.dart`

**Interfaces:**
- Consumes: `CategoriaResumo`, `CatalogoApiClient.listarCategorias()`, `CatalogoApiClient.buscarServicos(termo: ..., categoria: ...)` from Task 1.
- Produces:
  - `ListaCategoriasWidget({Key? key, required List<CategoriaResumo> categorias, required String? categoriaSelecionadaSlug, required ValueChanged<CategoriaResumo> onSelecionarCategoria, required VoidCallback onLimparCategoria})`

- [ ] **Step 1: Write the failing widget tests in `mobile/test/ui/widgets/busca/lista_categorias_widget_test.dart` and `mobile/test/ui/screens/busca_servicos_screen_test.dart`**

Create `mobile/test/ui/widgets/busca/lista_categorias_widget_test.dart`:

```dart
import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/models/categoria_resumo.dart';
import 'package:informaju_mobile/ui/widgets/busca/lista_categorias_widget.dart';

void main() {
  const categoriasMock = [
    CategoriaResumo(
      slug: 'assistencia-social',
      nome: 'Assistência Social e Benefícios',
      descricao: 'CRAS, CadÚnico e apoio para famílias e idosos',
      totalServicos: 2,
    ),
    CategoriaResumo(
      slug: 'saude',
      nome: 'Saúde',
      descricao: 'Vacinas, remédios gratuitos e atendimento médico',
      totalServicos: 1,
    ),
  ];

  testWidgets(
    'ListaCategoriasWidget deve renderizar categorias com alvos >= 56dp, Semantics(selected) e acionar seleção e limpeza',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      CategoriaResumo? selecionada;
      var limpou = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ListaCategoriasWidget(
                categorias: categoriasMock,
                categoriaSelecionadaSlug: 'saude',
                onSelecionarCategoria: (cat) => selecionada = cat,
                onLimparCategoria: () => limpou = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Explorar por assunto'), findsOneWidget);
      expect(find.text('Assistência Social e Benefícios (2 serviços)'), findsOneWidget);
      expect(find.text('Saúde (1 serviço)'), findsOneWidget);
      expect(find.text('Mostrando serviços de: Saúde'), findsOneWidget);
      expect(find.text('Ver todas as categorias / Limpar filtro'), findsOneWidget);

      final btnSaude = find.widgetWithText(OutlinedButton, 'Saúde (1 serviço)');
      final btnAssistencia = find.widgetWithText(
        OutlinedButton,
        'Assistência Social e Benefícios (2 serviços)',
      );

      expect(tester.getSize(btnSaude).height, greaterThanOrEqualTo(56.0));
      expect(tester.getSize(btnAssistencia).height, greaterThanOrEqualTo(56.0));
      expect(
        tester.getSemantics(btnSaude).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        tester.getSemantics(btnAssistencia).flagsCollection.isSelected,
        Tristate.isFalse,
      );

      await tester.tap(btnAssistencia);
      await tester.pump();
      expect(selecionada?.slug, 'assistencia-social');

      final btnLimpar = find.widgetWithText(
        OutlinedButton,
        'Ver todas as categorias / Limpar filtro',
      );
      expect(tester.getSize(btnLimpar).height, greaterThanOrEqualTo(56.0));
      await tester.tap(btnLimpar);
      await tester.pump();
      expect(limpou, isTrue);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semanticsHandle.dispose();
    },
  );

  testWidgets(
    'ListaCategoriasWidget não deve causar overflow em 320dp com escala de texto a 200%',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: ListaCategoriasWidget(
                  categorias: categoriasMock,
                  categoriaSelecionadaSlug: 'assistencia-social',
                  onSelecionarCategoria: (_) {},
                  onLimparCategoria: () {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    },
  );
}
```

Add the following test to `mobile/test/ui/screens/busca_servicos_screen_test.dart`:

```dart
  testWidgets(
    'BuscaServicosScreen deve listar categorias, filtrar por categoria e preservar filtro ao abrir detalhes e voltar (CT-O5-09)',
    (tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/categorias')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'categorias': [
                  {
                    'slug': 'saude',
                    'nome': 'Saúde',
                    'descricao': 'Vacinas e remédios gratuitos',
                    'totalServicos': 2,
                  },
                  {
                    'slug': 'transporte-mobilidade',
                    'nome': 'Transporte e Mobilidade',
                    'descricao': 'Passe livre e estacionamento',
                    'totalServicos': 1,
                  },
                ],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.endsWith('/servicos') &&
            request.url.queryParameters['categoria'] == 'saude') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'servicoId': 'srv-vacina-01',
                  'versaoPublicadaId': 'ver-01',
                  'nome': 'Vacinação para Pessoas 50+ e Idosos',
                  'explicacaoBreve': 'Imunização gratuita nas UBS de Aracaju.',
                  'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
                  'publicadaEm': '2026-10-20T10:00:00Z',
                  'categoriaSlug': 'saude',
                  'categoriaNome': 'Saúde',
                },
              ],
              'meta': {
                'requestId': 'req-saude',
                'pagina': 1,
                'tamanhoPagina': 20,
                'totalItens': 1,
                'totalPaginas': 1,
                'maxPagina': 1000,
                'hasLimiteNavegacao': false,
                'hasProxima': false,
                'situacao': 'RESULTADOS',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.endsWith('/servicos/srv-vacina-01')) {
          return http.Response(
            jsonEncode({
              'data': {
                'servicoId': 'srv-vacina-01',
                'versaoPublicadaId': 'ver-01',
                'nome': 'Vacinação para Pessoas 50+ e Idosos',
                'explicacao': 'Calendário de vacinação nas UBS de Aracaju.',
                'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
                'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Pessoas 50+'},
                'publicadaEm': '2026-10-20T10:00:00Z',
                'limitesOrientacao': 'Leve documento e cartão de vacina.',
                'categoriaSlug': 'saude',
                'categoriaNome': 'Saúde',
                'referencias': [],
                'blocos': [],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response('{}', 404);
      });

      final apiClient = CatalogoApiClient(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BuscaServicosScreen(apiClient: apiClient),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Explorar por assunto'), findsOneWidget);
      expect(find.text('Saúde (2 serviços)'), findsOneWidget);

      await tester.ensureVisible(find.text('Saúde (2 serviços)'));
      await tester.tap(find.text('Saúde (2 serviços)'));
      await tester.pumpAndSettle();

      expect(find.text('Mostrando serviços de: Saúde'), findsOneWidget);
      expect(find.text('Vacinação para Pessoas 50+ e Idosos'), findsOneWidget);
      expect(find.textContaining('1 serviço encontrado em "Saúde"'), findsOneWidget);

      // Abre detalhes e volta
      await tester.ensureVisible(find.text('Ver detalhes do serviço'));
      await tester.tap(find.text('Ver detalhes do serviço'));
      await tester.pumpAndSettle();

      expect(find.byType(DetalhesServicoScreen), findsOneWidget);
      await tester.tap(find.text('Voltar aos resultados'));
      await tester.pumpAndSettle();

      // Categoria ativa e resultados preservados
      expect(find.text('Mostrando serviços de: Saúde'), findsOneWidget);
      expect(find.text('Vacinação para Pessoas 50+ e Idosos'), findsOneWidget);

      // Limpa filtro de categoria
      await tester.ensureVisible(find.text('Ver todas as categorias / Limpar filtro'));
      await tester.tap(find.text('Ver todas as categorias / Limpar filtro'));
      await tester.pumpAndSettle();

      expect(find.text('Mostrando serviços de: Saúde'), findsNothing);
      expect(find.text('Vacinação para Pessoas 50+ e Idosos'), findsNothing);
    },
  );
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `cd mobile; flutter test test/ui/widgets/busca/lista_categorias_widget_test.dart test/ui/screens/busca_servicos_screen_test.dart`
Expected: FAIL with missing `lista_categorias_widget.dart`.

- [ ] **Step 3: Implement `ListaCategoriasWidget` and integrate category filtering into `BuscaServicosScreen`**

1. Create `mobile/lib/ui/widgets/busca/lista_categorias_widget.dart`:
   - If `categorias.isEmpty`, return `const SizedBox.shrink()`.
   - Render section header `Semantics(header: true, child: Text('Explorar por assunto', style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: AppTheme.textDark)))` and helper text `'Toque em uma categoria para ver os serviços disponíveis em Aracaju:'`.
   - Render a `Wrap(spacing: 10.0, runSpacing: 10.0)` with one `ConstrainedBox(constraints: const BoxConstraints(minHeight: 56.0), child: OutlinedButton(...))` per `CategoriaResumo`:
     - Label format: `'${categoria.nome} (${categoria.totalServicos == 1 ? '1 serviço' : '${categoria.totalServicos} serviços'})'`.
     - Selected state (`categoria.slug == categoriaSelecionadaSlug`): `backgroundColor: AppTheme.primaryDark` (`#084F4F`), `foregroundColor: AppTheme.paper` (`#FFFFFF`), `side: BorderSide(color: AppTheme.primaryDark, width: 1.5)`.
     - Default state: `backgroundColor: AppTheme.paper` (`#FFFFFF`), `foregroundColor: AppTheme.textDark`, `side: BorderSide(color: AppTheme.controlBorder, width: 1.5)`.
     - Wrap button child with `Semantics(selected: selecionada, child: Text(rotulo))` so `tester.getSemantics(find.widgetWithText(OutlinedButton, ...)).flagsCollection.isSelected` resolves to `Tristate.isTrue` / `Tristate.isFalse`.
   - When `categoriaSelecionada != null`, render below the `Wrap` a calm container (`AppTheme.primarySoft`, border `AppTheme.orientacaoBorder`) showing `'Mostrando serviços de: ${categoriaSelecionada.nome}'` and a `56dp` `OutlinedButton.icon` labeled `'Ver todas as categorias / Limpar filtro'` calling `onLimparCategoria`.
2. Update `mobile/lib/ui/screens/busca_servicos_screen.dart`:
   - Add state fields: `List<CategoriaResumo> _categorias = const [];` and `CategoriaResumo? _categoriaSelecionada;`.
   - In `initState()`, invoke `_carregarCategorias()` asynchronously (catching any error silently so `_categorias` remains empty if the mock/backend doesn't return categories).
   - Update `_buscar(String termo, int pagina, {CategoriaResumo? categoria})` (or pass `_categoriaSelecionada?.slug` to `_apiClient.buscarServicos(termo: termo, categoria: _categoriaSelecionada?.slug, pagina: pagina, tamanhoPagina: 20)`).
   - Add `_selecionarCategoria(CategoriaResumo categoria)`:
     - If `_categoriaSelecionada?.slug == categoria.slug`, call `_limparCategoria()`.
     - Otherwise set `_categoriaSelecionada = categoria` and call `_buscar(_termoAtual, 1)`.
   - Add `_limparCategoria()`:
     - Set `_categoriaSelecionada = null`.
     - If `_termoAtual.trim().isNotEmpty`, call `_buscar(_termoAtual, 1)`; otherwise reset `_estado = _EstadoTela.inicial`, `_resultadoAtual = null`, `_paginaAtual = 1`, `_mensagemErro = null`.
   - In `build`, inside `if (_modoBusca == ModoBusca.palavraChave) ...[`, render `ListaCategoriasWidget` right below `CampoBusca` (with `const SizedBox(height: 20.0)` spacing when `_categorias.isNotEmpty`).
   - Update the results summary heading in `_buildSecaoResultados()` so that:
     - When `_termoAtual.trim().isNotEmpty` and `_categoriaSelecionada != null`: `'$total ${total == 1 ? "serviço encontrado" : "serviços encontrados"} para "$_termoAtual" em "${_categoriaSelecionada!.nome}":'`
     - When `_termoAtual.trim().isEmpty` and `_categoriaSelecionada != null`: `'$total ${total == 1 ? "serviço encontrado" : "serviços encontrados"} em "${_categoriaSelecionada!.nome}":'`
     - When only `_termoAtual` is active: keep exact existing string `'$total ${total == 1 ? "serviço encontrado" : "serviços encontrados"} para "$_termoAtual":'`.
     - In `_EstadoTela.semResultados`, pass `_termoAtual.trim().isNotEmpty ? _termoAtual : (_categoriaSelecionada?.nome ?? '')` to `FeedbackBusca.semResultados`.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `cd mobile; flutter test test/ui/widgets/busca/lista_categorias_widget_test.dart test/ui/screens/busca_servicos_screen_test.dart`
Expected: PASS (all existing and new tests green).

- [ ] **Step 5: Commit**

```bash
git add mobile/lib/ui/widgets/busca/lista_categorias_widget.dart mobile/lib/ui/screens/busca_servicos_screen.dart mobile/test/ui/widgets/busca/lista_categorias_widget_test.dart mobile/test/ui/screens/busca_servicos_screen_test.dart
git commit -m "feat(mobile): implementar exploracao e filtro por categorias na BuscaServicosScreen (Issue #47)"
```

---

### Task 3: `OrientacaoLinguagemSimplesCard` e Integração na `DetalhesServicoScreen` (`MVP-12`)

**Files:**
- Modify: `mobile/lib/core/theme.dart`
- Create: `mobile/lib/ui/widgets/detalhes/orientacao_linguagem_simples_card.dart`
- Modify: `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Create: `mobile/test/ui/widgets/detalhes/orientacao_linguagem_simples_card_test.dart`
- Modify: `mobile/test/ui/screens/detalhes_servico_screen_test.dart`

**Interfaces:**
- Consumes: `OrientacaoLinguagemSimples`, `FonteOficialSimples`, `OrigemLinguagemSimples`, `CatalogoApiClient.obterOrientacaoLinguagemSimples(String servicoId)` from Task 1, and `AbridorLinkExterno` / `_abrirLink(String url)` in `DetalhesServicoScreen`.
- Produces:
  - `AppTheme.warningSurface` (`Color(0xFFFFF8EB)`) and `AppTheme.warningBorder` (`Color(0xFFD97706)`)
  - `OrientacaoLinguagemSimplesCard({Key? key, required String servicoId, required String servicoNome, required CatalogoApiClient apiClient, void Function(String url)? onAbrirLink})`

- [ ] **Step 1: Write the failing widget tests in `mobile/test/ui/widgets/detalhes/orientacao_linguagem_simples_card_test.dart` and `mobile/test/ui/screens/detalhes_servico_screen_test.dart`**

Create `mobile/test/ui/widgets/detalhes/orientacao_linguagem_simples_card_test.dart`:

```dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/orientacao_linguagem_simples_card.dart';

void main() {
  Map<String, dynamic> payloadPadrao({String origem = 'GEMINI_AI'}) => {
        'success': true,
        'data': {
          'servicoId': 'srv-farmacia-basica-01',
          'servicoNome': 'Retirada de Medicamentos na Farmácia Básica',
          'resumoSimples':
              'Você pode pegar remédios de graça para pressão e diabetes na farmácia da UBS.',
          'paraQuemServe':
              'Para moradores de Aracaju que tenham receita médica válida do SUS.',
          'passosPrincipais': [
            'Passe por consulta médica e pegue a receita do SUS.',
            'Vá à farmácia da UBS levando sua receita e documentos.',
          ],
          'documentosPrincipais': [
            'Documento oficial com foto e CPF',
            'Cartão Nacional de Saúde (Cartão do SUS)',
          ],
          'pontosDeAtencao': [
            'A entrega depende da disponibilidade do remédio no estoque da unidade.',
          ],
          'fontesOficiais': [
            {
              'referenciaId': 'ref-sms-farmacia',
              'titulo': 'Prefeitura de Aracaju — Assistência Farmacêutica',
              'orgaoNome': 'Secretaria Municipal da Saúde (SMS)',
              'urlOficial': 'https://www.aracaju.se.gov.br/saude/',
            },
          ],
          'avisoTransparencia':
              'Esta explicação foi simplificada com apoio de inteligência artificial a partir das informações oficiais cadastradas.',
          'origem': origem,
        },
      };

  testWidgets(
    'OrientacaoLinguagemSimplesCard deve acionar endpoint sob demanda, exibir blocos, abrir fonte oficial e permitir ocultar/reabrir sem nova chamada',
    (tester) async {
      var chamadasPost = 0;
      String? urlAberta;
      final completer = Completer<http.Response>();

      final mockClient = MockClient((request) {
        chamadasPost++;
        return completer.future;
      });

      final apiClient = CatalogoApiClient(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OrientacaoLinguagemSimplesCard(
                servicoId: 'srv-farmacia-basica-01',
                servicoNome: 'Retirada de Medicamentos na Farmácia Básica',
                apiClient: apiClient,
                onAbrirLink: (url) => urlAberta = url,
              ),
            ),
          ),
        ),
      );

      final btnAcionar = find.widgetWithText(
        OutlinedButton,
        'Explicar em linguagem mais simples',
      );
      expect(btnAcionar, findsOneWidget);
      expect(tester.getSize(btnAcionar).height, greaterThanOrEqualTo(56.0));

      await tester.tap(btnAcionar);
      await tester.pump();

      expect(find.text('Preparando explicação mais simples...'), findsOneWidget);

      completer.complete(
        http.Response(
          jsonEncode(payloadPadrao()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      await tester.pumpAndSettle();

      expect(chamadasPost, 1);
      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
      expect(
        find.text(
          'Você pode pegar remédios de graça para pressão e diabetes na farmácia da UBS.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Para moradores de Aracaju que tenham receita médica válida do SUS.'),
        findsOneWidget,
      );
      expect(
        find.text('1. Passe por consulta médica e pegue a receita do SUS.'),
        findsOneWidget,
      );
      expect(find.text('Documento oficial com foto e CPF'), findsOneWidget);
      expect(
        find.text('A entrega depende da disponibilidade do remédio no estoque da unidade.'),
        findsOneWidget,
      );

      final btnFonte = find.widgetWithText(
        OutlinedButton,
        'Consultar Prefeitura de Aracaju — Assistência Farmacêutica',
      );
      expect(btnFonte, findsOneWidget);
      expect(tester.getSize(btnFonte).height, greaterThanOrEqualTo(56.0));
      await tester.tap(btnFonte);
      await tester.pump();
      expect(urlAberta, 'https://www.aracaju.se.gov.br/saude/');

      // Oculta e reabre sem nova requisição HTTP
      final btnOcultar = find.widgetWithText(
        OutlinedButton,
        'Ocultar explicação simples',
      );
      expect(tester.getSize(btnOcultar).height, greaterThanOrEqualTo(56.0));
      await tester.tap(btnOcultar);
      await tester.pumpAndSettle();

      expect(find.text('Orientação em linguagem simples'), findsNothing);
      expect(find.text('Explicar em linguagem mais simples'), findsOneWidget);

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(chamadasPost, 1);
      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
    },
  );

  testWidgets(
    'OrientacaoLinguagemSimplesCard deve exibir nota de FALLBACK_ESTRUTURADO e recuperar de erro com Tentar novamente',
    (tester) async {
      var tentativa = 0;
      final mockClient = MockClient((_) async {
        tentativa++;
        if (tentativa == 1) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'ERRO_TEMPORARIO',
                'message': 'Não foi possível preparar a explicação agora.',
              },
            }),
            503,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode(payloadPadrao(origem: 'FALLBACK_ESTRUTURADO')),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OrientacaoLinguagemSimplesCard(
                servicoId: 'srv-farmacia-basica-01',
                servicoNome: 'Farmácia Básica',
                apiClient: CatalogoApiClient(client: mockClient),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível preparar a explicação agora.'), findsOneWidget);
      final btnRetry = find.widgetWithText(ElevatedButton, 'Tentar novamente');
      expect(tester.getSize(btnRetry).height, greaterThanOrEqualTo(56.0));

      await tester.tap(btnRetry);
      await tester.pumpAndSettle();

      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
      expect(
        find.text('Resumo estruturado a partir dos dados oficiais cadastrados'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'OrientacaoLinguagemSimplesCard não deve causar overflow em 320dp @ 200% e deve passar em meetsGuideline',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode(payloadPadrao()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: OrientacaoLinguagemSimplesCard(
                  servicoId: 'srv-farmacia-basica-01',
                  servicoNome: 'Retirada de Medicamentos na Farmácia Básica',
                  apiClient: CatalogoApiClient(client: mockClient),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semanticsHandle.dispose();
    },
  );
}
```

Add the following test to `mobile/test/ui/screens/detalhes_servico_screen_test.dart`:

```dart
  testWidgets(
    'DetalhesServicoScreen deve exibir botao Explicar em linguagem mais simples, renderizar orientacao e abrir link oficial (CT-O5-10)',
    (tester) async {
      String? urlAberta;
      final abridorFake = _FakeAbridorLink((url) async {
        urlAberta = url;
        return true;
      });

      final mockClient = MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path.endsWith('/servicos/srv-farmacia-01/linguagem-simples')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'servicoId': 'srv-farmacia-01',
                'servicoNome': 'Farmácia Básica',
                'resumoSimples': 'Pegue remédios de graça na UBS do seu bairro.',
                'paraQuemServe': 'Moradores de Aracaju com receita médica do SUS.',
                'passosPrincipais': ['Vá à UBS com receita e documento.'],
                'documentosPrincipais': ['RG e CPF', 'Receita do SUS'],
                'pontosDeAtencao': ['Confirme a disponibilidade do medicamento.'],
                'fontesOficiais': [
                  {
                    'referenciaId': 'ref-sms',
                    'titulo': 'Portal da Saúde de Aracaju',
                    'orgaoNome': 'SMS',
                    'urlOficial': 'https://www.aracaju.se.gov.br/saude',
                  },
                ],
                'avisoTransparencia':
                    'Explicação simplificada com apoio de inteligência artificial.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response(
          jsonEncode({
            'data': {
              'servicoId': 'srv-farmacia-01',
              'versaoPublicadaId': 'ver-01',
              'nome': 'Farmácia Básica',
              'explicacao': 'Dispensação de medicamentos essenciais nas UBS.',
              'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
              'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Moradores'},
              'publicadaEm': '2026-10-20T10:00:00Z',
              'limitesOrientacao': 'Limites oficiais.',
              'referencias': [],
              'blocos': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: DetalhesServicoScreen(
            servicoId: 'srv-farmacia-01',
            apiClient: CatalogoApiClient(client: mockClient),
            abridorLink: abridorFake,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final btnSimples = find.text('Explicar em linguagem mais simples');
      expect(btnSimples, findsOneWidget);

      await tester.ensureVisible(btnSimples);
      await tester.tap(btnSimples);
      await tester.pumpAndSettle();

      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
      expect(find.text('Pegue remédios de graça na UBS do seu bairro.'), findsOneWidget);

      final btnFonte = find.text('Consultar Portal da Saúde de Aracaju');
      await tester.ensureVisible(btnFonte);
      await tester.tap(btnFonte);
      await tester.pumpAndSettle();

      expect(urlAberta, 'https://www.aracaju.se.gov.br/saude');
    },
  );
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `cd mobile; flutter test test/ui/widgets/detalhes/orientacao_linguagem_simples_card_test.dart test/ui/screens/detalhes_servico_screen_test.dart`
Expected: FAIL with missing `orientacao_linguagem_simples_card.dart`.

- [ ] **Step 3: Add `HANDOFF-ONDA-5` tokens to `AppTheme`, implement `OrientacaoLinguagemSimplesCard`, and integrate it into `DetalhesServicoScreen`**

1. Update `mobile/lib/core/theme.dart`:
   - Add Onda 5 tokens:
     ```dart
     // Tokens visuais e de acessibilidade da Onda 5 (HANDOFF-ONDA-5.md v1.0.0)
     static const Color warningSurface = Color(0xFFFFF8EB);
     static const Color warningBorder = Color(0xFFD97706);
     ```
2. Create `mobile/lib/ui/widgets/detalhes/orientacao_linguagem_simples_card.dart`:
   - State fields: `OrientacaoLinguagemSimples? _orientacao;`, `bool _carregando = false;`, `bool _visivel = false;`, `String? _erro;`.
   - In `didUpdateWidget`, if `oldWidget.servicoId != widget.servicoId`, reset `_orientacao = null`, `_carregando = false`, `_visivel = false`, `_erro = null`.
   - Trigger button (shown when `!_visivel` and `!_carregando`):
     - `ConstrainedBox(constraints: const BoxConstraints(minHeight: 56.0))` containing `OutlinedButton.icon` with `backgroundColor: AppTheme.primarySoft` (`#E6F3F1`), `foregroundColor: AppTheme.primaryDark` (`#084F4F`), `side: const BorderSide(color: AppTheme.orientacaoBorder, width: 1.5)` (`#0D6E6E`), icon `ExcludeSemantics(child: Icon(Icons.menu_book_outlined, size: 22.0))`, label `'Explicar em linguagem mais simples'`.
     - If `_orientacao != null`, tapping sets `_visivel = true` without making a new HTTP call; otherwise calls `_carregarOrientacao()`.
   - Loading state (`_carregando`):
     - `Semantics(liveRegion: true)` container (`AppTheme.primarySoft`, left border `4.0` `AppTheme.orientacaoBorder`) with `CircularProgressIndicator` and text `'Preparando explicação mais simples...'`.
   - Error state (`_erro != null && !_carregando`):
     - `Semantics(liveRegion: true)` container (`AppTheme.alertBackground`, left border `4.0` `AppTheme.alertBorder`) displaying `_erro!` and a `56dp` `ElevatedButton.icon` labeled `'Tentar novamente'` calling `_carregarOrientacao()`.
   - Expanded panel (`_visivel && _orientacao != null`):
     - Container with `color: AppTheme.primarySoft` (`#E6F3F1`), `border: Border(left: BorderSide(color: AppTheme.orientacaoBorder, width: 4.0))`.
     - Header badge/heading `Semantics(header: true, child: Text('Orientação em linguagem simples'))` + origin subtitle (`'Resumo estruturado a partir dos dados oficiais cadastrados'` when `isFallbackEstruturado`, or `'Simplificada com apoio de inteligência artificial a partir da fonte oficial'` when `geminiAi`).
     - Internal sections:
       - `'Em resumo'` + `_orientacao!.resumoSimples`
       - `'Para quem serve'` + `_orientacao!.paraQuemServe`
       - If `_orientacao!.passosPrincipais.isNotEmpty`: `'O que fazer (passos principais)'` + numbered list (`'${i + 1}. ${passo}'`)
       - If `_orientacao!.documentosPrincipais.isNotEmpty`: `'Documentos principais'` + bulleted items
       - If `_orientacao!.pontosDeAtencao.isNotEmpty`: box with `color: AppTheme.warningSurface` (`#FFF8EB`) and `Border.all(color: AppTheme.warningBorder, width: 1.5)` (`#D97706`) with heading `'Pontos de atenção e limites'` and each attention item
       - If `_orientacao!.fontesOficiais.isNotEmpty`: `'Fontes oficiais desta orientação'` with each `FonteOficialSimples` showing title, `orgaoNome`, and (when `urlOficial` starts with `http://` or `https://`) a `56dp` `OutlinedButton.icon` labeled `'Consultar ${fonte.titulo}'` calling `widget.onAbrirLink?.call(fonte.urlOficial)`
       - Transparency notice box (`_orientacao!.avisoTransparencia`)
       - Collapse button (`56dp` `OutlinedButton.icon` labeled `'Ocultar explicação simples'` that sets `_visivel = false`).
3. Update `mobile/lib/ui/screens/detalhes_servico_screen.dart`:
   - Import `../widgets/detalhes/orientacao_linguagem_simples_card.dart`.
   - In `_buildCorpo()` under `case _EstadoDetalhes.sucesso:`, place `OrientacaoLinguagemSimplesCard(servicoId: detalhe.servicoId, servicoNome: detalhe.nome, apiClient: _client, onAbrirLink: _abrirLink)` right below `SecaoExplicacao(detalhe: detalhe)` and before the `"Compartilhar orientação"` button, separated by `const SizedBox(height: 16.0)`.

- [ ] **Step 4: Run the tests and static analyzer to verify everything passes**

Run: `cd mobile; flutter analyze; flutter test`
Expected: `No issues found!` in `flutter analyze` and all tests (133 existing + new Onda 5 tests) passing in `flutter test`.

- [ ] **Step 5: Commit**

```bash
git add mobile/lib/core/theme.dart mobile/lib/ui/widgets/detalhes/orientacao_linguagem_simples_card.dart mobile/lib/ui/screens/detalhes_servico_screen.dart mobile/test/ui/widgets/detalhes/orientacao_linguagem_simples_card_test.dart mobile/test/ui/screens/detalhes_servico_screen_test.dart
git commit -m "feat(mobile): implementar OrientacaoLinguagemSimplesCard na DetalhesServicoScreen (Issue #47)"
```
