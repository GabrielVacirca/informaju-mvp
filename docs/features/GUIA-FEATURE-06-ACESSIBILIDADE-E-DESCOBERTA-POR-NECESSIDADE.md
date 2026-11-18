# Guia de Desenvolvimento: Feature 06 — Acessibilidade e Descoberta por Necessidade (Onda 4)

**Fatia Vertical:** Onda 4 — Acessibilidade e Descoberta por Necessidade (Release 3 do Roadmap: `MVP-09`, `MVP-10` e `MVP-11`)  
**Issues Relacionadas (Milestone `Onda 4 - Acessibilidade e IA 1`):**  
- ☕ **Backend:** [Issue #39 (`O4-01`)](https://github.com/GabrielVacirca/informaju-mvp/issues/39) — Endpoint de Busca por Necessidade (`POST /api/v1/servicos/busca-necessidade`) com Gemini, Fallback Resiliente `pg_trgm`, Salvaguarda Anti-alucinação e Data de Atualização (`MVP-09` / `MVP-11`)
- ⚛️ **Frontend Web:** [Issue #40 (`O4-02`)](https://github.com/GabrielVacirca/informaju-mvp/issues/40) — Controles de Tamanho de Texto (`A-`/`A+`), Destaque de Data e Busca por Necessidade em React (`MVP-09`, `MVP-10`, `MVP-11`)
- 📱 **Frontend Mobile:** [Issue #41 (`O4-03`)](https://github.com/GabrielVacirca/informaju-mvp/issues/41) — Seletor de Escala de Fonte, Destaque de Data e Descoberta Assistida em Flutter (`MVP-09`, `MVP-10`, `MVP-11`)
- 🛡️ **Qualidade / Integração:** Issue `O4-04` — Validação ponta a ponta e matriz de conformidade (`CT-O4-01` a `CT-O4-12`)  
**Versão:** 1.0.0  
**Público-alvo:** Equipe de desenvolvimento implementando as funcionalidades da Onda 4 no Backend, Web e Mobile.

---

## 1. Visão Geral & Experiência do Cidadão 50+

Nas Ondas 1, 2 e 3, construímos a busca por palavra-chave, a exibição de requisitos, documentos, etapas, canais de atendimento e compartilhamento com a família.  
Na **Onda 4**, resolvemos três dores críticas de acessibilidade e acolhimento do público idoso de Aracaju:

1. **"Não sei o nome do serviço nem a lei, só sei o problema que estou passando" (`MVP-11`)**:
   - Em vez de forçar o idoso a adivinhar termos burocráticos como *"Benefício de Prestação Continuada"* ou *"CadÚnico"*, ele digita em linguagem natural da sua vida diária:  
     *Exemplo:* *"Minha mãe está acamada e precisamos de fraldas geriátricas"* ou *"Perdi meus documentos na enchente"*.
   - A IA (Google Gemini 2.5 Flash) interpreta a intenção e mapeia **estritamente para serviços reais e publicados no catálogo oficial de Aracaju**.
   - **Salvaguarda de Resiliência:** Se a API de IA estiver instável, demorar mais de 4 segundos ou a cota esgotar, o backend aciona **silenciosamente e imediatamente** a busca trigramática (`pg_trgm`), retornando os serviços pertinentes com o status `origem: "FALLBACK_TEXTUAL"`. O idoso nunca recebe erro 500 ou tela em branco!
2. **"As letras estão pequenas para os meus olhos" (`MVP-10`)**:
   - Controles diretos e visíveis na interface (`A-`, `A padrão`, `A+`) para ajustar a escala da fonte.
   - O tamanho escolhido é persistido no dispositivo do usuário para que ele não precise reajustar toda vez que abrir o InformAju.
   - O layout se adapta perfeitamente sem quebras, cortes ou scroll horizontal, mesmo em telas estreitas de 320px com 200% de escala.
3. **"Será que essa informação ainda vale hoje?" (`MVP-09`)**:
   - Exibição clara e acolhedora da data em que os dados do serviço foram verificados junto à fonte oficial (ex: *"Confirmado em 15/10/2026"*).
   - Transmite segurança imediata ao cidadão e aos familiares que o apoiam.

```mermaid
flowchart TD
    subgraph EntradaUsuario["Interação do Cidadão 50+"]
        A1["Busca por Necessidade:<br/>'Preciso de remédio para diabetes'"]
        A2["Ajuste de Fonte:<br/>Botão A+ (1.15x / 1.30x)"]
    end

    subgraph BackendFluxo["Backend - Busca por Necessidade"]
        B1["POST /api/v1/servicos/busca-necessidade"]
        B2{"Gemini API<br/>respondeu em < 4s?"}
        B3["Injeta Catálogo Publicado no Prompt"]
        B4["Gemini retorna IDs de serviços sugeridos"]
        B5{"IDs existem no<br/>Banco de Dados?"}
        B6["origem = IA_GEMINI<br/>Mensagem acolhedora gerada"]
        B7["Fallback Resiliente pg_trgm<br/>Busca textual ampla no catálogo"]
        B8["origem = FALLBACK_TEXTUAL<br/>Mensagem de busca direta"]
    end

    subgraph RespostaCliente["Exibição para o Cidadão"]
        C1["Lista de Serviços + Badge de Frescor (MVP-09)"]
        C2["Interface com Escala Aumentada (MVP-10)"]
        C3["Aviso calmo se foi por Fallback (MVP-11)"]
    end

    A1 --> B1
    B1 --> B2
    B2 -->|Sim| B3 --> B4 --> B5
    B5 -->|Sim, IDs válidos| B6 --> C1
    B5 -->|Não ou alucinação| B7
    B2 -->|Timeout / Erro 429 / Sem Chave| B7
    B7 --> B8 --> C1
    A2 --> C2
    C1 --> C3
```

---

## 2. Contrato da API REST (Extensão da Onda 4)

Consulte [`PROPOSTA-CONTRATOS-ONDA-4.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md) para a especificação formal completa.

### 2.1 Novo Endpoint: `POST /api/v1/servicos/busca-necessidade`

- **Requisição:**
  ```json
  {
    "textoNecessidade": "minha mãe precisa de fralda geriátrica e não temos dinheiro",
    "limite": 5
  }
  ```
  - `textoNecessidade`: obrigatório, mínimo de 3 caracteres, máximo de 500. Sanitizado contra injeções.
  - `limite`: opcional (padrão: 5, máximo: 10).

- **Resposta de Sucesso via Gemini (HTTP 200):**
  ```json
  {
    "sucesso": true,
    "dados": {
      "total": 2,
      "origem": "IA_GEMINI",
      "mensagemOrientacao": "Com base na sua necessidade, encontramos serviços da assistência social que podem ajudar com itens básicos e auxílio à família.",
      "servicos": [
        {
          "id": "srv-cras-aracaju-01",
          "nome": "Atendimento e Cadastro nos CRAS de Aracaju",
          "descricao": "Atendimento socioassistencial para famílias...",
          "orgao": "Secretaria Municipal da Família e da Assistência Social",
          "dataAtualizacao": "2026-10-15"
        }
      ]
    },
    "mensagem": "Busca por necessidade concluída com sucesso",
    "timestamp": "2026-11-17T18:00:00Z"
  }
  ```

- **Resposta de Sucesso via Fallback Resiliente (HTTP 200):**
  ```json
  {
    "sucesso": true,
    "dados": {
      "total": 1,
      "origem": "FALLBACK_TEXTUAL",
      "mensagemOrientacao": "Apresentamos os serviços mais próximos da sua busca encontrados em nosso catálogo oficial.",
      "servicos": [ ... ]
    },
    "mensagem": "Busca concluída via correspondência do catálogo",
    "timestamp": "2026-11-17T18:00:00Z"
  }
  ```

### 2.2 Campo de Data de Atualização (`MVP-09`)
Tanto `ServicoResumoDto` quanto `ServicoDetalheDto` agora expõem:
- `dataAtualizacao`: `LocalDate | null` (formato ISO `YYYY-MM-DD`).
- Indica a data da última confirmação humana do serviço no catálogo público.

---

## 3. Guia de Implementação por Raia

### 3.1 Raia Backend (Java 21 / Spring Boot / Gemini API / `pg_trgm`)

1. **DTOs e Enums (`com.informaju.catalogo.dto`):**
   - Criar `BuscaNecessidadeRequest` (record com validação `@NotBlank`, `@Size(min=3, max=500)`).
   - Criar `OrigemBuscaNecessidade` enum com valores `IA_GEMINI` e `FALLBACK_TEXTUAL`.
   - Criar `BuscaNecessidadeResponse` (record com `total`, `origem`, `mensagemOrientacao`, `List<ServicoResumoDto> servicos`).
   - Adicionar o campo `LocalDate dataAtualizacao` em `ServicoResumoDto` e `ServicoDetalheDto`, mantendo construtores anteriores delegados para garantir retrocompatibilidade.
2. **Integração com a Gemini API (`com.informaju.orientacaoia`):**
   - Configurar `GeminiClient` utilizando `RestClient` com timeout configurado de conexão (2s) e leitura (4s).
   - Chave via propriedade `${GEMINI_API_KEY:}`. Se vazia ou inválida, chave ausente deve acionar diretamente o fallback sem exceção fatal.
   - **System Prompt Restritivo:** Fornecer estritamente a lista de serviços ativos (`id`, `nome`, `descricao`) e exigir resposta em JSON com o formato:
     ```json
     {
       "servicoIds": ["srv-cras-aracaju-01"],
       "mensagemOrientacao": "..."
     }
     ```
   - **Salvaguarda Anti-Alucinação:** Filtrar os `servicoIds` retornados com consulta rápida ao repositório local. Se um ID retornado pelo modelo não existir no banco, ele é sumariamente descartado. Se nenhum ID for válido, ativar o fallback textual.
3. **Serviço de Fallback Resiliente (`com.informaju.catalogo.service.FallbackBuscaTextualService`):**
   - Reutilizar ou expandir a busca por similaridade trigramática (`pg_trgm`) para buscar serviços no catálogo a partir das palavras do texto informado.
   - Retornar `OrigemBuscaNecessidade.FALLBACK_TEXTUAL`.
4. **Controller (`com.informaju.catalogo.controller.ServicoController`):**
   - Implementar `@PostMapping("/busca-necessidade")` chamando o serviço orquestrador.

### 3.2 Raia Frontend Web (React 19 / TypeScript / Tailwind CSS / Vitest)

1. **Gerenciador de Escala de Fonte (`frontend-web/src/context/FonteContext.tsx`):**
   - Estados: `'padrao'` (100%), `'media'` (115%), `'grande'` (130%).
   - Persistência em `localStorage` sob a chave `informaju_escala_fonte`.
   - Aplica classe utilitária no elemento raiz (`<html class="fonte-media">` ou Tailwind custom scale) ajustando `font-size` base de forma relativa (`rem`).
2. **Componente de Controles de Fonte (`frontend-web/src/components/common/ControleFonte.tsx`):**
   - Botões `A-`, `A` (padrão) e `A+` na barra de navegação/topo.
   - Alvos de clique de no mínimo **48x48px** com `aria-label` descritivo ("Diminuir texto", "Texto tamanho normal", "Aumentar texto").
   - Destaque visual acessível (`aria-pressed="true"`) para o botão ativo.
3. **Badge de Frescor / Data de Atualização (`frontend-web/src/components/common/BadgeDataAtualizacao.tsx`):**
   - Renderiza: *"Confirmado em DD/MM/AAAA"* ou *"Atualizado recentemente"* se `null`.
   - Presente nos cards de busca e no topo da página de detalhes.
4. **Painel de Busca por Necessidade (`frontend-web/src/components/busca/BuscaNecessidadePanel.tsx`):**
   - Alternador de aba: *"Buscar por nome"* vs *"Preciso de ajuda com..."*.
   - Campo de texto amplo com placeholder encorajador: *"Ex: Minha mãe é idosa e precisa de auxílio ou remédio"*.
   - Renderização dos cards resultantes e banner acolhedor quando `origem === 'FALLBACK_TEXTUAL'`.

### 3.3 Raia Frontend Mobile (Flutter 3.29+ / Dart 3.7+)

1. **Estado de Escala de Texto (`mobile/lib/data/providers/escala_texto_notifier.dart`):**
   - Gerenciador de estado para escala tipográfica (`1.0x`, `1.15x`, `1.30x`).
   - Persistência de preferência via `SharedPreferences`.
   - Envolve o app em `MediaQuery` com `textScaler: TextScaler.linear(fatorEscala)`.
2. **Widget Seletor de Tamanho de Fonte (`mobile/lib/ui/widgets/common/seletor_fonte_widget.dart`):**
   - Botões com área de toque mínima de **56dp** na AppBar ou gaveta/cabeçalho.
   - Feedback sonoro e acessível com `Semantics(selected: true, label: "Tamanho de texto grande")`.
3. **Badge de Data de Atualização (`mobile/lib/ui/widgets/common/badge_data_atualizacao.dart`):**
   - Exibição da data formatada no padrão brasileiro (`dd/MM/yyyy`) usando `package:intl`.
   - Verificação de layout em 320dp sem estourar `RenderFlex`.
4. **Tela / Aba de Busca Assistida por Necessidade:**
   - Adição do modo de descoberta por necessidade em `BuscaServicosScreen`.
   - Tratamento de status da resposta: quando `origem == "FALLBACK_TEXTUAL"`, exibir faixa informativa calma sem assustar o usuário.

---

## 4. Matriz de Testes & Critérios de Aceite (TDD)

| Código | Critério de Aceite | Camada | Verificação Esperada |
| :---: | :--- | :---: | :--- |
| **`CT-O4-01`** | Endpoint `POST /api/v1/servicos/busca-necessidade` responde 200 OK | Backend | MockMvc / Integração |
| **`CT-O4-02`** | Validação anti-alucinação descarta IDs não existentes no banco | Backend | Teste unitário com mock de Gemini retornando ID inexistente |
| **`CT-O4-03`** | Fallback silencioso `pg_trgm` acionado em erro 429 ou timeout (> 4s) | Backend | Teste de resiliência sem falha 500 para o cliente |
| **`CT-O4-04`** | `dataAtualizacao` exposta corretamente em `ServicoResumoDto` e `ServicoDetalheDto` | Backend | Teste de contrato e desserialização |
| **`CT-O4-05`** | Controles `A-`, `A`, `A+` alteram tamanho da fonte na Web e persistem no `localStorage` | Web | Teste Vitest com simulação de clique e storage |
| **`CT-O4-06`** | Badge de data renderiza formatação amigável e segura no card e no detalhe | Web | Teste Vitest com datas válidas e valores nulos |
| **`CT-O4-07`** | Formulário de busca por necessidade envia requisição e exibe serviços | Web | Teste Vitest de integração de tela |
| **`CT-O4-08`** | Aviso explicativo acolhedor quando `origem === 'FALLBACK_TEXTUAL'` | Web | Teste Vitest de renderização condicional |
| **`CT-O4-09`** | Seletor de escala no Mobile altera `TextScaler` e persiste preferência | Mobile | Teste de widget Flutter com verificação de fonte |
| **`CT-O4-10`** | Alvos de toque $\ge 56\text{dp}$ no seletor de fonte e sem overflow em 320dp | Mobile | Teste de widget com `meetsGuideline` e tamanho 320x640 |
| **`CT-O4-11`** | Busca por necessidade no Mobile exibe serviços com badge de frescor | Mobile | Teste de widget com mock de API |
| **`CT-O4-12`** | Resiliência completa: fluxo ponta a ponta funciona mesmo com IA desconectada | Geral | Teste E2E sem chave de API |

---

## 5. Regras Inegociáveis de Governança

1. **Nunca alucinar serviços públicos:** A inteligência artificial serve apenas como interprete de linguagem cidadã para indexar o catálogo oficial publicado. Ela **nunca** pode inventar novos serviços, órgãos, contatos ou prazos que não existam na base de dados aprovada por Gabriel.
2. **Prioridade para o Idoso:** Os botões de aumentar fonte devem ser evidentes e simples. Aumentar a fonte nunca deve esconder o botão de voltar, quebrar o menu ou truncar informações essenciais.
3. **Transparência:** Se a resposta veio de um fallback por indisponibilidade momentânea da IA, informamos o cidadão com acolhimento e clareza, nunca fingindo que uma busca por palavras-chave foi uma análise semântica profunda.
