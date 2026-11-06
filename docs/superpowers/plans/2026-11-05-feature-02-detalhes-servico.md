# Feature 02: Detalhes do Serviço Público (Issue #10) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar o endpoint público `GET /api/v1/servicos/{servicoId}` para exibição dos dados completos, aplicabilidade em Aracaju/SE, referências oficiais e blocos estruturados (Documentos, Etapas e Atendimento), em estrita conformidade com os contratos do primeiro corte vertical (ADR-021) e acessibilidade 50+.

**Architecture:** Monólito modular no pacote `com.informaju.catalogo`. A camada de persistência armazena os detalhes imutáveis da versão publicada, o `ServicoService` orquestra a validação do identificador de rota e o mapeamento dos blocos e evidências, e o `ServicoController` expõe a rota REST com envelope padronizado (`data` e `meta`), controle de cache `no-store` e tratamento de erros sem vazamento de stacktrace ou metadados de candidatas.

**Tech Stack:** Java 21 LTS, Spring Boot 3.4+, Spring Data JPA, Jackson ObjectMapper, PostgreSQL 18.6 com SQL DDL, JUnit 5 e MockMvc.

**Spec:** [docs/features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md](../../features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md) e [docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md](../../development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md) (ADR-021, Seções 2, 3.2, 3.3 e 4).

## Global Constraints

- Rota pública: `GET /api/v1/servicos/{servicoId}`, sem autenticação e sem parâmetros de query.
- Identificador `servicoId`: string opaca não vazia de 1 a 128 caracteres ASCII contendo apenas letras, números, hífen e sublinhado (`^[a-zA-Z0-9_-]{1,128}$`).
- Formato de sucesso: envelope `{ "data": DetalheServico, "meta": { "requestId": "string" } }` com status HTTP 200 OK e cabeçalho `Cache-Control: no-store`.
- Ausência de serviço ou versão não publicada: status HTTP 404 com código `SERVICO_NAO_DISPONIVEL` e mensagem acolhedora sem jargões técnicos. Indistinguível de serviço inexistente (não revelar existência de versão candidata interna).
- IDs inválidos ou parâmetros desconhecidos: status HTTP 400 (`REQUISICAO_INVALIDA` ou `PARAMETRO_DESCONHECIDO`).
- Resposta de erro padronizada: envelope `{ "error": { "code": "...", "message": "...", "requestId": "...", "details": [...] } }`.
- Blocos publicados: enum com tipos `DOCUMENTOS_REQUISITOS`, `ETAPAS` e `ATENDIMENTO`, com itens numerados sequencialmente (`ordem >= 1`) sustentados por referências oficiais válidas.

## Review Focus

1. **`servicoId` com formato inválido (ex: caracteres especiais, espaços, >128 chars):** Deve retornar HTTP 400 com código `REQUISICAO_INVALIDA` e detalhe `ID_INVALIDO`, sem consultar o banco de dados.
2. **`servicoId` inexistente ou não publicado:** Deve retornar HTTP 404 com código `SERVICO_NAO_DISPONIVEL` e mensagem humana ("As informações deste serviço não estão disponíveis para consulta no momento."), sem expor se há candidata em revisão.
3. **Query parameters inesperados na URL de detalhes (ex: `?filtro=cras` ou `?versao=2`):** Deve recusar com HTTP 400 `PARAMETRO_DESCONHECIDO` para barrar tentativas de burlar a visibilidade de versões públicas.
4. **Respostas coerentes de mesma versão (CT-04):** Todos os blocos, referências e metadados devem pertencer estritamente à mesma versão publicada vigente do serviço.
5. **Avisos operacionais de fonte indisponível (ADR-017 / Seção 3.3):** Quando houver aviso de falha na última verificação da fonte, o payload deve encapsular o `AvisoFonteDto` sem transformar o HTTP 200 em 503 fictício.

---

## File Structure

