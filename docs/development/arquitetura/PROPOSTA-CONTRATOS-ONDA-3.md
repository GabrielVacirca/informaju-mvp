# Proposta: Evolução de Contratos e Especificação da Onda 3

**Versão:** 0.1.0  
**Status:** Aprovado por Gabriel Vacirca para planejamento e execução da Onda 3 na branch `main` em 13/11/2026 (Milestone `Onda 3 - Acessar o Atendimento`)  
**Data:** 13/11/2026  
**Base:** `InformAju_Roadmap_do_Produto_v1.0.docx` (Release 2: `F09`, `F10`), `BASELINE-DE-DESENVOLVIMENTO.md` (§6 — Onda 3), `BACKLOG-E-CRITERIOS-DE-ACEITE.md` (MVP-07, MVP-08), `REQUISITOS-DE-QUALIDADE-E-REGRAS-DE-NEGOCIO.md` (RN-05 e RN-06), `PROPOSTA-CONTRATOS-ONDA-2.md` (v0.1.1) e `PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md` (ADR-021).

---

## 1. Objetivo e Alcance

A Onda 1 entregou a base de consulta (`F02`, `F04`, `F07`) e a Onda 2 consolidou a preparação e compartilhamento (`F05`, `F06`, `F13`), fechando a **Release 1** do Roadmap do InformAju.

Esta especificação define os contratos de dados retrocompatíveis, as regras de negócio e os critérios de aceitação para a **Onda 3 — Acessar o Atendimento**, que inaugura a **Release 2 ("Orientação e Acesso")**:

1. **F09 / MVP-07 — Localizar canal ou local de atendimento:**
   - Apresentar canal presencial, digital ou telefônico quando a fonte oficial fornecer essa informação.
   - Distinguir de forma visual e semântica canais físicos de digitais para o público 50+.
   - Respeitar a regra **RN-06**: endereços, links e telefones só podem ser exibidos quando vinculados a uma fonte confirmada (zero alucinação ou suposição de contatos).
2. **F10 / MVP-08 — Consultar horário e forma de atendimento / agendamento:**
   - Informar horários de atendimento, dias da semana e modalidades operacionais confirmadas.
   - Indicar com clareza a forma de atendimento: se **exige agendamento prévio** ou se é por **ordem de chegada / demanda espontânea**.
   - Orientar a confirmação no canal oficial em caso de possíveis alterações ou feriados.
3. **Consistência de Ausência Conhecida (RN-05):**
   - Evoluir a seção *"Onde buscar atendimento?"* para que ela passe a ser **sempre exibida** na interface (Web e Mobile), apresentando cartão neutro acolhedor quando a fonte oficial não detalhar canais ou locais confirmados, sem inventar dados.

**Fora de escopo nesta Onda:**
- Destaque dedicado de data de atualização com política temporal e botão próprio de tamanho de texto (Onda 4 — MVP-09 e MVP-10).
- Interpretação de necessidade em linguagem natural com apoio de IA (Onda 4 — MVP-11 / F01).
- Orientação em linguagem simples via IA e navegação por categorias (Onda 5 — MVP-12 e MVP-13).

---

## 2. Regra de Evolução Retrocompatível (ADR-021)

Seguindo as diretrizes aprovadas de arquitetura:
1. O endpoint público continua sendo `GET /api/v1/servicos/{servicoId}`, preservando envelope JSON (`data`, `meta`, `error`), cache HTTP e rastreabilidade com `X-Request-Id` / SLF4J `MDC`.
2. Extensões no DTO `ItemPublicadoDto` e nos modelos de cliente adicionam campos opcionais; snapshots antigos sem os novos atributos continuam sendo desserializados com valores padrão seguros (`null` ou `false`).
3. O tipo de bloco `ATENDIMENTO` de `TipoBlocoPublicado` é reutilizado e enriquecido sem quebrar o consumo de `DOCUMENTOS_REQUISITOS` e `ETAPAS`.

---

## 3. Evolução do Contrato `GET /api/v1/servicos/{servicoId}`

### 3.1 Novos Enums e Tipos

