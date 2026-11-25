# Issues Prontas para os Devs — Onda 5 (Compreender e Explorar / Release 4 — Fechamento do MVP)

**Milestone no GitHub:** `Onda 5 - Compreensao e IA 2` (Milestone #6)  
**Status (25/11/2026):** **Onda 5 e MVP 100% Concluídos na `main`!** Issues **#45 (`O5-01` Backend — PR #48)**, **#46 (`O5-02` Web — PR #49)** e **#47 (`O5-03` Mobile — PR #50)** implementadas, revisadas e mescladas na `main`, seguidas pela homologação de usabilidade e auditoria Playwright (`O5-04`).  
**Base documental:**
- [`docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md`](../features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md) (v1.0.0)
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md) (v1.0.0)
- [`docs/design/HANDOFF-ONDA-5.md`](../design/HANDOFF-ONDA-5.md) (v1.0.0)
- [`docs/superpowers/plans/2026-11-24-onda-5-plano-mestre.md`](../superpowers/plans/2026-11-24-onda-5-plano-mestre.md)
- [`docs/development/BACKLOG-E-CRITERIOS-DE-ACEITE.md`](../development/BACKLOG-E-CRITERIOS-DE-ACEITE.md) (`MVP-12`, `MVP-13`)

---

## Ordem de Execução e Paralelismo

