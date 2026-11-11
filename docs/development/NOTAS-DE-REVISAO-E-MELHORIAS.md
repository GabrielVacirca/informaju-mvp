# Notas de Revisão de Código e Melhorias Futuras — InformAju

Este documento registra o histórico pedagógico e técnico de sugestões de refatoração identificadas durante as revisões de código (feitas pelo **Bot de IA / Gemini Code Reviewer** e revisores humanos), servindo como backlog de melhorias de arquitetura, Clean Code e manutenibilidade.

---

## 📌 PR #14 — Issue #7: DDL Inicial e Endpoint GET /api/v1/servicos
- **Autor da PR:** Yuri Cruz
- **Revisor Humano:** Gabriel Vacirca
- **Data do Merge:** 05/11/2026
- **Status:** Aprovado e Mesclado na `main` via *Squash and Merge*.

### 🟢 Pontos Fortes Elogiados:
1. **Records em Java 21:** DTOs imutáveis, tipados e concisos.
2. **Encapsulamento de Entidade:** O controller não expõe `@Entity` JPA, apenas DTOs públicos protegidos.
3. **TDD:** Suíte completa de testes com MockMvc e repositório mockado em memória.
4. **Ranking de Busca no SQL:** Ordenação por similaridade/relevância (Nome exato > Nome parcial > Descrição), fundamental para a busca pública.
5. **Normalização Unicode:** `TermoNormalizador` tratando `NFD` e `Case Folding` (ex: "CRÁS" == "cras").

### 🟡 Backlog de Melhorias Técnicas Sugeridas:
As melhorias abaixo foram mapeadas para execução nas etapas de polimento técnico do backend:

