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

1. **Abstração de Validação de Parâmetros e RequestId via Filter/Interceptor:**
   - **Problema:** O `ServicoController` faz a verificação manual de query params proibidos e gera `requestId` com `UUID.randomUUID()`.
   - **Melhoria Futura:** Mover a validação de parâmetros desconhecidos e a injeção do cabeçalho `X-Request-Id` para um `OncePerRequestFilter` ou `HandlerInterceptor` do Spring MVC.
   - **Benefício:** Deixa o controller focado puramente em roteamento HTTP e desacoplado de infraestrutura.

2. **Centralização DRY de Validação do Termo de Busca:**
   - **Problema:** `termo == null` é checado tanto no Controller quanto no `TermoNormalizador.normalizar()`.
   - **Melhoria Futura:** Deixar a validação de presença e formato do termo centralizada na camada de serviço/normalizador.

3. **Rastreabilidade Global com SLF4J MDC:**
   - **Problema:** O `GlobalExceptionHandler` recria um novo `requestId` em caso de erro, dificultando a correlação de logs.
   - **Melhoria Futura:** Injetar o `requestId` gerado no início da requisição no `MDC` (Mapped Diagnostic Context) do SLF4J, garantindo que todos os logs e a resposta de erro utilizem exatamente o mesmo ID de correlação.

---
