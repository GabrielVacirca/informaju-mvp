---
name: test-driven-development
description: Guia o desenvolvimento orientado a testes (TDD) no InformAju utilizando o ciclo Red-Green-Refactor no Spring Boot (MockMvc), React (Vitest) e Flutter (package:test).
---

# Desenvolvimento Orientado a Testes (TDD) - InformAju

No projeto InformAju, nenhuma lógica de negócio ou endpoint é implementado antes da criação do seu respectivo teste automatizado.

## O Ciclo Red-Green-Refactor

```text
[ 1. RED ] ➔ Escreva o teste automatizado primeiro. Rode no terminal e veja FALHAR.
    │
[ 2. GREEN ] ➔ Escreva a implementação mais simples possível para fazer o teste PASSAR.
    │
[ 3. REFACTOR ] ➔ Limpe o código, remova duplicações e garanta tipagem forte sem quebrar o teste.
```

## Como aplicar por Trilha

### 1. Backend (Spring Boot 3.4+ / Java 21)
- **Local:** `backend/src/test/java/com/informaju/`
- **Ferramentas:** JUnit 5, AssertJ e MockMvc.
- **Regras:**
  - Teste cenários de sucesso (ex: `200 OK` com dados).
  - Teste cenários de borda e validação (ex: termo de busca vazio deve retornar `422 Unprocessable Entity`).
  - DTOs devem ser validados como `record` imutáveis.

### 2. Frontend Web (React 19 / TypeScript / Vitest)
- **Local:** `frontend-web/src/components/*.test.tsx`
- **Ferramentas:** Vitest e React Testing Library.
- **Regras:**
  - Teste a renderização dos componentes nos 4 estados (Carregando, Vazio, Erro e Sucesso).
  - Verifique se botões possuem acessibilidade (`aria-label`, alvos de clique).

### 3. Frontend Mobile (Flutter / Dart)
- **Local:** `mobile/test/*_test.dart`
- **Ferramentas:** `flutter_test`.
- **Regras:**
  - Use `testWidgets` para validar que cards e botões são exibidos na árvore de widgets.
  - Garanta que textos principais e campos de entrada respondem aos toques do usuário.
