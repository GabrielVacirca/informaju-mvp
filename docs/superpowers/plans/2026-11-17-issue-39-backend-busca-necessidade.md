# Issue #39: Backend — Endpoint de Busca por Necessidade com Gemini, Fallback Resiliente e Data de Atualização (`O4-01`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar no backend do InformAju o endpoint `POST /api/v1/servicos/busca-necessidade` integrado à Google Gemini API (`gemini-2.5-flash`) com fallback resiliente para busca textual (`pg_trgm`), salvaguarda estrita anti-alucinação e enriquecimento dos DTOs `ResumoServicoDto` e `DetalheServicoDto` com data de atualização por extenso e rótulo de frescor (`MVP-09`, `MVP-11`), desbloqueando os clientes Web e Mobile da Onda 4.

**Architecture:** Monólito modular Spring Boot 3.4.3 em Java 21 LTS com registros imutáveis (Records). O módulo `catalogo` recebe novos DTOs contratuais (`NecessidadeBuscaRequest`, `NecessidadeBuscaResponse`, `ServicoRecomendadoDto`, `OrigemBuscaNecessidade`) e os DTOs existentes (`ResumoServicoDto`, `DetalheServicoDto`) são estendidos com construtores delegantes para garantir retrocompatibilidade. A integração com a Google Gemini API é encapsulada em `GeminiApiClient` via `RestClient` com timeouts estritos (2s conexão, 4s leitura) e tratamento defensivo (sem chave, erro HTTP 429 ou timeout retornam vazio sem lançar 500). O serviço `DescobertaNecessidadeService` orquestra a chamada, valida os IDs retornados contra o repositório local (descartando alucinações) e ativa fallback silencioso para busca textual no banco em caso de erro ou ausência de IDs válidos. `ServicoController` expõe o novo endpoint com envelope `ApiResponse<T>`, headers `Cache-Control: no-store` e validações de entrada.

**Tech Stack:** Java 21 LTS, Spring Boot 3.4.3, Spring Web MVC (`RestClient`), Jackson 2.18+, JUnit 5, AssertJ, Mockito, MockMvc.