```text
backend/
├── src/main/java/com/informaju/catalogo/
│   ├── controller/
│   │   └── ServicoController.java             # Adiciona endpoint @GetMapping("/{servicoId}")
│   ├── domain/
│   │   ├── Servico.java                       # Adiciona campos explicacao, aplicabilidade, limites e json
│   │   └── TipoBlocoPublicado.java            # Enum: DOCUMENTOS_REQUISITOS, ETAPAS, ATENDIMENTO
│   ├── dto/
│   │   ├── DetalheServicoDto.java             # Record completo de dados do serviço
│   │   ├── AplicabilidadeDto.java             # Record: municipio (Aracaju), uf (SE), descricao
│   │   ├── ReferenciaPublicaDto.java          # Record: referenciaId, fonteId, url, verificacao...
│   │   ├── VerificacaoFonteDto.java           # Record: estado, tentativaRegistradaEm, aviso...
│   │   ├── EstadoVerificacaoFonte.java        # Enum: SEM_TENTATIVA, ULTIMA_TENTATIVA_SUCESSO, ULTIMA_TENTATIVA_FALHOU
│   │   ├── AvisoFonteDto.java                 # Record: codigo (FALHA_DE_FONTE), fonteId, mensagem
│   │   ├── BlocoPublicadoDto.java             # Record: tipo, itens
│   │   ├── ItemPublicadoDto.java              # Record: itemId, ordem, texto, referenciaIds, urlOficial
│   │   ├── MetaDetalheDto.java                # Record: requestId
│   │   └── DetalheServicoResponse.java        # Record envelope: data e meta
│   └── service/
│       ├── ConteudoDetalheParser.java         # Utilitário para deserializar blocos e referências JSON
│       └── ServicoService.java                # Adiciona método buscarDetalhePorId(servicoId, requestId)
├── src/test/java/com/informaju/catalogo/
│   ├── TestCatalogoConfig.java                # Atualiza InMemServicoRepository para suportar detalhes
│   ├── controller/
│   │   └── ServicoControllerTest.java         # Adiciona testes MockMvc para GET /api/v1/servicos/{id}
│   └── service/
│       └── ServicoServiceTest.java            # Adiciona testes unitários de regras de detalhes
scripts/db/
├── 01-init-servicos.sql                       # Atualiza DDL padrão com colunas de detalhes
└── 02-add-detalhes-servicos.sql               # Script incremental ALTER TABLE para banco existente
```

---

## Tasks

### Task 1: DDL e Modelagem de Dados dos Detalhes

**Files:**
- Create: `scripts/db/02-add-detalhes-servicos.sql`
- Modify: `scripts/db/01-init-servicos.sql`
- Modify: `backend/src/main/java/com/informaju/catalogo/domain/Servico.java`
- Create: `backend/src/main/java/com/informaju/catalogo/domain/TipoBlocoPublicado.java`

**Interfaces:**
- Consumes: Estrutura da tabela `servicos` da Issue #7.
- Produces: Colunas `explicacao` (TEXT), `aplicabilidade_descricao` (TEXT), `limites_orientacao` (TEXT) e `conteudo_detalhes_json` (TEXT) na entidade JPA `Servico`. Enum `TipoBlocoPublicado` (`DOCUMENTOS_REQUISITOS`, `ETAPAS`, `ATENDIMENTO`).

- [x] **Step 1: Criar script incremental `scripts/db/02-add-detalhes-servicos.sql`**
  Adicionar colunas `explicacao`, `aplicabilidade_descricao`, `limites_orientacao` e `conteudo_detalhes_json` na tabela `servicos` com `ALTER TABLE servicos ADD COLUMN IF NOT EXISTS ...`.

- [x] **Step 2: Atualizar `scripts/db/01-init-servicos.sql`**
  Garantir que instalações novas do PostgreSQL já criem a tabela `servicos` com as novas colunas e os índices trigram.

- [x] **Step 3: Criar enum `TipoBlocoPublicado.java`**
  Definir enum com as três constantes contratuais: `DOCUMENTOS_REQUISITOS`, `ETAPAS` e `ATENDIMENTO`.

- [x] **Step 4: Atualizar entidade `Servico.java`**
  Adicionar os campos mapeados com getters e setters:
  - `private String explicacao;`
  - `private String aplicabilidadeDescricao;`
  - `private String limitesOrientacao;`
  - `private String conteudoDetalhesJson;`

- [x] **Step 5: Executar compilação de verificação**
  Run: `cmd /c "cd backend && mvnw.cmd compile"`  
  Expected: `BUILD SUCCESS`

- [x] **Step 6: Commit**
  ```bash
  git add scripts/db/ backend/src/main/java/com/informaju/catalogo/domain/
  git commit -m "feat(catalogo): expande DDL e entidade Servico com campos de detalhes"
  ```

---

### Task 2: DTOs Imutáveis de Detalhes (Records Java 21)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/dto/AplicabilidadeDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/EstadoVerificacaoFonte.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/AvisoFonteDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/VerificacaoFonteDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/ReferenciaPublicaDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/ItemPublicadoDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/BlocoPublicadoDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/DetalheServicoDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/MetaDetalheDto.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/DetalheServicoResponse.java`

**Interfaces:**
- Consumes: `OrgaoDto.java` e `TipoBlocoPublicado.java`.
- Produces: Contrato estruturado completo para o payload de `GET /api/v1/servicos/{servicoId}`.

