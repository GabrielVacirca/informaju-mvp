---
name: acessibilidade-50-mais
description: Diretrizes obrigatórias de acessibilidade e ergonomia digital para o público com 50 anos ou mais (Silver Economy / WCAG AA) no InformAju.
---

# Acessibilidade Digital e Ergonomia 50+ (InformAju)

O InformAju é voltado para pessoas idosas e seus familiares em Aracaju. Toda interface Web e Mobile deve seguir estas regras inegociáveis de acessibilidade:

## 1. Alvos de Toque e Clique (Mínimo 48x48px)
- **Web:** Botões, inputs e links devem ter altura mínima de `48px` (ex: classe Tailwind `h-12` ou `min-h-[48px]`) e padding generoso.
- **Mobile:** Todo widget clicável deve possuir área de toque mínima de `48x48dp`. Se o ícone for menor, use `IconButton` com `padding: EdgeInsets.all(12)` ou envolva com `Padding`.
- **Proibição:** Nunca use `<div onClick>` ou `GestureDetector` em elementos minúsculos sem rótulo acessível.

## 2. Tipografia e Legibilidade
- **Família:** `Source Sans 3` (fonte aberta e altamente legível).
- **Tamanhos Mínimos:**
  - Títulos: `24px` a `32px` (negrito/semi-negrito).
  - Texto de Leitura (Body): Mínimo de `18px` (nunca abaixo de `16px`).
  - Legendas: Mínimo de `14px`.
- **Espaçamento entre linhas:** `line-height: 1.5` ou superior para evitar que linhas se sobreponham visualmente para quem usa óculos de grau.

## 3. Cores e Alto Contraste (WCAG AA/AAA)
- Fundo padrão: `#F6F9F8` (neutro claro que evita ofuscamento).
- Texto principal: `#1F2933` (neutro escuro, contraste superior a 10:1 sobre o fundo).
- Cor primária: `#0B6B6B` (Teal principal) com hover/foco em `#084F4F` (Teal escuro).
- Destaques e avisos: `#FF7A5C` (Coral).
- Nunca transmita informação apenas por cor: use sempre texto e ícone juntos (ex: ícone de alerta + texto explicativo).

## 4. Linguagem Acolhedora e Anti-Jargão
- Nunca exiba termos técnicos ao usuário (*"500 Internal Server Error"*, *"NullPointerException"*, *"Payload inválido"*).
- Use mensagens claras e humanas:
  - *Erro:* "Não foi possível carregar as informações agora. Por favor, tente novamente em alguns instantes."
  - *Busca Vazia:* "Não encontramos nenhum serviço com esse nome. Tente pesquisar por palavras mais simples, como 'saúde' ou 'cras'."