1. **[Concluído no PR #27 / Issue #20] Abstração de Validação de Parâmetros e RequestId via Filter/Interceptor:**
   - **Problema:** O `ServicoController` faz a verificação manual de query params proibidos e gera `requestId` com `UUID.randomUUID()`.
   - **Resolução (PR #27):** Criado `RequestTraceFilter extends OncePerRequestFilter` (`com.informaju.common.filter`) para resolver/gerar `X-Request-Id` e propagá-lo no atributo da requisição e no cabeçalho de resposta, mantendo fallback no controller/handler quando invocados fora da cadeia HTTP.

2. **Centralização DRY de Validação do Termo de Busca:**
   - **Problema:** `termo == null` é checado tanto no Controller quanto no `TermoNormalizador.normalizar()`.
   - **Melhoria Futura:** Deixar a validação de presença e formato do termo centralizada na camada de serviço/normalizador.

3. **[Concluído no PR #27 / Issue #20] Rastreabilidade Global com SLF4J MDC:**
   - **Problema:** O `GlobalExceptionHandler` recria um novo `requestId` em caso de erro, dificultando a correlação de logs.
   - **Resolução (PR #27):** `RequestTraceFilter` injeta `requestId` no `MDC` (`SLF4J`) no início da requisição e realiza limpeza em bloco `finally`.

---


## 📌 PR #19 — Issue #12: Tela de Detalhes do Serviço no Mobile (Flutter)
- **Branch:** `feature/issue-12-mobile-detalhes`
- **Revisor Humano Designado:** Gabriel Vacirca
- **Data da Implementação e Refinamentos:** 09–10/11/2026
- **Status:** Aprovado e Mesclado na `main` via PR #19 (`2da86a2`) em 10/11/2026 (4/4 checks do GitHub Actions aprovados; `46` testes Mobile e `0` issues no `flutter analyze`).

### 🟢 Pontos Fortes Elogiados:
1. **Parsing Defensivo (ADR-021):** Uso de `whereType<Map<String, dynamic>>()` e fallbacks seguros na deserialização dos DTOs.
2. **Linguagem Acolhedora e Anti-Jargão:** Conversão de exceções de rede/timeout e HTTP `404`/`429` em mensagens humanas para o público 50+.
3. **TDD Contínuo:** Modelos, datasource (`MockClient`), formatadores, widgets isolados e fluxos completos entre telas guiados por testes.

### ✅ Refinamentos Aplicados Diretamente no PR #19:
1. **Imutabilidade Real em Runtime (`List.unmodifiable`):** Listas dos DTOs congeladas após ordenação por `ordem`, evitando mutações acidentais na camada de UI.
2. **Padronização de Datas com `package:intl` (`DataFormatter`):** Remoção da duplicação de `_formatarData` entre `AvisoFonteBanner` e `SecaoFontesOficiais`, adotando `DateFormat('dd/MM/yyyy', 'pt_BR')` com inicialização segura.
3. **Tratamento Explícito de HTTP `429` (`Retry-After`) e DRY HTTP:** Unificação do tratamento de erros em `_executarGet<T>` no `CatalogoApiClient`, com suporte a `Retry-After` numérico sem inventar prazos.
4. **Resiliência em Fonte `200%` e `320dp`:** Remoção de alturas fixas (`SizedBox(height: 48/56)`) nos botões em favor de `ConstrainedBox(minHeight: ...)`, adaptação de `CabecalhoAcesso`, `PaginacaoBusca` e `SecaoExplicacao` com `Wrap`/`Flexible`, e eliminação da seta duplicada no botão *"Voltar aos resultados"*.
5. **Preservação de Scroll (`PageStorageKey`) e Foco no Retorno:** `ScrollController` gerenciado + `PageStorageKey` em `BuscaServicosScreen`, unfocus do campo de busca na submissão e foco preservado no botão do `CardServico` acionado, evitando salto de rolagem para o topo ao retornar.

### 🟡 Backlog Técnico de Infraestrutura (CI):
1. **[Concluído no PR #26 / Issue #21] Recorte de Diff no Bot de Code Review (`.github/scripts/ai-code-review.js`):**
   - **Problema:** O limite `diff.slice(0, 50000)` trunca diffs grandes quando há planos extensos em `docs/` antes dos arquivos de código (`backend/`, `frontend-web/`, `mobile/`), impedindo que o modelo veja as alterações de código-fonte.
   - **Resolução (PR #26):** Implementado `priorizarDiffParaReview` ordenando blocos de código (`backend/`, `frontend-web/`, `mobile/`, `scripts/`, `.github/`) antes de `docs/` e demais caminhos, estruturado o script em 3 camadas e adicionada suíte com `9/9` testes em `.github/scripts/ai-code-review.test.mjs`.

---

## 📌 PRs #26, #27, #28 e #29 — Avanço da Onda 2 (CI, Backend e Web Completo)
- **PR #26 (`c3a8c2b` — Issue #21 / Bot CI):** Concluída a priorização de código no recorte de 50 KB (`CT-O2-14`) com sanitização de segredos e guarda de entrypoint CLI (`9/9` testes `node --test`). *Melhoria futura sugerida na revisão do PR #26:* incluir `node --test .github/scripts/ai-code-review.test.mjs` como etapa automática no workflow `.github/workflows/ci.yml`.
- **PR #27 (`9938559` — Issue #20 / Backend Onda 2):** Implementados `NaturezaItemPublicado`, `SituacaoBlocoPublicado`, extensões retrocompatíveis nos DTOs, `ConteudoDetalheParser` resiliente por campo, `UrlOficialValidador`, `RequestTraceFilter` + `MDC` e seed `scripts/db/03-seed-cras-detalhes.sql` atualizado (`87/87` testes Maven verdes). Para evitar defasagem em bancos locais já inicializados desde a Onda 1, o `docker-compose.yml` recebeu o serviço idempotente `db-sync`.
- **PR #28 (`ade9f1d` — Issue #22 / Web Documentos & Etapas):** Implementados `urlOficial.ts`, badges de natureza com contraste AA, fonte por item desduplicada, caixa calma de confirmação oficial e cartões neutros `RN-05` em `BlocosConteudo.tsx`, além de ajuste menor em `mobile/lib/ui/screens/busca_servicos_screen.dart` (`49/49` testes Vitest no PR; `46/46` testes Flutter e `0` issues no `flutter analyze`). *Observação técnica:* o `frontend-web/package.json` passou a declarar `"vitest": "^5.1.0"` — manter atenção no alinhamento do lockfile em futuras instalações limpas (`npm ci`).
- **PR #29 (`f9800cb` — Issue #24 / Web Rota Estável & Compartilhar Orientação):** Implementados `compartilharOrientacao.ts` (`RN-10`), `BotaoCompartilharOrientacao.tsx` (Web Share / Clipboard com região `aria-live="polite"` persistente) e roteamento SPA `/servicos/{servicoId}` em `App.tsx`, `Header.tsx`, `DetalheServicoPage.tsx` e `servicoService.ts` (`popstate`, `document.title`, foco defensivo, HTTP 400/404 amigável). Suíte Web com **`77/77` testes Vitest verdes** (`19` arquivos) e build Vite limpo. *Nota de infraestrutura futura:* configurar fallback de SPA (`try_files` / `/index.html` no S3/CloudFront/Nginx) antes do deploy em produção para suportar abertura direta de links `/servicos/{servicoId}`.
