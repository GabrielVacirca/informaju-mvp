---
name: react-best-practices
description: Boas práticas de desenvolvimento frontend com React 19, TypeScript estrito, Vite e Tailwind CSS no InformAju.
---

# Boas Práticas Frontend Web (React 19 + TypeScript)

Diretrizes obrigatórias para o desenvolvimento do `frontend-web/` do InformAju.

## 1. Tipagem Estrita (Zero `any`)
- Todos os tipos de dados compartilhados com a API devem ser definidos em `src/types/service.ts`.
- Proibido o uso do tipo `any`. Use tipos literais, uniões (`type Status = 'CARREGANDO' | 'SUCESSO'`) ou `unknown` com validação.

## 2. Padrões Modernos do React 19
- **Sem `useEffect` desnecessário:** Não use `useEffect` para transformar dados que podem ser calculados diretamente no corpo do componente ou em hooks dedicados.
- **Componentes Puros:** Separe a chamada da API (em `src/services/`) da renderização visual (em `src/components/`).
- **Estados Visuais Obrigatórios:** Toda tela que busca dados deve tratar explicitamente os 4 estados:
  1. *Inicial:* tela limpa e acolhedora.
  2. *Carregando:* indicador visual claro com texto descritivo.
  3. *Sem Resultados:* mensagem amigável sugerindo termos alternativos.
  4. *Erro:* alerta com botão de "Tentar Novamente".

## 3. Estilização com Tailwind CSS
- Utilize os tokens oficiais do projeto definidos nas variáveis CSS.
- Garanta que todo botão ou elemento interativo tenha foco visível por teclado (`focus:ring-4 focus:ring-teal-500`).
- Tamanho de fonte padrão para leitura: mínimo `text-lg` (18px) para o público 50+.
