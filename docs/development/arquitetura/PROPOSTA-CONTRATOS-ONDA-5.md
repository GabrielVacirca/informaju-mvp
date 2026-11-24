# Proposta de Contratos da Onda 5: Compreender e Explorar — Linguagem Simples e Categorias (Release 4 / Fechamento do MVP)

**Versão:** 1.0.0  
**Data:** 24/11/2026  
**Status:** Especificação de contratos retrocompatíveis para a última onda do MVP (`MVP-12` e `MVP-13`)  
**Features cobertas:** `MVP-12` (Receber orientação em linguagem simples) e `MVP-13` (Explorar serviços por categoria)  
**Decisões de referência:** ADR-017, ADR-021, ADR-024, ADR-029 (Google Gemini API com salvaguarda anti-alucinação e fallback resiliente)

---

## 1. Visão Geral e Objetivos

A **Onda 5 (Release 4)** encerra o escopo funcional aprovado do MVP na `BASELINE-DE-DESENVOLVIMENTO.md`, entregando duas capacidades complementares voltadas à autonomia da pessoa com 50 anos ou mais:

1. **Explorar Serviços por Categoria (`MVP-13`):**
   - Muitos cidadãos não conhecem o nome do serviço público nem sabem qual termo digitar na busca.
   - O catálogo passa a expor categorias compreensíveis e navegáveis (ex.: *Saúde*, *Assistência Social e Benefícios*, *Transporte e Mobilidade*, *Impostos e Isenções*, *Direitos e Proteção*, *Convivência e Cidade*).
   - A seleção de uma categoria conduz diretamente aos serviços publicados daquela área, podendo ser combinada opcionalmente com busca por palavra-chave e permitindo voltar ou limpar o filtro sem perder o contexto.
2. **Receber Orientação em Linguagem Simples (`MVP-12`):**
   - Na tela de detalhes de qualquer serviço publicado, o cidadão pode acionar sob demanda uma explicação simplificada em linguagem cidadã (sem jargões técnicos ou burocráticos).
   - A simplificação é gerada exclusivamente a partir dos dados oficiais publicados daquele serviço no banco de dados (nome, explicação, aplicabilidade, limites, documentos, etapas, atendimento e fontes), preservando condições, limites e exceções relevantes.
   - O sistema distingue visual e semanticamente a orientação simplificada da fonte oficial, mantém acesso direto às fontes originais e oferece fallback estruturado determinístico caso a API Gemini esteja indisponível, sem chave ou em limite de cota (HTTP 429).

---

## 2. Evolução do Modelo de Dados e Catálogo por Categorias (`MVP-13`)

### 2.1. Evolução da Tabela `servicos` (Idempotente / Retrocompatível)

Novo script SQL `scripts/db/05-add-categorias-servicos.sql`:

- Adiciona colunas retrocompatíveis na tabela `servicos`:
  - `categoria_slug VARCHAR(64)`
  - `categoria_nome VARCHAR(128)`
  - `categoria_descricao TEXT`
- Cria índice B-tree:
  - `CREATE INDEX IF NOT EXISTS idx_servicos_categoria_slug ON servicos (categoria_slug);`
- Atualiza os 12 serviços publicados do catálogo inicial de Aracaju nas 6 categorias cidadãs:
  1. `saude` — **Saúde** (*Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde*)
  2. `assistencia-social` — **Assistência Social e Benefícios** (*CRAS, CadÚnico e apoio para famílias e idosos*)
  3. `transporte-mobilidade` — **Transporte e Mobilidade** (*Passe livre, cartão de estacionamento e gratuidade no transporte*)
  4. `impostos-financas` — **Impostos e Isenções** (*Isenção de IPTU e benefícios fiscais para aposentados e idosos*)
  5. `direitos-protecao` — **Direitos e Proteção** (*Orientação jurídica, CREAS e defesa dos direitos da pessoa idosa*)
  6. `convivencia-cidade` — **Convivência e Cidade** (*Atividades culturais, inclusão digital e zeladoria urbana*)

### 2.2. Novo Endpoint: `GET /api/v1/categorias`

Retorna a lista de categorias que possuem ao menos um serviço publicado, ordenadas alfabeticamente por `nome`.

#### Response Body (HTTP 200 OK — `Cache-Control: no-store`)
```json
{
  "success": true,
  "data": {
    "categorias": [
      {
        "slug": "assistencia-social",
        "nome": "Assistência Social e Benefícios",
        "descricao": "CRAS, CadÚnico e apoio para famílias e idosos",
        "totalServicos": 2
      },
      {
        "slug": "saude",
        "nome": "Saúde",
        "descricao": "Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde",
        "totalServicos": 3
      }
    ]
  }
}
```

