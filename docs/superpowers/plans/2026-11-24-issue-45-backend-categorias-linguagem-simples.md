# Issue #45: Backend — Categorias de Serviços e Orientação em Linguagem Simples com Gemini e Fallback (`O5-01`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar no backend do InformAju a exploração e filtragem de serviços públicos por categorias cidadãs (`MVP-13`: `GET /api/v1/categorias`, filtro `?categoria=` em `GET /api/v1/servicos` e script SQL `05-add-categorias-servicos.sql`) e o endpoint de orientação em linguagem simples (`MVP-12`: `POST /api/v1/servicos/{servicoId}/linguagem-simples`) integrado à Google Gemini API com salvaguarda estrita anti-alucinação e fallback determinístico estruturado (`FALLBACK_ESTRUTURADO`), desbloqueando as frentes Web (#46) e Mobile (#47) da Onda 5.

**Architecture:** Monólito modular Spring Boot em Java 21 LTS com records imutáveis. A entidade `Servico` e a tabela `servicos` recebem `categoria_slug`, `categoria_nome` e `categoria_descricao` de forma retrocompatível; `ServicoRepository` expõe agregação de categorias publicadas com contagem e consultas paginadas filtradas por categoria (isolada ou combinada com busca textual `pg_trgm`). `CategoriaController` expõe `GET /api/v1/categorias` e `ServicoController` / `ServicoService` passam a aceitar `?categoria=` mantendo `HTTP 422 TERMO_OBRIGATORIO` apenas quando `termo` e `categoria` estiverem ambos ausentes. Para `MVP-12`, `GeminiApiClient` ganha o método `gerarLinguagemSimples` com schema JSON restrito e timeouts curtos, orquestrado por `OrientacaoLinguagemSimplesService` (sem `@Transactional` durante I/O externo), que preenche `fontesOficiais` exclusivamente a partir do banco, preserva limites/alertas ADR-017 em `pontosDeAtencao`, sanitiza HTML e degrada silenciosamente para `FALLBACK_ESTRUTURADO` quando o Gemini estiver sem chave, indisponível ou em erro HTTP 429.

**Tech Stack:** Java 21 LTS, Spring Boot, Spring Web MVC (`RestClient`), Spring Data JPA / PostgreSQL 18.6 (`pg_trgm`), Jackson, JUnit 5, AssertJ, MockMvc (`MockRestServiceServer`).