1. **Lote 1 (Marco Zero da Onda 5 — Backend):**
   - **[Issue #45 (`O5-01` Backend)](https://github.com/GabrielVacirca/informaju-mvp/issues/45):** Categorias (`GET /api/v1/categorias`, filtro `?categoria=` em `GET /api/v1/servicos`, script SQL `05-add-categorias-servicos.sql`) + Orientação em Linguagem Simples (`POST /api/v1/servicos/{servicoId}/linguagem-simples` com Gemini e `FALLBACK_ESTRUTURADO`). *(🚀 LIBERADA PARA DESENVOLVIMENTO — 1ª Prioridade / Marco Zero)*
2. **Lote 2 (Clientes — Web e Mobile em paralelo após Issue #45):**
   - **[Issue #46 (`O5-02` Web)](https://github.com/GabrielVacirca/informaju-mvp/issues/46):** Exploração por categorias na busca + painel *"Explicar em linguagem mais simples"* na tela de detalhes em React 19. *(⏳ Aguardando Issue #45)*
   - **[Issue #47 (`O5-03` Mobile)](https://github.com/GabrielVacirca/informaju-mvp/issues/47):** Exploração por categorias + orientação em linguagem simples em Flutter 3.29+ (`>= 56dp`, `320dp @ 200%`). *(⏳ Aguardando Issue #45)*
3. **Lote 3 (Fechamento do MVP):**
   - **`O5-04` (Qualidade & Fechamento do MVP):** Validação ponta a ponta das 4 suítes, conferência `CT-O5-01` a `CT-O5-12` e encerramento das 5 ondas do MVP.

---

## 1. [Onda 5 - Backend] Categorias de Serviços e Orientação em Linguagem Simples com Gemini + Fallback (`O5-01` — [Issue #45](https://github.com/GabrielVacirca/informaju-mvp/issues/45))

- **Labels sugeridas:** `onda-5`, `backend`, `database`, `ai`, `mastigada`
- **Milestone:** `Onda 5 - Compreensao e IA 2`
- **Prioridade:** 1ª (Marco Zero da Onda 5 — desbloqueia Web e Mobile)

### Descrição
1. Criar script SQL idempotente `scripts/db/05-add-categorias-servicos.sql` adicionando `categoria_slug`, `categoria_nome` e `categoria_descricao` em `servicos` com índice B-tree e categorizando os 12 serviços publicados.
2. Criar endpoint `GET /api/v1/categorias` listando categorias ordenadas com contagem de serviços publicados.
3. Evoluir `GET /api/v1/servicos` para aceitar `?categoria=` (sozinho ou combinado com `?termo=`), preservando `HTTP 422 TERMO_OBRIGATORIO` quando ambos estiverem ausentes, e incluir `categoriaSlug`/`categoriaNome` em `ResumoServicoDto` e `DetalheServicoDto`.
4. Criar endpoint `POST /api/v1/servicos/{servicoId}/linguagem-simples` com `GeminiApiClient` (schema restrito, anti-alucinação) e fallback determinístico `FALLBACK_ESTRUTURADO`, preenchendo `fontesOficiais` exclusivamente do banco.

### Critérios de Aceite
- [ ] `CT-O5-01` a `CT-O5-06` cobertos por testes unitários e MockMvc.
- [ ] `cd backend && .\mvnw.cmd test` 100% verde preservando os 152 testes anteriores.

---

## 2. [Onda 5 - Web] Exploração por Categorias e Orientação em Linguagem Simples em React 19 (`O5-02` — [Issue #46](https://github.com/GabrielVacirca/informaju-mvp/issues/46))

- **Labels sugeridas:** `onda-5`, `frontend-web`, `accessibility`, `ai`, `mastigada`
- **Milestone:** `Onda 5 - Compreensao e IA 2`
- **Dependência:** `O5-01`

### Descrição
1. Consumir `GET /api/v1/categorias`, `GET /api/v1/servicos?categoria=...` e `POST /api/v1/servicos/{servicoId}/linguagem-simples`.
2. Criar `ListaCategorias.tsx` com botões $\ge 48\text{px}$, `aria-pressed`, contagem de serviços e preservação do filtro ao navegar para detalhes e voltar.
3. Criar `OrientacaoLinguagemSimples.tsx` em `DetalheServicoPage.tsx` com botão sob demanda, `aria-busy`, resumo, passos, documentos, pontos de atenção, links de fontes oficiais e aviso transparente distinguindo orientação simplificada de fonte oficial.

### Critérios de Aceite
- [ ] `CT-O5-07` e `CT-O5-08` cobertos por testes Vitest.
- [ ] `cd frontend-web && npm test && npm run build` 100% verde e limpo.

---

## 3. [Onda 5 - Mobile] Exploração por Categorias e Orientação em Linguagem Simples em Flutter (`O5-03` — [Issue #47](https://github.com/GabrielVacirca/informaju-mvp/issues/47))

- **Labels sugeridas:** `onda-5`, `mobile`, `accessibility`, `ai`, `mastigada`
- **Milestone:** `Onda 5 - Compreensao e IA 2`
- **Dependência:** `O5-01`

### Descrição
1. Estender `CatalogoApiClient` e modelos Dart com `CategoriaResumo`, `OrientacaoLinguagemSimples` e parâmetro `categoria` em `buscarServicos`.
2. Criar `ListaCategoriasWidget` ($\ge 56\text{dp}$, `Semantics(selected)`) em `BuscaServicosScreen` preservando seleção ao abrir detalhes e retornar.
3. Criar `OrientacaoLinguagemSimplesCard` em `DetalhesServicoScreen` com botão 56dp, exibição estruturada resiliente em `320dp @ 200%` e links reais via `AbridorLinkExterno`.

### Critérios de Aceite
- [ ] `CT-O5-09` e `CT-O5-10` cobertos por testes Flutter.
- [ ] `cd mobile && flutter analyze && flutter test` com 0 issues e 100% verde.

---

## 4. [Onda 5 - Qualidade] Validação Ponta a Ponta e Fechamento do MVP (`O5-04`)

- **Labels sugeridas:** `onda-5`, `qa`, `accessibility`, `ai`
- **Milestone:** `Onda 5 - Compreensao e IA 2`
- **Dependência:** `O5-02` e `O5-03`

### Descrição
Validar ponta a ponta `CT-O5-01` a `CT-O5-12`, confirmar todas as 4 suítes verdes (Backend, Web, Mobile, CI) e formalizar o encerramento das 5 ondas do MVP.
