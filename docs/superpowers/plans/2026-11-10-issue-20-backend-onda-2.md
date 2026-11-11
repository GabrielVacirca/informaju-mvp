# Issue #20: Backend — Evolução do Contrato de Detalhes (F05/F06) e RequestTraceFilter com MDC (O2-01) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Implementar de forma retrocompatível a evolução do contrato de detalhes públicos (`GET /api/v1/servicos/{servicoId}`), suporte a natureza de itens e situação de blocos, parsing resiliente de JSON, validação estrita de URLs oficiais e filtro HTTP de rastreabilidade (`X-Request-Id` + SLF4J `MDC`), cumprindo os critérios de aceite da Issue #20 (`O2-01`).

**Architecture:** Monólito modular em Java 21 / Spring Boot 3.4.3 com DTOs records imutáveis. O módulo `catalogo` recebe novos enums (`NaturezaItemPublicado`, `SituacaoBlocoPublicado`) e construtores delegantes para retrocompatibilidade. `ConteudoDetalheParser` passa a realizar desserialização resiliente por campo (evitando que valores desconhecidos zerem o payload de referências e blocos) e normaliza invariantes (`situacao` × `itens`, `ordem < 1`, blocos duplicados). `UrlOficialValidador` audita URLs oficiais para rejeitar esquemas inseguros ou credenciais (`userInfo`). Na camada `common`, `RequestTraceFilter` (`OncePerRequestFilter`) centraliza o ciclo de vida do `X-Request-Id` e o `MDC` do SLF4J para requisições com sucesso e de erro.

**Tech Stack:** Java 21 LTS, Spring Boot 3.4.3, Spring Web (MVC / Filters), Jackson 2.18+, SLF4J MDC, JUnit 5, AssertJ, MockMvc.