### 2.3. Evolução Retrocompatível de `GET /api/v1/servicos`

- Novo query param opcional permitido: `categoria` (valor = `categoria_slug`, normalizado em lowercase/trim, máximo 64 caracteres, apenas `[a-z0-9-]`).
- `PARAMETROS_PERMITIDOS_BUSCA` passa a aceitar: `{"termo", "categoria", "pagina", "tamanhoPagina"}`.
- **Regra de validação retrocompatível:**
  - Se `categoria` estiver **ausente/vazia** e `termo` estiver **ausente/vazio**: mantém exatamente o comportamento ADR-021 (`HTTP 422 TERMO_OBRIGATORIO` ou `TERMO_VAZIO`).
  - Se `categoria` estiver **presente e válida** e `termo` estiver **ausente**: retorna todos os serviços publicados daquela categoria, paginados e ordenados por nome.
  - Se `categoria` e `termo` estiverem **ambos presentes**: filtra por categoria e aplica busca textual `pg_trgm` sobre o recorte da categoria.
  - Se `categoria` tiver formato inválido (caracteres inválidos ou > 64 chars): retorna `HTTP 400 PARAMETRO_INVALIDO`.
  - Se `categoria` tiver formato válido mas não corresponder a nenhum serviço publicado: retorna `HTTP 200 OK` com `items: []` e `meta.situacao: "SEM_RESULTADOS"`.

### 2.4. Extensão Retrocompatível dos DTOs de Serviço

`ResumoServicoDto` e `DetalheServicoDto` recebem os campos opcionais (nulos se um registro legado não tiver categoria):

```json
{
  "categoriaSlug": "saude",
  "categoriaNome": "Saúde"
}
```

---

## 3. Contrato do Endpoint de Orientação em Linguagem Simples (`MVP-12`)

### Endpoint
`POST /api/v1/servicos/{servicoId}/linguagem-simples`

> **Por que `POST` e não `GET`?** Aciona modelo generativo externo (Gemini) sob demanda do usuário. Usar `POST` com `Cache-Control: no-store` impede acionamento acidental por prefetch de navegador ou crawlers que consumiriam cota de IA sem intenção do cidadão, mantendo simetria com `POST /api/v1/servicos/busca-necessidade`.

### Headers
- `X-Request-Id: <uuid-opcional>` (preservado em log/MDC)

### Request Body
Não exige corpo (body opcional/vazio). Se `servicoId` for inválido (`HTTP 400`) ou inexistente no catálogo publicado (`HTTP 404`), aplica exatamente os mesmos códigos de erro do `GET /api/v1/servicos/{servicoId}` (ADR-021).

### Response Body de Sucesso (HTTP 200 OK — `Cache-Control: no-store`)
```json
{
  "success": true,
  "data": {
    "servicoId": "srv-farmacia-basica-01",
    "servicoNome": "Retirada de Medicamentos na Farmácia Básica",
    "resumoSimples": "Você pode pegar remédios de graça para pressão, diabetes e outras doenças comuns na farmácia do posto de saúde (UBS) do seu bairro.",
    "paraQuemServe": "Para moradores de Aracaju que tenham receita médica válida do SUS.",
    "passosPrincipais": [
      "Passe por consulta médica e pegue a receita do SUS.",
      "Vá à farmácia da UBS levando sua receita e documentos.",
      "Retire os remédios disponíveis no balcão."
    ],
    "documentosPrincipais": [
      "Documento oficial com foto e CPF",
      "Cartão Nacional de Saúde (Cartão do SUS)",
      "Receita médica dentro do prazo de validade"
    ],
    "pontosDeAtencao": [
      "A entrega depende da disponibilidade do remédio no estoque da unidade.",
      "O InformAju não substitui a Secretaria Municipal da Saúde; confirme sempre na UBS."
    ],
    "fontesOficiais": [
      {
        "referenciaId": "ref-sms-farmacia",
        "titulo": "Prefeitura de Aracaju — Assistência Farmacêutica",
        "orgaoNome": "Secretaria Municipal da Saúde (SMS)",
        "urlOficial": "https://www.aracaju.se.gov.br/saude/"
      }
    ],
    "avisoTransparencia": "Esta explicação foi simplificada com apoio de inteligência artificial a partir das informações oficiais cadastradas. Ela não substitui a fonte oficial nem garante direito ao serviço.",
    "origem": "GEMINI_AI"
  }
}
```