**Spec:**
- `docs/tasks/ISSUES-ONDA-5.md` (Issue #45 — `O5-01`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md` (v1.0.0 — Seções 2, 3, 4 e 5)
- `docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md` (v1.0.0)
- `docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md` (Lote 1 — Marco Zero Backend)

## Global Constraints

- **Retrocompatibilidade estrita da busca (ADR-021 / `CT-O5-03`):** `GET /api/v1/servicos` sem `termo` e sem `categoria` (ou com `termo` em branco e sem `categoria`) DEVE continuar retornando `HTTP 422 Unprocessable Entity` com código `TERMO_OBRIGATORIO`. Construtores legados de `Servico`, `ResumoServicoDto`, `DetalheServicoDto` e a sobrecarga de 4 argumentos de `ServicoService.buscarServicos` devem ser preservados para não quebrar os 152 testes existentes.
- **Validação de `categoria` (`PROPOSTA-CONTRATOS-ONDA-5` Seção 2.3):** O parâmetro `categoria` é normalizado com `trim().toLowerCase(Locale.ROOT)` e validado contra `^[a-z0-9-]{1,64}$`. Formato inválido retorna `HTTP 400 PARAMETRO_INVALIDO`; slug válido sem serviços correspondentes retorna `HTTP 200 OK` com `data: []` e `meta.situacao: "SEM_CORRESPONDENCIA"`.
- **Salvaguarda anti-alucinação e fontes 100% do banco (`MVP-12` / ADR-029 / `CT-O5-04`):** O array `fontesOficiais` em `OrientacaoLinguagemSimplesResponse` NUNCA é pedido nem confiado à saída do modelo Gemini; é construído exclusivamente a partir das referências publicadas do serviço no banco (com URLs validadas por `UrlOficialValidador`).
- **Preservação obrigatória de limites e avisos de fonte (ADR-017 / `MVP-12`):** `pontosDeAtencao` na orientação em linguagem simples (tanto via `GEMINI_AI` quanto via `FALLBACK_ESTRUTURADO`) deve preservar o `limitesOrientacao` do serviço e eventuais avisos de falha de verificação de fonte (`verificacao.aviso().mensagem()`), além de sanitizar qualquer tag HTML/script retornada pelo modelo.
- **Resiliência zero-500 e isolamento transacional (`CT-O5-05`):** Falhas na API Gemini (ausência de `GEMINI_API_KEY`, timeout, HTTP 429/400/500, bloqueio ou JSON malformado/incompleto) NUNCA retornam erro 500; acionam `FALLBACK_ESTRUTURADO` com `HTTP 200 OK`. `OrientacaoLinguagemSimplesService.gerarOrientacao` não deve manter `@Transactional` aberta durante a chamada HTTP externa.

## Review Focus

1. **`GET /api/v1/servicos` com `categoria` válida e sem `termo` vs sem ambos (`CT-O5-02` e `CT-O5-03`):** Quando `categoria=saude` é enviada sem `termo`, a busca não pode falhar em `TERMO_OBRIGATORIO`; quando nenhum dos dois é enviado (ou `categoria` está vazia e `termo` ausente), deve retornar `HTTP 422 TERMO_OBRIGATORIO` (Task 2).
2. **`GET /api/v1/servicos` com `categoria` de formato inválido (ex.: `"saude@123"`, `"   "` ou > 64 caracteres):** `categoria` com caracteres fora de `[a-z0-9-]` ou > 64 caracteres deve retornar `HTTP 400 PARAMETRO_INVALIDO` antes de consultar o banco (Task 2).
3. **Gemini retorna HTML/scripts ou omite `limitesOrientacao` / aviso ADR-017 em `pontosDeAtencao`:** `OrientacaoLinguagemSimplesService` deve remover tags `<script>`, `<style>` e HTML de todos os campos gerados pela IA e garantir que `limitesOrientacao` e avisos de falha de fonte oficial estejam presentes em `pontosDeAtencao` (Task 4).
4. **Gemini retorna JSON truncado (`finishReason: MAX_TOKENS`), campos obrigatórios (`resumoSimples` / `paraQuemServe`) em branco, ou HTTP 429 (`CT-O5-05`):** O cliente/serviço deve degradar para `FALLBACK_ESTRUTURADO` montando resumo, público-alvo, passos, documentos, limites e fontes diretamente do registro publicado (Task 3 e Task 4).
5. **`POST /api/v1/servicos/{servicoId}/linguagem-simples` para ID malformado ou serviço inexistente (`CT-O5-06`):** Deve retornar `HTTP 400 REQUISICAO_INVALIDA` (`ID_INVALIDO`) para ID fora de `^[a-zA-Z0-9_-]{1,128}$` e `HTTP 404 SERVICO_NAO_DISPONIVEL` para serviço não encontrado, sem acionar a API Gemini (Task 4 e Task 5).

---

## File Structure

```text
scripts/db/
├── 01-init-servicos.sql                          # [Modify] Incluir colunas categoria_slug, categoria_nome, categoria_descricao e índice idx_servicos_categoria_slug
└── 05-add-categorias-servicos.sql                # [Create] Migração idempotente e seed das 6 categorias nos 12 serviços publicados de Aracaju

backend/src/main/java/com/informaju/catalogo/
├── domain/
│   └── Servico.java                              # [Modify] Mapear categoriaSlug, categoriaNome, categoriaDescricao e builder fluente comCategoria(...)
├── dto/
│   ├── CategoriaResumoDto.java                   # [Create] Record: slug, nome, descricao, totalServicos
│   ├── ListaCategoriasResponse.java              # [Create] Record: List<CategoriaResumoDto> categorias
│   ├── ResumoServicoDto.java                     # [Modify] Estender com categoriaSlug e categoriaNome + construtor delegante de 9 parâmetros
│   ├── DetalheServicoDto.java                    # [Modify] Estender com categoriaSlug e categoriaNome + construtor delegante de 13 parâmetros
│   ├── OrigemLinguagemSimples.java               # [Create] Enum: GEMINI_AI, FALLBACK_ESTRUTURADO
│   ├── FonteOficialSimplesDto.java               # [Create] Record: referenciaId, titulo, orgaoNome, urlOficial
│   └── OrientacaoLinguagemSimplesResponse.java   # [Create] Record completo do contrato MVP-12
├── repository/
│   └── ServicoRepository.java                    # [Modify] Consultas listarCategoriasPublicadas, buscarPorCategoria e buscarPorTermoECategoria
├── client/
│   └── GeminiApiClient.java                      # [Modify] Método gerarLinguagemSimples, ServicoDetalhePrompt, GeminiLinguagemSimples e schema JSON
├── service/
│   ├── ServicoService.java                       # [Modify] listarCategorias, sobrecarga buscarServicos com categoria e mapeamento nos DTOs
│   └── OrientacaoLinguagemSimplesService.java    # [Create] Orquestração Gemini + sanitização + preservação de limites/fontes + FALLBACK_ESTRUTURADO
└── controller/
    ├── CategoriaController.java                  # [Create] Endpoint GET /api/v1/categorias com Cache-Control: no-store
    └── ServicoController.java                    # [Modify] Aceitar ?categoria= em GET /api/v1/servicos e expor POST /api/v1/servicos/{servicoId}/linguagem-simples

backend/src/test/java/com/informaju/catalogo/
├── TestCatalogoConfig.java                       # [Modify] Implementar listarCategoriasPublicadas, buscarPorCategoria e buscarPorTermoECategoria em memória
├── client/
│   └── GeminiApiClientTest.java                  # [Modify] Testes unitários de gerarLinguagemSimples (sucesso, sem chave, 429, thought, truncado)
├── service/
│   ├── ServicoServiceTest.java                   # [Modify] Testes de listarCategorias e busca filtrada por categoria (isolada, combinada e inválida)
│   └── OrientacaoLinguagemSimplesServiceTest.java# [Create] Testes unitários de simplificação IA, fallback estruturado, sanitização HTML, limites e erros 400/404
└── controller/
    ├── CategoriaControllerTest.java              # [Create] Testes MockMvc de GET /api/v1/categorias
    └── ServicoControllerOnda5Test.java           # [Create] Testes MockMvc de GET /api/v1/servicos?categoria=... e POST /api/v1/servicos/{id}/linguagem-simples
```

---

## Task Decomposition

### Task 1: Evolução do Schema SQL, Entidade `Servico`, DTOs de Categoria e `ServicoRepository` (`MVP-13`)

**Files:**
- Modify: `scripts/db/01-init-servicos.sql`
- Create: `scripts/db/05-add-categorias-servicos.sql`
- Modify: `backend/src/main/java/com/informaju/catalogo/domain/Servico.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/CategoriaResumoDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/ListaCategoriasResponse.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/ResumoServicoDto.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/DetalheServicoDto.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/repository/ServicoRepository.java`
- Modify: `backend/src/test/java/com/informaju/catalogo/TestCatalogoConfig.java`

**Interfaces:**
- Produces: `CategoriaResumoDto(String slug, String nome, String descricao, long totalServicos)`
- Produces: `ListaCategoriasResponse(List<CategoriaResumoDto> categorias)`
- Produces: `Servico.comCategoria(String categoriaSlug, String categoriaNome, String categoriaDescricao) -> Servico`
- Produces: `ServicoRepository.listarCategoriasPublicadas() -> List<CategoriaResumoDto>`
- Produces: `ServicoRepository.buscarPorCategoria(String categoriaSlug, Pageable pageable) -> Page<Servico>`
- Produces: `ServicoRepository.buscarPorTermoECategoria(String termo, String categoriaSlug, Pageable pageable) -> Page<Servico>`

- [x] **Step 1: Sincronizar a branch `feature/issue-45` com `main` (`4e4f849`) e criar `scripts/db/05-add-categorias-servicos.sql`**

Garantir que `feature/issue-45` incorpora os commits documentais da Onda 5 (`4e4f849`) e criar `scripts/db/05-add-categorias-servicos.sql` com:
- `ALTER TABLE servicos ADD COLUMN IF NOT EXISTS categoria_slug VARCHAR(64), ADD COLUMN IF NOT EXISTS categoria_nome VARCHAR(128), ADD COLUMN IF NOT EXISTS categoria_descricao TEXT;`
- `CREATE INDEX IF NOT EXISTS idx_servicos_categoria_slug ON servicos (categoria_slug);`
- `UPDATE` idempotente categorizando os 12 serviços publicados nas 6 categorias de `PROPOSTA-CONTRATOS-ONDA-5.md` Seção 2.1:
  - `saude` (`srv-vacinacao-idoso-01`, `srv-farmacia-basica-01`, `srv-atendimento-domiciliar-01`)
  - `assistencia-social` (`srv-cras-aracaju-01`, `srv-cadunico-aracaju-01`)
  - `transporte-mobilidade` (`srv-estacionamento-idoso-01`, `srv-passe-livre-idoso-01`)
  - `impostos-financas` (`srv-isencao-iptu-01`)
  - `direitos-protecao` (`srv-orientacao-juridica-idoso-01`)
  - `convivencia-cidade` (`srv-centro-convivencia-idoso-01`, `srv-iluminacao-publica-01`, `srv-demonstracao-ausencia-01`)
Atualizar também `scripts/db/01-init-servicos.sql` incluindo as 3 colunas e o índice `idx_servicos_categoria_slug`.

- [x] **Step 2: Criar `CategoriaResumoDto` e `ListaCategoriasResponse` e estender `ResumoServicoDto` e `DetalheServicoDto`**

1. Criar `backend/src/main/java/com/informaju/catalogo/dto/CategoriaResumoDto.java`:
```java
package com.informaju.catalogo.dto;

public record CategoriaResumoDto(
    String slug,
    String nome,
    String descricao,
    long totalServicos
) {}
```
2. Criar `backend/src/main/java/com/informaju/catalogo/dto/ListaCategoriasResponse.java`:
```java
package com.informaju.catalogo.dto;

import java.util.List;

public record ListaCategoriasResponse(
    List<CategoriaResumoDto> categorias
) {}
```
3. Em `ResumoServicoDto.java`, adicionar `String categoriaSlug, String categoriaNome` ao final do record canônico (11 parâmetros) e manter construtor delegante de 9 parâmetros passando `null, null`.
4. Em `DetalheServicoDto.java`, adicionar `String categoriaSlug, String categoriaNome` ao final do record canônico (15 parâmetros) e manter construtor delegante de 13 parâmetros passando `null, null`.

- [x] **Step 3: Evoluir `Servico.java`, `ServicoRepository.java` e `TestCatalogoConfig.java`**

1. Em `Servico.java`: adicionar campos `categoriaSlug`, `categoriaNome`, `categoriaDescricao` com `@Column`, getters/setters e o método fluente:
```java
public Servico comCategoria(String categoriaSlug, String categoriaNome, String categoriaDescricao) {
    this.categoriaSlug = categoriaSlug;
    this.categoriaNome = categoriaNome;
    this.categoriaDescricao = categoriaDescricao;
    return this;
}
```
2. Em `ServicoRepository.java`: adicionar `listarCategoriasPublicadas()`, `buscarPorCategoria(String categoriaSlug, Pageable pageable)` e `buscarPorTermoECategoria(String termo, String categoriaSlug, Pageable pageable)`.
3. Em `TestCatalogoConfig.InMemServicoRepository`: implementar os 3 novos métodos em memória com a mesma ordenação contratual (categorias ordenadas por `nome ASC, slug ASC`; serviços por categoria ordenados por `nomeNormalizado ASC, id ASC`).

- [x] **Step 4: Executar testes existentes para garantir compilação e zero regressão**

Run: `cd backend && .\mvnw.cmd test -Dtest=ServicoControllerTest,ServicoControllerNecessidadeTest`
Expected: PASS

- [x] **Step 5: Commit**

```bash
git add scripts/db/01-init-servicos.sql \
        scripts/db/05-add-categorias-servicos.sql \
        backend/src/main/java/com/informaju/catalogo/domain/Servico.java \
        backend/src/main/java/com/informaju/catalogo/dto/CategoriaResumoDto.java \
        backend/src/main/java/com/informaju/catalogo/dto/ListaCategoriasResponse.java \
        backend/src/main/java/com/informaju/catalogo/dto/ResumoServicoDto.java \
        backend/src/main/java/com/informaju/catalogo/dto/DetalheServicoDto.java \
        backend/src/main/java/com/informaju/catalogo/repository/ServicoRepository.java \
        backend/src/test/java/com/informaju/catalogo/TestCatalogoConfig.java
git commit -m "feat(catalogo): adicionar schema SQL, DTOs e consultas de categorias de servicos (MVP-13)"
```

---

### Task 2: Listagem de Categorias e Filtro `?categoria=` em `ServicoService`, `CategoriaController` e `ServicoController` (`MVP-13` / `CT-O5-01` a `CT-O5-03`)

**Files:**
- Modify: `backend/src/main/java/com/informaju/catalogo/service/ServicoService.java`
- Create: `backend/src/main/java/com/informaju/catalogo/controller/CategoriaController.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
- Modify: `backend/src/test/java/com/informaju/catalogo/service/ServicoServiceTest.java`
- Create: `backend/src/test/java/com/informaju/catalogo/controller/CategoriaControllerTest.java`

**Interfaces:**
- Consumes: `ServicoRepository.listarCategoriasPublicadas()`, `buscarPorCategoria(...)`, `buscarPorTermoECategoria(...)`
- Produces: `ServicoService.listarCategorias() -> ListaCategoriasResponse`
- Produces: `ServicoService.buscarServicos(String termo, String categoria, int pagina, int tamanhoPagina, String requestId) -> BuscaServicosResponse`
- Produces: `GET /api/v1/categorias` -> `ResponseEntity<ApiResponse<ListaCategoriasResponse>>`
- Produces: `GET /api/v1/servicos?categoria={slug}&termo={opcional}` -> `ResponseEntity<BuscaServicosResponse>`

- [x] **Step 1: Escrever testes que falham em `ServicoServiceTest` e `CategoriaControllerTest`**

1. Em `ServicoServiceTest.java` (atualizando `TestableServicoRepository` com os 3 métodos do repositório), adicionar testes:
   - `deveListarCategoriasPublicadasOrdenadas` (`CT-O5-01`)
   - `deveBuscarServicosApenasPorCategoriaSemTermo` (`CT-O5-02`)
   - `deveBuscarServicosCombinandoTermoECategoria` (`CT-O5-02`)
   - `deveRejeitarCategoriaComFormatoInvalidoCom400ParametroInvalido` (ex.: `"saude@123"`, `"a".repeat(65)`)
   - `deveMapearCategoriaSlugECategoriaNomeEmResumoEDetalhe`
2. Criar `backend/src/test/java/com/informaju/catalogo/controller/CategoriaControllerTest.java` testando:
   - `getCategorias_retorna200ComCategoriasOrdenadasEHeaderNoStore` (`CT-O5-01`)
   - `getCategorias_comParametroQueryDesconhecido_retorna400ParametroDesconhecido`

- [x] **Step 2: Executar os novos testes para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=ServicoServiceTest,CategoriaControllerTest`
Expected: FAIL (métodos e controller ainda não implementados).

- [x] **Step 3: Implementar `listarCategorias` e filtro de `categoria` em `ServicoService`, criar `CategoriaController` e atualizar `ServicoController`**

1. Em `ServicoService.java`:
   - Adicionar `private static final Pattern CATEGORIA_SLUG_PATTERN = Pattern.compile("^[a-z0-9-]{1,64}$");`
   - Implementar `@Transactional(readOnly = true) public ListaCategoriasResponse listarCategorias()` retornando `new ListaCategoriasResponse(servicoRepository.listarCategoriasPublicadas())`.
   - Manter `buscarServicos(String termo, int pagina, int tamanhoPagina, String requestId)` delegando para `buscarServicos(termo, null, pagina, tamanhoPagina, requestId)`.
   - Na sobrecarga `buscarServicos(String termo, String categoria, int pagina, int tamanhoPagina, String requestId)`:
     - Validar `pagina` e `tamanhoPagina`.
     - Normalizar `categoria`: se `categoria != null && !categoria.isBlank()`, `categoriaNormalizada = categoria.trim().toLowerCase(Locale.ROOT)` e validar contra `CATEGORIA_SLUG_PATTERN`; se inválido, lançar `ContratoException(HttpStatus.BAD_REQUEST, "PARAMETRO_INVALIDO", "A categoria informada é inválida.", List.of(new DetalheErro("categoria", "FORMATO_INVALIDO")))`.
     - Se `categoriaNormalizada == null` (ou se `termo != null && !termo.isBlank()`): normalizar `termo` via `termoNormalizador.normalizar(termo)`. (Quando ambos `categoria` e `termo` estão ausentes/em branco, `termoNormalizador.normalizar(termo)` lança `HTTP 422 TERMO_OBRIGATORIO`).
     - Verificar `servicoRepository.count() == 0` -> `CATALOGO_SEM_PUBLICACAO`.
     - Executar `buscarPorCategoria`, `buscarPorTermoECategoria` ou `buscarPorTermo` conforme presença de `categoriaNormalizada` e `termoNormalizado`.
     - Mapear `s.getCategoriaSlug()` e `s.getCategoriaNome()` em `mapearParaResumoDto` e `buscarDetalhePorId`.
2. Criar `CategoriaController.java` em `/api/v1/categorias` injetando `ServicoService`, validando ausência de query params desconhecidos e retornando `ResponseEntity.ok().header(HttpHeaders.CACHE_CONTROL, "no-store").body(ApiResponse.ok(servicoService.listarCategorias()))`.
3. Em `ServicoController.java`:
   - Atualizar `PARAMETROS_PERMITIDOS_BUSCA = Set.of("termo", "categoria", "pagina", "tamanhoPagina")`.
   - Adicionar `@RequestParam(name = "categoria", required = false) String categoria` em `buscarServicos`.
   - Alterar a guarda inicial: lançar `HTTP 422 TERMO_OBRIGATORIO` quando `(termo == null || termo.isBlank()) && (categoria == null || categoria.isBlank())` (se `termo` foi enviado apenas com espaços e sem `categoria`, ou ambos ausentes). Passar `categoria` para `servicoService.buscarServicos(termo, categoria, pagina, tamanhoPagina, requestId)`.

- [x] **Step 4: Executar testes para verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=ServicoServiceTest,CategoriaControllerTest,ServicoControllerTest`
Expected: PASS

- [x] **Step 5: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/service/ServicoService.java \
        backend/src/main/java/com/informaju/catalogo/controller/CategoriaController.java \
        backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java \
        backend/src/test/java/com/informaju/catalogo/service/ServicoServiceTest.java \
        backend/src/test/java/com/informaju/catalogo/controller/CategoriaControllerTest.java
git commit -m "feat(catalogo): expor GET /api/v1/categorias e filtro por categoria na busca (MVP-13)"
```

---

### Task 3: DTOs de Linguagem Simples e Extensão do `GeminiApiClient` (`MVP-12` / ADR-029)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/dto/OrigemLinguagemSimples.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/FonteOficialSimplesDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/OrientacaoLinguagemSimplesResponse.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java`
- Modify: `backend/src/test/java/com/informaju/catalogo/client/GeminiApiClientTest.java`

**Interfaces:**
- Produces: `OrigemLinguagemSimples` enum (`GEMINI_AI`, `FALLBACK_ESTRUTURADO`)
- Produces: `FonteOficialSimplesDto(String referenciaId, String titulo, String orgaoNome, String urlOficial)`
- Produces: `OrientacaoLinguagemSimplesResponse(String servicoId, String servicoNome, String resumoSimples, String paraQuemServe, List<String> passosPrincipais, List<String> documentosPrincipais, List<String> pontosDeAtencao, List<FonteOficialSimplesDto> fontesOficiais, String avisoTransparencia, OrigemLinguagemSimples origem)`
- Produces: `GeminiApiClient.ServicoDetalhePrompt(...)`
- Produces: `GeminiApiClient.GeminiLinguagemSimples(String resumoSimples, String paraQuemServe, List<String> passosPrincipais, List<String> documentosPrincipais, List<String> pontosDeAtencao)`
- Produces: `GeminiApiClient.gerarLinguagemSimples(ServicoDetalhePrompt prompt) -> Optional<GeminiLinguagemSimples>`

- [x] **Step 1: Criar os DTOs `OrigemLinguagemSimples`, `FonteOficialSimplesDto` e `OrientacaoLinguagemSimplesResponse`**

1. `OrigemLinguagemSimples.java`: enum com `GEMINI_AI` e `FALLBACK_ESTRUTURADO`.
2. `FonteOficialSimplesDto.java`: record com `referenciaId`, `titulo`, `orgaoNome`, `urlOficial`.
3. `OrientacaoLinguagemSimplesResponse.java`: record com `servicoId`, `servicoNome`, `resumoSimples`, `paraQuemServe`, `passosPrincipais`, `documentosPrincipais`, `pontosDeAtencao`, `fontesOficiais`, `avisoTransparencia`, `origem`.

- [x] **Step 2: Escrever testes que falham em `GeminiApiClientTest` para `gerarLinguagemSimples`**

Em `GeminiApiClientTest.java`, adicionar testes:
1. `gerarLinguagemSimples_quandoChaveNaoConfigurada_deveRetornarVazio`
2. `gerarLinguagemSimples_quandoGeminiResponder200ComJsonValido_deveExtrairCamposEstruturados`
3. `gerarLinguagemSimples_quandoGeminiRetornar429OuTimeout_deveRetornarVazioSilenciosamente`
4. `gerarLinguagemSimples_quandoResumoSimplesVierVazioNoJson_deveRetornarVazio`

- [x] **Step 3: Executar teste para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=GeminiApiClientTest`
Expected: FAIL (método `gerarLinguagemSimples` não definido).

- [x] **Step 4: Implementar `gerarLinguagemSimples` em `GeminiApiClient`**

Em `GeminiApiClient.java`:
1. Definir `ServicoDetalhePrompt`:
```java
public record ServicoDetalhePrompt(
    String servicoId,
    String nome,
    String orgaoNome,
    String explicacaoBreve,
    String explicacao,
    String aplicabilidade,
    String limitesOrientacao,
    List<String> documentos,
    List<String> etapas,
    List<String> canaisAtendimento,
    List<String> avisosFontes
) {}
```
2. Definir `GeminiLinguagemSimples`:
```java
public record GeminiLinguagemSimples(
    String resumoSimples,
    String paraQuemServe,
    List<String> passosPrincipais,
    List<String> documentosPrincipais,
    List<String> pontosDeAtencao
) {}
```
3. Definir `RESPONSE_SCHEMA_LINGUAGEM_SIMPLES` com `type: OBJECT`, propriedades `resumoSimples` (`STRING`), `paraQuemServe` (`STRING`), `passosPrincipais` (`ARRAY` de `STRING`), `documentosPrincipais` (`ARRAY` de `STRING`), `pontosDeAtencao` (`ARRAY` de `STRING`), todas em `required`.
4. Implementar `gerarLinguagemSimples(ServicoDetalhePrompt servicoPrompt)`:
   - Se `!isConfigurado()` ou `servicoPrompt == null`, retorna `Optional.empty()`.
   - Monta `systemInstruction` com regra inegociável anti-alucinação (simplificar exclusivamente os dados oficiais do serviço enviado para leitura fácil por pessoas 50+, sem inventar documentos, prazos, valores, locais ou direitos, e preservando limites/condições em `pontosDeAtencao`).
   - Envia POST com `x-goog-api-key` e `construirGenerationConfig(RESPONSE_SCHEMA_LINGUAGEM_SIMPLES)`.
   - Faz parse seguro do JSON (ignorando `thought: true` e blocos markdown); se `resumoSimples` ou `paraQuemServe` estiverem vazios, retorna `Optional.empty()`.

- [x] **Step 5: Executar `GeminiApiClientTest` para verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=GeminiApiClientTest`
Expected: PASS

- [x] **Step 6: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/dto/OrigemLinguagemSimples.java \
        backend/src/main/java/com/informaju/catalogo/dto/FonteOficialSimplesDto.java \
        backend/src/main/java/com/informaju/catalogo/dto/OrientacaoLinguagemSimplesResponse.java \
        backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java \
        backend/src/test/java/com/informaju/catalogo/client/GeminiApiClientTest.java
git commit -m "feat(catalogo): adicionar DTOs de linguagem simples e suporte no GeminiApiClient (MVP-12)"
```

---

### Task 4: Serviço `OrientacaoLinguagemSimplesService` com Salvaguardas e `FALLBACK_ESTRUTURADO` (`MVP-12` / `CT-O5-04` a `CT-O5-06`)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/service/OrientacaoLinguagemSimplesService.java`
- Create: `backend/src/test/java/com/informaju/catalogo/service/OrientacaoLinguagemSimplesServiceTest.java`

**Interfaces:**
- Consumes: `ServicoRepository.findById(String id)`, `ConteudoDetalheParser.parse(String json)`, `GeminiApiClient.gerarLinguagemSimples(ServicoDetalhePrompt prompt)`
- Produces: `OrientacaoLinguagemSimplesService.gerarOrientacao(String servicoId) -> OrientacaoLinguagemSimplesResponse`

- [x] **Step 1: Escrever testes unitários que falham em `OrientacaoLinguagemSimplesServiceTest`**

Criar `backend/src/test/java/com/informaju/catalogo/service/OrientacaoLinguagemSimplesServiceTest.java` cobrindo:
1. `deveGerarOrientacaoViaGeminiEPreencherFontesOficiaisExclusivamenteDoBanco` (`CT-O5-04`): verifica `origem == GEMINI_AI`, campos simplificados, `fontesOficiais` vindas do banco e preservação de `limitesOrientacao` em `pontosDeAtencao`.
2. `quandoGeminiFalharOuSemChave_deveRetornarFallbackEstruturadoDeterministico` (`CT-O5-05`): verifica `origem == FALLBACK_ESTRUTURADO`, extração determinística de `resumoSimples`, `paraQuemServe`, `passosPrincipais` (do bloco `ETAPAS`), `documentosPrincipais` (do bloco `DOCUMENTOS_REQUISITOS`), `pontosDeAtencao` (incluindo `limitesOrientacao` e aviso ADR-017 se houver) e `fontesOficiais`.
3. `deveSanitizarTagsHtmlEScriptsRetornadosPeloGemini`: verifica que `<script>alert(1)</script>` e tags HTML são removidas de `resumoSimples`, `paraQuemServe`, `passosPrincipais`, `documentosPrincipais` e `pontosDeAtencao`.
4. `quandoServicoIdForInvalido_deveLancarContratoException400` (`CT-O5-06`): ex.: `"@invalido!"`, `""`, `null`.
5. `quandoServicoNaoExistir_deveLancarContratoException404` (`CT-O5-06`): ex.: `"srv-inexistente"`.
6. `gerarOrientacaoNaoDeveSerTransactionalParaNaoSegurarConexaoDuranteChamadaHttp`: verifica via reflection que `gerarOrientacao` não possui `@Transactional`.

- [x] **Step 2: Executar teste para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=OrientacaoLinguagemSimplesServiceTest`
Expected: FAIL com classe `OrientacaoLinguagemSimplesService` não encontrada.

- [x] **Step 3: Implementar `OrientacaoLinguagemSimplesService`**

Criar `backend/src/main/java/com/informaju/catalogo/service/OrientacaoLinguagemSimplesService.java`:
- Validar `servicoId` com `^[a-zA-Z0-9_-]{1,128}$` (lançando `HTTP 400 REQUISICAO_INVALIDA` com detalhe `servicoId` / `ID_INVALIDO`).
- Buscar `Servico` em `servicoRepository.findById(servicoId)` (lançando `HTTP 404 SERVICO_NAO_DISPONIVEL` quando ausente).
- Extrair `ConteudoDetalhes` com `conteudoDetalheParser.parse(servico.getConteudoDetalhesJson())`.
- Extrair itens de `DOCUMENTOS_REQUISITOS`, `ETAPAS` e `ATENDIMENTO` dos blocos publicados.
- Construir `List<FonteOficialSimplesDto> fontesOficiais` exclusivamente a partir de `conteudo.referencias()`.
- Coletar avisos obrigatórios: `servico.getLimitesOrientacao()` e eventuais mensagens de `ref.verificacao().aviso().mensagem()`.
- Se `geminiApiClient.isConfigurado()`:
  - Montar `ServicoDetalhePrompt` e chamar `geminiApiClient.gerarLinguagemSimples(prompt)`.
  - Se presente, sanitizar todos os campos contra HTML/scripts; se `resumoSimples` e `paraQuemServe` não estiverem em branco após sanitização, garantir que `limitesOrientacao` e avisos de fonte constem em `pontosDeAtencao` e retornar `OrientacaoLinguagemSimplesResponse` com `OrigemLinguagemSimples.GEMINI_AI` e `AVISO_TRANSPARENCIA_IA`.
- Caso contrário, montar e retornar o `FALLBACK_ESTRUTURADO` determinístico com `OrigemLinguagemSimples.FALLBACK_ESTRUTURADO` e `AVISO_TRANSPARENCIA_FALLBACK`.

- [x] **Step 4: Executar `OrientacaoLinguagemSimplesServiceTest` para verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=OrientacaoLinguagemSimplesServiceTest`
Expected: PASS

- [x] **Step 5: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/service/OrientacaoLinguagemSimplesService.java \
        backend/src/test/java/com/informaju/catalogo/service/OrientacaoLinguagemSimplesServiceTest.java
git commit -m "feat(catalogo): implementar OrientacaoLinguagemSimplesService com fallback estruturado (MVP-12)"
```

---

### Task 5: Endpoint `POST /api/v1/servicos/{servicoId}/linguagem-simples` e Validação Integrada da Onda 5 (`CT-O5-01` a `CT-O5-06`)

**Files:**
- Modify: `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
- Create: `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerOnda5Test.java`

**Interfaces:**
- Consumes: `OrientacaoLinguagemSimplesService.gerarOrientacao(String servicoId)`
- Produces: `POST /api/v1/servicos/{servicoId}/linguagem-simples` -> `ResponseEntity<ApiResponse<OrientacaoLinguagemSimplesResponse>>`

- [x] **Step 1: Escrever testes MockMvc em `ServicoControllerOnda5Test` cobrindo `CT-O5-01` a `CT-O5-06`**

Criar `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerOnda5Test.java` testando:
1. `ctO502_getServicos_apenasComCategoriaValida_retorna200EApenasServicosDaCategoria`
2. `ctO502_getServicos_combinandoCategoriaETermo_filtraAmbos`
3. `ctO502_getServicos_comCategoriaInvalida_retorna400ParametroInvalido`
4. `ctO503_getServicos_semTermoESemCategoria_preserva422TermoObrigatorio`
5. `ctO505_postLinguagemSimples_semChaveGemini_retorna200ComFallbackEstruturadoEFontesDoBanco`
6. `ctO506_postLinguagemSimples_paraServicoInexistente_retorna404ServicoNaoDisponivel`
7. `ctO506_postLinguagemSimples_paraIdInvalido_retorna400IdInvalido`

- [x] **Step 2: Executar `ServicoControllerOnda5Test` para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=ServicoControllerOnda5Test`
Expected: FAIL (rota `POST /api/v1/servicos/{servicoId}/linguagem-simples` ainda não mapeada).

- [x] **Step 3: Expor `POST /api/v1/servicos/{servicoId}/linguagem-simples` em `ServicoController`**

Em `ServicoController.java`:
- Injetar `OrientacaoLinguagemSimplesService orientacaoLinguagemSimplesService` no construtor principal (e manter construtor de 2 argumentos se algum teste instanciar `ServicoController` diretamente, ou injetar via Spring).
- Adicionar o método:
```java
@PostMapping("/{servicoId}/linguagem-simples")
public ResponseEntity<ApiResponse<OrientacaoLinguagemSimplesResponse>> gerarOrientacaoLinguagemSimples(
    @PathVariable("servicoId") String servicoId
) {
    OrientacaoLinguagemSimplesResponse response = orientacaoLinguagemSimplesService.gerarOrientacao(servicoId);
    return responderSemCache(ApiResponse.ok(response));
}
```

- [x] **Step 4: Executar toda a suíte de testes do Backend (`mvn test`)**

Run: `cd backend && .\mvnw.cmd test`
Expected: PASS em 100% dos testes (152 testes anteriores + novos testes da Onda 5, 0 falhas, 0 erros).

- [x] **Step 5: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java \
        backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerOnda5Test.java
git commit -m "feat(catalogo): expor POST /api/v1/servicos/{servicoId}/linguagem-simples e validar CT-O5-01 a CT-O5-06"
```
