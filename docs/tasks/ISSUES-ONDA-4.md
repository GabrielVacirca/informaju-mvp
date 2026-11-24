# Issues Prontas para os Devs — Onda 4 (Acessibilidade e Descoberta por Necessidade / Release 3)

**Milestone no GitHub:** `Onda 4 - Acessibilidade e IA 1` (Milestone #5)  
**Status na `main` (24/11/2026):** **100% CONCLUÍDA NA `main`** — Backend (`O4-01` / Issue #39 / PR #42, `152/152` testes Maven), Frontend Web (`O4-02` / Issue #40 / PR #43, `120/120` testes Vitest + build limpo) e Frontend Mobile (`O4-03` / Issue #41 / PR #44, `133/133` testes Flutter + `0` issues no `flutter analyze`) integrados ao tronco principal. Próxima fase aberta em [`ISSUES-ONDA-5.md`](ISSUES-ONDA-5.md).  
**Base documental:**
- [`docs/features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md`](../features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md) (v1.0.0)
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md) (v1.0.0)
- [`docs/design/HANDOFF-ONDA-4.md`](../design/HANDOFF-ONDA-4.md) (v0.1.0)
- [`docs/superpowers/plans/2026-11-17-onda-4-plano-mestre.md`](../superpowers/plans/2026-11-17-onda-4-plano-mestre.md)
- [`docs/development/BACKLOG-E-CRITERIOS-DE-ACEITE.md`](../development/BACKLOG-E-CRITERIOS-DE-ACEITE.md) (`MVP-09`, `MVP-10`, `MVP-11`)

---

## Ordem de Execução e Paralelismo

1. **Lote 1 (Marco Zero da Onda 4 — Backend):**
   - **Issue #39 (`O4-01` Backend):** ✅ **CONCLUÍDA** (PR #42 mesclado em `25b5d33`, 152/152 testes). Desbloqueou integralmente as frentes Web e Mobile.
2. **Lote 2 (Clientes — Web e Mobile):**
   - **Issue #40 (`O4-02` Web):** ✅ **CONCLUÍDA** (PR #43 mesclado em `7699235`, 120/120 testes Vitest em 25 arquivos e build limpo).
   - **Issue #41 (`O4-03` Mobile):** 🚀 **LIBERADA PARA DESENVOLVIMENTO (Próxima Issue Prioritária da Onda 4)** — Controles de tamanho de texto em Flutter, destaque da data de atualização e tela/campo de descoberta assistida por necessidade com feedback acessível (`MVP-09`, `MVP-10`, `MVP-11`).
3. **Lote 3 (Fechamento e Integração da Onda 4):**
   - **Issue `O4-04` (Integração & Qualidade):** Validação ponta a ponta das 4 suítes, testes de salvaguarda anti-alucinação da IA e fallback sem cota/chave.

---

## 1. [Onda 4 - Backend] Endpoint de Busca por Necessidade com Gemini, Fallback Resiliente e Data de Atualização (`O4-01` — Issue #39) — ✅ CONCLUÍDA (PR #42)

- **Labels sugeridas:** `onda-4`, `backend`, `ai`, `mastigada`
- **Milestone:** `Onda 4 - Acessibilidade e Descoberta`
- **Prioridade:** 1ª (Marco Zero da Onda 4 — desbloqueia Web e Mobile)

```markdown
### Descrição
Implementar o endpoint de descoberta de serviços a partir do relato de necessidade em linguagem natural (`MVP-11` / `F01`) e evoluir os DTOs com informações de data de atualização e frescor da informação (`MVP-09`):
1. Criar endpoint `POST /api/v1/servicos/busca-necessidade` recebendo `{ "descricaoNecessidade": "..." }`.
2. Integrar com a API Google Gemini (`gemini-2.5-flash` via RestClient ou Spring AI - ADR-029) com chave `GEMINI_API_KEY`, injetando no prompt de sistema a lista de serviços cadastrados e instrução estrita anti-alucinação (mapear apenas para IDs reais, nunca inventar serviços).
3. Implementar fallback automático e silencioso para a busca textual por similaridade (`pg_trgm`) caso a chave não esteja configurada, ocorra timeout (> 5s) ou erro de cota (HTTP 429).
4. Adicionar nos DTOs `ServicoResumoDto` e `ServicoDetalheDto` os campos `dataAtualizacaoFormatada`, `diasDesdeAtualizacao` e `rotuloAtualizacao` (`MVP-09`).

### Onde Mexer
- `backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaRequest.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaResponse.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/dto/ServicoRecomendadoDto.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/service/DescobertaNecessidadeService.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java`
- `backend/src/main/java/com/informaju/catalogo/dto/ServicoResumoDto.java`
- `backend/src/main/java/com/informaju/catalogo/dto/ServicoDetalheDto.java`
- Testes: `DescobertaNecessidadeServiceTest.java`, `GeminiApiClientTest.java`, `ServicoControllerNecessidadeTest.java`

### Critérios de Aceite
- [ ] Endpoint `POST /api/v1/servicos/busca-necessidade` valida entrada (3 a 500 chars) e devolve HTTP 400 em entradas vazias.
- [ ] Quando a API Gemini responde com sucesso, mapeia com precisão para os IDs de serviços existentes no banco e devolve `origem: "GEMINI_AI"`.
- [ ] Em caso de falha de conexão, ausência de chave ou HTTP 429 na API Gemini, executa fallback automático para busca por trigram e devolve HTTP 200 com `origem: "FALLBACK_TEXTUAL"`.
- [ ] Resumo e detalhes incluem `dataAtualizacaoFormatada` por extenso e rótulo de frescor.
- [ ] Todos os 120 testes anteriores continuam verdes somados aos novos testes da Onda 4.

### Como Testar Localmente
- `cd backend && .\mvnw.cmd test`
```

---

## 2. [Onda 4 - Web] Controles de Tamanho de Texto (A-/A+), Destaque de Data e Busca por Necessidade (`O4-02` — Issue #40) — ✅ CONCLUÍDA (PR #43)

- **Labels sugeridas:** `onda-4`, `frontend-web`, `accessibility`, `ai`, `mastigada`
- **Milestone:** `Onda 4 - Acessibilidade e IA 1`
- **Status:** ✅ **Concluída e mesclada na `main` via PR #43 (`7699235`, 120/120 testes Vitest + build limpo)**

```markdown
### Descrição
Implementar na aplicação Web em React 19 os controles dedicados de zoom tipográfico (`MVP-10`), o destaque da data de atualização da informação oficial (`MVP-09`) e o painel acolhedor de busca por necessidade assistida por IA (`MVP-11`):
1. Criar componente `ControleTamanhoFonte.tsx` no Header com botões `A-`, `A` e `A+` (alvos >= 48px, escala 100%, 115%, 130%) com persistência em `localStorage`.
2. Adicionar badge de data de atualização no topo da tela de detalhes e nos cards (`DataAtualizacaoBadge.tsx`).
3. Criar campo/painel expansível de busca por necessidade ("Prefere explicar com suas palavras?"), consumindo `POST /api/v1/servicos/busca-necessidade`.
4. Renderizar a caixa calma de orientação com aviso legal de transparência e os cards de serviços sugeridos (com suporte ao status `origem: "FALLBACK_TEXTUAL"`).

### Onde Mexer
- `frontend-web/src/types/service.ts` (adicionar `OrigemBuscaNecessidade`, `ServicoRecomendado`, `NecessidadeBuscaResponse`, e estender `ResumoServico` e `DetalheServico`)
- `frontend-web/src/context/AcessibilidadeContext.tsx` (novo gerenciador de escala com localStorage)
- `frontend-web/src/components/ControleTamanhoFonte.tsx` (novo)
- `frontend-web/src/components/ControleTamanhoFonte.test.tsx` (novo)
- `frontend-web/src/components/Header.tsx`
- `frontend-web/src/components/detalhes/DataAtualizacaoBadge.tsx` (novo)
- `frontend-web/src/components/detalhes/DataAtualizacaoBadge.test.tsx` (novo)
- `frontend-web/src/components/BuscaNecessidade.tsx` (novo)
- `frontend-web/src/components/BuscaNecessidade.test.tsx` (novo)
- `frontend-web/src/services/servicoService.ts` (adicionar `buscarPorNecessidade`)
- `frontend-web/src/App.tsx` / `frontend-web/src/pages/BuscaServicosPage.tsx`
- `frontend-web/src/pages/DetalheServicoPage.tsx`

### Critérios de Aceite
- [ ] Botões `A-` e `A+` alteram a escala tipográfica sem quebrar o layout e persistem a escolha do usuário no `localStorage`.
- [ ] Data de atualização exibida em português claro no card de detalhes.
- [ ] Busca por necessidade exibe feedback de carregamento acessível (`aria-busy`), orientação amigável e lista de serviços sugeridos.
- [ ] Aviso explícito de que a orientação é gerada por IA com recomendação de checagem nas fontes oficiais.
- [ ] Testes Vitest 100% verdes e build limpo (`npm test && npm run build`).

### Como Testar Localmente
- `cd frontend-web && npm test && npm run build`
```

---

## 3. [Onda 4 - Mobile] Controles de Tamanho de Texto, Destaque de Data e Descoberta Assistida em Flutter (`O4-03` — Issue #41)

- **Labels sugeridas:** `onda-4`, `mobile`, `accessibility`, `ai`, `mastigada`
- **Milestone:** `Onda 4 - Acessibilidade e IA 1`
- **Prioridade:** 🚀 **1ª Prioridade Liberada para Desenvolvimento** (Backend `O4-01` e Web `O4-02` concluídos; última trilha de código da Onda 4)

```markdown
### Descrição
Evoluir o aplicativo Mobile em Flutter para suportar ajuste direto de escala de fonte (`MVP-10`), exibição destacada da data de atualização oficial (`MVP-09`) e a busca por necessidade em linguagem comum (`MVP-11`):
1. Criar `AcessibilidadeController` com persistência em `shared_preferences` para alternar entre escala padrão, grande e muito grande.
2. Adicionar widget `ControleTamanhoFonte` acessível (alvos de toque >= 56dp) no cabeçalho ou menu da AppBar.
3. Exibir no topo de `DetalhesServicoScreen` a data da última conferência com ícone de calendário e badge de frescor.
4. Adicionar campo/aba de busca por necessidade na tela inicial, consumindo o endpoint do backend e renderizando a orientação da IA com cards interativos.

### Onde Mexer
- `mobile/lib/core/theme/acessibilidade_controller.dart` (novo)
- `mobile/lib/ui/widgets/controle_tamanho_fonte.dart` (novo)
- `mobile/lib/ui/widgets/detalhes/data_atualizacao_badge.dart` (novo)
- `mobile/lib/ui/widgets/busca_necessidade_card.dart` (novo)
- `mobile/lib/ui/screens/busca_servicos_screen.dart`
- `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- `mobile/lib/data/datasources/servico_remote_datasource.dart`
- Testes: `controle_tamanho_fonte_test.dart`, `data_atualizacao_badge_test.dart`, `busca_necessidade_test.dart`

### Critérios de Aceite
- [ ] Alternância de tamanho de texto afeta toda a aplicação dinamicamente e é persistida entre reinicializações.
- [ ] Layout não quebra nem estoura em viewport de 320dp com fonte a 200% (`meetsGuideline`).
- [ ] Busca por necessidade aciona o backend e exibe a orientação acolhedora com aviso de transparência.
- [ ] `flutter analyze` com 0 issues e `flutter test` 100% verde.

### Como Testar Localmente
- `cd mobile && flutter analyze && flutter test`
```

---

## 4. [Onda 4 - Qualidade] Validação Ponta a Ponta, Salvaguardas de IA e Conformidade (`O4-04` — Issue #42)

- **Labels sugeridas:** `onda-4`, `qa`, `accessibility`, `ai`
- **Milestone:** `Onda 4 - Acessibilidade e Descoberta`
- **Prioridade:** 3ª (Finaliza a Onda 4)

```markdown
### Descrição
Validar a integração completa da Onda 4 (Release 3) em Backend, Web e Mobile:
1. Comprovar que a IA não inventa serviços e que o fallback funciona perfeitamente quando a API Gemini estiver sem cota ou indisponível.
2. Conferir conformidade dos controles de redimensionamento de texto em todos os navegadores e dispositivos.
3. Garantir 100% de testes verdes nas 4 suítes automatizadas.
```