### Fallback Resiliente Determinístico (`origem: "FALLBACK_ESTRUTURADO"`)
Quando a chave `GEMINI_API_KEY` não estiver configurada, houver timeout, erro de rede ou HTTP 429 da API Gemini:
- O backend **nunca falha a tela do usuário**.
- Constrói deterministicamente o `OrientacaoLinguagemSimplesResponse` a partir dos próprios campos e blocos publicados do serviço no banco (`explicacao`, `aplicabilidadeDescricao`, `limitesOrientacao`, itens de `DOCUMENTOS_REQUISITOS`, `ETAPAS_PROXIMOS_PASSOS` e `fontesOficiais`), retornando `HTTP 200 OK` com:
  - `origem: "FALLBACK_ESTRUTURADO"`
  - `avisoTransparencia: "Esta explicação resumida foi montada diretamente a partir das informações oficiais cadastradas no InformAju. Ela não substitui o órgão público responsável."`

---

## 4. Salvaguardas Anti-Alucinação e Governança (`MVP-12` / ADR-029)

1. **Fonte Única de Verdade (Contexto Fechado):** O prompt enviado ao Gemini recebe exclusivamente o registro publicado do `servicoId` solicitado (nome, explicação, aplicabilidade, limites e blocos confirmados).
2. **Proibição de Invenção:** A instrução de sistema proíbe inventar documentos, valores, prazos, endereços, telefones ou garantias de direito que não constem no registro oficial enviado.
3. **Preservação de Limites e Exceções:** `pontosDeAtencao` preserva obrigatoriamente `limitesOrientacao` e eventuais alertas de verificação de fonte (ADR-017).
4. **Fontes Oficiais Nunca Geradas pela IA:** O array `fontesOficiais` da resposta é preenchido **100% pelo backend** diretamente dos dados publicados no banco (com URLs já sanitizadas por `UrlOficialValidador`), nunca confiado à saída do modelo.
5. **Sanitização de Saída:** Todo texto retornado pelo modelo passa por sanitização defensiva contra tags HTML (`<script>`, `<style>`, etc.) antes de chegar aos clientes Web e Mobile.

---

## 5. Matriz de Critérios de Aceite da Onda 5 (`CT-O5-01` a `CT-O5-12`)

| Código | Camada | Critério Verificável |
| :--- | :---: | :--- |
| `CT-O5-01` | Backend | `GET /api/v1/categorias` retorna lista ordenada de categorias com serviços publicados e `totalServicos > 0`. |
| `CT-O5-02` | Backend | `GET /api/v1/servicos?categoria=saude` funciona sem `termo` e retorna apenas serviços da categoria; combinar `termo` + `categoria` aplica ambos os filtros. |
| `CT-O5-03` | Backend | `GET /api/v1/servicos` sem `termo` e sem `categoria` preserva exatamente `HTTP 422 TERMO_OBRIGATORIO` (retrocompatibilidade ADR-021). |
| `CT-O5-04` | Backend | `POST /api/v1/servicos/{id}/linguagem-simples` retorna `origem: "GEMINI_AI"` quando o Gemini responde JSON válido, com `fontesOficiais` preenchidas diretamente do banco. |
| `CT-O5-05` | Backend | Em falha/timeout/429 ou ausência de chave Gemini, `POST /api/v1/servicos/{id}/linguagem-simples` retorna `HTTP 200` com `origem: "FALLBACK_ESTRUTURADO"` sem quebrar a experiência. |
| `CT-O5-06` | Backend | `POST /api/v1/servicos/{id}/linguagem-simples` retorna `HTTP 404` para serviço inexistente e `HTTP 400` para ID inválido, preservando ADR-021. |
| `CT-O5-07` | Web | Página inicial exibe categorias navegáveis (`alvos >= 48px`, `aria-pressed`), filtra serviços por categoria e permite limpar/trocar categoria sem perder contexto. |
| `CT-O5-08` | Web | Tela de detalhes oferece botão *"Explicar em linguagem mais simples"*, exibe estado `aria-busy`, resumo estruturado, `pontosDeAtencao`, `fontesOficiais` e aviso explícito de distinção da fonte oficial. |
| `CT-O5-09` | Mobile | Tela de busca exibe categorias navegáveis (`alvos >= 56dp`, `Semantics(selected)`), filtra serviços por categoria e preserva filtro ao abrir detalhes e voltar. |
| `CT-O5-10` | Mobile | Tela de detalhes oferece botão *"Explicar em linguagem mais simples"* (56dp), exibe orientação simplificada acessível em `320dp @ 200%` com `meetsGuideline` e links reais para fontes oficiais. |
| `CT-O5-11` | Cross | Todas as 4 suítes automatizadas (Maven, Vitest + build, Flutter analyze + test, Node CI) permanecem 100% verdes. |
| `CT-O5-12` | Cross | Nenhuma informação inventada: orientação simplificada mantém distinção clara da fonte oficial e funciona mesmo sem `GEMINI_API_KEY`. |
