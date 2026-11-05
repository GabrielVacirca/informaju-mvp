---
name: requesting-code-review
description: Checklist e auto-avaliação do diff antes de abrir um Pull Request para Gabriel Vacirca. Garante que o código atende aos padrões do InformAju antes de ser submetido à revisão humana.
---

# Auto-Revisão Pré-PR (Requesting Code Review)

Antes de abrir um Pull Request ou solicitar revisão humana de Gabriel Vacirca, o desenvolvedor (ou agente de IA) deve inspecionar o próprio `git diff` contra este checklist rigoroso.

## 1. Integridade Arquitetural
- [ ] O Controller apenas recebe HTTP e chama o Service (proibido Controller chamar Repository diretamente).
- [ ] O retorno do Controller usa DTOs imutáveis (`records` em Java). Nenhuma `@Entity` JPA de banco é exposta na API.
- [ ] No Frontend Web, não há nenhum uso de `any` no TypeScript.

## 2. Testes (TDD)
- [ ] Cada nova regra de negócio ou endpoint possui arquivo de teste correspondente.
- [ ] Todos os testes locais rodam 100% verdes:
  - Backend: `.\mvnw.cmd test`
  - Web: `npm test`
  - Mobile: `flutter test`

## 3. Acessibilidade 50+ & Ergonomia
- [ ] Alvos de toque e botões têm no mínimo `48x48px` (ou `48dp`).
- [ ] Cores seguem a paleta oficial (`#0B6B6B`, `#1F2933`, `#F6F9F8`).
- [ ] Mensagens de erro e telas vazias usam linguagem acolhedora, sem códigos técnicos expostos ao cidadão.

## 4. Limpeza de Código & Segurança
- [ ] Sem `console.log`, `System.out.println` ou blocos de código comentados deixados para trás.
- [ ] Nenhuma credencial, senha ou chave de API foi commitada.
- [ ] A mensagem do commit segue o padrão semântico (`feat:`, `test:`, `fix:`).
