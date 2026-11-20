# Proposta de Contratos da Onda 4: Acessibilidade e Descoberta por Necessidade (Release 3)

**Versão:** 1.0.0  
**Data:** 20/11/2026  
**Status:** Aprovado e implementado no Backend (Issue #39 / PR #42); vigente para consumo no Frontend Web (Issue #40) e Mobile (Issue #41)  
**Features cobertas:** `MVP-09` (Data de Atualização), `MVP-10` (Ajustar Tamanho do Texto), `MVP-11` (`F01` — Encontrar Serviço a partir da Necessidade / Descoberta com IA)  
**Decisões de referência:** ADR-016, ADR-017, ADR-021, ADR-024, ADR-029 (Google Gemini API via Free Tier / Spring AI)  

---

## 1. Visão Geral e Objetivos

A **Onda 4 (Release 3)** tem dois objetivos fundamentais voltados à pessoa idosa (50+) e à integridade das informações públicas:
1. **Ergonomia e Confiabilidade da Leitura (`MVP-09` e `MVP-10`):**
   - Transparência sobre a idade da informação: exibir de forma acolhedora a data da última conferência oficial, sem jargões ou cálculos complexos, e mantendo o aviso de falha na fonte (ADR-017).
   - Ajuste de tamanho de texto sob demanda (zoom tipográfico A- / A+) diretamente na interface, permitindo conforto visual sem quebrar o layout nem exigir que o usuário domine as configurações de acessibilidade do sistema operacional ou do navegador.
2. **Descoberta por Necessidade com Apoio de IA (`MVP-11` / `F01`):**
   - Muitas pessoas idosas não sabem o nome formal do serviço público (ex: procuram por "remédio de pressão de graça", "passe livre de ônibus", "vaga de idoso", "ajuda financeira"), mas conhecem perfeitamente sua necessidade cotidiana.
   - O endpoint de busca por necessidade interpreta o relato em linguagem comum usando a API Google Gemini (`gemini-2.5-flash` — ADR-029) e **mapeia com exclusividade** para os serviços reais do catálogo cadastrado no banco, com instrução estrita anti-alucinação.
   - O sistema oferece fallback resiliente para a busca textual existente (`pg_trgm`) caso a API esteja temporariamente indisponível ou a cota gratuita atinja o limite.

---

## 2. Contrato do Endpoint de Busca por Necessidade (`MVP-11` / `F01`)

### Endpoint
`POST /api/v1/servicos/busca-necessidade`

### Headers
- `Content-Type: application/json`
- `X-Request-Id: <uuid-opcional>` (preservado e registrado em log/MDC)

### Request Body
```json
{
  "descricaoNecessidade": "Minha mãe tem 68 anos e precisa de remédios para pressão e diabetes todo mês, onde podemos pegar sem pagar nada?"
}
```

#### Regras de Validação do Request:
- `descricaoNecessidade`: Obrigatória, texto com no mínimo 3 caracteres e no máximo 500 caracteres.
- Tratamento defensivo: Espaços em excesso e quebras de linha são normalizados antes do envio à IA.
- Se o campo for nulo ou vazio: Retorna HTTP 400 (`Bad Request`) com mensagem orientadora em linguagem simples.

### Response Body de Sucesso (HTTP 200 OK)
```json
{
  "success": true,
  "data": {
    "termoOriginal": "Minha mãe tem 68 anos e precisa de remédios para pressão e diabetes todo mês, onde podemos pegar sem pagar nada?",
    "termoInterpretado": "medicamentos gratuitos para idosos e hipertensão",
    "orientacaoGeral": "Pessoas com 60 anos ou mais podem retirar medicamentos para hipertensão e diabetes gratuitamente nas farmácias das Unidades Básicas de Saúde (UBS) de Aracaju.",
    "servicosRecomendados": [
      {
        "id": "srv-farmacia-basica-01",
        "nome": "Retirada de Medicamentos na Farmácia Básica",
        "explicacaoBreve": "Dispensação gratuita de remédios essenciais para pressão, diabetes, colesterol e dores nas farmácias das UBS de Aracaju.",
        "orgaoNome": "Secretaria Municipal da Saúde (SMS)",
        "orgaoEsfera": "MUNICIPAL",
        "motivoRecomendacao": "Fornece os medicamentos de uso contínuo prescritos pelo médico do SUS sem nenhum custo."
      }
    ],
    "avisoTransparencia": "Esta orientação foi sugerida com apoio de inteligência artificial para auxiliar sua localização. O InformAju não substitui os órgãos públicos. Confirme sempre as condições oficiais nos canais de atendimento.",
    "origem": "GEMINI_AI"
  }
}
```

### Response Body de Fallback Resiliente (HTTP 200 OK)
Caso a API da Google Gemini esteja sem chave configurada, atinja limite de requisições por minuto (HTTP 429), apresente timeout (> 5 segundos) ou falhe na comunicação, o backend **não quebra a tela do usuário** e realiza fallback automático para a busca por trigram (`pg_trgm`), retornando:
```json
{
  "success": true,
  "data": {
    "termoOriginal": "remédio de pressão",
    "termoInterpretado": "remédio de pressão",
    "orientacaoGeral": "Encontramos serviços relacionados à sua busca no catálogo municipal de Aracaju.",
    "servicosRecomendados": [
      {
        "id": "srv-farmacia-basica-01",
        "nome": "Retirada de Medicamentos na Farmácia Básica",
        "explicacaoBreve": "Dispensação gratuita de remédios essenciais para pressão, diabetes, colesterol e dores nas farmácias das UBS de Aracaju.",
        "orgaoNome": "Secretaria Municipal da Saúde (SMS)",
        "orgaoEsfera": "MUNICIPAL",
        "motivoRecomendacao": "Serviço relacionado aos termos informados na pesquisa."
      }
    ],
    "avisoTransparencia": "A busca foi realizada pelo catálogo oficial de serviços de Aracaju.",
    "origem": "FALLBACK_TEXTUAL"
  }
}
```

---

## 3. Salvaguardas Anti-Alucinação e Rastreabilidade (`RN-06` e ADR-029)

1. **Contexto Fechado de Catálogo:**
   - O prompt do sistema enviado à API Gemini contém a lista de todos os serviços publicados existentes no banco (IDs, nomes e explicações breves).
   - A instrução do sistema proíbe categoricamente inventar serviços, endereços, links ou órgãos inexistentes.
   - O modelo deve retornar exclusivamente uma estrutura JSON restrita com os IDs dos serviços sugeridos e uma breve explicação acolhedora.
2. **Validação Estrita de IDs pelo Backend:**
   - O backend faz o parse do JSON da IA e verifica se cada ID retornado existe de fato no banco de dados local.
   - IDs não encontrados são sumariamente descartados.
   - Se nenhum ID for válido, o sistema aciona o fallback para busca por similaridade textual.
3. **Isolamento de Credenciais:**
   - A chave de API (`GEMINI_API_KEY`) reside estritamente no ambiente do servidor backend (variável de ambiente) e **nunca** é exposta aos clientes Web ou Mobile.

---

## 4. Evolução do Contrato de Data de Atualização (`MVP-09`)

Os DTOs `ServicoResumoDto` e `ServicoDetalheDto` do endpoint `GET /api/v1/servicos` e `GET /api/v1/servicos/{servicoId}` recebem campos opcionais de auditoria temporal formatada:

```json
{
  "publicadaEm": "2026-10-20T14:00:00Z",
  "dataAtualizacaoFormatada": "20 de outubro de 2026",
  "diasDesdeAtualizacao": 28,
  "rotuloAtualizacao": "Atualizado recentemente",
  "avisoDesatualizacao": null
}
```

- `dataAtualizacaoFormatada`: Data por extenso em português claro (`dd 'de' MMMM 'de' yyyy`).
- `rotuloAtualizacao`: Classificação textual calma:
  - $\le 90$ dias: `"Atualizado recentemente"`
  - $> 90$ e $\le 180$ dias: `"Informação verificada"`
  - $> 180$ dias: `"Recomendamos confirmar com o órgão"`
- `avisoDesatualizacao`: Preserva o alerta de falha de coleta oficial aprovado no ADR-017 quando a última verificação tiver falhado.

---

## 5. Especificação de Acessibilidade de Texto (`MVP-10`)

### Controles de Zoom Tipográfico no Frontend Web e Mobile:
1. Três estados de escala tipográfica:
   - **Padrão:** `100%` (tamanho base 16px / rem padrão)
   - **Grande:** `125%` (tamanho base 20px)
   - **Muito Grande:** `150%` (tamanho base 24px)
2. **Persistência de Preferência:**
   - Web: Salvo em `localStorage.getItem('informaju_tamanho_fonte')`.
   - Mobile: Salvo em `shared_preferences` (`informaju_escala_fonte`).
3. **Resiliência de Layout:**
   - O layout não pode sofrer quebra de caixa nem sobreposição de elementos em viewport estreito de `320px` combinado com escala de `150%` ou zoom de SO a `200%` (`meetsGuideline`).
   - Botões de ajuste `A-` e `A+` com área de toque mínima de `48px` no Web e `56dp` no Mobile.