**Spec:**
- `docs/tasks/ISSUES-ONDA-4.md` (Issue #39 — `O4-01`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md` (v0.1.0 — Seções 2, 3 e 4)
- `docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md` (v1.0.0 — `CT-O4-01` a `CT-O4-04`)
- `docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md` (Lote 1 — Marco Zero da Onda 4)

## Global Constraints

- **Preservação de retrocompatibilidade contratual (ADR-021):** Construtores legados de `ResumoServicoDto` e `DetalheServicoDto` devem continuar funcionando, calculando automaticamente `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` a partir de `publicadaEm`.
- **Salvaguarda anti-alucinação estrita (RN-06 / ADR-029):** O sistema NUNCA deve expor ou inventar serviços públicos inexistentes. Todo ID sugerido pela IA deve ser checado contra o banco de dados; IDs inexistentes são descartados e, se nenhum restar, o fallback textual é acionado.
- **Resiliência total do cidadão (Zero 500 por IA):** Falhas na API Gemini (ausência de chave `GEMINI_API_KEY`, quota esgotada HTTP 429, timeout > 4s ou queda de rede) NUNCA podem retornar HTTP 500 para o usuário; devem acionar silenciosamente o fallback com `origem = "FALLBACK_TEXTUAL"`.
- **Validação estrita de entrada (ADR-021 / PROPOSTA-CONTRATOS-ONDA-4):** O campo `descricaoNecessidade` é obrigatório, com comprimento entre 3 e 500 caracteres, retornando HTTP 400 (`Bad Request`) com envelope padronizado `ApiErrorResponse` quando inválido.
- **Isolamento de credenciais:** A chave de API reside estritamente nas variáveis de ambiente do backend e nunca é repassada aos clientes HTTP ou headers de resposta.

## Review Focus

1. **Gemini retorna IDs alucinados que não existem no banco:** O serviço deve descartar os IDs fantasmas e, se nenhum for válido, acionar automaticamente o fallback textual sem quebrar a requisição (Task 3).
2. **Ausência de chave de API (`GEMINI_API_KEY` vazia/nula):** O cliente Gemini deve identificar a ausência e degradar diretamente para o fallback textual sem tentar conexões de rede ou lançar exceções (Task 2 e Task 3).
3. **Timeout na chamada da API Gemini (> 4s):** O cliente deve respeitar timeout curto (2s connect, 4s read) e, ao estourar, o serviço deve responder via fallback dentro de um tempo aceitável para o usuário idoso (Task 2 e Task 3).
4. **Entrada vazia, em branco ou fora dos limites (ex: 2 caracteres ou > 500 caracteres):** O controller deve validar e devolver HTTP 400 com mensagem clara em português sem chamar o modelo de IA (Task 4).
5. **Cálculo de frescor temporal para datas antigas ou recentes:** `rotuloAtualizacao` deve mapear corretamente `<= 90` dias ("Atualizado recentemente"), `91-180` dias ("Informação verificada") e `> 180` dias ("Recomendamos confirmar com o órgão"), formatando a data em português por extenso ("dd 'de' MMMM 'de' yyyy") (Task 1).

---

## File Structure

```text
backend/src/main/java/com/informaju/
├── catalogo/
│   ├── client/
│   │   └── GeminiApiClient.java                  # [Create] Cliente REST para Google Gemini API com timeout e fallback silencioso
│   ├── dto/
│   │   ├── OrigemBuscaNecessidade.java           # [Create] Enum: GEMINI_AI, FALLBACK_TEXTUAL
│   │   ├── ServicoRecomendadoDto.java            # [Create] DTO do serviço recomendado com motivo e esfera
│   │   ├── NecessidadeBuscaRequest.java          # [Create] Request DTO com validação de 3 a 500 chars e alias textoNecessidade
│   │   ├── NecessidadeBuscaResponse.java         # [Create] Response DTO estruturado conforme contrato Onda 4
│   │   ├── ResumoServicoDto.java                 # [Modify] Novos campos dataAtualizacaoFormatada, diasDesdeAtualizacao, rotuloAtualizacao
│   │   └── DetalheServicoDto.java                # [Modify] Novos campos dataAtualizacaoFormatada, diasDesdeAtualizacao, rotuloAtualizacao
│   ├── service/
│   │   ├── DataAtualizacaoHelper.java            # [Create] Utilitário de formatação de data pt-BR e cálculo de frescor
│   │   ├── DescobertaNecessidadeService.java     # [Create] Orquestrador com salvaguarda anti-alucinação e fallback pg_trgm
│   │   └── ServicoService.java                   # [Modify] Mapeamento dos novos campos de data em resumo e detalhes
│   └── controller/
│       └── ServicoController.java               # [Modify] Novo endpoint POST /api/v1/servicos/busca-necessidade
└── common/
    └── exception/
        └── GlobalExceptionHandler.java           # [Modify] Suporte a MethodArgumentNotValidException retornando HTTP 400

backend/src/test/java/com/informaju/
└── catalogo/
    ├── client/
    │   └── GeminiApiClientTest.java              # [Create] Testes unitários do cliente Gemini (sucesso, sem chave, 429, timeout)
    ├── controller/
    │   └── ServicoControllerNecessidadeTest.java # [Create] Testes MockMvc do endpoint /busca-necessidade e novos campos
    └── service/
        ├── DataAtualizacaoHelperTest.java        # [Create] Testes unitários de formatação de data e rótulos de frescor
        └── DescobertaNecessidadeServiceTest.java # [Create] Testes unitários de orquestração, anti-alucinação e fallback
```

---

## Task Decomposition

### Task 1: Evolução dos DTOs com Data de Atualização e Helper de Frescor (`MVP-09`)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/service/DataAtualizacaoHelper.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/ResumoServicoDto.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/DetalheServicoDto.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/service/ServicoService.java:197-206`
- Create Test: `backend/src/test/java/com/informaju/catalogo/service/DataAtualizacaoHelperTest.java`

**Interfaces:**
- Produces: `DataAtualizacaoHelper.formatarDataPorExtenso(Instant instant) -> String`
- Produces: `DataAtualizacaoHelper.calcularDiasDesdeAtualizacao(Instant instant, Clock clock) -> Long`
- Produces: `DataAtualizacaoHelper.calcularRotuloFrescor(Long dias) -> String`
- Consumes: `Instant publicadaEm` de `Servico`

- [x] **Step 1: Escrever teste que falha para `DataAtualizacaoHelper`**

Criar `backend/src/test/java/com/informaju/catalogo/service/DataAtualizacaoHelperTest.java` validando:
1. `formatarDataPorExtenso`: para `Instant.parse("2026-10-20T14:00:00Z")` devolve `"20 de outubro de 2026"`.
2. `calcularRotuloFrescor`: `<= 90` dias -> `"Atualizado recentemente"`; `91` a `180` dias -> `"Informação verificada"`; `> 180` dias -> `"Recomendamos confirmar com o órgão"`.
3. Tratamento seguro para `null`.

- [x] **Step 2: Executar teste para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=DataAtualizacaoHelperTest`  
Expected: FAIL com classe não encontrada.

- [x] **Step 3: Implementar `DataAtualizacaoHelper`**

Criar `backend/src/main/java/com/informaju/catalogo/service/DataAtualizacaoHelper.java`:
- `DateTimeFormatter` configurado para `dd 'de' MMMM 'de' yyyy` com `Locale("pt", "BR")` e `ZoneId.of("America/Maceio")`.
- Método `formatar(Instant instant)`.
- Método `diasDesde(Instant instant, LocalDate hoje)`.
- Método `rotulo(Long dias)`.

- [x] **Step 4: Atualizar `ResumoServicoDto` e `DetalheServicoDto` com construtores delegantes**

Em `ResumoServicoDto.java`:
```java
public record ResumoServicoDto(
    String servicoId,
    String versaoPublicadaId,
    String nome,
    String explicacaoBreve,
    OrgaoDto orgao,
    Instant publicadaEm,
    String dataAtualizacaoFormatada,
    Long diasDesdeAtualizacao,
    String rotuloAtualizacao
) {
    public ResumoServicoDto(String servicoId, String versaoPublicadaId, String nome,
                            String explicacaoBreve, OrgaoDto orgao, Instant publicadaEm) {
        this(servicoId, versaoPublicadaId, nome, explicacaoBreve, orgao, publicadaEm,
             DataAtualizacaoHelper.formatar(publicadaEm),
             DataAtualizacaoHelper.diasDesde(publicadaEm, LocalDate.now()),
             DataAtualizacaoHelper.rotulo(DataAtualizacaoHelper.diasDesde(publicadaEm, LocalDate.now())));
    }
}
```
Aplicar a mesma extensão delegante em `DetalheServicoDto.java`.

- [x] **Step 5: Executar testes de unidade e verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=DataAtualizacaoHelperTest,ServicoServiceTest`  
Expected: PASS

- [x] **Step 6: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/service/DataAtualizacaoHelper.java \
        backend/src/main/java/com/informaju/catalogo/dto/ResumoServicoDto.java \
        backend/src/main/java/com/informaju/catalogo/dto/DetalheServicoDto.java \
        backend/src/test/java/com/informaju/catalogo/service/DataAtualizacaoHelperTest.java
git commit -m "feat(backend): adicionar campos de data formatada e rotulo de frescor (MVP-09)"
```

---

### Task 2: DTOs do Contrato Onda 4 e Cliente Google Gemini API (`MVP-11` / ADR-029)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/dto/OrigemBuscaNecessidade.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/ServicoRecomendadoDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaRequest.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaResponse.java`
- Create: `backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java`
- Create Test: `backend/src/test/java/com/informaju/catalogo/client/GeminiApiClientTest.java`

**Interfaces:**
- Produces: `OrigemBuscaNecessidade` enum (`GEMINI_AI`, `FALLBACK_TEXTUAL`)
- Produces: `NecessidadeBuscaRequest(String descricaoNecessidade)` com validação 3..500
- Produces: `ServicoRecomendadoDto(String id, String nome, String explicacaoBreve, String orgaoNome, EsferaGoverno orgaoEsfera, String motivoRecomendacao)`
- Produces: `NecessidadeBuscaResponse(String termoOriginal, String termoInterpretado, String orientacaoGeral, List<ServicoRecomendadoDto> servicosRecomendados, String avisoTransparencia, OrigemBuscaNecessidade origem)`
- Produces: `GeminiApiClient.interpretarNecessidade(String relato, List<ServicoCatalogoPrompt> catalogo) -> Optional<GeminiInterpretacao>`

- [x] **Step 1: Criar os DTOs do contrato da Onda 4**

Criar:
1. `OrigemBuscaNecessidade.java`: enum com `GEMINI_AI("GEMINI_AI")` e `FALLBACK_TEXTUAL("FALLBACK_TEXTUAL")`.
2. `ServicoRecomendadoDto.java`: record com `id`, `nome`, `explicacaoBreve`, `orgaoNome`, `orgaoEsfera`, `motivoRecomendacao`.
3. `NecessidadeBuscaRequest.java`: record com `@NotBlank`, `@Size(min = 3, max = 500)` em `descricaoNecessidade`. Adicionar construtor secundário ou getter alternativo aceitando `textoNecessidade` para compatibilidade mútua entre especificações.
4. `NecessidadeBuscaResponse.java`: record com `termoOriginal`, `termoInterpretado`, `orientacaoGeral`, `servicosRecomendados`, `avisoTransparencia`, `origem`.

- [x] **Step 2: Escrever teste que falha para `GeminiApiClient`**

Criar `backend/src/test/java/com/informaju/catalogo/client/GeminiApiClientTest.java` cobrindo:
1. `quandoChaveNaoConfigurada_deveRetornarVazioSemLancarExcecao`: com `apiKey = ""` ou `null`, retorna `Optional.empty()`.
2. `quandoGeminiRetornarSucesso_deveFazerParseDoJson`: simula resposta HTTP 200 com JSON contendo `termoInterpretado`, `orientacaoGeral` e recomendações com `servicoId` e `motivo`.
3. `quandoGeminiRetornar429OuTimeout_deveRetornarVazioSilenciosamente`: simula falha HTTP 429 ou `ResourceAccessException` e verifica retorno `Optional.empty()`.

- [x] **Step 3: Executar teste para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=GeminiApiClientTest`  
Expected: FAIL com classe não encontrada.

- [x] **Step 4: Implementar `GeminiApiClient`**

Criar `backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java`:
- Construtor injetando `RestClient.Builder` e `@Value("${gemini.api.key:${GEMINI_API_KEY:}}") String apiKey`.
- Configuração de `JdkClientHttpRequestFactory` com `connectTimeout = Duration.ofSeconds(2)` e `readTimeout = Duration.ofSeconds(4)`.
- URL base: `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={key}`.
- System prompt injetando estritamente catálogo publicado e instrução anti-alucinação: "Mapeie a necessidade do cidadão EXCLUSIVAMENTE para um ou mais IDs de serviços fornecidos. NUNCA invente serviços, órgãos ou IDs inexistentes. Responda estritamente em JSON."
- Parse resiliente com Jackson ObjectMapper.

- [x] **Step 5: Executar testes de unidade e verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=GeminiApiClientTest`  
Expected: PASS

- [x] **Step 6: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/dto/OrigemBuscaNecessidade.java \
        backend/src/main/java/com/informaju/catalogo/dto/ServicoRecomendadoDto.java \
        backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaRequest.java \
        backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaResponse.java \
        backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java \
        backend/src/test/java/com/informaju/catalogo/client/GeminiApiClientTest.java
git commit -m "feat(backend): criar DTOs da Onda 4 e GeminiApiClient resiliente (MVP-11)"
```

---

### Task 3: Serviço de Descoberta por Necessidade com Anti-Alucinação e Fallback Resiliente (`MVP-11`)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/service/DescobertaNecessidadeService.java`
- Create Test: `backend/src/test/java/com/informaju/catalogo/service/DescobertaNecessidadeServiceTest.java`

**Interfaces:**
- Consumes: `GeminiApiClient.interpretarNecessidade(...)`
- Consumes: `ServicoRepository.buscarPorTermo(...)` e `ServicoRepository.findById(...)`
- Produces: `DescobertaNecessidadeService.descobrir(NecessidadeBuscaRequest request) -> NecessidadeBuscaResponse`

- [x] **Step 1: Escrever teste que falha para `DescobertaNecessidadeService`**

Criar `backend/src/test/java/com/informaju/catalogo/service/DescobertaNecessidadeServiceTest.java` cobrindo:
1. `deveRecomendarServicosViaGeminiComSucesso`: mock de Gemini retorna ID real existente no banco -> retorno com `OrigemBuscaNecessidade.GEMINI_AI`.
2. `deveDescartarIdsAlucinadosEPreservarApenasExistentes`: Gemini retorna `srv-real` e `srv-fantasma-999` -> apenas `srv-real` é retornado.
3. `quandoTodosIdsForemAlucinados_deveAcionarFallbackTextual`: Gemini retorna apenas IDs inexistentes -> executa fallback `pg_trgm` com `OrigemBuscaNecessidade.FALLBACK_TEXTUAL`.
4. `quandoGeminiFalharOuSemChave_deveAcionarFallbackSilencioso`: Gemini retorna `Optional.empty()` -> fallback acionado com sucesso e HTTP 200 equivalente.
5. `quandoDescricaoForInvalida_deveLancarContratoException`: texto vazio ou < 3 caracteres -> lança `ContratoException(BAD_REQUEST)`.

- [x] **Step 2: Executar teste para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=DescobertaNecessidadeServiceTest`  
Expected: FAIL com classe não encontrada.

- [x] **Step 3: Implementar `DescobertaNecessidadeService`**

Criar `backend/src/main/java/com/informaju/catalogo/service/DescobertaNecessidadeService.java`:
- Injetar `GeminiApiClient`, `ServicoRepository`, `TermoNormalizador`.
- Validação defensiva de entrada (3 a 500 caracteres).
- Normalização do relato.
- Se `geminiApiClient.isConfigurado()`:
  - Carrega serviços publicados e submete ao cliente.
  - Ao receber retorno: valida cada ID contra `servicoRepository.findById(id)`.
  - Se houver ao menos 1 serviço válido: monta `NecessidadeBuscaResponse` com `OrigemBuscaNecessidade.GEMINI_AI` e aviso de transparência padrão.
- Se `Optional.empty()` ou zero serviços válidos pós-filtro anti-alucinação:
  - Executa busca textual de fallback via `servicoRepository.buscarPorTermo(termoNormalizado, PageRequest.of(0, 5))`.
  - Mapeia resultados para `ServicoRecomendadoDto`.
  - Monta `NecessidadeBuscaResponse` com `OrigemBuscaNecessidade.FALLBACK_TEXTUAL`, `orientacaoGeral: "Encontramos serviços relacionados à sua busca no catálogo municipal de Aracaju."` e `avisoTransparencia: "A busca foi realizada pelo catálogo oficial de serviços de Aracaju."`.

- [x] **Step 4: Executar testes de unidade e verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=DescobertaNecessidadeServiceTest`  
Expected: PASS

- [x] **Step 5: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/service/DescobertaNecessidadeService.java \
        backend/src/test/java/com/informaju/catalogo/service/DescobertaNecessidadeServiceTest.java
git commit -m "feat(backend): implementar DescobertaNecessidadeService com salvaguarda anti-alucinação e fallback (MVP-11)"
```

---

### Task 4: Endpoint REST no Controller, Validação e Tratamento de Exceções (`POST /api/v1/servicos/busca-necessidade`)

**Files:**
- Modify: `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
- Modify: `backend/src/main/java/com/informaju/common/exception/GlobalExceptionHandler.java`
- Create Test: `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerNecessidadeTest.java`
- Modify Test: `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java`

**Interfaces:**
- Produces: `POST /api/v1/servicos/busca-necessidade` -> `ResponseEntity<ApiResponse<NecessidadeBuscaResponse>>`
- Produces: Header `Cache-Control: no-store`

- [x] **Step 1: Escrever teste MockMvc que falha para o novo endpoint**

Criar `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerNecessidadeTest.java`:
1. `postBuscaNecessidade_comEntradaValida_retorna200EHeadersNoStore`.
2. `postBuscaNecessidade_comEntradaVaziaOuCurta_retorna400BadRequest`.
3. `postBuscaNecessidade_comFallback_retorna200ComOrigemFallbackTextual`.
4. `getServicos_retornaCamposDeDataAtualizacaoFormatadaERotulo`.

- [x] **Step 2: Executar teste para verificar falha**

Run: `cd backend && .\mvnw.cmd test -Dtest=ServicoControllerNecessidadeTest`  
Expected: FAIL com status 404 / 405 endpoint não encontrado.

- [x] **Step 3: Implementar endpoint em `ServicoController` e suporte a validação em `GlobalExceptionHandler`**

Em `ServicoController.java`:
- Injetar `DescobertaNecessidadeService`.
- Adicionar:
```java
@PostMapping("/busca-necessidade")
public ResponseEntity<ApiResponse<NecessidadeBuscaResponse>> buscarPorNecessidade(
    @Valid @RequestBody(required = false) NecessidadeBuscaRequest request,
    HttpServletRequest httpRequest
) {
    if (request == null || request.obterTextoValidado() == null || request.obterTextoValidado().isBlank()) {
        throw new ContratoException(
            HttpStatus.BAD_REQUEST,
            "REQUISICAO_INVALIDA",
            "Informe ao menos uma palavra ou relato da sua necessidade para realizar a busca.",
            List.of(new DetalheErro("descricaoNecessidade", "VAZIO"))
        );
    }
    NecessidadeBuscaResponse response = descobertaNecessidadeService.descobrir(request);
    return ResponseEntity.ok()
        .header(HttpHeaders.CACHE_CONTROL, "no-store")
        .body(ApiResponse.ok(response));
}
```
Em `GlobalExceptionHandler.java`:
- Adicionar `@ExceptionHandler(MethodArgumentNotValidException.class)` para traduzir erros de validação do `@Valid` em `ApiErrorResponse` com status HTTP 400 (`BAD_REQUEST`).

- [x] **Step 4: Executar testes de controller e verificar passagem**

Run: `cd backend && .\mvnw.cmd test -Dtest=ServicoControllerNecessidadeTest,ServicoControllerTest`  
Expected: PASS

- [x] **Step 5: Commit**

```bash
git add backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java \
        backend/src/main/java/com/informaju/common/exception/GlobalExceptionHandler.java \
        backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerNecessidadeTest.java \
        backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java
git commit -m "feat(backend): expor endpoint POST /api/v1/servicos/busca-necessidade (MVP-11)"
```

---

### Task 5: Validação Integrada da Suíte do Backend e Matriz de Conformidade (`CT-O4-01` a `CT-O4-04`)

**Files:**
- Modify / Verify: todas as classes de teste do backend
- Command: `cd backend && .\mvnw.cmd test`

- [x] **Step 1: Executar a suíte completa de testes do backend**

Run: `cd backend && .\mvnw.cmd test`  
Expected: Todos os testes anteriores (120+) somados aos novos testes da Onda 4 verdes (0 failures, 0 errors).

- [x] **Step 2: Verificar cobertura dos critérios contratuais da Issue #39 (`O4-01`)**

Conferir:
- [x] `CT-O4-01`: Endpoint `POST /api/v1/servicos/busca-necessidade` responde 200 OK com payload estruturado.
- [x] `CT-O4-02`: Salvaguarda anti-alucinação descarta com precisão IDs inexistentes no repositório.
- [x] `CT-O4-03`: Fallback silencioso `pg_trgm` acionado em erro 429, timeout (> 4s) ou sem chave.
- [x] `CT-O4-04`: Campos `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` expostos nos DTOs de resumo e detalhes.

- [x] **Step 3: Commit final do Marco Zero da Onda 4**

```bash
git commit --allow-empty -m "chore(backend): validar suíte completa da Issue #39 (Marco Zero da Onda 4)"
```
