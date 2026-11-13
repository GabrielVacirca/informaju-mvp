# Guia de Desenvolvimento: Feature 03 — Documentos, Requisitos e Etapas (Onda 2)

**Fatia Vertical:** Onda 2 — Preparar e Agir (Release 1 do Roadmap: `F05` / `MVP-04` e `F06` / `MVP-05`)  
**Issues Relacionadas (Milestone `Onda 2 - Preparar e Agir`):**  
- ☕ **Backend:** [Issue #20 (`O2-01`)](https://github.com/GabrielVacirca/informaju-mvp/issues/20) *(Concluída — PR #27)* — Evolução retrocompatível de `GET /api/v1/servicos/{servicoId}` + polimento `RequestTraceFilter` / SLF4J `MDC`  
- 🤖 **CI:** [Issue #21 (`O2-02`)](https://github.com/GabrielVacirca/informaju-mvp/issues/21) *(Concluída — PR #26)* — Priorização de código-fonte no recorte de diff em `.github/scripts/ai-code-review.js`  
- ⚛️ **Frontend Web:** [Issue #22 (`O2-03`)](https://github.com/GabrielVacirca/informaju-mvp/issues/22) *(Concluída — PR #28)* — Distinção de natureza, fonte por item, confirmação em etapa e ausência conhecida (`BlocosConteudo` / `DetalheServicoPage`)  
- 📱 **Frontend Mobile:** [Issue #23 (`O2-04`)](https://github.com/GabrielVacirca/informaju-mvp/issues/23) *(A Fazer — desbloqueada)* — Distinção de natureza, fonte por item, confirmação em etapa e ausência conhecida (`BlocoConteudo` / `DetalhesServicoScreen`)  
**Versão:** 0.1.0  
**Público-alvo:** Pessoas desenvolvedoras das trilhas Backend, Web e Mobile implementando o detalhamento completo de preparação e próximos passos da Onda 2.

---

## 1. Visão Geral & Experiência do Usuário 50+

Na Onda 1, o cidadão já via listas simples de documentos e etapas quando existiam no serviço publicado. Na **Onda 2**, completamos os critérios de aceite do backlog (`MVP-04` e `MVP-05`) e do Roadmap (`F05` e `F06`) para que a pessoa 50+ ou seu familiar possa **se preparar com segurança antes de sair de casa**:

1. **O que é obrigatório vs. o que é apenas recomendação ou observação?** (`MVP-04`, critério 2)
2. **De qual fonte oficial veio cada documento ou etapa?** (`MVP-04`, critério 3; `MVP-05`, critério 3)
3. **Quando não existem requisitos ou etapas conhecidos pela fonte, o app avisa com clareza sem inventar exigências?** (`MVP-04`, critério 4; `RN-05`)
4. **Quando uma etapa depende de confirmação direta no canal oficial (ex.: agendamento/horário), há um aviso visível antes de seguir?** (`MVP-05`, critério 4)

```mermaid
flowchart LR
    A["GET /api/v1/servicos/{servicoId}"] --> B["BlocoPublicadoDto<br/>(situacao: COM_ITENS | SEM_DADOS_CONFIRMADOS)"]
    B --> C["ItemPublicadoDto<br/>(+ natureza, + requerConfirmacaoOficial)"]
    C --> D["Web & Mobile<br/>Badge (ícone + texto) + Fonte por item + Aviso de confirmação"]
    B -->|ausente ou SEM_DADOS_CONFIRMADOS| E["Cartão neutro RN-05<br/>Comunica ausência sem inventar"]
```

---

## 2. Contrato da API REST (Extensão Retrocompatível ADR-021)

Consulte os detalhes formais em [`PROPOSTA-CONTRATOS-ONDA-2.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md). Resumo operacional:

### Novos campos opcionais em `ItemPublicado` (`GET /api/v1/servicos/{servicoId}`):
- `natureza`: `"OBRIGATORIO" | "RECOMENDACAO" | "OBSERVACAO" | null`
- `requerConfirmacaoOficial`: `boolean` (padrão `false`)

### Novo campo opcional em `BlocoPublicado`:
- `situacao`: `"COM_ITENS" | "SEM_DADOS_CONFIRMADOS" | null`
  - Quando `situacao` for `"SEM_DADOS_CONFIRMADOS"`, `itens` pode ser `[]`.
  - Se `situacao` vier `null` ou ausente (snapshots da Onda 1): `itens` não vazio ➔ `COM_ITENS`; `itens` vazio ➔ `SEM_DADOS_CONFIRMADOS`.
- `referenciaIds`: `string[] | null` (opcional em blocos `SEM_DADOS_CONFIRMADOS` para rastrear a fonte que confirmou ausência).

---

## 3. Raia Backend (Java 21 / Spring Boot) — [Issue Planejada O2-01]

### O que implementar:
1. **Novos Enums de Domínio/DTO (`com.informaju.catalogo.dto`):**
   - `NaturezaItemPublicado`: `OBRIGATORIO`, `RECOMENDACAO`, `OBSERVACAO`.
   - `SituacaoBlocoPublicado`: `COM_ITENS`, `SEM_DADOS_CONFIRMADOS`.
2. **Extensão retrocompatível de DTOs (`records`) e Validação Segura:**
   - `ItemPublicadoDto`: manter construtor delegante de 5 argumentos para preservar compatibilidade com testes e snapshots legados, adicionando o construtor canônico de 7 argumentos com `NaturezaItemPublicado natureza` e `boolean requerConfirmacaoOficial`.
   - `BlocoPublicadoDto`: manter construtor delegante de 2 argumentos, adicionando `SituacaoBlocoPublicado situacao` e `List<String> referenciaIds` (ou construtores delegantes compatíveis).
   - **Crítico em `ConteudoDetalheParser`:** **nunca** deixar um valor desconhecido de `natureza` ou `situacao` no JSON causar `JacksonException` que zere `referencias` e `blocos` inteiros (violaria `RN-01`). Desserializar esses enums de forma segura por campo (fallback: `natureza -> null`, `situacao -> inferFromItens`), normalizar `COM_ITENS` vazio ➔ `SEM_DADOS_CONFIRMADOS` e `SEM_DADOS_CONFIRMADOS` com itens ➔ `COM_ITENS`, normalizar `ordem < 1` ➔ `>= 1`, deduplicar blocos do mesmo `tipo` e validar URLs (`http`/`https`, host não vazio, sem `userInfo` embutida; inválidas viram `null`).
3. **Polimento técnico Onda 1 (`com.informaju.common` + `ServicoController`):**
   - Criar `RequestTraceFilter extends OncePerRequestFilter` para resolver/gerar `X-Request-Id`, registrar no atributo da requisição, injetar no `MDC` (`MDC.put("requestId", requestId)`) e limpar em `finally`.
   - Remover geração duplicada de `requestId` em `ServicoController` e `GlobalExceptionHandler` (mantendo fallback defensivo caso o handler seja invocado fora da cadeia de filtro em testes unitários diretos).
   - Centralizar validação de `termo == null` ou usar helper limpo sem quebrar `400 PARAMETRO_DESCONHECIDO` e `422 TERMO_OBRIGATORIO`.
4. **Atualização do seed local (`scripts/db/03-seed-cras-detalhes.sql`):**
   - Enriquecer o JSON do serviço de demonstração `srv-cras-aracaju-01` com `situacao: "COM_ITENS"`, `natureza` nos documentos (`OBRIGATORIO` / `RECOMENDACAO`) e `requerConfirmacaoOficial` coerente nas etapas, mantendo estritamente a referência oficial da SEMFAS/GOV.BR sem inventar endereços ou horários não validados.

---

## 4. Raia Frontend Web (React 19 / TypeScript) — [Issue Planejada O2-03]

### O que implementar:
1. **Tipos (`frontend-web/src/types/service.ts`):**
   - Adicionar `NaturezaItemPublicado`, `SituacaoBlocoPublicado` e os campos opcionais em `ItemPublicado` e `BlocoPublicado`.
2. **Componentes (`frontend-web/src/components/detalhes/`):**
   - Evoluir `BlocosConteudo.tsx` para receber também `referencias: ReferenciaPublica[]` (passado por `DetalheServicoPage.tsx`).
   - Criar helper puro para resolver `item.referenciaIds` contra `referencias` preservando ordem e desduplicando por `referenciaId`; caso vazio ou sem match, exibir `"Fonte: consulte as fontes oficiais do serviço abaixo"` (sem assumir `referencias[0]`).
   - Validar `item.urlOficial` e `ref.url` com helper seguro (`http`/`https`, sem `userInfo`).
   - Exibir badge de `natureza` acima do texto (ícone `aria-hidden="true"` + texto: `Obrigatório` em `#FFF0EB`/`#9A2F19`/`#C4492E`, `Recomendação` em `#E6F3F1`/`#084F4F`/`#0B6B6B`, `Observação` em `#F0F3F2`/`#1F2933`/`#7B8985`).
   - Exibir linha `Fonte: ...` (`>= 16px`, `text-base`) por item e, quando `item.urlOficial` for válida, renderizar link acessível (`min-h-[48px]`) com `target="_blank" rel="noopener noreferrer"` e texto descritivo único (ex.: `Consultar fonte: [nome]` + contexto e `(abre outro site em nova aba)` em `sr-only` dentro do `<a>`).
   - Quando `item.requerConfirmacaoOficial === true` (em etapas ou documentos), exibir caixa informativa calma em `#E6F3F1` / borda `#0B6B6B` / texto `#1F2933` (visualmente distinta do alerta ADR-017).
   - Quando `DOCUMENTOS_REQUISITOS` ou `ETAPAS` vier ausente ou com `situacao === 'SEM_DADOS_CONFIRMADOS'` e `itens.length === 0`, **manter o `<h2>`** da seção e renderizar o cartão neutro de ausência conhecida ([HANDOFF-ONDA-2.md §2.2.C e §2.3](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/design/HANDOFF-ONDA-2.md)). *Obs.: `ATENDIMENTO` continua sempre omitido quando vazio.*
3. **Atualização de testes (`BlocosConteudo.test.tsx` e `DetalheServicoPage.test.tsx`):**
   - Atualizar o teste antigo de `BlocosConteudo` que esperava `<h2>` ocultos quando `blocos = []` para validar o novo comportamento explícito de `DOCUMENTOS_REQUISITOS`/`ETAPAS` (mantendo `Onde buscar atendimento?` omitido quando vazio).

---

## 5. Raia Frontend Mobile (Flutter / Dart) — [Issue Planejada O2-04]

### O que implementar:
1. **Modelos (`mobile/lib/data/models/bloco_publicado.dart`):**
   - Enums `NaturezaItemPublicado` (`obrigatorio`, `recomendacao`, `observacao`) e `SituacaoBlocoPublicado` (`comItens`, `semDadosConfirmados`) com parsing defensivo (`fromString`).
   - Atualizar `ItemPublicado` (`natureza`, `requerConfirmacaoOficial = false`) e `BlocoPublicado` (`situacao`, `referenciaIds`) mantendo `const`, `List.unmodifiable` e invariantes `situacao` × `itens`.
2. **Tema (`mobile/lib/core/theme.dart`):**
   - Adicionar tokens de alto contraste `alertForeground = Color(0xFF9A2F19)` e `alertOutline = Color(0xFFC4492E)` (reservando `#FF7A5C` apenas para barras decorativas).
   - Ajustar `ElevatedButtonThemeData.minimumSize` de `Size(double.infinity, 56)` para `Size(48, 56)`, adicionar `TextButtonThemeData(minimumSize: Size(48, 48), tapTargetSize: MaterialTapTargetSize.padded)` e configurar destaque de foco em `#084F4F`.
3. **Widgets e Tela (`bloco_conteudo.dart`, `detalhes_servico_screen.dart`, `secao_explicacao.dart`, `secao_fontes_oficiais.dart`):**
   - Adicionar `Semantics(header: true)` nos títulos de seção e no `h1` do serviço.
   - Em `BlocoConteudo`: receber `List<ReferenciaPublica> referencias` e `void Function(String url)? onAbrirLink`. Remover `Icons.check_circle_outline` genérico dos documentos (usar ícone neutro apenas quando não houver badge); trocar marcador de etapa de `BoxShape.circle` para `BorderRadius.circular(999)` para não inflar com 2 dígitos a 200%.
   - Empilhar verticalmente na coluna do item: `[Badge opcional] -> [Texto] -> [Caixa calma de confirmação oficial se requerConfirmacaoOficial] -> [Fonte: ... (>= 16sp)] -> [Botão de link >= 48dp se urlOficial válida]`.
   - **Regra crítica de acessibilidade:** não usar `MergeSemantics` envolvendo o botão de link do item; usar `ClipRRect` + `Stack`/`Positioned` (em vez de `IntrinsicHeight`) para barras laterais; marcar caixas estáticas de etapa/ausência com `liveRegion: false`.
   - Em `DetalhesServicoScreen`: sempre renderizar `DOCUMENTOS_REQUISITOS` e `ETAPAS` (exibindo cartão neutro de ausência conhecida quando `null` ou vazio). Manter `ATENDIMENTO` omitido quando vazio.
4. **Testes (`flutter test` e `flutter analyze`):**
   - Testar deserialização retrocompatível em `detalhe_servico_test.dart`.
   - Atualizar `bloco_conteudo_test.dart` (atendimento vazio continua `SizedBox.shrink()`, enquanto documentos/etapas vazios exibem cartão explícito).
   - Testar `320dp` com `TextScaler.linear(2.0)` + `meetsGuideline` (`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline`).

---

## 6. Checklist de Aceite da Feature

- [x] `mvn clean test --batch-mode` verde com regressão + testes Onda 2 + testes de `RequestTraceFilter`/`MDC` (87/87 testes na Issue #20 / PR #27).
- [x] `node --test .github/scripts/ai-code-review.test.mjs` verde (9/9 testes na Issue #21 / PR #26).
- [x] `npm test` e `npm run build` verdes na Web com novos testes de `BlocosConteudo`, `SecaoFontesOficiais`, `DetalheServicoPage` e `urlOficial` (49/49 testes na Issue #22 / PR #28).
- [x] `flutter analyze` (0 issues) e `flutter test` verdes com verificações `320dp @ 200%` e `meetsGuideline(...)` (55/55 testes na Issue #23 / PR #31).
- [x] Rastreabilidade preservada: `F05` (`MVP-04`) e `F06` (`MVP-05`) atendidos em Backend, Web e Mobile sem dados inventados (Backend, Web e Mobile 100% concluídos).