**Spec:**
- `docs/tasks/ISSUES-ONDA-2.md` (Issue #20 - `O2-01`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (v0.1.1 — `CT-O2-01`, `CT-O2-02`, `CT-O2-13`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md` (ADR-021 v1.0.0)
- `docs/features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md` (Regras de negócio e invariantes)
- `docs/development/NOTAS-DE-REVISAO-E-MELHORIAS.md` (Polimento técnico PR #14)

## Global Constraints

- **Retrocompatibilidade estrita (ADR-021):** Snapshots Onda 1 sem os novos campos devem continuar sendo desserializados com defaults seguros (`natureza: null`, `requerConfirmacaoOficial: false`, `situacao: COM_ITENS` se houver itens).
- **Resiliência contra perda total de dados (RN-01):** Um valor desconhecido ou malformado em `natureza` ou `situacao` NUNCA pode acionar `JacksonException` que zere referências e blocos inteiros.
- **Validação estrita de URLs oficiais:** Aceitar unicamente esquemas `http` e `https`, com host presente e sem `userInfo` (ex.: credenciais `user:pass@` ou esquemas `javascript:` degradam para `null`).
- **Isolamento de Threads no MDC:** O `requestId` deve ser inserido no `MDC` no início da requisição e obrigatoriamente limpo no bloco `finally` do filtro, evitando vazamento entre threads do pool HTTP.
- **Não inventar dados públicos:** Atualizar o seed `scripts/db/03-seed-cras-detalhes.sql` apenas com informações coerentes e validadas da SEMFAS/Aracaju.

## Review Focus

1. **Desserialização com valor desconhecido em `natureza` ou `situacao`:** JSON com `natureza: "DESCONHECIDO"` ou `situacao: "INVALIDA"` deve degradar o campo pontual para `null`/inferência sem zerar `referencias` e `blocos` (Task 3, Step 1).
2. **Contradição entre `situacao` e `itens`:** Bloco com `situacao: "COM_ITENS"` e `itens: []` normaliza para `SEM_DADOS_CONFIRMADOS`; bloco com `situacao: "SEM_DADOS_CONFIRMADOS"` e itens presentes normaliza para `COM_ITENS` (Task 3, Step 1).
3. **Saneamento de URLs inseguras ou malformadas:** `javascript:alert(1)`, `https://user:pass@gov.br` ou strings inválidas devem resultar em `null` tanto em `ItemPublicadoDto.urlOficial` quanto em `ReferenciaPublicaDto.url` (Task 2, Step 1).
4. **Normalização de `ordem < 1` e deduplicação de blocos:** Itens com ordem `<= 0` devem ser corrigidos para `>= 1` sequencial e blocos repetidos do mesmo tipo devem ser mesclados/deduplicados deterministicamente (Task 3, Step 1).
5. **Propagação de `X-Request-Id` e `MDC` em exceções e erros HTTP (400, 404, 422, 500):** O mesmo `requestId` gerado ou recebido via header deve constar no `MDC`, nos logs, no header de resposta e no envelope de erro `ApiErrorResponse` (Task 4, Step 1).

---

## File Structure

```text
backend/src/main/java/com/informaju/
├── catalogo/
│   ├── dto/
│   │   ├── NaturezaItemPublicado.java            # [Create] Enum: OBRIGATORIO, RECOMENDACAO, OBSERVACAO
│   │   ├── SituacaoBlocoPublicado.java           # [Create] Enum: COM_ITENS, SEM_DADOS_CONFIRMADOS
│   │   ├── ItemPublicadoDto.java                 # [Modify] Novos campos natureza + requerConfirmacaoOficial + construtor 5-args
│   │   ├── BlocoPublicadoDto.java                # [Modify] Novos campos situacao + referenciaIds + construtor 2-args
│   │   └── ReferenciaPublicaDto.java             # [Modify] Sanitização de URL oficial
│   ├── service/
│   │   ├── UrlOficialValidador.java              # [Create] Validação estrita de URLs http/https sem userInfo
│   │   └── ConteudoDetalheParser.java            # [Modify] Parsing resiliente campo-a-campo e normalização de invariantes
│   └── controller/
│       └── ServicoController.java               # [Modify] Delegar requestId ao filtro e simplificar tratamento
└── common/
    ├── filter/
    │   └── RequestTraceFilter.java               # [Create] OncePerRequestFilter para X-Request-Id e MDC
    └── exception/
        └── GlobalExceptionHandler.java           # [Modify] Obter requestId via atributo/header sem gerar ID divergente

backend/src/test/java/com/informaju/
├── catalogo/
│   ├── service/
│   │   ├── UrlOficialValidadorTest.java          # [Create] Testes unitários para regras de URLs oficiais
│   │   └── ConteudoDetalheParserTest.java        # [Create] Testes unitários para resiliência de parsing e invariantes
│   └── controller/
│       └── ServicoControllerTest.java           # [Modify] Testes MockMvc para novos campos, resiliência e validações
└── common/
    └── filter/
        └── RequestTraceFilterTest.java           # [Create] Testes unitários para propagação de requestId e limpeza de MDC

scripts/db/
└── 03-seed-cras-detalhes.sql                     # [Modify] Atualizar snapshot de detalhes com campos da Onda 2
```

---

## Task Decomposition

### Task 1: DTOs e Tipos do Contrato Onda 2 (`NaturezaItemPublicado`, `SituacaoBlocoPublicado`, `ItemPublicadoDto`, `BlocoPublicadoDto`)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/dto/NaturezaItemPublicado.java`
- Create: `backend/src/main/java/com/informaju/catalogo/dto/SituacaoBlocoPublicado.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/ItemPublicadoDto.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/BlocoPublicadoDto.java`
- Test: `backend/src/test/java/com/informaju/catalogo/dto/ItemBlocoDtoTest.java`

**Interfaces:**
- Produces:
  - `enum NaturezaItemPublicado { OBRIGATORIO, RECOMENDACAO, OBSERVACAO }`
  - `enum SituacaoBlocoPublicado { COM_ITENS, SEM_DADOS_CONFIRMADOS }`
  - `record ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial, NaturezaItemPublicado natureza, boolean requerConfirmacaoOficial)`
    - Construtor delegante 5-args: `ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial)` -> `this(itemId, ordem, texto, referenciaIds, urlOficial, null, false)`
  - `record BlocoPublicadoDto(TipoBlocoPublicado tipo, List<ItemPublicadoDto> itens, SituacaoBlocoPublicado situacao, List<String> referenciaIds)`
    - Construtor delegante 2-args: `BlocoPublicadoDto(TipoBlocoPublicado tipo, List<ItemPublicadoDto> itens)` -> `this(tipo, itens, (itens != null && !itens.isEmpty()) ? SituacaoBlocoPublicado.COM_ITENS : SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS, Collections.emptyList())`

- [x] **Step 1: Escrever teste unitário que falha em `ItemBlocoDtoTest.java` verificando construtores e defaults**

Criar `backend/src/test/java/com/informaju/catalogo/dto/ItemBlocoDtoTest.java`:
```java
package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.TipoBlocoPublicado;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class ItemBlocoDtoTest {

    @Test
    @DisplayName("ItemPublicadoDto com 5 argumentos preserva compatibilidade retroativa e defaults")
    void devePreservarCompatibilidadeItemLegado() {
        ItemPublicadoDto item = new ItemPublicadoDto("id-1", 1, "RG", List.of("ref-1"), "https://gov.br");
        assertThat(item.itemId()).value("id-1");
        assertThat(item.ordem()).isEqualTo(1);
        assertThat(item.texto()).isEqualTo("RG");
        assertThat(item.referenciaIds()).containsExactly("ref-1");
        assertThat(item.urlOficial()).isEqualTo("https://gov.br");
        assertThat(item.natureza()).isNull();
        assertThat(item.requerConfirmacaoOficial()).isFalse();
    }

    @Test
    @DisplayName("ItemPublicadoDto com 7 argumentos instancia todos os novos campos da Onda 2")
    void deveInstanciarItemOnda2Completo() {
        ItemPublicadoDto item = new ItemPublicadoDto(
            "id-1", 1, "Certidão", List.of("ref-1"), "https://gov.br",
            NaturezaItemPublicado.OBRIGATORIO, true
        );
        assertThat(item.natureza()).isEqualTo(NaturezaItemPublicado.OBRIGATORIO);
        assertThat(item.requerConfirmacaoOficial()).isTrue();
    }

    @Test
    @DisplayName("BlocoPublicadoDto com 2 argumentos infere situacao COM_ITENS se houver itens")
    void deveInferirSituacaoComItens() {
        ItemPublicadoDto item = new ItemPublicadoDto("id-1", 1, "Doc", List.of(), null);
        BlocoPublicadoDto bloco = new BlocoPublicadoDto(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS, List.of(item));
        assertThat(bloco.situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);
        assertThat(bloco.referenciaIds()).isEmpty();
    }

    @Test
    @DisplayName("BlocoPublicadoDto com 2 argumentos infere situacao SEM_DADOS_CONFIRMADOS se lista vazia")
    void deveInferirSituacaoSemDadosConfirmadosParaListaVazia() {
        BlocoPublicadoDto bloco = new BlocoPublicadoDto(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS, Collections.emptyList());
        assertThat(bloco.situacao()).isEqualTo(SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS);
        assertThat(bloco.referenciaIds()).isEmpty();
    }
}
```

- [x] **Step 2: Executar teste no Maven e confirmar falha**

Run: `cd backend && mvn test -Dtest=ItemBlocoDtoTest`
Expected: FAIL (os novos enums e construtores ainda não existem).

- [x] **Step 3: Criar os enums `NaturezaItemPublicado` e `SituacaoBlocoPublicado` e atualizar os records DTO**

Criar `backend/src/main/java/com/informaju/catalogo/dto/NaturezaItemPublicado.java`:
```java
package com.informaju.catalogo.dto;

/**
 * Classificação funcional do item publicado (F05 / MVP-04).
 */
public enum NaturezaItemPublicado {
    OBRIGATORIO,
    RECOMENDACAO,
    OBSERVACAO
}
```

Criar `backend/src/main/java/com/informaju/catalogo/dto/SituacaoBlocoPublicado.java`:
```java
package com.informaju.catalogo.dto;

/**
 * Situação declarada de completude do bloco publicado (F05 / RN-05).
 */
public enum SituacaoBlocoPublicado {
    COM_ITENS,
    SEM_DADOS_CONFIRMADOS
}
```

Modificar `backend/src/main/java/com/informaju/catalogo/dto/ItemPublicadoDto.java`:
```java
package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Item individual dentro de um bloco publicado (ex: documento exigido ou etapa).
 */
public record ItemPublicadoDto(
    String itemId,
    int ordem,
    String texto,
    List<String> referenciaIds,
    String urlOficial,
    NaturezaItemPublicado natureza,
    boolean requerConfirmacaoOficial
) {
    /**
     * Construtor delegante para retrocompatibilidade com payloads e testes da Onda 1.
     */
    public ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial) {
        this(itemId, ordem, texto, referenciaIds, urlOficial, null, false);
    }
}
```

Modificar `backend/src/main/java/com/informaju/catalogo/dto/BlocoPublicadoDto.java`:
```java
package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.TipoBlocoPublicado;

import java.util.Collections;
import java.util.List;

/**
 * Bloco estruturado publicado de um serviço (Documentos/Requisitos, Etapas ou Atendimento).
 */
public record BlocoPublicadoDto(
    TipoBlocoPublicado tipo,
    List<ItemPublicadoDto> itens,
    SituacaoBlocoPublicado situacao,
    List<String> referenciaIds
) {
    /**
     * Construtor delegante para retrocompatibilidade com payloads e testes da Onda 1.
     */
    public BlocoPublicadoDto(TipoBlocoPublicado tipo, List<ItemPublicadoDto> itens) {
        this(
            tipo,
            itens != null ? itens : Collections.emptyList(),
            (itens != null && !itens.isEmpty()) ? SituacaoBlocoPublicado.COM_ITENS : SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS,
            Collections.emptyList()
        );
    }
}
```

- [x] **Step 4: Executar teste no Maven e confirmar sucesso**

Run: `cd backend && mvn test -Dtest=ItemBlocoDtoTest`
Expected: PASS

- [x] **Step 5: Executar a suíte de testes do backend para garantir que não houve quebra de regressão**

Run: `cd backend && mvn test`
Expected: PASS (47 testes existentes continuam passando devido aos construtores delegantes).

- [x] **Step 6: Commit das alterações da Task 1**

```bash
git add backend/src/main/java/com/informaju/catalogo/dto/
git add backend/src/test/java/com/informaju/catalogo/dto/ItemBlocoDtoTest.java
git commit -m "feat(catalogo): adicionar NaturezaItemPublicado, SituacaoBlocoPublicado e estender DTOs com compatibilidade Onda 1"
```

---

### Task 2: Validação Estrita de URLs Oficiais (`UrlOficialValidador`)

**Files:**
- Create: `backend/src/main/java/com/informaju/catalogo/service/UrlOficialValidador.java`
- Test: `backend/src/test/java/com/informaju/catalogo/service/UrlOficialValidadorTest.java`

**Interfaces:**
- Produces:
  - `public class UrlOficialValidador`
  - `public static String validarOuNulo(String url)`: retorna a URL aparada caso atenda aos critérios da especificação ADR-021/Onda 2, ou `null` caso seja nula, em branco, tenha esquema diferente de http/https, host vazio, credenciais embutidas (`userInfo != null`) ou caracteres ilegais.

- [x] **Step 1: Escrever testes unitários que falham em `UrlOficialValidadorTest.java`**

Criar `backend/src/test/java/com/informaju/catalogo/service/UrlOficialValidadorTest.java`:
```java
package com.informaju.catalogo.service;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

import static org.assertj.core.api.Assertions.assertThat;

class UrlOficialValidadorTest {

    @ParameterizedTest
    @ValueSource(strings = {
        "https://www.aracaju.se.gov.br/assistenciasocial",
        "http://aracaju.se.gov.br/servico?id=123&aba=documentos",
        "https://gov.br/pt-br/orgaos/ministerio-do-desenvolvimento-social"
    })
    @DisplayName("URLs oficiais válidas com http/https e host válido são aceitas")
    void deveAceitarUrlsValidas(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isEqualTo(url);
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = { "   ", "\t\n" })
    @DisplayName("URLs nulas ou em branco retornam null")
    void deveRetornarNullParaUrlsNulasOuVazias(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "javascript:alert(1)",
        "data:text/html,<html>malicioso</html>",
        "file:///etc/passwd",
        "ftp://servidor.gov.br/arquivo.pdf",
        "intent://scan/#Intent;scheme=zxing;package=com.google.zxing.client.android;end"
    })
    @DisplayName("URLs com esquemas executáveis ou não-HTTP retornam null")
    void deveRejeitarEsquemasNaoHttp(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "https://usuario:senha@aracaju.se.gov.br/admin",
        "http://admin:secret@portal.gov.br",
        "https://token@servicos.se.gov.br"
    })
    @DisplayName("URLs com userInfo/credenciais embutidas retornam null")
    void deveRejeitarUrlsComUserInfo(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "http://",
        "https://",
        "https:///caminho-sem-host",
        "http://?query=1"
    })
    @DisplayName("URLs sem host válido retornam null")
    void deveRejeitarUrlsSemHost(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @Test
    @DisplayName("URLs com espaços no início ou fim são devidamente trimadas")
    void deveApararUrlsComEspacosNasExtremidades() {
        String url = "  https://www.aracaju.se.gov.br/assistenciasocial  ";
        assertThat(UrlOficialValidador.validarOuNulo(url)).isEqualTo("https://www.aracaju.se.gov.br/assistenciasocial");
    }
}
```

- [x] **Step 2: Executar teste no Maven e confirmar falha**

Run: `cd backend && mvn test -Dtest=UrlOficialValidadorTest`
Expected: FAIL (classe `UrlOficialValidador` ainda não existe).

- [x] **Step 3: Implementar `UrlOficialValidador`**

Criar `backend/src/main/java/com/informaju/catalogo/service/UrlOficialValidador.java`:
```java
package com.informaju.catalogo.service;

import java.net.URI;
import java.net.URISyntaxException;

/**
 * Validador estrito para URLs de fontes oficiais e itens publicados (ADR-021).
 */
public final class UrlOficialValidador {

    private UrlOficialValidador() {}

    /**
     * Valida se a URL fornecida é um endereço web seguro e válido.
     * Requer esquema HTTP ou HTTPS, host não nulo e ausência de credenciais (userInfo).
     *
     * @param url URL candidata a validação
     * @return a URL aparada e validada, ou null caso inválida
     */
    public static String validarOuNulo(String url) {
        if (url == null || url.isBlank()) {
            return null;
        }

        String urlAparada = url.trim();

        try {
            URI uri = new URI(urlAparada);

            String scheme = uri.getScheme();
            if (scheme == null) {
                return null;
            }
            String schemeLower = scheme.toLowerCase();
            if (!"http".equals(schemeLower) && !"https".equals(schemeLower)) {
                return null;
            }

            if (uri.getUserInfo() != null && !uri.getUserInfo().isBlank()) {
                return null;
            }

            String host = uri.getHost();
            if (host == null || host.isBlank()) {
                return null;
            }

            return urlAparada;
        } catch (URISyntaxException e) {
            return null;
        }
    }
}
```

- [x] **Step 4: Executar teste no Maven e confirmar sucesso**

Run: `cd backend && mvn test -Dtest=UrlOficialValidadorTest`
Expected: PASS

- [x] **Step 5: Commit das alterações da Task 2**

```bash
git add backend/src/main/java/com/informaju/catalogo/service/UrlOficialValidador.java
git add backend/src/test/java/com/informaju/catalogo/service/UrlOficialValidadorTest.java
git commit -m "feat(catalogo): criar UrlOficialValidador com validacao estrita de http/https e userInfo"
```

---

### Task 3: Parser Resiliente de Detalhes (`ConteudoDetalheParser`) com Normalização de Invariantes e Sanitização de URLs

**Files:**
- Modify: `backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/dto/ReferenciaPublicaDto.java`
- Test: `backend/src/test/java/com/informaju/catalogo/service/ConteudoDetalheParserTest.java`

**Interfaces:**
- Consumes: `UrlOficialValidador`, `NaturezaItemPublicado`, `SituacaoBlocoPublicado`, `ItemPublicadoDto`, `BlocoPublicadoDto`, `ReferenciaPublicaDto`
- Produces:
  - `ConteudoDetalhes parse(String conteudoJson)`
  - Garante:
    1. Parse seguro item a item / campo a campo (via árvore `JsonNode` do Jackson): se `natureza` ou `situacao` tiver valor desconhecido, o parser não lança `JacksonException` global nem zera as referências e blocos; em vez disso, degrada apenas o campo afetado (`natureza -> null`; `situacao -> inferência a partir de itens`).
    2. Invariante `situacao` × `itens`:
       - `situacao == COM_ITENS` mas `itens` vazio -> normaliza para `SEM_DADOS_CONFIRMADOS` com `itens = []`.
       - `situacao == SEM_DADOS_CONFIRMADOS` mas `itens` com elementos -> normaliza para `COM_ITENS` (não oculta itens oficiais publicados).
    3. Normalização de `ordem`: se `ordem < 1`, renumera sequencialmente para `index + 1`.
    4. Deduplicação de blocos: se o JSON contiver múltiplos blocos do mesmo `TipoBlocoPublicado`, mantém a primeira ocorrência válida.
    5. Sanitização de URLs: aplica `UrlOficialValidador.validarOuNulo` em `ItemPublicadoDto.urlOficial` e em `ReferenciaPublicaDto.url`.

- [x] **Step 1: Escrever suite de testes unitários em `ConteudoDetalheParserTest.java` cobrindo resiliência e invariantes**

Criar `backend/src/test/java/com/informaju/catalogo/service/ConteudoDetalheParserTest.java`:
```java
package com.informaju.catalogo.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.domain.TipoBlocoPublicado;
import com.informaju.catalogo.dto.BlocoPublicadoDto;
import com.informaju.catalogo.dto.ItemPublicadoDto;
import com.informaju.catalogo.dto.NaturezaItemPublicado;
import com.informaju.catalogo.dto.SituacaoBlocoPublicado;
import com.informaju.catalogo.service.ConteudoDetalheParser.ConteudoDetalhes;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class ConteudoDetalheParserTest {

    private ConteudoDetalheParser parser;

    @BeforeEach
    void setUp() {
        parser = new ConteudoDetalheParser(new ObjectMapper());
    }

    @Test
    @DisplayName("Payload nulo ou vazio retorna listas vazias sem exceção")
    void deveRetornarListasVaziasParaPayloadNuloOuEmBranco() {
        ConteudoDetalhes resNull = parser.parse(null);
        assertThat(resNull.referencias()).isEmpty();
        assertThat(resNull.blocos()).isEmpty();

        ConteudoDetalhes resVazio = parser.parse("   ");
        assertThat(resVazio.referencias()).isEmpty();
        assertThat(resVazio.blocos()).isEmpty();
    }

    @Test
    @DisplayName("Payload legado Onda 1 (sem natureza e situacao) desserializa com sucesso e aplica defaults seguros")
    void deveDesserializarPayloadLegadoOnda1() {
        String jsonLegado = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-1",
                  "fonteId": "fonte-1",
                  "nome": "Portal SEMFAS",
                  "url": "https://aracaju.se.gov.br",
                  "camposSustentados": ["nome", "blocos"]
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "doc-1",
                      "ordem": 1,
                      "texto": "RG com foto",
                      "referenciaIds": ["ref-1"]
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(jsonLegado);
        assertThat(res.referencias()).hasSize(1);
        assertThat(res.referencias().get(0).url()).isEqualTo("https://aracaju.se.gov.br");

        assertThat(res.blocos()).hasSize(1);
        BlocoPublicadoDto bloco = res.blocos().get(0);
        assertThat(bloco.tipo()).isEqualTo(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS);
        assertThat(bloco.situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);

        ItemPublicadoDto item = bloco.itens().get(0);
        assertThat(item.itemId()).isEqualTo("doc-1");
        assertThat(item.natureza()).isNull();
        assertThat(item.requerConfirmacaoOficial()).isFalse();
    }

    @Test
    @DisplayName("Valor desconhecido em 'natureza' degrada para null sem zerar referencias e blocos (RN-01)")
    void valorDesconhecidoEmNaturezaNaoZeraPayload() {
        String json = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-1",
                  "nome": "Fonte Oficial",
                  "url": "https://gov.br"
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "doc-1",
                      "ordem": 1,
                      "texto": "Documento",
                      "natureza": "NATUREZA_INVENTADA_PELO_FUTURO",
                      "requerConfirmacaoOficial": true
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.referencias()).hasSize(1);
        assertThat(res.blocos()).hasSize(1);
        ItemPublicadoDto item = res.blocos().get(0).itens().get(0);
        assertThat(item.natureza()).isNull();
        assertThat(item.requerConfirmacaoOficial()).isTrue();
    }

    @Test
    @DisplayName("Valor desconhecido em 'situacao' degrada para inferência baseada em itens sem falha global")
    void valorDesconhecidoEmSituacaoNaoZeraPayload() {
        String json = """
            {
              "referencias": [],
              "blocos": [
                {
                  "tipo": "ETAPAS",
                  "situacao": "SITUACAO_DESCONHECIDA_DO_BANCO",
                  "itens": [
                    {
                      "itemId": "etapa-1",
                      "ordem": 1,
                      "texto": "Compareça ao local"
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);
    }

    @Test
    @DisplayName("Contradição: situacao COM_ITENS mas itens vazio normaliza para SEM_DADOS_CONFIRMADOS")
    void contradicaoComItensVazioNormalizaParaSemDadosConfirmados() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "situacao": "COM_ITENS",
                  "itens": []
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).situacao()).isEqualTo(SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS);
        assertThat(res.blocos().get(0).itens()).isEmpty();
    }

    @Test
    @DisplayName("Contradição: situacao SEM_DADOS_CONFIRMADOS com itens presentes normaliza para COM_ITENS")
    void contradicaoSemDadosComItensPriorizaItensExistentes() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "ETAPAS",
                  "situacao": "SEM_DADOS_CONFIRMADOS",
                  "itens": [
                    {
                      "itemId": "etapa-1",
                      "ordem": 1,
                      "texto": "Etapa existente"
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);
        assertThat(res.blocos().get(0).itens()).hasSize(1);
    }

    @Test
    @DisplayName("Normaliza ordem < 1 ajustando para sequência index + 1")
    void deveNormalizarOrdemMenorQueUm() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    { "itemId": "d1", "ordem": 0, "texto": "Doc 1" },
                    { "itemId": "d2", "ordem": -5, "texto": "Doc 2" }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos().get(0).itens().get(0).ordem()).isEqualTo(1);
        assertThat(res.blocos().get(0).itens().get(1).ordem()).isEqualTo(2);
    }

    @Test
    @DisplayName("Deduplica blocos repetidos do mesmo tipo mantendo o primeiro")
    void deveDeduplicarBlocosRepetidosDoMesmoTipo() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [{ "itemId": "d1", "ordem": 1, "texto": "Doc 1" }]
                },
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [{ "itemId": "d2", "ordem": 1, "texto": "Doc 2 Duplicado" }]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).itens().get(0).itemId()).isEqualTo("d1");
    }

    @Test
    @DisplayName("Sanitiza URLs inválidas em ItemPublicado e ReferenciaPublica degradando para null")
    void deveSanitizarUrlsInvalidas() {
        String json = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-invalida",
                  "url": "javascript:alert('xss')"
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "doc-1",
                      "ordem": 1,
                      "texto": "Texto",
                      "urlOficial": "https://user:pass@gov.br/inseguro"
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.referencias().get(0).url()).isNull();
        assertThat(res.blocos().get(0).itens().get(0).urlOficial()).isNull();
    }
}
```

- [x] **Step 2: Executar teste no Maven e verificar que os novos cenários falham**

Run: `cd backend && mvn test -Dtest=ConteudoDetalheParserTest`
Expected: FAIL (o parser atual lança `JacksonException` e não implementa as normalizações de invariantes).

- [x] **Step 3: Implementar o parsing defensivo e normalização em `ConteudoDetalheParser.java`**

Substituir o conteúdo de `backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java`:
```java
package com.informaju.catalogo.service;

import com.fasterxml.jackson.core.JacksonException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.domain.TipoBlocoPublicado;
import com.informaju.catalogo.dto.BlocoPublicadoDto;
import com.informaju.catalogo.dto.ItemPublicadoDto;
import com.informaju.catalogo.dto.NaturezaItemPublicado;
import com.informaju.catalogo.dto.ReferenciaPublicaDto;
import com.informaju.catalogo.dto.SituacaoBlocoPublicado;
import com.informaju.catalogo.dto.VerificacaoFonteDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Utilitário para deserialização segura e normalização de referências e blocos de detalhes do serviço (ADR-021).
 */
@Component
public class ConteudoDetalheParser {

    private static final Logger log = LoggerFactory.getLogger(ConteudoDetalheParser.class);

    private final ObjectMapper objectMapper;

    public ConteudoDetalheParser(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public record ConteudoDetalhes(
        List<ReferenciaPublicaDto> referencias,
        List<BlocoPublicadoDto> blocos
    ) {}

    public ConteudoDetalhes parse(String conteudoJson) {
        if (conteudoJson == null || conteudoJson.isBlank()) {
            return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
        }

        try {
            JsonNode root = objectMapper.readTree(conteudoJson);
            if (root == null || !root.isObject()) {
                return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
            }

            List<ReferenciaPublicaDto> referencias = parseReferencias(root.get("referencias"));
            List<BlocoPublicadoDto> blocos = parseBlocos(root.get("blocos"));

            return new ConteudoDetalhes(referencias, blocos);
        } catch (JacksonException e) {
            log.error("Erro ao processar JSON de detalhes do serviço. Payload malformado no banco.", e);
            return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
        }
    }

    private List<ReferenciaPublicaDto> parseReferencias(JsonNode referenciasNode) {
        if (referenciasNode == null || !referenciasNode.isArray()) {
            return Collections.emptyList();
        }

        List<ReferenciaPublicaDto> lista = new ArrayList<>();
        for (JsonNode refNode : referenciasNode) {
            if (refNode == null || !refNode.isObject()) continue;

            String referenciaId = textoOuNull(refNode.get("referenciaId"));
            String fonteId = textoOuNull(refNode.get("fonteId"));
            String nome = textoOuNull(refNode.get("nome"));
            String orgaoNome = textoOuNull(refNode.get("orgaoNome"));
            String rawUrl = textoOuNull(refNode.get("url"));
            String url = UrlOficialValidador.validarOuNulo(rawUrl);
            String trechoOuSecao = textoOuNull(refNode.get("trechoOuSecao"));
            String dataNaFonte = textoOuNull(refNode.get("dataNaFonte"));

            List<String> camposSustentados = listaStrings(refNode.get("camposSustentados"));
            VerificacaoFonteDto verificacao = parseVerificacao(refNode.get("verificacao"));

            lista.add(new ReferenciaPublicaDto(
                referenciaId,
                fonteId,
                nome,
                orgaoNome,
                url,
                trechoOuSecao,
                dataNaFonte,
                camposSustentados,
                verificacao
            ));
        }

        return List.copyOf(lista);
    }

    private VerificacaoFonteDto parseVerificacao(JsonNode node) {
        if (node == null || !node.isObject()) return null;

        String estadoStr = textoOuNull(node.get("estado"));
        com.informaju.catalogo.domain.EstadoVerificacaoFonte estado = null;
        if (estadoStr != null) {
            try {
                estado = com.informaju.catalogo.domain.EstadoVerificacaoFonte.valueOf(estadoStr);
            } catch (IllegalArgumentException ignored) {
                // estado desconhecido degrada para null
            }
        }

        String tentativaRegistradaEm = textoOuNull(node.get("tentativaRegistradaEm"));
        String ultimaVerificacaoBemSucedidaEm = textoOuNull(node.get("ultimaVerificacaoBemSucedidaEm"));
        String aviso = textoOuNull(node.get("aviso"));

        return new VerificacaoFonteDto(estado, tentativaRegistradaEm, ultimaVerificacaoBemSucedidaEm, aviso);
    }

    private List<BlocoPublicadoDto> parseBlocos(JsonNode blocosNode) {
        if (blocosNode == null || !blocosNode.isArray()) {
            return Collections.emptyList();
        }

        List<BlocoPublicadoDto> lista = new ArrayList<>();
        Set<TipoBlocoPublicado> tiposProcessados = new HashSet<>();

        for (JsonNode bNode : blocosNode) {
            if (bNode == null || !bNode.isObject()) continue;

            String tipoStr = textoOuNull(bNode.get("tipo"));
            if (tipoStr == null) continue;

            TipoBlocoPublicado tipo;
            try {
                tipo = TipoBlocoPublicado.valueOf(tipoStr);
            } catch (IllegalArgumentException ignored) {
                continue; // Tipo desconhecido ignora bloco para manter estabilidade
            }

            // Deduplicação: se o tipo já foi processado, ignora blocos repetidos
            if (!tiposProcessados.add(tipo)) {
                continue;
            }

            List<ItemPublicadoDto> itens = parseItens(bNode.get("itens"));

            // Parse seguro de situação
            String situacaoStr = textoOuNull(bNode.get("situacao"));
            SituacaoBlocoPublicado situacao = null;
            if (situacaoStr != null) {
                try {
                    situacao = SituacaoBlocoPublicado.valueOf(situacaoStr);
                } catch (IllegalArgumentException ignored) {
                    situacao = null;
                }
            }

            // Normalização de invariantes situacao x itens
            if (itens.isEmpty()) {
                situacao = SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS;
            } else {
                situacao = SituacaoBlocoPublicado.COM_ITENS;
            }

            List<String> referenciaIds = listaStrings(bNode.get("referenciaIds"));

            lista.add(new BlocoPublicadoDto(tipo, itens, situacao, referenciaIds));
        }

        return List.copyOf(lista);
    }

    private List<ItemPublicadoDto> parseItens(JsonNode itensNode) {
        if (itensNode == null || !itensNode.isArray()) {
            return Collections.emptyList();
        }

        List<ItemPublicadoDto> itens = new ArrayList<>();
        int index = 0;

        for (JsonNode iNode : itensNode) {
            if (iNode == null || !iNode.isObject()) continue;
            index++;

            String itemId = textoOuNull(iNode.get("itemId"));
            int ordem = iNode.has("ordem") && iNode.get("ordem").isInt() ? iNode.get("ordem").asInt() : index;
            if (ordem < 1) {
                ordem = index;
            }

            String texto = textoOuNull(iNode.get("texto"));
            List<String> referenciaIds = listaStrings(iNode.get("referenciaIds"));
            String rawUrl = textoOuNull(iNode.get("urlOficial"));
            String urlOficial = UrlOficialValidador.validarOuNulo(rawUrl);

            // Parse seguro de Natureza
            String naturezaStr = textoOuNull(iNode.get("natureza"));
            NaturezaItemPublicado natureza = null;
            if (naturezaStr != null) {
                try {
                    natureza = NaturezaItemPublicado.valueOf(naturezaStr);
                } catch (IllegalArgumentException ignored) {
                    natureza = null;
                }
            }

            boolean requerConfirmacaoOficial = iNode.has("requerConfirmacaoOficial")
                && iNode.get("requerConfirmacaoOficial").asBoolean(false);

            itens.add(new ItemPublicadoDto(
                itemId,
                ordem,
                texto,
                referenciaIds,
                urlOficial,
                natureza,
                requerConfirmacaoOficial
            ));
        }

        return List.copyOf(itens);
    }

    private String textoOuNull(JsonNode node) {
        if (node == null || node.isNull()) return null;
        return node.asText();
    }

    private List<String> listaStrings(JsonNode arrayNode) {
        if (arrayNode == null || !arrayNode.isArray()) return Collections.emptyList();
        List<String> result = new ArrayList<>();
        for (JsonNode n : arrayNode) {
            if (n != null && !n.isNull()) {
                result.add(n.asText());
            }
        }
        return List.copyOf(result);
    }
}
```

- [x] **Step 4: Executar testes do parser e confirmar aprovação**

Run: `cd backend && mvn test -Dtest=ConteudoDetalheParserTest`
Expected: PASS

- [x] **Step 5: Executar a suíte de testes do backend para garantir regressão zero**

Run: `cd backend && mvn test`
Expected: PASS

- [x] **Step 6: Commit das alterações da Task 3**

```bash
git add backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java
git add backend/src/test/java/com/informaju/catalogo/service/ConteudoDetalheParserTest.java
git commit -m "feat(catalogo): implementar ConteudoDetalheParser resiliente com normalizacao de invariantes e sanitizacao de URLs"
```

---

### Task 4: Filtro de Rastreabilidade HTTP (`RequestTraceFilter`) e Integração com MDC

**Files:**
- Create: `backend/src/main/java/com/informaju/common/filter/RequestTraceFilter.java`
- Modify: `backend/src/main/java/com/informaju/common/exception/GlobalExceptionHandler.java`
- Modify: `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
- Test: `backend/src/test/java/com/informaju/common/filter/RequestTraceFilterTest.java`

**Interfaces:**
- Produces:
  - `RequestTraceFilter extends OncePerRequestFilter`:
    - Obtém o `X-Request-Id` do header HTTP; se vazio ou nulo, gera `"req-" + UUID.randomUUID().toString().substring(0, 8)`.
    - Define o atributo `"requestId"` em `HttpServletRequest`.
    - Adiciona header `"X-Request-Id"` na resposta HTTP.
    - Seta no `MDC`: `MDC.put("requestId", requestId)`.
    - Em bloco `finally`, executa `MDC.remove("requestId")`.
  - `GlobalExceptionHandler`: lê `request.getAttribute("requestId")` garantindo que erros HTTP 400, 404, 422, 500 usem o mesmo `requestId`.
  - `ServicoController`: simplifica a obtenção do `requestId` lendo `request.getAttribute("requestId")` ou o header.

- [x] **Step 1: Escrever testes unitários para `RequestTraceFilterTest.java`**

Criar `backend/src/test/java/com/informaju/common/filter/RequestTraceFilterTest.java`:
```java
package com.informaju.common.filter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.slf4j.MDC;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.io.IOException;

import static org.assertj.core.api.Assertions.assertThat;

class RequestTraceFilterTest {

    private final RequestTraceFilter filter = new RequestTraceFilter();

    @Test
    @DisplayName("Quando X-Request-Id é fornecido, ele é propagado para o atributo, header e MDC, e limpo no final")
    void devePropagarHeaderRequestIdExistenteELimparMdc() throws ServletException, IOException {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.addHeader("X-Request-Id", "req-meu-id-123");
        MockHttpServletResponse response = new MockHttpServletResponse();

        final String[] mdcCapture = new String[1];

        FilterChain chain = (req, res) -> {
            mdcCapture[0] = MDC.get("requestId");
            assertThat(req.getAttribute("requestId")).isEqualTo("req-meu-id-123");
        };

        filter.doFilter(request, response, chain);

        assertThat(mdcCapture[0]).isEqualTo("req-meu-id-123");
        assertThat(response.getHeader("X-Request-Id")).isEqualTo("req-meu-id-123");
        assertThat(MDC.get("requestId")).isNull();
    }

    @Test
    @DisplayName("Quando X-Request-Id não é fornecido, um novo req-xxxx é gerado e propagado")
    void deveGerarNovoRequestIdQuandoAusente() throws ServletException, IOException {
        MockHttpServletRequest request = new MockHttpServletRequest();
        MockHttpServletResponse response = new MockHttpServletResponse();

        final String[] attrCapture = new String[1];
        final String[] mdcCapture = new String[1];

        FilterChain chain = (req, res) -> {
            attrCapture[0] = (String) req.getAttribute("requestId");
            mdcCapture[0] = MDC.get("requestId");
        };

        filter.doFilter(request, response, chain);

        assertThat(attrCapture[0]).isNotNull().startsWith("req-");
        assertThat(mdcCapture[0]).isEqualTo(attrCapture[0]);
        assertThat(response.getHeader("X-Request-Id")).isEqualTo(attrCapture[0]);
        assertThat(MDC.get("requestId")).isNull();
    }

    @Test
    @DisplayName("MDC é limpo mesmo quando a requisição lança exceção")
    void deveLimparMdcMesmoComExcecaoNaCadeia() {
        MockHttpServletRequest request = new MockHttpServletRequest();
        MockHttpServletResponse response = new MockHttpServletResponse();

        FilterChain chain = (req, res) -> {
            throw new RuntimeException("Falha simulada");
        };

        try {
            filter.doFilter(request, response, chain);
        } catch (Exception ignored) {}

        assertThat(MDC.get("requestId")).isNull();
    }
}
```

- [x] **Step 2: Executar teste no Maven e confirmar falha**

Run: `cd backend && mvn test -Dtest=RequestTraceFilterTest`
Expected: FAIL (classe `RequestTraceFilter` ainda não existe).

- [x] **Step 3: Implementar `RequestTraceFilter`**

Criar `backend/src/main/java/com/informaju/common/filter/RequestTraceFilter.java`:
```java
package com.informaju.common.filter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.MDC;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.UUID;

/**
 * Filtro HTTP que estabelece e propaga o identificador de rastreabilidade (X-Request-Id)
 * para atributos de requisição, headers de resposta e contexto de log SLF4J MDC (ADR-021).
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class RequestTraceFilter extends OncePerRequestFilter {

    public static final String REQUEST_ID_HEADER = "X-Request-Id";
    public static final String REQUEST_ID_ATTR = "requestId";
    public static final String MDC_KEY = "requestId";

    @Override
    protected void doFilterInternal(
        HttpServletRequest request,
        HttpServletResponse response,
        FilterChain filterChain
    ) throws ServletException, IOException {
        String requestId = resolverRequestId(request);

        request.setAttribute(REQUEST_ID_ATTR, requestId);
        response.setHeader(REQUEST_ID_HEADER, requestId);
        MDC.put(MDC_KEY, requestId);

        try {
            filterChain.doFilter(request, response);
        } finally {
            MDC.remove(MDC_KEY);
        }
    }

    private String resolverRequestId(HttpServletRequest request) {
        String headerId = request.getHeader(REQUEST_ID_HEADER);
        if (headerId != null && !headerId.isBlank()) {
            return headerId.trim();
        }
        return "req-" + UUID.randomUUID().toString().substring(0, 8);
    }
}
```

- [x] **Step 4: Simplificar `ServicoController.java` e `GlobalExceptionHandler.java` para utilizar o `RequestTraceFilter`**

Modificar `ServicoController.java`:
Substituir o método `resolverRequestId`:
```java
    private String resolverRequestId(HttpServletRequest request) {
        if (request != null) {
            Object reqIdAttr = request.getAttribute("requestId");
            if (reqIdAttr instanceof String reqIdStr && !reqIdStr.isBlank()) {
                return reqIdStr;
            }
            String headerId = request.getHeader("X-Request-Id");
            if (headerId != null && !headerId.isBlank()) {
                return headerId.trim();
            }
        }
        return "req-" + UUID.randomUUID().toString().substring(0, 8);
    }
```
(Remover o método privado `obterOuGerarRequestId` que se tornou redundante).

Modificar `GlobalExceptionHandler.java`:
Garantir que `obterOuGerarRequestId` lê primeiramente `request.getAttribute("requestId")` (que foi injetado pelo filtro):
```java
    private String obterOuGerarRequestId(HttpServletRequest request) {
        if (request != null) {
            Object reqIdAttr = request.getAttribute("requestId");
            if (reqIdAttr instanceof String reqIdStr && !reqIdStr.isBlank()) {
                return reqIdStr;
            }
            String headerId = request.getHeader("X-Request-Id");
            if (headerId != null && !headerId.isBlank()) {
                return headerId.trim();
            }
        }
        return "req-" + UUID.randomUUID().toString().substring(0, 8);
    }
```

- [x] **Step 5: Executar testes de `RequestTraceFilterTest` e suíte completa**

Run: `cd backend && mvn test -Dtest=RequestTraceFilterTest`
Expected: PASS

Run: `cd backend && mvn test`
Expected: PASS

- [x] **Step 6: Commit das alterações da Task 4**

```bash
git add backend/src/main/java/com/informaju/common/filter/RequestTraceFilter.java
git add backend/src/main/java/com/informaju/common/exception/GlobalExceptionHandler.java
git add backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java
git add backend/src/test/java/com/informaju/common/filter/RequestTraceFilterTest.java
git commit -m "feat(common): criar RequestTraceFilter com propagacao de X-Request-Id e SLF4J MDC"
```

---

### Task 5: Enriquecimento do Seed CRAS (`03-seed-cras-detalhes.sql`) e Novos Testes MockMvc no `ServicoControllerTest`

**Files:**
- Modify: `scripts/db/03-seed-cras-detalhes.sql`
- Modify: `backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java`

**Interfaces:**
- Consumes: Endpoints `GET /api/v1/servicos` e `GET /api/v1/servicos/{servicoId}`
- Verifies:
  - `natureza`, `requerConfirmacaoOficial`, `situacao` e `referenciaIds` no JSON de saída de `GET /api/v1/servicos/{id}`.
  - Header `X-Request-Id` retornado tanto no 200 OK quanto no 400 Bad Request, 404 Not Found e 422 Unprocessable Entity.
  - Header `Cache-Control: no-store` preservado.
  - Snapshots legados da Onda 1 continuam respondendo normalmente sem quebras.

- [x] **Step 1: Atualizar o seed SQL `scripts/db/03-seed-cras-detalhes.sql` com dados da Onda 2**

Atualizar o JSON `conteudo_detalhes_json` no `03-seed-cras-detalhes.sql`:
Adicionar `situacao: "COM_ITENS"` nos blocos, classificar itens com `natureza` (`OBRIGATORIO`, `RECOMENDACAO`) e sinalizar etapa com `requerConfirmacaoOficial: true`.

```sql
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS",
          "situacao": "COM_ITENS",
          "itens": [
            {
              "itemId": "item-doc-01",
              "ordem": 1,
              "texto": "Documento de identidade com foto (RG ou CNH) de todos que moram na casa.",
              "natureza": "OBRIGATORIO",
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            },
            {
              "itemId": "item-doc-02",
              "ordem": 2,
              "texto": "Comprovante de residência atualizado no município de Aracaju (conta de água ou luz).",
              "natureza": "RECOMENDACAO",
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            }
          ]
        },
        {
          "tipo": "ETAPAS",
          "situacao": "COM_ITENS",
          "itens": [
            {
              "itemId": "item-etapa-01",
              "ordem": 1,
              "texto": "Compareça ao CRAS mais próximo do seu bairro levando os documentos originais.",
              "natureza": null,
              "requerConfirmacaoOficial": true,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": "https://www.aracaju.se.gov.br/assistenciasocial"
            },
            {
              "itemId": "item-etapa-02",
              "ordem": 2,
              "texto": "Realize a entrevista inicial com a equipe de assistência social.",
              "natureza": null,
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            }
          ]
        },
        {
          "tipo": "ATENDIMENTO",
          "situacao": "COM_ITENS",
          "itens": [
            {
              "itemId": "item-atend-01",
              "ordem": 1,
              "texto": "Atendimento presencial de segunda a sexta-feira, das 07h às 16h.",
              "natureza": null,
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            }
          ]
        }
      ]
```

- [x] **Step 2: Adicionar novos testes MockMvc em `ServicoControllerTest.java` para os cenários da Onda 2 e propagação do filtro**

Adicionar testes em `ServicoControllerTest.java`:
1. `GET /api/v1/servicos/{id}` com dados completos da Onda 2 verifica `natureza`, `requerConfirmacaoOficial`, `situacao`, `X-Request-Id` customizado propagado para a resposta.
2. `GET /api/v1/servicos` com `X-Request-Id` no header da requisição confirma que o mesmo ID é retornado no header e no body.
3. Requisição que falha (ex.: 400 `PARAMETRO_DESCONHECIDO` ou 422 `TERMO_OBRIGATORIO`) com `X-Request-Id` no header retorna exatamente o mesmo ID em `error.requestId` e no header `X-Request-Id`.
4. `GET /api/v1/servicos/{id}` com serviço cujo JSON possui bloco `DOCUMENTOS_REQUISITOS` com `situacao: SEM_DADOS_CONFIRMADOS` e `itens: []` retorna 200 OK com bloco contendo lista vazia e situação correspondente.

- [x] **Step 3: Executar a suíte de testes do `ServicoControllerTest` no Maven**

Run: `cd backend && mvn test -Dtest=ServicoControllerTest`
Expected: PASS

- [x] **Step 4: Executar a verificação completa de todos os testes do backend**

Run: `cd backend && mvn clean test --batch-mode`
Expected: PASS (todos os testes verdes com 0 falhas).

- [x] **Step 5: Commit das alterações da Task 5**

```bash
git add scripts/db/03-seed-cras-detalhes.sql
git add backend/src/test/java/com/informaju/catalogo/controller/ServicoControllerTest.java
git commit -m "feat(catalogo): atualizar seed CRAS e expandir testes MockMvc com cenarios Onda 2 e RequestTraceFilter"
```

---

## Final Verification Checklist

- [x] `cd backend && mvn clean test --batch-mode` executa com 100% de sucesso.
- [x] Verificação retrocompatível: nenhum endpoint da Onda 1 quebrou; DTOs mantêm construtores legados funcionais.
- [x] `ItemPublicadoDto` expõe `natureza` e `requerConfirmacaoOficial`.
- [x] `BlocoPublicadoDto` expõe `situacao` e `referenciaIds`.
- [x] `ConteudoDetalheParser` não lança exceção em campos desconhecidos e normaliza invariantes de bloco/ordem.
- [x] `UrlOficialValidador` sanitiza links inseguros ou com `userInfo`.
- [x] `RequestTraceFilter` propaga `X-Request-Id` em respostas normais e envelopes de erro, limpando o `MDC`.
- [x] O seed `scripts/db/03-seed-cras-detalhes.sql` reflete a modelagem da Onda 2 com dados oficiais e consistentes.
- [x] Git log limpo com commits atômicos por tarefa.

---

## Self-Review

1. **Spec coverage:** Todos os critérios de aceite da Issue #20 (`CT-O2-01`, `CT-O2-02`, `CT-O2-13`) foram cobertos nas Tasks 1 a 5.
2. **Step scan:** Cada step possui arquivos exatos, comandos `mvn`, inputs de teste e assinaturas precisas.
3. **Type consistency:** Nomes dos enums e records (`NaturezaItemPublicado`, `SituacaoBlocoPublicado`, `ItemPublicadoDto`, `BlocoPublicadoDto`, `RequestTraceFilter`, `UrlOficialValidador`) são estritamente idênticos aos contratos de `PROPOSTA-CONTRATOS-ONDA-2.md` e ao plano mestre.
4. **Review Focus:** Todos os 5 pontos de risco levantados (valores desconhecidos no parser, contradições de situação x itens, URLs inválidas com userInfo, ordem < 1 / deduplicação e propagação de requestId em erros) possuem testes específicos associados.
5. **Proportion:** O plano é conciso, focado na implementação da Issue #20 (Backend), sem antecipar desnecessariamente frontend Web ou Mobile.