#### `CanalTipo` (Java / TypeScript / Dart)
Classifica a modalidade do canal de atendimento (MVP-07, Critério 2):
- `PRESENCIAL`: atendimento físico em unidade, posto ou órgão (exige endereço ou descrição do local).
- `DIGITAL`: atendimento por portal web, aplicativo oficial ou plataforma online (exige link seguro HTTP/HTTPS).
- `TELEFONICO`: atendimento por central telefônica, telefone fixo ou canal de voz oficial (exige número sanitizado).
- `null`: item de atendimento textual geral sem classificação de canal.

### 3.2 Extensão em `ItemPublicadoDto`

| Campo | Tipo | Obrigatoriedade no JSON | Padrão se ausente | Semântica na Onda 3 |
|---|---|---|---|---|
| `itemId` | `string` | Obrigatório | — | Identificador estável do item publicado. |
| `ordem` | `integer >= 1` | Obrigatório | — | Ordem de exibição do canal no bloco. |
| `texto` | `string` | Obrigatório | — | Descrição legível do canal ou orientação de atendimento. |
| `natureza` | `NaturezaItemPublicado \| null` | Opcional | `null` | Mantido (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`). |
| `requerConfirmacaoOficial` | `boolean` | Opcional | `false` | Indica se o canal/horário requer confirmação prévia oficial. |
| `referenciaIds` | `string[]` | Obrigatório | `[]` | Referências que sustentam o canal (RN-06). |
| `urlOficial` | `string \| null` | Opcional | `null` | URL oficial do canal digital ou de agendamento online. |
| **`canalTipo`** | `CanalTipo \| null` | **Novo (opcional)** | `null` | `PRESENCIAL`, `DIGITAL`, `TELEFONICO` ou `null`. |
| **`horario`** | `string \| null` | **Novo (opcional)** | `null` | Descrição do horário (ex.: `"Segunda a sexta-feira, das 07h às 16h"`). |
| **`exigeAgendamento`** | `boolean \| null` | **Novo (opcional)** | `null` | `true` (exige agendamento), `false` (ordem de chegada), `null` (não informado). |
| **`contato`** | `string \| null` | **Novo (opcional)** | `null` | Telefone sanitizado (ex.: `"(79) 3179-1450"`) ou endereço físico. |

### 3.3 Extensão em `BlocoPublicadoDto`

O bloco `ATENDIMENTO` suporta:
- `situacao: "COM_ITENS"`: quando houver um ou mais canais publicados e confirmados por fontes oficiais.
- `situacao: "SEM_DADOS_CONFIRMADOS"`: quando a fonte oficial consultada não detalhar canais de atendimento conhecidos.
- `referenciaIds`: fontes que sustentam a situação do bloco de atendimento.

---

## 4. Validação Defensiva e Regras de Negócio

### 4.1 Validação de Canais Telefônicos (`TelefoneValidador`)
Para proteger o usuário 50+ contra números malformados ou injeções de protocolos:
1. O backend e os clientes validam se o contato telefônico informado:
   - Contém apenas dígitos após remoção de pontuação e espaços (`(`, `)`, `-`, ` `).
   - Possui DDD brasileiro válido (2 dígitos) seguido de 8 dígitos (fixo) ou 9 dígitos (móvel), totalizando 10 ou 11 dígitos.
   - Formato padronizado de exibição: `(XX) XXXX-XXXX` ou `(XX) 9XXXX-XXXX`.
   - Esquema de ligação gerado: `tel:+55XXXXXXXXXXX` (somente dígitos com prefixo do país).
2. Se o telefone for inválido, degrada graciosamente para texto comum sem gerar link de chamada clicável.

### 4.2 Validação de Canais Digitais
1. Utiliza o `UrlOficialValidador` já implementado na Onda 2:
   - Aceita somente esquemas `http` ou `https`.
   - Host não vazio e proibição estrita de credenciais (`userInfo`).
2. Links abrem com `target="_blank" rel="noopener noreferrer"` na Web e via `LaunchMode.externalApplication` no Mobile (`url_launcher`).

### 4.3 Regra RN-06 — Dados de Acesso Vinculados a Fontes
Nenhum canal, endereço ou telefone pode ser publicado sem que possua ao menos um `referenciaId` válido apontando para uma fonte oficial comprovada.

---

## 5. Exemplo de Snapshot JSON (`GET /api/v1/servicos/srv-cras-aracaju-01`)

```json
{
  "tipo": "ATENDIMENTO",
  "situacao": "COM_ITENS",
  "referenciaIds": ["ref-semfas-01"],
  "itens": [
    {
      "itemId": "item-atend-01",
      "ordem": 1,
      "texto": "Centro de Referência de Assistência Social - CRAS",
      "natureza": null,
      "requerConfirmacaoOficial": false,
      "referenciaIds": ["ref-semfas-01"],
      "urlOficial": null,
      "canalTipo": "PRESENCIAL",
      "horario": "Segunda a sexta-feira, das 07h às 16h",
      "exigeAgendamento": false,
      "contato": "Procure a unidade do CRAS mais próxima do seu território em Aracaju/SE."
    },
    {
      "itemId": "item-atend-02",
      "ordem": 2,
      "texto": "Central de Atendimento da Assistência Social",
      "natureza": null,
      "requerConfirmacaoOficial": false,
      "referenciaIds": ["ref-semfas-01"],
      "urlOficial": null,
      "canalTipo": "TELEFONICO",
      "horario": "Segunda a sexta-feira, das 08h às 17h",
      "exigeAgendamento": false,
      "contato": "(79) 3179-1450"
    },
    {
      "itemId": "item-atend-03",
      "ordem": 3,
      "texto": "Portal Oficial de Serviços SEMFAS",
      "natureza": null,
      "requerConfirmacaoOficial": true,
      "referenciaIds": ["ref-semfas-01"],
      "urlOficial": "https://www.aracaju.se.gov.br/assistenciasocial",
      "canalTipo": "DIGITAL",
      "horario": "Disponível 24 horas pela internet",
      "exigeAgendamento": true,
      "contato": "Agendamento e orientações online no portal oficial."
    }
  ]
}
```

---

## 6. Critérios de Aceitação da Onda 3 (Matriz de Rastreabilidade)

| Código | Critério de Aceite | Mapeamento |
|---|---|:---:|
| **CT-O3-01** | `ItemPublicadoDto` suporta `canalTipo`, `horario`, `exigeAgendamento` e `contato` de forma retrocompatível, mantendo construtores anteriores íntegros. | F09, F10 / MVP-07, MVP-08 |
| **CT-O3-02** | `ConteudoDetalheParser` faz parsing seguro de `canalTipo` e enums desconhecidos sem falhar a requisição nem zerar blocos. | RN-01, RN-06 |
| **CT-O3-03** | `TelefoneValidador` valida e sanitiza telefones com DDD brasileiro (10 ou 11 dígitos), gerando formato `(XX) XXXX-XXXX` e link `tel:+55...`. | F09 / MVP-07 |
| **CT-O3-04** | Seed `03-seed-cras-detalhes.sql` atualizado com canais reais do CRAS (presencial, telefônico e digital) com referências oficiais válidas. | RN-06 |
| **CT-O3-05** | Na Web, a seção *"Onde buscar atendimento?"* é **sempre exibida**; se vazia ou `SEM_DADOS_CONFIRMADOS`, exibe cartão neutro `RN-05`. | RN-05 |
| **CT-O3-06** | Na Web, canais telefônicos renderizam link acessível com `href="tel:..."`, alvo $\ge 48\text{px}$ e leitor de tela anunciando "Ligar para...". | A11y 50+, F09 |
| **CT-O3-07** | Na Web, canais digitais renderizam link seguro com ícone externo e aviso acessível `sr-only`. | F09 / MVP-07 |
| **CT-O3-08** | Na Web, horário de funcionamento e badges de agendamento (`Ordem de chegada` vs `Exige agendamento prévio`) são exibidos com contraste WCAG AA. | F10 / MVP-08 |
| **CT-O3-09** | No Mobile, a seção *"Onde buscar atendimento?"* é **sempre exibida** com `Semantics(header: true)` e cartão neutro `RN-05` quando ausente. | RN-05 |
| **CT-O3-10** | No Mobile, canais telefônicos acionam discador nativo via `url_launcher` com esquema `tel:` e fallback com `SnackBar` acessível de 6s. | F09 / MVP-07 |
| **CT-O3-11** | No Mobile, canais digitais abrem no navegador do aparelho (`LaunchMode.externalApplication`) via `AbridorLinkExterno`. | F09 / MVP-07 |
| **CT-O3-12** | Layout do bloco de atendimento em Web e Mobile permanece funcional e sem quebras visuais em telas de 320dp com fonte ampliada a 200%. | A11y 50+ |