- [x] **Step 1: Criar DTOs de aplicabilidade e fonte**
  - `AplicabilidadeDto(String municipio, String uf, String descricao)` com defaults `"Aracaju"` e `"SE"`.
  - `EstadoVerificacaoFonte`: enum com `SEM_TENTATIVA`, `ULTIMA_TENTATIVA_SUCESSO`, `ULTIMA_TENTATIVA_FALHOU`.
  - `AvisoFonteDto(String codigo, String fonteId, String mensagem)`.
  - `VerificacaoFonteDto(EstadoVerificacaoFonte estado, Instant tentativaRegistradaEm, Instant ultimaVerificacaoBemSucedidaEm, AvisoFonteDto aviso)`.
  - `ReferenciaPublicaDto(String referenciaId, String fonteId, String nome, String orgaoNome, String url, String trechoOuSecao, String dataNaFonte, List<String> camposSustentados, VerificacaoFonteDto verificacao)`.

- [x] **Step 2: Criar DTOs de blocos e resposta completa**
  - `ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial)`.
  - `BlocoPublicadoDto(TipoBlocoPublicado tipo, List<ItemPublicadoDto> itens)`.
  - `DetalheServicoDto(String servicoId, String versaoPublicadaId, String nome, String explicacao, OrgaoDto orgao, AplicabilidadeDto aplicabilidade, Instant publicadaEm, String limitesOrientacao, List<ReferenciaPublicaDto> referencias, List<BlocoPublicadoDto> blocos)`.
  - `MetaDetalheDto(String requestId)`.
  - `DetalheServicoResponse(DetalheServicoDto data, MetaDetalheDto meta)`.

- [x] **Step 3: Executar compilação**
  Run: `cmd /c "cd backend && mvnw.cmd compile"`  
  Expected: `BUILD SUCCESS`

- [x] **Step 4: Commit**
  ```bash
  git add backend/src/main/java/com/informaju/catalogo/dto/
  git commit -m "feat(catalogo): cria DTOs imutaveis para detalhes do servico publico"
  ```

---

### Task 3: Parser de Conteúdo e Regra de Negócio no `ServicoService` (TDD)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/service/ServicoService.java`
- Modify: `backend/src/test/java/com/informaju/catalogo/service/ServicoServiceTest.java`
- Modify: `backend/src/test/java/com/informaju/catalogo/TestCatalogoConfig.java`

**Interfaces:**
- Consumes: `ServicoRepository.findById(String id)` e DTOs da Task 2.
- Produces: `ServicoService.buscarDetalhePorId(String servicoId, String requestId) -> DetalheServicoResponse`.

- [x] **Step 1: Escrever testes unitários que falham (Red) em `ServicoServiceTest.java`**
  - `deveLancar400QuandoServicoIdForInvalido`: passar IDs nulos, vazios ou com caracteres proibidos (ex: `"srv cras!"`, `""`, string de 129 chars).
  - `deveLancar404QuandoServicoNaoForEncontrado`: consultar ID inexistente e esperar `ContratoException` com status `404 NOT_FOUND` e código `SERVICO_NAO_DISPONIVEL`.
  - `deveRetornarDetalhesCompletosParaServicoExistente`: consultar ID existente e validar campos `nome`, `explicacao`, `aplicabilidade`, `limitesOrientacao`, `referencias` e `blocos`.

- [x] **Step 2: Executar teste para verificar falha (Red)**
  Run: `cmd /c "cd backend && mvnw.cmd test -Dtest=ServicoServiceTest"`  
  Expected: FAIL com método `buscarDetalhePorId` inexistente.

- [x] **Step 3: Implementar `ConteudoDetalheParser.java`**
  Criar componente Spring injetando `ObjectMapper` para deserializar `conteudoDetalhesJson` em listas tipadas de `ReferenciaPublicaDto` e `BlocoPublicadoDto`, garantindo fallback seguro para listas vazias em caso de JSON nulo.

- [x] **Step 4: Implementar método `buscarDetalhePorId` em `ServicoService.java`**
  - Validar regex do `servicoId`: `^[a-zA-Z0-9_-]{1,128}$`. Se inválido, lançar `ContratoException(HttpStatus.BAD_REQUEST, "REQUISICAO_INVALIDA", ...)` com detalhe `field: "servicoId", code: "ID_INVALIDO"`.
  - Consultar `servicoRepository.findById(servicoId)`.
  - Se ausente, lançar `ContratoException(HttpStatus.NOT_FOUND, "SERVICO_NAO_DISPONIVEL", "As informações deste serviço não estão disponíveis para consulta no momento.")`.
  - Montar e retornar `DetalheServicoResponse(detalheDto, new MetaDetalheDto(requestId))`.

- [x] **Step 5: Executar testes de serviço para verificar sucesso (Green)**
  Run: `cmd /c "cd backend && mvnw.cmd test -Dtest=ServicoServiceTest"`  
  Expected: PASS (`Tests run: 21, Failures: 0, Errors: 0`).

