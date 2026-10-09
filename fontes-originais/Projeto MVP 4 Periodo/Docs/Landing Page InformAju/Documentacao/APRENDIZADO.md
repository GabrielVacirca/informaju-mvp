# Aprendizado: como o InformAju foi construído

Este guia descreve o código **atual**. Para acompanhar o processo de digitação passo a passo, consulte `ROTEIRO-DE-GRAVACAO.md`; alguns valores visuais foram refinados depois daquele roteiro.

## 1. Ambiente e execução

Node.js executa as ferramentas de desenvolvimento. npm instala as dependências descritas em `package.json`, respeitando as versões resolvidas em `package-lock.json` quando usamos `npm ci`. Vite abre o servidor local com `npm run dev`; `npm run build` gera os arquivos estáticos em `dist/`; `npm run preview` permite conferir esse build localmente. O Prettier formata código com `npm run format` e verifica sem alterar com `npm run format:check`.

Para reproduzir o ambiente do zero: instale uma versão de Node compatível com `package.json`, abra a pasta do projeto no VS Code, execute `npm ci`, depois `npm run dev`. Não abra `index.html` diretamente no navegador: os imports do projeto são preparados pelo Vite.

## 2. Do HTML à página

`index.html` fornece o elemento `#root`. `src/main.jsx` carrega a fonte Source Sans 3, os tokens e os estilos globais, depois monta `App` nesse elemento. `App` renderiza `LandingPage`, que coloca as seções na ordem da prancha. Esse encadeamento é **composição**: peças menores formam uma página maior.

Cada seção tem uma pasta própria. `Hero.jsx` descreve a estrutura; `Hero.module.css` descreve sua aparência. O arquivo `.module.css` é importado como `styles`, e `styles.cta` recebe um nome local gerado pelo Vite. Assim, uma regra `.cta` em outra seção não interfere no Hero.

`Container` é reutilizado para manter a mesma largura e alinhamento. `Logo` é reutilizado no header e no footer, escolhendo o SVG principal ou branco pela prop `inverse`. Esses componentes existem por **repetição real**; não criamos um componente para cada tag HTML.

## 3. JSX, componentes e props

Um componente React é uma função que devolve JSX. JSX lembra HTML, mas expressões JavaScript entram entre chaves. No Hero:

```jsx
<h1 id="hero-title">{hero.title}</h1>
```

O caminho desse texto é: `hero.title` em `src/content/landingContent.js` → importação em `Hero.jsx` → expressão entre chaves → título no navegador. Para editar a frase, altere o conteúdo centralizado e confira se continua fiel à prancha.

Uma **prop** é um dado que um componente recebe. Em `<Logo inverse />`, `inverse` vale `true` e seleciona a marca branca. Em `<Container className={styles.grid}>`, `className` adiciona o layout particular daquela seção ao alinhamento compartilhado do container. `children` representa o conteúdo colocado entre as tags de abertura e fechamento de um componente.

## 4. Listas, chaves e conteúdo estático

`navigation`, `guide.pillars`, `howItWorks.steps` e outras listas são renderizadas com `map`. Cada elemento recebe uma `key` estável, como `item.href` ou `pillar.title`, para o React identificar os itens. Conteúdo estático continua estático: uma lista não precisa de estado só porque foi criada em JavaScript.

O projeto contém um `h1` e vários `h2` para seções. Links com `href="#como-funciona"` apontam para um `id` existente. Os campos desenhados nas ilustrações são decorativos, não formulários nem uma pesquisa funcional.

## 5. Do clique à mudança do menu

O `Header` é o único componente com estado local. `useState(false)` inicia o menu fechado. Ao clicar no botão, `onClick` alterna `isOpen`; `aria-expanded` comunica o estado e `hidden` retira os links fechados da navegação por teclado. Um clique em um link fecha o menu. No evento `onKeyDown`, Escape fecha o menu e `useRef` devolve o foco ao botão.

Fluxo resumido: clique → `setIsOpen` muda o estado → React renderiza novamente → `hidden` e `aria-expanded` acompanham o novo valor. Não foi preciso `useEffect`: nenhuma sincronização com serviço externo ou efeito após renderização foi necessária. Também não usamos Context, reducer, hooks personalizados, memoização, roteador ou backend.

## 6. Antes e depois de uma alteração real

Para alterar um texto, edite apenas `landingContent.js`:

```js
// Antes
title: 'Do que você precisa ao próximo passo.',

// Exemplo de estudo, sem substituir a copy aprovada
title: 'Um caminho mais claro até o próximo passo.',
```

Salve e veja o H2 de “Como funciona” mudar. Depois **restaure o texto aprovado** do primeiro exemplo. O componente não muda; essa é a vantagem de separar conteúdo e apresentação.

Para ajustar responsividade, compare o bloco desktop e o `@media (max-width: 48rem)` no CSS Module da seção. Alterar um valor de `gap` ou `font-size` deve ser acompanhado por conferência em 1440, 390 e 320 pixels.

## 7. Exercícios

1. **Editar texto:** mude temporariamente `hero.description`. Resultado esperado: o parágrafo do Hero muda, sem editar `Hero.jsx`. Restaure a copy do handoff depois.
2. **Criar e reutilizar:** acrescente temporariamente um item a `about.highlights`. Resultado esperado: um terceiro destaque aparece com a mesma estrutura e estilo. Remova-o antes de publicar, pois a prancha aprova apenas dois.
3. **Ajustar responsividade:** altere um espaçamento em `Audience.module.css` dentro do media query. Resultado esperado: a seção muda no mobile e continua legível em 320 pixels, sem rolagem horizontal.

## Glossário

| Termo      | Em palavras simples                                               |
| ---------- | ----------------------------------------------------------------- |
| Componente | Função que representa uma parte da interface                      |
| JSX        | Sintaxe usada para descrever a interface em JavaScript            |
| Prop       | Dado passado de um componente para outro                          |
| Estado     | Dado que muda durante uma interação                               |
| Hook       | Função do React, como `useState` ou `useRef`, usada no componente |
| CSS Module | CSS cujos nomes de classe ficam locais ao arquivo importador      |
| Token      | Valor visual compartilhado, como uma cor                          |
| Build      | Arquivos finais gerados pelo Vite em `dist/`                      |
| Commit     | Registro de uma etapa no histórico local do Git                   |
