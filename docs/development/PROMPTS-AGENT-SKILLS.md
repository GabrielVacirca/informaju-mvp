# Guia de Modelos de Prompts por Skill — InformAju

Este guia reúne modelos de prompts prontos para copiar e colar para **cada uma das 16 Agent Skills oficiais** disponíveis na pasta `.agent/skills/` do repositório.

Qualquer desenvolvedor da equipe pode copiar o modelo, preencher as variáveis entre colchetes (`[ASSIM]`) e colar no chat com seu assistente de IA (Antigravity, Cursor, GitHub Copilot, Claude Code).

---

## 📑 Índice Rápido de Prompts

1. [Planejamento Estruturado (`writing-plans`)](#1-writing-plans-planejamento-estruturado)
2. [Execução Disciplinada de Planos (`executing-plans`)](#2-executing-plans-execução-passo-a-passo)
3. [Desenvolvimento Guiado por Testes (`test-driven-development`)](#3-test-driven-development-tdd-estrito)
4. [Depuração Sistemática de Bugs (`systematic-debugging`)](#4-systematic-debugging-diagnóstico-de-causa-raiz)
5. [Auto-Revisão Pré-PR (`requesting-code-review`)](#5-requesting-code-review-revisão-antes-do-pr)
6. [Atendimento a Pareceres de Revisão (`receiving-code-review`)](#6-receiving-code-review-refatoração-pós-review)
7. [Evidências Antes de Concluir (`verification-before-completion`)](#7-verification-before-completion-prova-real)
8. [Boas Práticas de React 19 (`react-best-practices`)](#8-react-best-practices-padrões-vercel-react-19)
9. [Acessibilidade para Público 50+ (`acessibilidade-50-mais`)](#9-acessibilidade-50-mais-silver-economy-wcag-aa)
10. [Engenharia de Interfaces Web (`frontend-ui-engineering`)](#10-frontend-ui-engineering-ui-semântica-e-acessível)
11. [Otimização de PostgreSQL e pg_trgm (`postgresql-review`)](#11-postgresql-review-banco-de-dados-e-busca)
12. [Segurança e Hardening de Código (`security-and-hardening`)](#12-security-and-hardening-segurança-e-owasp)
13. [Design de APIs e Contratos REST (`api-and-interface-design`)](#13-api-and-interface-design-contratos-estáveis)
14. [Revisão Holística de Qualidade (`code-review-and-quality`)](#14-code-review-and-quality-qualidade-multieixo)
15. [Otimização de Desempenho (`performance-optimization`)](#15-performance-optimization-performance-geral)
16. [Pipelines de CI/CD e Automação (`ci-cd-and-automation`)](#16-ci-cd-and-automation-github-actions-e-ci)

---

## 1. `writing-plans` (Planejamento Estruturado)
* **Quando usar:** No início de qualquer Issue, **antes** de criar ou editar qualquer arquivo de código.
* **Objetivo:** Forçar a IA a planejar tarefas atômicas com arquivos, assinaturas e testes previstos.

### 📋 Modelo de Prompt:
```text
Ative a skill `writing-plans`.
Estou iniciando a Issue #[NÚMERO_DA_ISSUE] ([NOME_DA_ISSUE]).
Leia a especificação em [CAMINHO_DO_GUIA_DA_FEATURE_OU_CONTRATO].

Antes de escrever qualquer código de produção, crie um plano de implementação detalhado e em fatias atômicas contendo:
1. Arquivos que serão criados ou alterados (com caminhos exatos).
2. Assinaturas de classes, métodos, DTOs e entidades necessárias.
3. Testes unitários/integração que serão escritos para cada etapa.
4. Comando exato de verificação no terminal para comprovar cada passo.

Aguarde minha aprovação do plano antes de iniciar qualquer código.
```

### 💡 Exemplo Prático (InformAju - Issue #8 Web Busca):
```text
Ative a skill `writing-plans`.
Estou iniciando a Issue #8 ([Onda 1 - Web] Tela de busca com campo acessível e listagem de cards).
Leia a especificação em docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md e o contrato da API em docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md.

Antes de escrever qualquer código, elabore um plano passo a passo com os componentes React, hooks de chamada à API GET /api/v1/servicos, testes Vitest e regras de acessibilidade 50+. Aguarde minha confirmação para executar.
```

---

## 2. `executing-plans` (Execução Passo a Passo)
* **Quando usar:** Logo após você ter aprovado o plano gerado pela skill `writing-plans`.
* **Objetivo:** Executar cada tarefa com disciplina, uma de cada vez, reportando o progresso.

### 📋 Modelo de Prompt:
```text
Ative a skill `executing-plans`.
O plano da Issue #[NÚMERO_DA_ISSUE] foi aprovado.

Execute estritamente uma tarefa por vez:
1. Mostre qual passo está iniciando.
2. Escreva o teste correspondente.
3. Implemente o código mínimo para o teste passar.
4. Execute o comando de validação no terminal e apresente a saída.
5. Peça confirmação antes de avançar para a próxima etapa do plano.
```

---

## 3. `test-driven-development` (TDD Estrito)
* **Quando usar:** Ao implementar qualquer nova regra de negócio, controller, service ou componente.
* **Objetivo:** Garantir a *Lei de Ferro*: **nenhum código entra em produção sem um teste falhando primeiro (RED -> GREEN -> REFACTOR)**.

### 📋 Modelo de Prompt:
```text
Ative a skill `test-driven-development`.
Preciso implementar a funcionalidade: [DESCREVER_A_FUNCIONALIDADE].
Tecnologia: [Spring Boot / React Vitest / Flutter test].

Siga estritamente o ciclo TDD:
Passo 1 (RED): Escreva primeiro apenas o teste automatizado que define o comportamento esperado. O teste deve falhar inicialmente. Mostre-me o código do teste e o resultado da execução.
Passo 2 (GREEN): Somente após a falha confirmada, escreva a implementação mínima para fazê-lo passar.
Passo 3 (REFACTOR): Refatore o código garantindo imutabilidade e boas práticas, sem quebrar os testes.
```

### 💡 Exemplo Prático (InformAju - Issue #10 Backend Detalhes):
```text
Ative a skill `test-driven-development`.
Preciso implementar o endpoint GET /api/v1/servicos/{id} conforme especificado na Issue #10.
Escreva primeiro o teste em ServicoControllerTest que valida o retorno 200 OK com o DetalheServicoResponse e o retorno 404 NOT_FOUND para ID inexistente. Não escreva o controller nem o service ainda.
```

---

## 4. `systematic-debugging` (Diagnóstico de Causa-Raiz)
* **Quando usar:** Sempre que um teste quebrar, um container der erro ou o build falhar.
* **Objetivo:** Descobrir a causa real por análise de logs e evidências, sem "chutes" aleatórios.

### 📋 Modelo de Prompt:
```text
Ative a skill `systematic-debugging`.
Ocorreu uma falha no componente [NOME_DO_COMPONENTE_OU_COMANDO].

Logs e saída do terminal:
```
[COLAR_AQUI_O_ERRO_COMPLETO_DO_TERMINAL_OU_LOG]
```

Siga as 4 etapas obrigatórias:
1. Reproduzir e isolar o erro exato.
2. Formular hipóteses baseadas em evidências do log (não adivinhe).
3. Testar a hipótese mais provável com mínima alteração.
4. Explicar a causa-raiz identificada e aplicar a correção definitiva.
```

---

## 5. `requesting-code-review` (Revisão Antes do PR)
* **Quando usar:** Com o código pronto e testes passando, **antes** de abrir o Pull Request no GitHub.
* **Objetivo:** Rodar uma auditoria preventiva no `git diff` para não passar bugs para a revisão de Gabriel.

### 📋 Modelo de Prompt:
```text
Ative a skill `requesting-code-review`.
Concluí a implementação da Issue #[NÚMERO_DA_ISSUE] na branch [NOME_DA_BRANCH].

Analise o meu `git diff` em relação à branch `main` e avalie:
1. Respeito aos contratos arquiteturais (ADR-018, ADR-021).
2. Ausência de violações do edital (Spring MVC, Java 21, React 19, Flutter).
3. Cobertura de testes e ausência de 'TODO' ou dados fictícios.
4. Conformidade com acessibilidade 50+ (se houver frontend).
5. Forneça um resumo dos pontos de atenção antes de eu criar o PR.
```

---

## 6. `receiving-code-review` (Refatoração Pós-Review)
* **Quando usar:** Quando o Bot de IA ou Gabriel Vacirca fizer comentários no seu Pull Request.
* **Objetivo:** Avaliar tecnicamente o feedback com rigor, sem concordâncias cegas, e refatorar com testes.

### 📋 Modelo de Prompt:
```text
Ative a skill `receiving-code-review`.
Recebi o seguinte parecer de code review no Pull Request #[NÚMERO_DO_PR]:

```text
[COLAR_AQUI_O_PARECER_DO_REVIEWER_OU_BOT]
```

Para cada ponto levantado:
1. Avalie a solidez técnica da sugestão no contexto do InformAju.
2. Se válida, proponha o plano de refatoração garantindo que os testes existentes continuem passando.
3. Se houver algum impacto negativo ou falso-positivo, explique o motivo técnico com clareza.
```

---

## 7. `verification-before-completion` (Prova Real)
* **Quando usar:** Quando você estiver prestes a dizer "terminei a tarefa".
* **Objetivo:** Exigir evidências de terminal rodando e passando antes de assumir vitória.

### 📋 Modelo de Prompt:
```text
Ative a skill `verification-before-completion`.
Estou pronto para finalizar a Issue #[NÚMERO_DA_ISSUE].

Não faça asserções sem prova. Execute no terminal os comandos de verificação:
1. Build e suíte completa de testes da camada afetada.
2. Verificação de linter/análise estática.
3. Apresente a saída real do terminal comprovando 0 erros e 0 falhas antes de aprovar a conclusão da tarefa.
```

---

## 8. `react-best-practices` (Padrões Vercel React 19)
* **Quando usar:** Sempre que escrever ou refatorar código no `frontend-web/`.
* **Objetivo:** Aplicar o guia oficial da Vercel (eliminação de waterfalls, renderização correta, performance).

### 📋 Modelo de Prompt:
```text
Ative a skill `react-best-practices`.
Vou implementar o componente [NOME_DO_COMPONENTE] no frontend web (React 19 + TypeScript + Vite + Tailwind).

Aplique rigorosamente as regras oficiais da Vercel:
1. Evite cascatas de requisições assíncronas (waterfalls).
2. Mantenha os componentes funcionais limpos, com estados locais bem delimitados.
3. Otimize a renderização e o uso de dependências no `useEffect` / `useCallback`.
4. Garanta tipagem estrita no TypeScript sem usar `any`.
```

---

## 9. `acessibilidade-50-mais` (Silver Economy / WCAG AA)
* **Quando usar:** Em **todas** as telas e componentes de Frontend Web (`frontend-web/`) e Mobile (`mobile/`).
* **Objetivo:** Cumprir os critérios de ergonomia para pessoas com 50+ anos em Aracaju.

### 📋 Modelo de Prompt:
```text
Ative a skill `acessibilidade-50-mais`.
Estou construindo a interface da tela [NOME_DA_TELA] para o [Web React / Mobile Flutter].

Aplique as regras obrigatórias de acessibilidade do InformAju:
1. Área de toque mínima de 48x48px (ou dp) para todos os botões, links e campos.
2. Contraste mínimo de 4.5:1 para texto normal e 3:1 para títulos grandes (WCAG AA).
3. Tamanho de fonte base legível (mínimo de 16px no corpo e 20px+ em cabeçalhos).
4. Linguagem simples e acolhedora, sem termos técnicos da TI ou da burocracia pública.
5. Mensagens de erro com ícone + texto explícito (nunca confiar apenas na cor vermelha).
6. Suporte completo a leitores de tela com rótulos semânticos (`aria-label` / `Semantics`).
```

---

## 10. `frontend-ui-engineering` (UI Semântica e Acessível)
* **Quando usar:** Ao arquitetar a estrutura de páginas, layouts responsivos e hierarquia de tags HTML.
* **Objetivo:** Interfaces robustas, sem quebras de layout em celulares pequenos e semântica pura.

### 📋 Modelo de Prompt:
```text
Ative a skill `frontend-ui-engineering`.
Preciso desenhar a estrutura da página [NOME_DA_PAGINA] no [React 19 / Tailwind].

Requisitos de engenharia de interface:
1. Use HTML semântico estrito (`<header>`, `<main>`, `<section>`, `<article>`, `<button>`).
2. Garanta layout 100% responsivo para telas móveis (360px a 414px) até desktop (1920px).
3. Implemente estados explícitos de: Carregamento (Skeleton), Sucesso, Vazio (Empty State) e Erro.
4. Garanta navegação completa via teclado (Focus states visíveis e bem destacados).
```

---

## 11. `postgresql-review` (Banco de Dados e Busca)
* **Quando usar:** Ao criar tabelas, queries SQL, DDLs ou índices de busca no PostgreSQL 18.6.
* **Objetivo:** Garantir uso eficiente da extensão `pg_trgm`, evitar *Full Table Scan* e estruturar ordenações rápidas.

### 📋 Modelo de Prompt:
```text
Ative a skill `postgresql-review`.
Preciso escrever o script SQL/JPQL para a funcionalidade: [DESCREVER_A_QUERY_OU_DDL].
Versão do Banco: PostgreSQL 18.6 com extensão `pg_trgm`.

Verifique:
1. Uso correto de índices GIN com `gin_trgm_ops` nas colunas de busca textual.
2. Existência de colunas normalizadas (minúsculas e sem acento) para busca indexada.
3. Prevenção de Full Table Scan usando paginação com `LIMIT` e `OFFSET` / `Pageable`.
4. Ordenação otimizada respeitando os critérios de relevância do ADR-021.
```

---

## 12. `security-and-hardening` (Segurança e OWASP)
* **Quando usar:** Ao criar endpoints, receber entradas de usuários ou manipular autenticação/sessão.
* **Objetivo:** Bloquear injeção de SQL, sanitizar dados e proteger contratos públicos.

### 📋 Modelo de Prompt:
```text
Ative a skill `security-and-hardening`.
Audite e implemente a segurança no componente [NOME_DO_CONTROLLER_OU_ENDPOINT].

Garanta as defesas:
1. Rejeição imediata de parâmetros de query estranhos/desconhecidos (evita poluição HTTP).
2. Validação estrita de limites numéricos (páginas entre 1 e 1000, limites de string).
3. Consultas preparadas no banco (sem concatenação manual de SQL/JPQL).
4. Headers de segurança adequados (ex: `Cache-Control: no-store` para impedir cache indevido).
5. Mascaramento ou não-exposição de stacktraces técnicos para o cliente final.
```

---

## 13. `api-and-interface-design` (Contratos Estáveis)
* **Quando usar:** Ao desenhar novos endpoints REST ou definir contratos entre Frontend e Backend.
* **Objetivo:** APIs estáveis, padronizadas, com envelopes `data`/`meta` e `error` consistentes (ADR-021).

### 📋 Modelo de Prompt:
```text
Ative a skill `api-and-interface-design`.
Preciso modelar o contrato REST do endpoint: [METODO_HTTP] [CAMINHO_DO_ENDPOINT].

Diretrizes obrigatórias:
1. Seguir a convenção RESTful e JSON envelope do InformAju:
   - Sucesso: `{ "data": ..., "meta": ... }`
   - Erro: `{ "error": { "code": ..., "message": ..., "requestId": ..., "details": [...] } }`
2. No Java 21, use exclusivamente `record` para todos os DTOs (imutabilidade garantida).
3. Nunca exponha entidades JPA de banco diretamente na resposta da API.
4. Forneça o payload JSON de exemplo para os cenários de 200 OK, 400 Bad Request e 404/422.
```

---

## 14. `code-review-and-quality` (Qualidade Multieixo)
* **Quando usar:** Para avaliar código sob múltiplos ângulos: legibilidade, DRY, manutenibilidade e arquitetura.
* **Objetivo:** Elevar o nível de qualidade do código antes da avaliação final dos professores da disciplina.

### 📋 Modelo de Prompt:
```text
Ative a skill `code-review-and-quality`.
Faça uma revisão profunda e construtiva nos arquivos: [LISTA_DE_ARQUIVOS].

Avalie sob os 5 eixos de qualidade:
1. **Corretude:** A lógica cumpre a regra de negócio sem falhas de borda?
2. **Manutenibilidade:** O código é limpo, legível e autoexplicativo (Clean Code)?
3. **Padrão Arquitetural:** Respeita Spring MVC / Monólito Modular e a separação de camadas?
4. **Resiliência:** Tratamento adequado de exceções e entradas inesperadas?
5. **Legibilidade:** Nomes de métodos e variáveis estão em português claro e expressivo?
```

---

## 15. `performance-optimization` (Performance Geral)
* **Quando usar:** Quando uma query estiver lenta, a renderização travar ou o payload estiver pesado.
* **Objetivo:** Tempo de resposta abaixo de 200ms na API e 60 FPS nas animações mobile/web.

### 📋 Modelo de Prompt:
```text
Ative a skill `performance-optimization`.
Estou otimizando a performance do recurso [ENDPOINT_OU_TELA].

Analise e aplique melhorias para:
1. Reduzir a carga de dados transitada (projeções DTO enxutas em vez de objetos inteiros).
2. Otimizar a consulta no banco (eliminar N+1 queries, verificar índices GIN).
3. No Frontend, evitar re-renderizações desnecessárias e reduzir o tamanho dos bundles JS.
4. No Mobile Flutter, usar `const` construtores e renderização preguiçosa (`ListView.builder`).
```

---

## 16. `ci-cd-and-automation` (GitHub Actions e CI)
* **Quando usar:** Ao criar ou modificar workflows em `.github/workflows/`, jobs de teste ou regras de build.
* **Objetivo:** Feedback rápido nos PRs, cache de dependências e pipelines à prova de quebra.

### 📋 Modelo de Prompt:
```text
Ative a skill `ci-cd-and-automation`.
Preciso configurar ou ajustar o workflow de CI em `.github/workflows/[NOME_DO_ARQUIVO.yml]`.

Garanta as boas práticas:
1. Execução paralela dos jobs independentes (Backend, Web, Mobile, Code Review).
2. Uso adequado de cache (Maven `.m2`, npm, Gradle/Flutter).
3. Tratamento seguro de secrets (chaves de API como `GEMINI_API_KEY`).
4. Feedback claro nos checks do Pull Request para que o desenvolvedor saiba exatamente onde houve falha.
```

---
*InformAju MVP — Documento mantido pela liderança técnica do projeto.*
