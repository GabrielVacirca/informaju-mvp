# Guia Prático da Feature 07: Linguagem Simples e Categorias (Onda 5 — Fechamento do MVP)

**Versão:** 1.0.0  
**Data:** 24/11/2026  
**Features cobertas:** `MVP-12` (Receber orientação em linguagem simples) e `MVP-13` (Explorar serviços por categoria)  
**Contratos de referência:** `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md`  
**Handoff visual:** `docs/design/HANDOFF-ONDA-5.md`

---

## 1. Por que esta feature existe?

Na **Onda 5 (última onda do MVP)**, fechamos as duas últimas jornadas do Sequenciador da Lean Inception:
- **Dona Irene** abre o InformAju sem saber o nome de um serviço: ela toca em **"Saúde"** ou **"Transporte e Mobilidade"** e encontra rapidamente os serviços disponíveis em Aracaju (`MVP-13`).
- **Seu Adamastor** abre os detalhes de um serviço com termos técnicos (ex.: *CadÚnico*, *BPC/LOAS*, *Isenção de IPTU*) e toca em **"Explicar em linguagem mais simples"** para ler uma orientação curta, humana e fiel, sempre com a fonte oficial ao lado (`MVP-12`).

---

## 2. Arquitetura nas 3 Camadas

### 2.1. Backend (`O5-01`)
1. **Banco de Dados (`scripts/db/05-add-categorias-servicos.sql`):**
   - Adiciona `categoria_slug`, `categoria_nome`, `categoria_descricao` na tabela `servicos` com índice `idx_servicos_categoria_slug` e popula as 6 categorias para os 12 serviços de Aracaju.
2. **Categorias (`GET /api/v1/categorias` e `GET /api/v1/servicos?categoria=...`):**
   - `CategoriaController` expõe `GET /api/v1/categorias` retornando `ApiResponse<ListaCategoriasResponse>`.
   - `ServicoController` e `ServicoService` aceitam `categoria` opcional em `GET /api/v1/servicos`, mantendo `termo` obrigatório apenas quando `categoria` também estiver ausente.
   - `ResumoServicoDto` e `DetalheServicoDto` incluem `categoriaSlug` e `categoriaNome`.
3. **Linguagem Simples (`POST /api/v1/servicos/{servicoId}/linguagem-simples`):**
   - `OrientacaoLinguagemSimplesService` carrega o serviço publicado do banco, extrai seus blocos reais e aciona `GeminiApiClient.gerarLinguagemSimples(...)` com schema JSON restrito e prompt anti-alucinação.
   - Em qualquer falha do Gemini (sem chave, timeout, HTTP 429, erro de parsing), monta `FALLBACK_ESTRUTURADO` diretamente a partir dos dados oficiais publicados.
   - `fontesOficiais` sempre vem do banco (nunca gerada pela IA).

### 2.2. Frontend Web (`O5-02`)
- **Categorias (`MVP-13`):** Componente `ListaCategorias.tsx` com botões $\ge 48\text{px}$, `aria-pressed`, contagem de serviços e filtro integrado ao `App.tsx` preservando categoria ao abrir/voltar de detalhes.
- **Linguagem Simples (`MVP-12`):** Componente `OrientacaoLinguagemSimples.tsx` em `DetalheServicoPage.tsx` acionado sob demanda via `POST /api/v1/servicos/{servicoId}/linguagem-simples`, exibindo resumo, para quem serve, passos, documentos, pontos de atenção, fontes oficiais e aviso de transparência.

### 2.3. Frontend Mobile (`O5-03`)
- **Categorias (`MVP-13`):** Widget `ListaCategoriasWidget` em Flutter com alvos $\ge 56\text{dp}$, `Semantics(selected: ...)`, integrado à `BuscaServicosScreen` preservando seleção ao navegar para `DetalhesServicoScreen`.
- **Linguagem Simples (`MVP-12`):** Widget `OrientacaoLinguagemSimplesCard` em `DetalhesServicoScreen` com botão 56dp, loading acessível, fallback amigável, links reais via `AbridorLinkExterno` e resiliência em `320dp @ 200%`.

---

## 3. Checklist Rápido de Verificação

- [ ] `cd backend && .\mvnw.cmd test` — 100% verde
- [ ] `cd frontend-web && npm test && npm run build` — 100% verde e build limpo
- [ ] `cd mobile && flutter analyze && flutter test` — 0 issues e 100% verde
- [ ] `node --test .github/scripts/ai-code-review.test.mjs` — 9/9 verdes
- [ ] Testado com e sem `GEMINI_API_KEY` (validando `GEMINI_AI` e `FALLBACK_ESTRUTURADO`)