- [x] **Step 6: Commit**
  ```bash
  git add backend/src/main/java/com/informaju/catalogo/service/ backend/src/test/java/com/informaju/catalogo/
  git commit -m "feat(catalogo): implementa logica de busca de detalhes por ID no ServicoService"
  ```

---

### Task 4: Exposição do Endpoint REST no `ServicoController` e Testes MockMvc (TDD)

**Files:**
- Modify: `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
- Modify: `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java`

**Interfaces:**
- Consumes: `ServicoService.buscarDetalhePorId` e `GlobalExceptionHandler`.
- Produces: Endpoint HTTP `GET /api/v1/servicos/{servicoId}`.

- [x] **Step 1: Escrever testes MockMvc que falham (Red) em `ServicoControllerTest.java`**
  - Teste 1: `GET /api/v1/servicos/{id}` existente ➔ Status 200 OK, cabeçalho `Cache-Control: no-store`, `$.data.servicoId`, `$.data.aplicabilidade.municipio` = `"Aracaju"`, `$.data.blocos[0].tipo` = `"DOCUMENTOS_REQUISITOS"`, `$.meta.requestId` não vazio.
  - Teste 2: `GET /api/v1/servicos/{id}` inexistente ➔ Status 404 Not Found, `$.error.code` = `"SERVICO_NAO_DISPONIVEL"`.
  - Teste 3: `GET /api/v1/servicos/{id}` com formato inválido (`@invalid!`) ➔ Status 400 Bad Request, `$.error.code` = `"REQUISICAO_INVALIDA"`.
  - Teste 4: `GET /api/v1/servicos/{id}?queryInvalida=123` ➔ Status 400 Bad Request, `$.error.code` = `"PARAMETRO_DESCONHECIDO"`.

- [x] **Step 2: Executar testes MockMvc para verificar falha (Red)**
  Run: `cmd /c "cd backend && mvnw.cmd test -Dtest=ServicoControllerTest"`  
  Expected: FAIL (`404` genérico do Spring ou endpoint não mapeado).

- [x] **Step 3: Implementar endpoint `@GetMapping("/{servicoId}")` em `ServicoController.java`**
  - Validar se `request.getParameterMap()` contém parâmetros de query; se houver qualquer um, lançar `ContratoException(HttpStatus.BAD_REQUEST, "PARAMETRO_DESCONHECIDO", ...)`.
  - Obter ou gerar `requestId` para correlação e telemetria segura.
  - Chamar `servicoService.buscarDetalhePorId(servicoId, requestId)`.
  - Retornar `ResponseEntity.ok().header(HttpHeaders.CACHE_CONTROL, "no-store").body(response)`.

- [x] **Step 4: Executar testes MockMvc para verificar aprovação (Green)**
  Run: `cmd /c "cd backend && mvnw.cmd test -Dtest=ServicoControllerTest"`  
  Expected: PASS com 12 testes verdes.

- [x] **Step 5: Executar suíte completa de testes do backend**
  Run: `cmd /c "cd backend && mvnw.cmd test"`  
  Expected: `BUILD SUCCESS` (todos os testes de busca, detalhes, normalização e integridade passando).

- [x] **Step 6: Commit**
  ```bash
  git add backend/src/main/java/com/informaju/catalogo/controller/ backend/src/test/java/com/informaju/catalogo/
  git commit -m "feat(catalogo): exposicao do endpoint GET /api/v1/servicos/{servicoId} com testes MockMvc"
  ```

---

### Task 5: Script de Carga de Teste e Validação no Banco Real

**Files:**
- Create: `scripts/db/03-seed-cras-detalhes.sql`
- Documentation: `docs/superpowers/plans/2026-11-05-feature-02-detalhes-servico.md`

**Interfaces:**
- Consumes: Tabela `servicos` no container `informaju-postgres`.
- Produces: Dados de homologação do serviço `"srv-cras-aracaju-01"` com blocos reais de documentos, etapas e atendimento.

- [x] **Step 1: Criar script SQL de carga com dados do CRAS**
  Inserir ou atualizar registro `'srv-cras-aracaju-01'` com explicação completa, aplicabilidade em Aracaju e JSON estruturado com os 3 blocos contratuais e referências da SEMFAS.

- [x] **Step 2: Aplicar scripts no PostgreSQL local via Docker**
  Executar `02-add-detalhes-servicos.sql` e `03-seed-cras-detalhes.sql` no container `informaju-postgres` (quando Docker iniciado).

- [x] **Step 3: Teste de fumaça (Smoke Test) no backend**
  Iniciar o backend localmente e verificar resposta HTTP 200 em `http://localhost:8080/api/v1/servicos/srv-cras-aracaju-01`.

- [x] **Step 4: Commit**
  ```bash
  git add scripts/db/
  git commit -m "chore(db): adiciona script de seed para detalhes do servico CRAS"
  ```
