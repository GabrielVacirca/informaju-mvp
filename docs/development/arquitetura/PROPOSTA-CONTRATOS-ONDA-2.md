# Proposta: Evolução de Contratos e Especificação da Onda 2

**Versão:** 0.1.1  
**Status:** proposta de planejamento construída com base nas diretrizes definidas em 10/11/2026 sobre a branch `main` (após merge do PR #19); aguarda aprovação formal da equipe e abertura das Issues para iniciar a implementação  
**Atualizado em:** 10/11/2026  
**Base:** `InformAju_Roadmap_do_Produto_v1.0.pdf` (Release 1: `F05`, `F06`, `F13`), `BASELINE-DE-DESENVOLVIMENTO.md` (Onda 2), `BACKLOG-E-CRITERIOS-DE-ACEITE.md` (MVP-04, MVP-05, MVP-06), `REQUISITOS-DE-QUALIDADE-E-REGRAS-DE-NEGOCIO.md` (RN-01 a RN-11), `PROPOSTA-PRIMEIRO-CORTE-VERTICAL.md` v1.0.0 e `PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md` v1.0.0 (ADR-021).

---

## 1. Objetivo e Alcance

A Onda 1 entregou a busca textual (`F02`/`MVP-01`), a tela de detalhes públicos (`F04`/`MVP-02`), a consulta à fonte oficial (`F07`/`MVP-03`) e a exibição básica de blocos já publicados (`DOCUMENTOS_REQUISITOS`, `ETAPAS`, `ATENDIMENTO`), mas `PROPOSTA-PRIMEIRO-CORTE-VERTICAL.md` estabelece expressamente que exibir esses blocos no corte inicial **não conclui os fluxos dedicados das ondas seguintes**.

Esta especificação define os ajustes contratuais retrocompatíveis, o comportamento funcional e os critérios verificáveis para concluir a **Onda 2 — Preparar e Agir** e fechar a **Release 1 (Base de consulta e confiança)** do Roadmap do Produto:

1. **F05 / MVP-04 — Consultar documentos e requisitos:** distinção entre exigência obrigatória e recomendação/observação, conferência da fonte oficial por item e comunicação explícita da ausência de requisitos conhecidos sem inventar exigências.
2. **F06 / MVP-05 — Consultar etapas e próximos passos:** vínculo explícito da etapa ao serviço e à fonte correspondente, e sinalização quando uma etapa depender de confirmação no canal oficial.
3. **F13 / MVP-06 — Compartilhar orientação:** compartilhamento acessível em Web e Mobile com identificação do serviço, fonte oficial e link estável Web (`/servicos/{servicoId}`), sem exposição de dados pessoais (RN-10).
4. **Fechamento da Onda 1 no Mobile (`F07`/`MVP-03`) & Polimento técnico pontual (`NOTAS-DE-REVISAO-E-MELHORIAS.md`):** abertura real de URLs externas no Mobile (`url_launcher`), filtro/interceptor para validação de parâmetros e rastreabilidade via SLF4J `MDC` (`X-Request-Id`) no backend, e priorização de arquivos de código-fonte no recorte de diff de `.github/scripts/ai-code-review.js`.

**Fora de escopo nesta Onda:**
- Canais/locais/horários dedicados e agendamento (Onda 3 — MVP-07 e MVP-08).
- Destaque dedicado de data de atualização com política temporal, botão próprio de tamanho de texto e busca por necessidade com IA (Onda 4 — MVP-09, MVP-10, MVP-11).
- Linguagem simples via IA e navegação por categorias (Onda 5 — MVP-12, MVP-13).
- Implementação da fila durável (`atualizacao`), conector CRAS (`fontes`), área administrativa Web (`governanca` / `acessos`) e DDL completo do modelo lógico de publicação (trilha interna separada).

---

## 2. Regra de Evolução Retrocompatível (ADR-021)

Conforme a Seção 2 de `PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md` (v1.0.0):
- Extensões compatíveis adicionam campos opcionais; consumidores ignoram campos desconhecidos e aplicam defaults seguros quando ausentes em snapshots antigos.
- Nenhuma rota existente muda de caminho, método HTTP ou formato de envelope (`data`, `meta`, `error`).
- Os snapshots em `servicos.conteudo_detalhes_json` continuam estritamente governados pelos DTOs de saída do catálogo.

---

## 3. Evolução do Contrato `GET /api/v1/servicos/{servicoId}`

### 3.1 Extensões em `ItemPublicado`

| Campo | Tipo | Obrigatoriedade no JSON | Padrão se ausente | Semântica |
|---|---|---|---|---|
| `itemId` | `string` | Obrigatório (existente) | — | Identificador estável do item publicado. |
| `ordem` | `integer >= 1` | Obrigatório (existente) | — | Ordem de exibição dentro do bloco. |
| `texto` | `string` | Obrigatório (existente) | — | Texto em linguagem clara e não técnica. |
| `referenciaIds` | `string[]` | Obrigatório (existente) | `[]` | IDs das referências presentes em `data.referencias` que sustentam este item. |
| `urlOficial` | `string \| null` | Obrigatório (existente) | `null` | URL oficial específica confirmada para o item, quando existir. |
| `natureza` | `NaturezaItemPublicado \| null` | **Novo (opcional)** | `null` | Classifica o item: `OBRIGATORIO`, `RECOMENDACAO` ou `OBSERVACAO`. `null` indica item ainda não classificado (não presumir obrigatoriedade nem recomendação). |
| `requerConfirmacaoOficial` | `boolean` | **Novo (opcional)** | `false` | Indica se o cumprimento do item/etapa exige confirmação prévia no canal oficial do órgão (MVP-05, critério 4). |

**Valores válidos de `NaturezaItemPublicado`:**
- `OBRIGATORIO`: documento ou requisito exigido segundo a fonte oficial.
- `RECOMENDACAO`: item sugerido ou útil para agilizar/facilitar o atendimento, mas não exigido como condição obrigatória pela fonte.
- `OBSERVACAO`: esclarecimento ou condição adicional de atendimento ligada ao item.
- `null` (ou ausente em snapshots Onda 1): item publicado sem classificação explícita de natureza; a interface exibe o item sem rótulo inventado.

### 3.2 Extensões em `BlocoPublicado`

| Campo | Tipo | Obrigatoriedade no JSON | Padrão se ausente | Semântica |
|---|---|---|---|---|
| `tipo` | `TipoBlocoPublicado` | Obrigatório (existente) | — | `DOCUMENTOS_REQUISITOS`, `ETAPAS` ou `ATENDIMENTO`. |
| `itens` | `ItemPublicado[]` | Obrigatório | `[]` | Lista ordenada por `ordem` (`>= 1`). Pode ser `[]` **exclusivamente** quando `situacao` for `SEM_DADOS_CONFIRMADOS`. |
| `situacao` | `SituacaoBlocoPublicado \| null` | **Novo (opcional)** | Inferido: `COM_ITENS` se `itens` não vazio | Valores: `COM_ITENS` ou `SEM_DADOS_CONFIRMADOS`. |
| `referenciaIds` | `string[] \| null` | **Novo (opcional)** | `[]` | Opcional em blocos `SEM_DADOS_CONFIRMADOS` para rastrear qual fonte confirmou a ausência (complementando `camposSustentados`, ex.: `"blocos/DOCUMENTOS_REQUISITOS"`). |

**Evolução explícita sobre a Seção 3.2 de `PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md`:**
- Na v1.0.0 do contrato, `BlocoPublicado.itens` era não vazia e blocos sem itens eram omitidos.
- Na evolução proposta para a Onda 2:
  1. Um bloco pode existir com `situacao: "SEM_DADOS_CONFIRMADOS"` e `itens: []` quando a curadoria/publicação registrar que **a fonte oficial não informa requisitos ou etapas para aquele serviço**.
  2. Se um bloco (`DOCUMENTOS_REQUISITOS` ou `ETAPAS`) continuar ausente da lista `blocos` (caso de snapshots antigos ou versão parcial), a interface Web e Mobile **também** exibe o estado explícito de ausência conhecida conforme RN-05 (seguindo a redação exata de `HANDOFF-ONDA-2.md`: *"A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento..."* e *"A fonte oficial não detalhou etapas passo a passo para este serviço..."*), **sem afirmar que o serviço é isento de documentos ou etapas**.
  3. O bloco `ATENDIMENTO` continua sendo **omitido na interface** sempre que `itens` estiver vazio, independentemente de `situacao`, pois seus fluxos dedicados pertencem à Onda 3 (`F09`/`MVP-07` e `F10`/`MVP-08`).
  4. Itens com `requerConfirmacaoOficial: true` são exibidos com destaque de confirmação oficial tanto em `ETAPAS` quanto em `DOCUMENTOS_REQUISITOS`.

### 3.3 Exemplo de Payload Evoluído (`HTTP 200 OK`)

```json
{
  "data": {
    "servicoId": "srv-cras-aracaju-01",
    "versaoPublicadaId": "ver-pub-2026-002",
    "nome": "Atendimento Social no CRAS",
    "explicacao": "O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais do município.",
    "orgao": {
      "orgaoId": "org-semfas-aju",
      "nome": "Secretaria Municipal da Assistência Social (SEMFAS)",
      "esfera": "MUNICIPAL"
    },
    "aplicabilidade": {
      "municipio": "Aracaju",
      "uf": "SE",
      "descricao": "Disponível para residentes de Aracaju/SE."
    },
    "publicadaEm": "2026-10-14T10:00:00Z",
    "limitesOrientacao": "As informações contidas neste guia são informativas e baseadas em dados oficiais.",
    "referencias": [
      {
        "referenciaId": "ref-semfas-01",
        "fonteId": "fonte-semfas-portal",
        "nome": "Portal da Assistência Social de Aracaju",
        "orgaoNome": "Prefeitura Municipal de Aracaju",
        "url": "https://www.aracaju.se.gov.br/assistenciasocial",
        "trechoOuSecao": "Serviços CRAS",
        "dataNaFonte": "2026-10-01",
        "camposSustentados": ["nome", "explicacao", "blocos"],
        "verificacao": {
          "estado": "ULTIMA_TENTATIVA_SUCESSO",
          "tentativaRegistradaEm": "2026-10-14T08:00:00Z",
          "ultimaVerificacaoBemSucedidaEm": "2026-10-14T08:00:00Z",
          "aviso": null
        }
      }
    ],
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
            "texto": "Cartão de vacinação ou boletim escolar das crianças, quando houver na família.",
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
            "texto": "Verifique se a unidade CRAS do seu território exige agendamento prévio por telefone ou presencialmente.",
            "natureza": null,
            "requerConfirmacaoOficial": true,
            "referenciaIds": ["ref-semfas-01"],
            "urlOficial": "https://www.aracaju.se.gov.br/assistenciasocial"
          }
        ]
      }
    ]
  },
  "meta": {
    "requestId": "req-detalhes-onda2"
  }
}
```

### 3.4 Resiliência de Desserialização, Invariantes e Validação de URLs

1. **Desserialização segura por campo (`ConteudoDetalheParser` — crítico):** nunca deixar um valor desconhecido em `natureza` ou `situacao` lançar `JacksonException` que zere `referencias` e `blocos` inteiros (o que violaria `RN-01`). Desserializar enums com fallback seguro por campo (`natureza` desconhecido ➔ `null`; `situacao` desconhecido ➔ inferido a partir de `itens`).
2. **Invariantes `situacao` × `itens`:**
   - Se `situacao` for `null` ou `COM_ITENS` mas `itens` for vazio/nulo ➔ normalizar para `SEM_DADOS_CONFIRMADOS` com `itens = []`.
   - Se `situacao` for `SEM_DADOS_CONFIRMADOS` mas `itens` não estiver vazio ➔ priorizar os itens publicados (`COM_ITENS`) para nunca ocultar conteúdo válido silenciosamente.
   - Se `ordem < 1` ou ausente ➔ normalizar para `>= 1` preservando a ordem sequencial (`index + 1`).
   - Se houver blocos duplicados do mesmo `tipo` ➔ deduplicar/mesclar de forma determinística no backend e manter primeiro bloco válido defensivamente nos clientes.
3. **Validação estrita de URLs (`ReferenciaPublica.url` e `ItemPublicado.urlOficial`):**
   - Conforme a Seção 2 do ADR-021, aceitar apenas URLs parseáveis com esquema `http` ou `https`, `host` não vazio, **sem credenciais embutidas (`userInfo` vazio)** e sem esquemas executáveis (`javascript:`, `data:`, `file:`, `intent:`) ou endereços locais privados em produção.
   - Qualquer URL inválida é degradada para `null` (nunca renderizar link clicável inseguro ou quebrado).

---

## 4. Contrato de Origem por Item e Compartilhamento (`F05`/`MVP-04`, `F06`/`MVP-05`, `F13`/`MVP-06`)

### 4.1 Vínculo de Fonte por Item (`referenciaIds` e `urlOficial`)

- Cada `ItemPublicado` resolve seus `referenciaIds` contra `data.referencias` da mesma resposta, preservando a ordem e **desduplicando** por `referenciaId`; IDs inexistentes são ignorados defensivamente sem quebrar a tela.
- Web e Mobile exibem de forma legível junto ao item:
  - o nome da(s) referência(s) oficial(is) correspondente(s) (ex.: *"Fonte: Portal da Assistência Social de Aracaju"*), e
  - quando `item.urlOficial` for válida (`http`/`https` sem credenciais), uma ação acessível descritiva com contexto único por item/fonte (ex.: *"Consultar fonte: [nome]"*, evitando links repetidos idênticos; conferir WCAG 2.4.4 e 2.5.3).
- Caso `referenciaIds` esteja vazio ou nenhum ID exista em `data.referencias`, **não** assumir `referencias[0]` por proximidade: exibir *"Fonte: consulte as fontes oficiais do serviço abaixo"*.

### 4.2 Rota Estável Web e Formato de Compartilhamento (`F13` / `MVP-06`)

1. **Rota estável e tratamento de URL na Web:**
   - `/` exibe a tela de busca de serviços.
   - `/servicos/{servicoId}` (tolerando barra final opcional `/servicos/{servicoId}/` via `replaceState`) exibe os detalhes do serviço publicado correspondente.
   - **Parse defensivo e validação prévia:** extrair apenas `window.location.pathname` (ignorando query parameters externos como `?fbclid=` ou `?utm_source=`, que nunca devem ser enviados para `GET /api/v1/servicos/{id}` pois gerariam 400 `PARAMETRO_DESCONHECIDO`); decodificar com `try/catch` para `decodeURIComponent`; validar contra `^[a-zA-Z0-9_-]{1,128}$`.
   - **Rotas inválidas ou desconhecidas:** se o ID não passar na regex, ou for `/servicos`, `/servicos/`, `/servicos/a/b`, ou outra rota desconhecida do SPA, exibir a tela acolhedora *"Este serviço não está disponível para consulta"* com ação clara *"Ir para a busca de serviços"* (sem disparar requisição 400 desnecessária e sem vazar estados internos).
   - **Mapeamento de HTTP 400 + 404 nos clientes:** tanto Web (`servicoService.ts`) quanto Mobile (`DetalhesServicoScreen`) devem mapear **HTTP 400 (`REQUISICAO_INVALIDA`) e HTTP 404 (`SERVICO_NAO_DISPONIVEL`)** para o estado amigável de indisponibilidade (corrigindo o comportamento atual em que 400 caía em erro genérico de rede).
   - **Histórico, `document.title` e foco:** atualizar URL via `window.history.pushState({ fromSearch: true }, '', ...)` ao abrir da busca; atualizar `document.title` em todos os estados (`{nome} — InformAju` no sucesso e título padrão em `/`); escutar `popstate` (Voltar/Avançar do navegador); quando aberto diretamente por link compartilhado (`!fromSearch`), o botão de retorno usa *"Ir para a busca de serviços"* e navega via `pushState({}, '', '/')` focando `#ir-search-web` (sem sair do site via `history.back()`). O link do logo em `Header.tsx` também navega via SPA (preservando `Ctrl/Cmd+Click`).
   - Requisito de implantação Web (S3/CloudFront/Nginx): configurar fallback de rotas SPA não-API para `index.html`.
2. **Conteúdo canônico compartilhado (Web e Mobile):**
   - Deve incluir exclusivamente dados publicados do serviço:
     - Nome do serviço (`detalhe.nome`)
     - Órgão responsável (`detalhe.orgao.nome`)
     - Resumo derivado de `detalhe.explicacao` truncado de forma determinística em fronteira de palavra (máx. ~220 caracteres + `…`, pois `DetalheServicoDto` não possui `explicacaoBreve`)
     - Referência oficial principal (nome da primeira referência e a primeira `url` oficial válida disponível; se não houver URL válida, orientação textual pelo nome da fonte/órgão)
     - Aviso resumido caso haja falha registrada em fonte (ADR-017), **citando o(s) nome(s) da(s) fonte(s) afetada(s)** e `publicadaEm` em `dd/MM/yyyy`
     - Link estável da página Web do InformAju (`{originWeb}/servicos/{servicoId}` via `VITE_PUBLIC_WEB_ORIGIN` na Web e `--dart-define=INFORMAJU_WEB_ORIGIN=...` no Mobile — **proibido** emitir `localhost` ou `10.0.2.2` em links compartilhados de produção; omitir linha do link caso não haja origem pública válida configurada no Mobile)
     - Nota curta de limite (*"Orientação informativa baseada em fonte oficial. Confirme horários e condições no canal oficial antes de comparecer."*)
   - **Proibido (RN-10 / RQ-06):** incluir qualquer dado pessoal, termo de busca pessoal, identificador de dispositivo, token ou observação privada do usuário.
3. **Mecanismo por plataforma:**
   - **Web:** nunca executar `await` antes de chamar `navigator.share` (preservando ativação do gesto do usuário). Quando `navigator.share` for usado com `url`, omitir o link duplicado ao final de `text`; tratar `AbortError` silenciosamente; proteger contra clique duplo (`isSharing` / `InvalidStateError`); em indisponibilidade ou erro do `share`, acionar `navigator.clipboard?.writeText` em `try/catch` próprio; anunciar sucesso ou falha em `<div role="status" aria-live="polite">` montado permanentemente no DOM.
   - **Mobile:** usar abstrações injetáveis `ShareOrientationService` (encapsulando `share_plus` + `Clipboard.setData`) e `LinkLauncher` (encapsulando `url_launcher` com `LaunchMode.externalApplication` e validação estrita de URL) em `DetalhesServicoScreen`. No compartilhamento, passar `sharePositionOrigin` (suporte iPad) e **não** acionar fallback do `Clipboard` quando o resultado for `ShareResultStatus.dismissed` (apenas em `ShareResultStatus.unavailable` ou erro). A abertura de links externos substitui o `SnackBar` provisório da Onda 1 (fechando `F07`/`MVP-03`). *Obs.: quando `mobile/android/` for gerado, configurar `<queries>` (`https`/`http`) no `AndroidManifest.xml`.*

---

## 5. Melhorias Técnicas de Backend e CI (Polimento Técnico da Onda 1)

1. **Filtro HTTP de Rastreabilidade e Parâmetros (`RequestTraceFilter` — Backend):**
   - Mover a resolução/geração do `X-Request-Id` e o registro no `MDC` do SLF4J (`requestId`) para um `OncePerRequestFilter`, garantindo que `ServicoController`, `ServicoService` e `GlobalExceptionHandler` compartilhem exatamente o mesmo `requestId` em respostas e logs (e limpando o `MDC` no bloco `finally`).
   - Manter 100% intactos os códigos de erro HTTP 400 (`PARAMETRO_DESCONHECIDO`) e 422 (`TERMO_OBRIGATORIO`).
2. **Recorte Inteligente de Diff no Bot de Review (`.github/scripts/ai-code-review.js`):**
   - Ao montar o payload de até 50.000 caracteres para o modelo Gemini, ordenar os hunks de `git diff` priorizando código-fonte e testes (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de arquivos de documentação (`docs/`), garantindo que planos longos não ocultem alterações de código na revisão automatizada.

---

## 6. Critérios de Aceite Contratuais e Verificação da Onda 2

### A. Critérios Funcionais e de Interface (Release 1: `F05`, `F06`, `F13` e fechamento de `F07`)

| ID | Condição Verificável | Rastreio |
|---|---|---|
| CT-O2-01 | `ItemPublicadoDto` aceita `natureza` (`OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO` ou `null`) e `requerConfirmacaoOficial` (`boolean`), mantendo compatibilidade com JSONs Onda 1 e fallback seguro por campo (sem `JacksonException` zerando `referencias`). | F05, F06 / MVP-04, MVP-05, ADR-021 |
| CT-O2-02 | `BlocoPublicadoDto` aceita `situacao` (`COM_ITENS` ou `SEM_DADOS_CONFIRMADOS`) e normaliza contradições (`COM_ITENS` vazio ➔ `SEM_DADOS_CONFIRMADOS`; `SEM_DADOS_CONFIRMADOS` com itens ➔ `COM_ITENS`; `ordem < 1` ➔ `>= 1`). | F05 / MVP-04, RN-05 |
| CT-O2-03 | Web e Mobile exibem distinção visual e textual acessível (ícone + texto com contraste >= 4.5:1) entre documento/requisito obrigatório e recomendação/observação; itens `null` não recebem rótulo inventado nem ícone enganoso de obrigatório. | F05 / MVP-04, WCAG 50+ |
| CT-O2-04 | Cada item em Documentos e Etapas exibe sua(s) fonte(s) oficial(is) desduplicada(s) via `referenciaIds` (sem assumir `referencias[0]` quando ausente) e oferece link com nome acessível único apenas se `urlOficial` for HTTP/HTTPS válida sem credenciais. | F05, F06 / MVP-04, MVP-05, RN-04 |
| CT-O2-05 | Quando `DOCUMENTOS_REQUISITOS` ou `ETAPAS` estiver ausente ou com `situacao: SEM_DADOS_CONFIRMADOS`, Web e Mobile mantêm o cabeçalho da seção e comunicam ausência sem inventar exigências; `ATENDIMENTO` vazio continua omitido. | F05 / MVP-04, RN-05 |
| CT-O2-06 | Itens com `requerConfirmacaoOficial: true` exibem aviso explícito de confirmação no canal oficial (visualmente distinto do banner ADR-017 e sem `liveRegion` estático). | F06 / MVP-05 (critério 4) |
| CT-O2-07 | O botão *"Compartilhar orientação"* fica em fluxo após o cabeçalho do serviço, com alvo mínimo de 48x48 px/dp e rótulo acessível claro em Web e Mobile. | F13 / MVP-06, Acessibilidade 50+ |
| CT-O2-08 | O conteúdo compartilhado identifica serviço, órgão, resumo truncado (~220 chars), referência/link oficial válido e aviso ADR-017 com nome da fonte quando aplicável, sem dados pessoais ou URLs `localhost`/`10.0.2.2`. | F13 / MVP-06, RN-10 |
| CT-O2-09 | Rota Web `/servicos/{servicoId}` (ignorando query strings externas) carrega diretamente o serviço, trata IDs inválidos/rotas desconhecidas e HTTP 400/404 com tela amigável, sincroniza `document.title`/`popstate` e restaura foco corretamente no retorno. | F13 / MVP-06, CV-09 |
| CT-O2-10 | Web Share trata `AbortError` sem erro, não duplica URL ao usar `url`, evita clique duplo e aciona fallback Clipboard + `<div role="status" aria-live="polite">` persistente no DOM. | F13 / MVP-06, Acessibilidade 50+ |
| CT-O2-11 | No Mobile, links externos válidos abrem via abstração de `url_launcher` (`F07`); compartilhar aciona `share_plus` (com `sharePositionOrigin` e sem fallback em `dismissed`) com fallback para `Clipboard`. | F07, F13 / MVP-03, MVP-06 |
| CT-O2-12 | Todos os textos (>= 16px/16sp em leitura) e controles novos permanecem sem corte ou rolagem horizontal em 320 px/dp com fonte em 200%, passando em `meetsGuideline` no Mobile. | RQ-01, Acessibilidade 50+ |
| CT-O2-15 | **Fechamento da Release 1 (Roadmap pág. 6):** fluxo integrado completo (`busca -> detalhes -> documentos/etapas -> fonte oficial -> compartilhar -> retorno`) funciona ponta a ponta em Web e Mobile para o catálogo de demonstração/piloto com origem identificável e **zero** dependência do módulo `orientacaoia`/IA. | Roadmap Release 1 (`F02,F04,F07,F05,F06,F13`) |

### B. Polimento Técnico Associado (Não altera escopo do Roadmap)

| ID | Condição Verificável | Rastreio |
|---|---|---|
| CT-O2-13 | `RequestTraceFilter` propaga o mesmo `requestId` no `MDC`, no cabeçalho/atributo de requisição e em `GlobalExceptionHandler` tanto em respostas 200 quanto em erros 400/404/422/500. | Notas de Revisão PR #14 |
| CT-O2-14 | `.github/scripts/ai-code-review.js` prioriza arquivos de código antes de `docs/` no recorte enviado ao Gemini quando o diff exceder 50.000 caracteres. | Notas de Revisão PR #19 |

> **Nota sobre dados do catálogo:** Enquanto os módulos internos de ingestão/governança (`fontes`, `atualizacao`, `governanca`, `acessos`) e a licença GOV.BR CC BY-ND 3.0 mantiverem seus gates abertos, a demonstração local da Release 1 usa o registro sintético/seed explícito em `scripts/db/03-seed-cras-detalhes.sql` com referências verificáveis, sem afirmar publicação em produção nem coletar automaticamente dados sem revisão humana.
