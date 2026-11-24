# Handoff Visual e de Acessibilidade: Onda 5 (Release 4 — Fechamento do MVP)

**Versão:** 1.0.0  
**Data:** 24/11/2026  
**Status:** Especificação de design e interação para Web (React 19) e Mobile (Flutter)  
**Identidade Visual:** Acesso v1.1.0 (Aracaju/SE)  
**Público-alvo prioritário:** Pessoas com 50 anos ou mais (Silver Economy / WCAG AA)

---

## 1. Componente: Explorar Serviços por Categoria (`MVP-13`)

### Localização
- **Web e Mobile:** Na tela inicial (`BuscaServicosPage` / `BuscaServicosScreen`), exibida em uma seção clara *"Explorar por assunto"* logo abaixo da área de busca, permitindo descoberta visual imediata mesmo sem digitar nenhum termo.

### Anatomia dos Cartões/Botões de Categoria
- Botão/chip de categoria com **altura mínima de 48px (Web) e 56dp (Mobile)**, padding generoso e texto sem abreviações.
- Mostra:
  - Nome da categoria em destaque (ex.: **Saúde**)
  - Quantidade clara de serviços (ex.: `3 serviços` ou `1 serviço`)
- **Estado padrão:** Fundo branco `#FFFFFF`, borda `#CBD5E1`, texto `#1E293B`.
- **Estado selecionado (`aria-pressed="true"` / `Semantics(selected: true)`):** Fundo `#084F4F` (azul-petróleo Acesso), texto `#FFFFFF` (contraste > 8:1), borda `#084F4F`.
- **Ação de limpeza:** Quando uma categoria está ativa, exibir banner/chip calmo *"Mostrando serviços de: Saúde"* com botão acessível *"Ver todas as categorias / Limpar filtro"* (`>= 48px` Web / `>= 56dp` Mobile).
- **Retorno sem perda de contexto:** Ao abrir um serviço filtrado por categoria e clicar em *"Voltar aos resultados"*, a categoria selecionada, a lista e a posição de rolagem permanecem preservadas.

---

## 2. Componente: Orientação em Linguagem Simples (`MVP-12`)

### Localização
- **Web (`DetalheServicoPage.tsx`) e Mobile (`DetalhesServicoScreen.dart`):** Logo abaixo da explicação oficial do serviço (e antes dos blocos detalhados de documentos/etapas/atendimento), como uma ação opcional e sob demanda.

### Botão Acionador
- Texto claro e acolhedor: **"Explicar em linguagem mais simples"** (com ícone de livro/texto simplificado `aria-hidden="true"`).
- Altura mínima: `48px` (Web) / `56dp` (Mobile).
- Cor: Secundária destacada `#E6F3F1` com borda `#0D6E6E` e texto `#084F4F` (contraste > 7:1).
- Ao clicar durante o carregamento: exibe indicador calmo *"Preparando explicação mais simples..."* (`aria-busy="true"` / `role="status"`).

### Painel de Orientação Simplificada
1. **Cabeçalho e Distinção Clara da Fonte Oficial:**
   - Fundo `#E6F3F1` com borda lateral esquerda de `4px` `#0D6E6E`.
   - Badge/etiqueta no topo: **"Orientação em linguagem simples"** (nunca confundir com texto oficial do órgão).
   - Botão recolher/fechar acessível (*"Ocultar explicação simples"*).
2. **Blocos Internos Curtos e Escaneáveis:**
   - **Em resumo:** parágrafo curto (`resumoSimples`).
   - **Para quem serve:** texto claro (`paraQuemServe`).
   - **O que fazer (passos principais):** lista numerada simples (`passosPrincipais`), exibida apenas se não vazia.
   - **Documentos principais:** lista com marcadores (`documentosPrincipais`), exibida apenas se não vazia.
   - **Pontos de atenção e limites:** caixa suave `#FFF8EB` com borda `#D97706` destacando condições e exceções (`pontosDeAtencao`).
3. **Acesso Direto às Fontes Oficiais & Aviso de Transparência:**
   - Lista de links oficiais (`fontesOficiais`) com abertura segura e indicação de link externo.
   - Nota discreta de transparência (`avisoTransparencia`) explicando se veio de apoio de IA (`GEMINI_AI`) ou resumo estruturado local (`FALLBACK_ESTRUTURADO`), reforçando que a orientação simplificada não substitui a fonte oficial.

### Resiliência 50+ (WCAG AA)
- Funciona em `320px/320dp` com zoom/escala a `200%` sem overflow horizontal nem sobreposição.
- Nenhum texto truncado com reticências que esconda condições ou limites do serviço.
