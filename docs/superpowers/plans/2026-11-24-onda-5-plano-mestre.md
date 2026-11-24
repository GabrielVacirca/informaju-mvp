# Plano Mestre de Implementação — Onda 5 (Compreender e Explorar / Release 4 — Fechamento do MVP)

**Data:** 24/11/2026  
**Milestone:** `Onda 5 - Compreensao e IA 2`  
**Escopo:** `MVP-12` (Orientação em linguagem simples) e `MVP-13` (Explorar serviços por categoria)  
**Contratos:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md`  
**Handoff Visual:** `docs/design/HANDOFF-ONDA-5.md`  
**Guia Prático:** `docs/features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md`

---

## Estratégia de Execução em 3 Lotes

### Lote 1 — Marco Zero Backend (`O5-01`)
1. **DDL & Seed (`scripts/db/05-add-categorias-servicos.sql`):**
   - Adicionar `categoria_slug`, `categoria_nome`, `categoria_descricao` em `servicos` + índice `idx_servicos_categoria_slug`.
   - Categorizar os 12 serviços publicados de Aracaju em 6 categorias cidadãs.
2. **Entidade & Repositório (`Servico.java`, `ServicoRepository.java`):**
   - Mapear colunas de categoria em `Servico`.
   - Adicionar consultas de listagem de categorias com contagem (`listarCategoriasPublicadas`) e busca filtrada por `categoria_slug` (sozinha e combinada com `pg_trgm`).
3. **Contratos & Endpoints de Categorias (`MVP-13`):**
   - Criar `CategoriaResumoDto`, `ListaCategoriasResponse`, `CategoriaController` (`GET /api/v1/categorias`).
   - Evoluir `ServicoController` (`GET /api/v1/servicos?categoria=...`), `ServicoService`, `ResumoServicoDto` e `DetalheServicoDto` mantendo 100% de retrocompatibilidade ADR-021.
4. **Orientação em Linguagem Simples (`MVP-12`):**
   - Criar `OrigemLinguagemSimples` (`GEMINI_AI`, `FALLBACK_ESTRUTURADO`), `OrientacaoLinguagemSimplesResponse`.
   - Estender `GeminiApiClient` com `gerarLinguagemSimples(...)` usando schema JSON estrito, header `x-goog-api-key` e salvaguarda anti-alucinação.
   - Criar `OrientacaoLinguagemSimplesService` com fallback determinístico estruturado a partir dos blocos publicados e preenchimento exclusivo de `fontesOficiais` a partir do banco.
   - Expor `POST /api/v1/servicos/{servicoId}/linguagem-simples` em `ServicoController`.
5. **Verificação TDD Backend:**
   - Testes unitários e MockMvc cobrindo `CT-O5-01` a `CT-O5-06` + toda a suíte anterior (`152` testes preservados).

### Lote 2 — Clientes Web (`O5-02`) e Mobile (`O5-03`) em Paralelo
- **`O5-02` (Web — React 19 / TypeScript / Vitest):**
  - Tipos e métodos `listarCategorias`, `buscarServicos({ termo, categoria })` e `obterOrientacaoLinguagemSimples` em `servicoService.ts`.
  - Componente `ListaCategorias.tsx` na busca com preservação de estado ao voltar de detalhes.
  - Componente `OrientacaoLinguagemSimples.tsx` em `DetalheServicoPage.tsx` com distinção clara da fonte oficial, `pontosDeAtencao`, `fontesOficiais` e `avisoTransparencia`.
  - Testes Vitest + build `tsc -b && vite build`.
- **`O5-03` (Mobile — Flutter 3.29+ / Dart 3.7+):**
  - Modelos `CategoriaResumo`, `OrientacaoLinguagemSimples` e métodos no `CatalogoApiClient`.
  - Widget `ListaCategoriasWidget` (alvos $\ge 56\text{dp}$, `Semantics(selected)`) em `BuscaServicosScreen`.
  - Widget `OrientacaoLinguagemSimplesCard` (botão 56dp, resiliência `320dp @ 200%`, links reais) em `DetalhesServicoScreen`.
  - `flutter analyze` (0 issues) + `flutter test` 100% verde.

### Lote 3 — Fechamento do MVP (`O5-04`)
- Executar todas as 4 suítes automatizadas (Maven, Vitest + build, Flutter analyze + test, Node CI).
- Validar `CT-O5-01` a `CT-O5-12` com e sem `GEMINI_API_KEY`.
- Atualizar documentação final marcando o MVP (Ondas 1 a 5) 100% entregue na `main`.
