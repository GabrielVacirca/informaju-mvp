# Roteiro de gravação — InformAju

> **Arquivo histórico de estudo.** A implementação completa agora está nos arquivos de `src/`. Alguns exemplos deste roteiro representam a primeira versão e podem diferir dos ajustes visuais finais. Use o código do projeto como versão atual.

> **Estado atual:** a pasta do projeto contém ambiente, assets, tokens e estilos globais. Os componentes React deste roteiro **não foram criados na pasta do projeto**, para que você possa digitá-los durante a gravação. Uma cópia isolada do código abaixo passou em `npm run build`; a comparação visual e os testes de navegador ainda serão feitos por você durante a implementação.

## Como usar este roteiro

Abra a pasta `informaju` no VS Code e mantenha a prancha `docs/handoff/referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png` ao lado. Leia uma etapa, digite cada bloco no caminho indicado, salve, explique o motivo em voz alta, execute a verificação indicada e faça o commit. Os comandos são para o terminal PowerShell do VS Code. Quando criar um arquivo em uma pasta que contém `.gitkeep`, apague esse `.gitkeep`.

A ordem visual vem da prancha. Os textos legíveis vêm de `docs/handoff/especificacoes/CONTEUDO.md`. Os SVGs da marca já estão no projeto. A área inferior da imagem está cortada: CTA final e footer são provisórios; não apresente os placeholders como conteúdo aprovado.

### Antes de gravar o primeiro commit

O Git local está em `main`, sem commits. O e-mail está configurado, mas falta o nome de autoria. No terminal, digite seu nome como quer que apareça nos commits:

```powershell
git config user.name "Seu nome de autoria"
git config user.name
git status
```

Depois registre a preparação já existente:

```powershell
git add .
git commit -m "chore: preparar ambiente e identidade"
```

**Por quê:** esse commit vira o ponto de partida limpo para mostrar cada mudança na gravação. Ele inclui os styles já prontos, os assets, o handoff e este roteiro. Ainda não publica nada no GitHub.

## Styles já definidos

`src/styles/tokens.css` já contém as nove cores do pacote, a superfície `#F7FAF9`, a família Source Sans 3 e nomes de uso para texto, fundo e foco. `src/styles/global.css` já contém reset, fonte, foco visível, link para pular conteúdo e respeito a movimento reduzido. O pacote de fonte local já está instalado. Você só precisará importar esses arquivos em `src/main.jsx` na etapa 1.

A cor coral `#FF7A5C` e o teal claro `#3BB3AD` ficam disponíveis como destaque, mas não são usados como texto pequeno sobre branco sem conferir contraste. O tamanho de containers e espaçamentos são valores iniciais para ajustar ao comparar com a prancha.

## Decisão de estilos: CSS Modules

Tailwind coloca classes utilitárias diretamente no JSX; CSS Modules deixa regras em um arquivo `.module.css` junto do componente e cria nomes locais automaticamente. Para acompanhar a digitação e ajustar a prancha visual, CSS Modules facilita ler estrutura e estilo separadamente. Também evita instalar/configurar Tailwind nesta página única. O Vite suporta `.module.css` diretamente.

O mesmo botão nas duas abordagens:

```jsx
<a className="rounded bg-teal-900 px-5 py-3 text-white" href="#como-funciona">
  Ver como funciona
</a>
```

```jsx
import styles from './Hero.module.css';
<a className={styles.cta} href="#como-funciona">
  Ver como funciona
</a>;
```

```css
.cta {
  background: var(--informaju-teal-escuro);
  color: var(--informaju-branco);
  padding: 0.75rem 1.25rem;
}
```

O primeiro bloco ilustra Tailwind; não copie esse botão para o projeto. Os dois últimos mostram a abordagem escolhida. [CSS Modules no Vite](https://vite.dev/guide/features.html#css-modules).

## 1. Fazer a página mínima funcionar

Você liga HTML, Vite e React. Ao terminar, o navegador deve mostrar apenas uma tela provisória. Isso dá uma primeira vitória verificável antes de criar as seções.

Crie primeiro uma versão provisória de `src/app/App.jsx` para ver a aplicação iniciar sem depender das seções futuras:

```jsx
export default function App() {
  return (
    <main id="conteudo">
      <h1>InformAju em construção</h1>
    </main>
  );
}
```

Esse texto provisório será substituído na etapa 5. Ele serve para você demonstrar que o ambiente está funcionando.

### `package.json`

Acrescente `dev`, `build` e `preview` aos scripts. As dependências já estão instaladas; mantenha as versões fixas.

```json
{
  "name": "informaju",
  "version": "0.0.0",
  "private": true,
  "type": "module",
  "engines": {
    "node": "^20.19.0 || >=22.12.0"
  },
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "format": "prettier --write .",
    "format:check": "prettier --check ."
  },
  "dependencies": {
    "@fontsource-variable/source-sans-3": "5.3.0",
    "react": "19.3.0",
    "react-dom": "19.3.0"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "6.1.1",
    "prettier": "3.9.9",
    "vite": "8.3.1"
  }
}
```

### `index.html`

É a entrada do Vite: define idioma, descrição, favicon, título e a `div` onde o React será montado.

```html
<!doctype html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="theme-color" content="#0b6b6b" />
    <meta
      name="description"
      content="Conheça o InformAju: informações sobre serviços com orientações mais claras e fontes identificadas."
    />
    <link rel="icon" type="image/svg+xml" href="%BASE_URL%favicon.svg" />
    <title>InformAju — Encontre, compreenda, confie</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
```

### `vite.config.js`

Liga o plugin React e deixa a base da URL configurável para um futuro GitHub Pages, sem escolher agora um repositório.

```js
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  base: process.env.VITE_BASE || '/',
});
```

### `src/main.jsx`

Importa a fonte local, os tokens, os estilos globais e monta `App` dentro de `#root`.

```jsx
import '@fontsource-variable/source-sans-3/wght.css';
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import App from './app/App.jsx';
import './styles/tokens.css';
import './styles/global.css';

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
```

Agora execute `npm run dev`, abra o endereço mostrado no terminal e confira o texto provisório. Encerre o servidor com `Ctrl+C`; execute `npm run build` e `npm run format:check`.

Faça o commit desta etapa:

```powershell
git add package.json index.html vite.config.js src/main.jsx src/app/App.jsx
git commit -m "feat: iniciar React e Vite"
```

**O que explicar no vídeo:** Você liga HTML, Vite e React. Ao terminar, o navegador deve mostrar apenas uma tela provisória. Isso dá uma primeira vitória verificável antes de criar as seções.

## 2. Separar textos e peças reutilizáveis

Os textos ficam em um lugar fácil de revisar. `Container` mantém a largura consistente e `Logo` escolhe a variante clara ou branca sem duplicar a marca.

### `src/content/landingContent.js`

Guarda a transcrição conferida do handoff em objetos e listas. Os placeholders preservam as lacunas sem inventar conteúdo.

```js
export const navigation = [
  { label: 'Como funciona', href: '#como-funciona' },
  { label: 'Para quem é', href: '#para-quem' },
  { label: 'Sobre', href: '#sobre' },
  { label: 'Projeto', href: '#projeto' },
];

export const hero = {
  title: 'Encontre o serviço que precisa. Entenda como resolver.',
  description:
    'Diga o que você precisa. O InformAju ajuda a encontrar informações sobre serviços locais e governamentais, entender os próximos passos e identificar as fontes das informações.',
};

export const problem = {
  title: 'Encontrar uma informação não deveria ser tão complicado.',
  paragraphs: [
    'Ao buscar informações sobre um serviço local ou governamental, uma necessidade simples pode trazer várias perguntas: onde procurar? Qual serviço atende ao que preciso? O que preciso fazer? Essa informação é confiável?',
    'Quando as respostas estão espalhadas ou são difíceis de compreender, descobrir o próximo passo também fica mais difícil.',
  ],
};

export const guide = {
  title: 'Encontrar. Compreender. Confiar.',
  intro:
    'Encontrar uma informação é apenas o começo. O InformAju busca tornar mais claro o caminho entre aquilo que você precisa e o próximo passo.',
  pillars: [
    {
      title: 'Encontrar',
      description: 'Ajudar a localizar informações e serviços relacionados à sua necessidade.',
    },
    {
      title: 'Compreender',
      description: 'Apresentar orientações de forma mais clara e organizada.',
    },
    {
      title: 'Confiar',
      description: 'Identificar as fontes para que você saiba de onde vêm as informações.',
    },
  ],
  result: 'Mais autonomia para você seguir adiante.',
};

export const howItWorks = {
  title: 'Do que você precisa ao próximo passo.',
  description:
    'Você descreve o que precisa em linguagem simples e o InformAju organiza as informações, apresenta orientações de forma clara e indica as fontes oficiais para você seguir com mais segurança.',
  steps: [
    {
      title: 'Você informa o que precisa',
      description: 'Escreva sua dúvida em linguagem simples.',
      icon: 'search',
    },
    {
      title: 'O InformAju organiza a informação',
      description: 'Apresenta orientações claras e serviços relacionados.',
      icon: 'document',
    },
    {
      title: 'Você acessa as fontes',
      description: 'Veja de onde vêm as informações e siga o próximo passo.',
      icon: 'link',
    },
  ],
};

export const sources = {
  title: 'Informações com base em fontes oficiais.',
  description:
    'O InformAju prioriza informações de canais oficiais e indica as fontes correspondentes, para que você possa verificar e acessar os conteúdos diretamente.',
  categories: [
    'Sites e portais oficiais.',
    'Órgãos e instituições governamentais.',
    'Documentos e orientações públicas.',
    'Outras fontes oficiais relevantes.',
  ],
};

export const audience = {
  title: 'Para todas as pessoas que buscam informações.',
  description:
    'O InformAju é para qualquer pessoa que precise encontrar, compreender e acessar informações sobre serviços locais e governamentais de forma mais simples e segura.',
  examples:
    'Estudantes, trabalhadores, famílias, empreendedores e todas as pessoas que precisam de informações para o seu dia a dia.',
};

export const about = {
  title: 'Tecnologia a serviço de uma informação mais acessível.',
  description:
    'O InformAju é um projeto que utiliza inteligência artificial como apoio para organizar informações, apresentar orientações de forma clara e facilitar o acesso a fontes oficiais.',
  highlights: [
    {
      title: 'IA como apoio',
      description:
        'A tecnologia ajuda a organizar e apresentar informações, mas não substitui as fontes oficiais.',
    },
    {
      title: 'Foco no interesse público',
      description: 'O objetivo é tornar o acesso à informação mais simples, claro e confiável.',
    },
  ],
};

export const governance = {
  title: 'Um projeto com responsabilidade e compromisso público.',
  policy: '[Política de governança — conteúdo pendente de definição]',
};
```

### `src/components/Container/Container.jsx`

Recebe conteúdo por `children` e permite escolher a tag com a prop `as`.

```jsx
import styles from './Container.module.css';

export default function Container({ as: Element = 'div', className = '', children }) {
  return <Element className={`${styles.container} ${className}`.trim()}>{children}</Element>;
}
```

### `src/components/Container/Container.module.css`

Centraliza o conteúdo e aplica o mesmo limite de largura às seções.

```css
.container {
  width: min(100% - 2 * var(--page-gutter), var(--container-width));
  margin-inline: auto;
}
```

### `src/components/Logo/Logo.jsx`

Importa os SVGs existentes; usa a versão branca quando `inverse` é verdadeiro.

```jsx
import principal from '../../assets/brand/informaju-horizontal-principal.svg';
import branca from '../../assets/brand/informaju-horizontal-branca.svg';
import styles from './Logo.module.css';

export default function Logo({ inverse = false }) {
  return (
    <a className={styles.link} href="#inicio" aria-label="InformAju — início">
      <img src={inverse ? branca : principal} alt="" width="166" height="50" />
    </a>
  );
}
```

### `src/components/Logo/Logo.module.css`

Controla tamanho e respiro sem distorcer o SVG.

```css
.link {
  display: inline-flex;
  align-items: center;
  min-width: 10rem;
  min-height: 2.75rem;
}

.link img {
  width: 10.4rem;
  height: auto;
}
```

Confira os arquivos salvos e execute `npm run format:check`. A tela ainda pode mostrar o App provisório; a composição completa vem na etapa 5.

Faça o commit desta etapa:

```powershell
git add src/content src/components/Container src/components/Logo
git commit -m "feat: organizar conteúdo e identidade"
```

**O que explicar no vídeo:** Os textos ficam em um lugar fácil de revisar. `Container` mantém a largura consistente e `Logo` escolhe a variante clara ou branca sem duplicar a marca.

## 3. Construir a primeira metade da página

Nesta parte aparecem navegação, Hero, problema e os três pilares. A ilustração do Hero é feita com elementos visuais sem criar um campo de pesquisa funcional.

### `src/components/Header/Header.jsx`

O único estado interativo é a abertura do menu mobile. Escape fecha e devolve o foco ao botão.

```jsx
import { useRef, useState } from 'react';
import Container from '../Container/Container.jsx';
import Logo from '../Logo/Logo.jsx';
import { navigation } from '../../content/landingContent.js';
import styles from './Header.module.css';

export default function Header() {
  const [isOpen, setIsOpen] = useState(false);
  const menuButton = useRef(null);

  function closeMenu() {
    setIsOpen(false);
  }

  function handleKeyDown(event) {
    if (event.key === 'Escape' && isOpen) {
      closeMenu();
      menuButton.current?.focus();
    }
  }

  return (
    <header className={styles.header} id="inicio" onKeyDown={handleKeyDown}>
      <Container className={styles.inner}>
        <Logo />
        <nav className={styles.desktopNav} aria-label="Navegação principal">
          {navigation.map((item) => (
            <a key={item.href} href={item.href}>
              {item.label}
            </a>
          ))}
        </nav>
        <a className={styles.desktopCta} href="#como-funciona">
          Ver como funciona
        </a>
        <button
          ref={menuButton}
          className={styles.menuButton}
          type="button"
          aria-expanded={isOpen}
          aria-controls="menu-mobile"
          onClick={() => setIsOpen((current) => !current)}
        >
          {isOpen ? 'Fechar' : 'Menu'} <span aria-hidden="true">{isOpen ? '×' : '☰'}</span>
        </button>
      </Container>
      <nav
        className={styles.mobileNav}
        id="menu-mobile"
        aria-label="Navegação móvel"
        hidden={!isOpen}
      >
        {navigation.map((item) => (
          <a key={item.href} href={item.href} onClick={closeMenu}>
            {item.label}
          </a>
        ))}
        <a href="#como-funciona" onClick={closeMenu}>
          Ver como funciona
        </a>
      </nav>
    </header>
  );
}
```

### `src/components/Header/Header.module.css`

Mantém navegação desktop, CTA do header e menu mobile como na prancha.

```css
.header {
  position: relative;
  z-index: 10;
  background: var(--surface-page);
}

.inner {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 2rem;
  min-height: 5rem;
}

.desktopNav {
  display: flex;
  align-items: center;
  gap: clamp(1rem, 2vw, 2rem);
  margin-left: auto;
}

.desktopNav a {
  color: var(--color-heading);
  font-size: 0.875rem;
  font-weight: 600;
  text-decoration: none;
}

.desktopNav a:hover,
.mobileNav a:hover {
  text-decoration: underline;
}

.desktopCta {
  border-radius: 0.35rem;
  background: var(--surface-brand-dark);
  color: var(--informaju-branco);
  font-size: 0.875rem;
  font-weight: 700;
  padding: 0.65rem 1.1rem;
  text-decoration: none;
}

.menuButton,
.mobileNav {
  display: none;
}

.mobileNav[hidden] {
  display: none;
}

@media (max-width: 48rem) {
  .inner {
    min-height: 4.25rem;
  }

  .desktopNav,
  .desktopCta {
    display: none;
  }

  .menuButton {
    display: inline-flex;
    align-items: center;
    gap: 0.5rem;
    border: 0;
    background: transparent;
    color: var(--color-heading);
    font-weight: 700;
    padding: 0.5rem;
  }

  .menuButton span {
    font-size: 1.4rem;
    line-height: 1;
  }

  .mobileNav {
    display: grid;
    gap: 0.25rem;
    padding: 0.25rem var(--page-gutter) 1rem;
    background: var(--surface-page);
    box-shadow: 0 0.65rem 1rem rgb(8 79 79 / 10%);
  }

  .mobileNav a {
    color: var(--color-heading);
    font-weight: 600;
    padding: 0.65rem 0;
    text-decoration: none;
  }
}
```

### `src/components/Hero/Hero.jsx`

Exibe o único `h1`, o CTA com âncora real e a ilustração decorativa.

```jsx
import Container from '../Container/Container.jsx';
import { hero } from '../../content/landingContent.js';
import styles from './Hero.module.css';

function HeroIllustration() {
  return (
    <div className={styles.art} aria-hidden="true">
      <div className={styles.browser}>
        <div className={styles.browserTop}>
          <span />
          <span />
          <span />
        </div>
        <div className={styles.browserBody}>
          <div className={styles.search}>
            <span className={styles.magnifier} />
            <span className={styles.searchLine} />
            <span className={styles.searchButton} />
          </div>
          {[0, 1, 2].map((item) => (
            <div className={styles.result} key={item}>
              <span className={styles.resultDot} />
              <span className={styles.resultLines}>
                <i />
                <i />
              </span>
            </div>
          ))}
        </div>
      </div>
      <span className={styles.journey} />
    </div>
  );
}

export default function Hero() {
  return (
    <section className={styles.section} aria-labelledby="hero-title">
      <Container className={styles.grid}>
        <div className={styles.copy}>
          <h1 id="hero-title">{hero.title}</h1>
          <p>{hero.description}</p>
          <a className={styles.cta} href="#como-funciona">
            Ver como funciona <span aria-hidden="true">↓</span>
          </a>
        </div>
        <HeroIllustration />
      </Container>
    </section>
  );
}
```

### `src/components/Hero/Hero.module.css`

Define a composição em duas colunas e sua adaptação mobile.

```css
.section {
  overflow: hidden;
  background: var(--surface-soft);
}

.grid {
  display: grid;
  grid-template-columns: minmax(0, 0.88fr) minmax(0, 1.12fr);
  align-items: center;
  gap: clamp(2rem, 6vw, 6rem);
  min-height: 27rem;
  padding-block: 3rem 4rem;
}

.copy {
  max-width: 33rem;
}

.copy h1 {
  margin: 0 0 1rem;
  color: var(--color-heading);
  font-size: clamp(2.5rem, 3.3vw, 3.75rem);
  font-weight: 700;
  line-height: 1.03;
  letter-spacing: -0.035em;
}

.copy p {
  max-width: 30rem;
  margin: 0 0 1.75rem;
  font-size: clamp(1rem, 1.25vw, 1.2rem);
  line-height: 1.42;
}

.cta {
  display: inline-flex;
  align-items: center;
  gap: 0.7rem;
  min-height: 2.75rem;
  border-radius: 0.4rem;
  background: var(--surface-brand-dark);
  color: var(--informaju-branco);
  font-weight: 700;
  padding: 0.7rem 1.3rem;
  text-decoration: none;
}

.art {
  position: relative;
  display: grid;
  place-items: center;
  min-width: 0;
  min-height: 23rem;
}

.browser {
  position: relative;
  z-index: 1;
  width: min(100%, 34rem);
  overflow: hidden;
  border-radius: 0.8rem;
  background: #e6ecec;
  box-shadow: 0 1.5rem 3rem rgb(8 79 79 / 9%);
}

.browserTop {
  display: flex;
  align-items: center;
  gap: 0.4rem;
  height: 2.5rem;
  background: #9bcfcf;
  padding-inline: 1rem;
}

.browserTop span,
.mockTop i {
  width: 0.55rem;
  height: 0.55rem;
  border-radius: 50%;
  background: var(--informaju-branco);
}

.browserBody {
  width: 85%;
  margin: 1.5rem auto;
  border-radius: 0.6rem;
  background: var(--informaju-branco);
  padding: 1.2rem;
}

.search {
  display: flex;
  align-items: center;
  gap: 0.65rem;
  height: 2.35rem;
  border: 1px solid #cce0e0;
  border-radius: 0.45rem;
  padding-inline: 0.6rem;
}

.magnifier {
  width: 0.8rem;
  height: 0.8rem;
  border: 2px solid var(--informaju-teal-principal);
  border-radius: 50%;
}

.searchLine,
.resultLines i {
  display: block;
  height: 0.32rem;
  border-radius: 1rem;
  background: #d8e2f1;
}

.searchLine {
  width: 50%;
}

.searchButton {
  width: 3rem;
  height: 1.25rem;
  margin-left: auto;
  border-radius: 0.25rem;
  background: #94aed1;
}

.result {
  display: flex;
  align-items: center;
  gap: 0.8rem;
  margin-top: 0.8rem;
}

.resultDot {
  width: 1rem;
  height: 1rem;
  border-radius: 50%;
  background: #bddfdf;
}

.resultLines {
  display: grid;
  gap: 0.35rem;
  width: 70%;
}

.resultLines i:last-child {
  width: 62%;
}

.journey {
  position: absolute;
  top: -2rem;
  right: -2rem;
  width: 34%;
  height: 95%;
  border: 2px solid #8ccfd0;
  border-left: 0;
  border-radius: 0 3rem 3rem 0;
}

@media (max-width: 48rem) {
  .grid {
    grid-template-columns: 1fr;
    gap: 1.5rem;
    min-height: 0;
    padding-block: 3.2rem 2.5rem;
  }

  .copy h1 {
    max-width: 22rem;
    font-size: clamp(2.2rem, 9vw, 3.3rem);
  }

  .art {
    min-height: 12rem;
    margin-left: 25%;
  }

  .browser {
    max-width: 20rem;
  }

  .browserBody {
    margin-block: 0.65rem;
    padding: 0.65rem;
  }

  .result {
    margin-top: 0.4rem;
  }

  .journey {
    right: -1rem;
  }
}
```

### `src/components/Problem/Problem.jsx`

Renderiza os parágrafos do problema a partir do conteúdo centralizado.

```jsx
import Container from '../Container/Container.jsx';
import { problem } from '../../content/landingContent.js';
import styles from './Problem.module.css';

export default function Problem() {
  return (
    <section className={styles.section} aria-labelledby="problem-title">
      <Container className={styles.inner}>
        <h2 id="problem-title">{problem.title}</h2>
        {problem.paragraphs.map((paragraph) => (
          <p key={paragraph}>{paragraph}</p>
        ))}
      </Container>
    </section>
  );
}
```

### `src/components/Problem/Problem.module.css`

Desloca a área editorial no desktop e remove o deslocamento no mobile.

```css
.section {
  background: var(--surface-page);
  padding-block: var(--section-space);
}

.inner {
  max-width: 62rem;
  padding-left: clamp(0rem, 8vw, 8rem);
}

.inner h2 {
  max-width: 45rem;
  margin: 0 0 1rem;
  color: var(--color-heading);
  font-size: clamp(2rem, 3.5vw, 3.7rem);
  line-height: 1.05;
  letter-spacing: -0.025em;
}

.inner p {
  max-width: 48rem;
  margin: 0.85rem 0 0;
  font-size: clamp(1rem, 1.25vw, 1.18rem);
}

@media (max-width: 48rem) {
  .inner {
    padding-left: 0;
  }
}
```

### `src/components/TrustedGuide/TrustedGuide.jsx`

Os três pilares vêm de uma lista; autonomia fica separada, não como quarto pilar.

```jsx
import Container from '../Container/Container.jsx';
import { guide } from '../../content/landingContent.js';
import styles from './TrustedGuide.module.css';

export default function TrustedGuide() {
  return (
    <section className={styles.section} aria-labelledby="guide-title">
      <Container>
        <p className={styles.eyebrow}>O guia confiável</p>
        <h2 id="guide-title">{guide.title}</h2>
        <p className={styles.intro}>{guide.intro}</p>
        <ol className={styles.pillars}>
          {guide.pillars.map((pillar) => (
            <li key={pillar.title}>
              <h3>{pillar.title}</h3>
              <p>{pillar.description}</p>
            </li>
          ))}
        </ol>
        <div className={styles.result}>
          <p className={styles.eyebrow}>O resultado que buscamos:</p>
          <p>{guide.result}</p>
        </div>
      </Container>
    </section>
  );
}
```

### `src/components/TrustedGuide/TrustedGuide.module.css`

Cria o percurso dos pilares e empilha os blocos no mobile.

```css
.section {
  overflow: hidden;
  background: var(--surface-soft);
  padding-block: var(--section-space);
}

.eyebrow {
  margin: 0 0 0.45rem;
  color: var(--color-heading);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.section h2 {
  margin: 0 0 0.75rem;
  color: var(--color-heading);
  font-size: clamp(2.3rem, 4vw, 4.3rem);
  line-height: 1.08;
  letter-spacing: -0.03em;
}

.intro {
  max-width: 44rem;
  margin: 0;
  font-size: clamp(1rem, 1.2vw, 1.2rem);
}

.pillars {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: clamp(1.5rem, 3vw, 3.5rem);
  margin: 3.5rem 0 0;
  padding: 0;
  list-style: none;
}

.pillars li {
  position: relative;
  border-top: 2px solid #9bcfcf;
  padding-top: 1rem;
}

.pillars li::before {
  position: absolute;
  top: -0.45rem;
  left: 0;
  width: 0.85rem;
  height: 0.85rem;
  border-radius: 50%;
  background: var(--informaju-teal-claro);
  content: '';
}

.pillars h3 {
  margin: 0 0 0.25rem;
  color: var(--color-heading);
  font-size: clamp(1.3rem, 1.7vw, 1.7rem);
}

.pillars p {
  max-width: 18rem;
  margin: 0;
}

.result {
  width: fit-content;
  max-width: 30rem;
  margin: 4.5rem 8% 0 auto;
  border-top: 2px solid #9bcfcf;
  padding-top: 1rem;
}

.result > p:last-child {
  margin: 0;
  color: var(--color-heading);
  font-size: clamp(1.8rem, 3vw, 3rem);
  font-weight: 700;
  line-height: 1.1;
}

@media (max-width: 48rem) {
  .pillars {
    grid-template-columns: 1fr;
    gap: 0;
    margin-top: 2.5rem;
    margin-left: 0.5rem;
  }

  .pillars li {
    border-top: 0;
    border-left: 2px solid #9bcfcf;
    padding: 0 0 1.8rem 1.2rem;
  }

  .pillars li::before {
    top: 0;
    left: -0.45rem;
  }

  .result {
    max-width: 22rem;
    margin: 1.5rem 0 0 2rem;
  }
}
```

Confira os arquivos salvos e execute `npm run format:check`. A tela ainda pode mostrar o App provisório; a composição completa vem na etapa 5.

Faça o commit desta etapa:

```powershell
git add src/components/Header src/components/Hero src/components/Problem src/components/TrustedGuide
git commit -m "feat: criar abertura e guia confiável"
```

**O que explicar no vídeo:** Nesta parte aparecem navegação, Hero, problema e os três pilares. A ilustração do Hero é feita com elementos visuais sem criar um campo de pesquisa funcional.

## 4. Construir funcionamento, fontes e público

Aqui você usa listas com `map` e `key` para os três passos e para as fontes. As fontes são categorias, sem links inventados.

### `src/components/HowItWorks/HowItWorks.jsx`

Mostra três passos, ícones SVG e uma ilustração conceitual sem prometer uma ferramenta funcional.

```jsx
import Container from '../Container/Container.jsx';
import { howItWorks } from '../../content/landingContent.js';
import styles from './HowItWorks.module.css';

function StepIcon({ type }) {
  if (type === 'search')
    return (
      <svg viewBox="0 0 32 32" aria-hidden="true">
        <circle cx="13" cy="13" r="7" />
        <path d="m18 18 8 8" />
      </svg>
    );
  if (type === 'document')
    return (
      <svg viewBox="0 0 32 32" aria-hidden="true">
        <path d="M8 4h12l4 4v20H8zM20 4v5h4M12 15h8M12 20h8" />
      </svg>
    );
  return (
    <svg viewBox="0 0 32 32" aria-hidden="true">
      <path d="m14 12 4-4a6 6 0 0 1 8 8l-5 5a6 6 0 0 1-8 0M18 20l-4 4a6 6 0 0 1-8-8l5-5a6 6 0 0 1 8 0" />
    </svg>
  );
}

function StepsIllustration() {
  return (
    <div className={styles.art} aria-hidden="true">
      <div className={styles.mockBack}>
        <span />
        <span />
        <span />
      </div>
      <div className={styles.mockFront}>
        <div className={styles.mockTop}>
          <i />
          <i />
          <i />
        </div>
        <div className={styles.mockRows}>
          <span />
          <span />
          <span />
        </div>
      </div>
    </div>
  );
}

export default function HowItWorks() {
  return (
    <section className={styles.section} id="como-funciona" aria-labelledby="how-title">
      <Container>
        <div className={styles.introGrid}>
          <div>
            <p className={styles.eyebrow}>Como funciona</p>
            <h2 id="how-title">{howItWorks.title}</h2>
            <p className={styles.description}>{howItWorks.description}</p>
          </div>
          <StepsIllustration />
        </div>
        <ol className={styles.steps}>
          {howItWorks.steps.map((step, index) => (
            <li key={step.title}>
              <span className={styles.icon}>
                <StepIcon type={step.icon} />
              </span>
              <h3>
                {index + 1}. {step.title}
              </h3>
              <p>{step.description}</p>
            </li>
          ))}
        </ol>
      </Container>
    </section>
  );
}
```

### `src/components/HowItWorks/HowItWorks.module.css`

Organiza texto, ilustração e conexão entre passos.

```css
.section {
  overflow: hidden;
  background: var(--surface-page);
  padding-block: var(--section-space);
}

.introGrid {
  display: grid;
  grid-template-columns: 1fr 0.9fr;
  align-items: center;
  gap: 3rem;
}

.eyebrow {
  margin: 0 0 0.45rem;
  color: var(--color-heading);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.section h2 {
  max-width: 30rem;
  margin: 0 0 0.75rem;
  color: var(--color-heading);
  font-size: clamp(2.3rem, 3.8vw, 4.1rem);
  line-height: 1.05;
  letter-spacing: -0.03em;
}

.description {
  max-width: 39rem;
  margin: 0;
  font-size: clamp(1rem, 1.25vw, 1.2rem);
}

.art {
  position: relative;
  min-height: 17rem;
}

.mockBack,
.mockFront {
  position: absolute;
  width: 75%;
  height: 13rem;
  border-radius: 0.5rem;
  background: #edf5f5;
  box-shadow: 0 0.8rem 2rem rgb(8 79 79 / 7%);
}

.mockBack {
  top: 0;
  right: 0;
  padding: 2rem 1.5rem;
}

.mockBack span {
  display: block;
  width: 80%;
  height: 0.65rem;
  margin-bottom: 0.8rem;
  border-radius: 1rem;
  background: #d5e4ed;
}

.mockFront {
  bottom: 0;
  left: 0;
  overflow: hidden;
  background: var(--informaju-branco);
}

.mockTop {
  display: flex;
  gap: 0.35rem;
  height: 2rem;
  background: #a5d4d3;
  padding: 0.7rem;
}

.mockTop i {
  width: 0.55rem;
  height: 0.55rem;
  border-radius: 50%;
  background: var(--informaju-branco);
}

.mockRows {
  display: grid;
  gap: 0.9rem;
  padding: 1.5rem;
}

.mockRows span {
  width: 82%;
  height: 1.4rem;
  border-left: 1rem solid #bddede;
  border-radius: 0.5rem;
  background: #e9eff6;
}

.steps {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: clamp(1.5rem, 4vw, 4rem);
  margin: 3rem 0 0;
  padding: 0;
  list-style: none;
}

.steps li {
  position: relative;
}

.steps li:not(:last-child)::after {
  position: absolute;
  top: 1.45rem;
  left: 4rem;
  width: calc(100% - 3rem);
  border-top: 2px solid #9bcfcf;
  content: '';
}

.icon {
  display: grid;
  place-items: center;
  width: 3rem;
  height: 3rem;
  border-radius: 50%;
  background: var(--informaju-teal-suave);
  color: var(--color-heading);
}

.icon svg {
  width: 1.5rem;
  fill: none;
  stroke: currentColor;
  stroke-linecap: round;
  stroke-linejoin: round;
  stroke-width: 2;
}

.steps h3 {
  max-width: 18rem;
  margin: 0.8rem 0 0.25rem;
  color: var(--color-heading);
  font-size: clamp(1.1rem, 1.5vw, 1.55rem);
  line-height: 1.15;
}

.steps p {
  max-width: 18rem;
  margin: 0;
}

@media (max-width: 48rem) {
  .introGrid,
  .steps {
    grid-template-columns: 1fr;
  }

  .introGrid {
    gap: 1.5rem;
  }

  .art {
    min-height: 10rem;
    margin-left: 20%;
  }

  .mockBack,
  .mockFront {
    height: 8rem;
  }

  .mockRows {
    gap: 0.4rem;
    padding: 0.7rem;
  }

  .mockRows span {
    height: 0.75rem;
  }

  .steps {
    gap: 1.5rem;
    margin-top: 2rem;
  }

  .steps li {
    display: grid;
    grid-template-columns: 3rem 1fr;
    column-gap: 0.9rem;
  }

  .steps li:not(:last-child)::after {
    top: 3.4rem;
    left: 1.45rem;
    width: 0;
    height: calc(100% - 2.4rem);
    border-top: 0;
    border-left: 2px solid #9bcfcf;
  }

  .icon {
    grid-row: span 2;
  }

  .steps h3 {
    margin-top: 0;
  }
}
```

### `src/components/Sources/Sources.jsx`

Apresenta a copy e quatro categorias de fontes do handoff.

```jsx
import Container from '../Container/Container.jsx';
import { sources } from '../../content/landingContent.js';
import styles from './Sources.module.css';

export default function Sources() {
  return (
    <section className={styles.section} aria-labelledby="sources-title">
      <Container className={styles.grid}>
        <div>
          <p className={styles.eyebrow}>Confiança e fontes</p>
          <h2 id="sources-title">{sources.title}</h2>
          <p>{sources.description}</p>
        </div>
        <ul className={styles.list}>
          {sources.categories.map((category, index) => (
            <li key={category}>
              <span aria-hidden="true">{['▣', '▤', '▧', '♧'][index]}</span>
              {category}
            </li>
          ))}
        </ul>
      </Container>
    </section>
  );
}
```

### `src/components/Sources/Sources.module.css`

Mantém texto à esquerda e a lista em cartão à direita.

```css
.section {
  background: var(--surface-soft);
  padding-block: var(--section-space);
}

.grid {
  display: grid;
  grid-template-columns: 1fr 0.85fr;
  align-items: center;
  gap: clamp(2rem, 7vw, 7rem);
}

.eyebrow {
  margin: 0 0 0.45rem;
  color: var(--color-heading);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.grid h2 {
  max-width: 31rem;
  margin: 0 0 0.7rem;
  color: var(--color-heading);
  font-size: clamp(2.1rem, 3.4vw, 3.6rem);
  line-height: 1.08;
  letter-spacing: -0.025em;
}

.grid p:last-child {
  max-width: 36rem;
  margin: 0;
}

.list {
  margin: 0;
  border-radius: 0.6rem;
  background: var(--informaju-branco);
  padding: 0.7rem 1.3rem;
  list-style: none;
}

.list li {
  display: flex;
  align-items: center;
  gap: 1rem;
  min-height: 2.8rem;
  border-bottom: 1px solid #e8eeee;
}

.list li:last-child {
  border-bottom: 0;
}

.list span {
  width: 1.5rem;
  color: var(--color-heading);
  font-size: 1.25rem;
  text-align: center;
}

@media (max-width: 48rem) {
  .grid {
    grid-template-columns: 1fr;
    gap: 2rem;
  }
}
```

### `src/components/Audience/Audience.jsx`

Preserva a copy ampla da prancha atual e uma ilustração simples de pessoas.

```jsx
import Container from '../Container/Container.jsx';
import { audience } from '../../content/landingContent.js';
import styles from './Audience.module.css';

function PeopleIllustration() {
  return (
    <div className={styles.people} aria-hidden="true">
      <span />
      <span />
      <span />
      <span />
    </div>
  );
}

export default function Audience() {
  return (
    <section className={styles.section} id="para-quem" aria-labelledby="audience-title">
      <Container className={styles.grid}>
        <div className={styles.copy}>
          <p className={styles.eyebrow}>Para quem é</p>
          <h2 id="audience-title">{audience.title}</h2>
          <p>{audience.description}</p>
        </div>
        <div className={styles.artAndText}>
          <PeopleIllustration />
          <p>{audience.examples}</p>
        </div>
      </Container>
    </section>
  );
}
```

### `src/components/Audience/Audience.module.css`

Adapta a composição para telas menores.

```css
.section {
  background: var(--surface-page);
  padding-block: var(--section-space);
}

.grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: center;
  gap: clamp(2rem, 7vw, 7rem);
}

.eyebrow {
  margin: 0 0 0.45rem;
  color: var(--color-heading);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.copy h2 {
  max-width: 34rem;
  margin: 0 0 0.75rem;
  color: var(--color-heading);
  font-size: clamp(2.1rem, 3.5vw, 3.8rem);
  line-height: 1.06;
  letter-spacing: -0.025em;
}

.copy p:last-child {
  max-width: 35rem;
  margin: 0;
}

.artAndText {
  display: flex;
  align-items: center;
  gap: 1.5rem;
  min-width: 0;
}

.artAndText p {
  max-width: 13rem;
}

.people {
  display: flex;
  align-items: end;
  min-width: 14rem;
  height: 8rem;
}

.people span {
  position: relative;
  width: 3.8rem;
  height: 4.1rem;
  margin-left: -0.55rem;
  border-radius: 2rem 2rem 0 0;
  background: #b5dbd8;
}

.people span::before {
  position: absolute;
  bottom: 4.25rem;
  left: 0.75rem;
  width: 2.2rem;
  height: 2.2rem;
  border-radius: 50%;
  background: inherit;
  content: '';
}

.people span:nth-child(2) {
  height: 3.5rem;
  background: #8cb2c9;
}

.people span:nth-child(3) {
  height: 4.5rem;
  background: #9dcfca;
}

.people span:nth-child(4) {
  width: 2.8rem;
  height: 3.6rem;
  background: #c4dab5;
}

@media (max-width: 48rem) {
  .grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }

  .artAndText {
    gap: 0.8rem;
    flex-wrap: wrap;
  }

  .people {
    min-width: 10rem;
    transform: scale(0.8);
    transform-origin: left center;
  }
}
```

### `src/components/About/About.jsx`

Organiza a descrição e os dois destaques do projeto.

```jsx
import Container from '../Container/Container.jsx';
import { about } from '../../content/landingContent.js';
import styles from './About.module.css';

export default function About() {
  return (
    <section className={styles.section} id="sobre" aria-labelledby="about-title">
      <Container className={styles.grid}>
        <div>
          <p className={styles.eyebrow}>Sobre o InformAju</p>
          <h2 id="about-title">{about.title}</h2>
          <p>{about.description}</p>
        </div>
        <div className={styles.highlights}>
          {about.highlights.map((item, index) => (
            <article key={item.title} className={styles.highlight}>
              <span className={styles.icon} aria-hidden="true">
                {index === 0 ? '✧' : '◎'}
              </span>
              <div>
                <h3>{item.title}</h3>
                <p>{item.description}</p>
              </div>
            </article>
          ))}
        </div>
      </Container>
    </section>
  );
}
```

### `src/components/About/About.module.css`

Posiciona descrição e destaques sem criar nova seção.

```css
.section {
  background: var(--surface-soft);
  padding-block: var(--section-space);
}

.grid {
  display: grid;
  grid-template-columns: 1fr 0.9fr;
  align-items: center;
  gap: clamp(2rem, 7vw, 7rem);
}

.eyebrow {
  margin: 0 0 0.45rem;
  color: var(--color-heading);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.grid h2 {
  max-width: 34rem;
  margin: 0 0 0.7rem;
  color: var(--color-heading);
  font-size: clamp(2.1rem, 3.2vw, 3.6rem);
  line-height: 1.08;
  letter-spacing: -0.025em;
}

.grid > div:first-child > p:last-child {
  max-width: 37rem;
  margin: 0;
}

.highlights {
  display: grid;
  gap: 1.5rem;
}

.highlight {
  display: flex;
  align-items: start;
  gap: 1rem;
}

.icon {
  display: grid;
  flex: 0 0 3rem;
  place-items: center;
  width: 3rem;
  height: 3rem;
  border-radius: 50%;
  background: #d6e9ee;
  color: var(--color-heading);
  font-size: 1.5rem;
}

.highlight h3 {
  margin: 0 0 0.2rem;
  color: var(--color-heading);
  font-size: 1.3rem;
}

.highlight p {
  margin: 0;
}

@media (max-width: 48rem) {
  .grid {
    grid-template-columns: 1fr;
    gap: 2rem;
  }
}
```

Confira os arquivos salvos e execute `npm run format:check`. A tela ainda pode mostrar o App provisório; a composição completa vem na etapa 5.

Faça o commit desta etapa:

```powershell
git add src/components/HowItWorks src/components/Sources src/components/Audience src/components/About
git commit -m "feat: apresentar funcionamento e público"
```

**O que explicar no vídeo:** Aqui você usa listas com `map` e `key` para os três passos e para as fontes. As fontes são categorias, sem links inventados.

## 5. Fechar a página e conectar as seções

A parte inferior da prancha não está completa. O código usa placeholders visíveis e registra que CTA e footer são provisórios. Com todas as seções prontas, a página passa a compô-las na ordem aprovada.

### `src/components/Governance/Governance.jsx`

Mostra o texto literal da política pendente e placeholders para responsáveis.

```jsx
import Container from '../Container/Container.jsx';
import { governance } from '../../content/landingContent.js';
import styles from './Governance.module.css';

export default function Governance() {
  return (
    <section className={styles.section} id="projeto" aria-labelledby="governance-title">
      <Container className={styles.grid}>
        <div>
          <p className={styles.eyebrow}>Projeto e governança</p>
          <h2 id="governance-title">{governance.title}</h2>
        </div>
        <div className={styles.cards}>
          <article>
            <h3>Líderes e responsáveis</h3>
            <p>[Nomes, cargos e instituições pendentes de confirmação]</p>
          </article>
          <article>
            <h3>Política de governança</h3>
            <p>{governance.policy}</p>
          </article>
        </div>
      </Container>
    </section>
  );
}
```

### `src/components/Governance/Governance.module.css`

Distribui os dois blocos de governança.

```css
.section {
  background: var(--surface-page);
  padding-block: var(--section-space);
}

.grid {
  display: grid;
  grid-template-columns: 0.85fr 1.15fr;
  gap: clamp(2rem, 6vw, 6rem);
}

.eyebrow {
  margin: 0 0 0.45rem;
  color: var(--color-heading);
  font-size: 0.75rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.grid h2 {
  max-width: 34rem;
  margin: 0;
  color: var(--color-heading);
  font-size: clamp(2.1rem, 3.3vw, 3.7rem);
  line-height: 1.08;
  letter-spacing: -0.025em;
}

.cards {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;
}

.cards article {
  min-width: 0;
  border: 1px solid #e1eaea;
  border-radius: 0.6rem;
  background: var(--surface-soft);
  padding: 1.25rem;
}

.cards h3 {
  margin: 0 0 1rem;
  color: var(--color-heading);
  font-size: 1.15rem;
}

.cards p {
  margin: 0;
  overflow-wrap: anywhere;
}

@media (max-width: 48rem) {
  .grid,
  .cards {
    grid-template-columns: 1fr;
  }

  .grid {
    gap: 1.8rem;
  }
}
```

### `src/components/FinalCTA/FinalCTA.jsx`

Mantém uma área teal provisória e uma âncora existente; título e texto exatos continuam pendentes.

```jsx
import Container from '../Container/Container.jsx';
import styles from './FinalCTA.module.css';

export default function FinalCTA() {
  return (
    <section className={styles.section} aria-labelledby="final-title">
      <Container className={styles.grid}>
        <h2 id="final-title">[Título do CTA final — conteúdo pendente]</h2>
        <div>
          <p>[Texto do CTA final — conteúdo pendente]</p>
          <a href="#como-funciona">Ver como funciona</a>
        </div>
      </Container>
    </section>
  );
}
```

### `src/components/FinalCTA/FinalCTA.module.css`

Segue apenas a direção visual disponível no painel lateral.

```css
.section {
  background: var(--surface-brand);
  color: var(--informaju-branco);
  padding-block: var(--section-space);
}

.grid {
  display: grid;
  grid-template-columns: 1fr 0.8fr;
  align-items: center;
  gap: 3rem;
}

.grid h2 {
  max-width: 35rem;
  margin: 0;
  font-size: clamp(2rem, 3.5vw, 3.7rem);
  line-height: 1.08;
}

.grid p {
  margin: 0 0 1.25rem;
  font-size: 1.1rem;
}

.grid a {
  display: inline-block;
  border-radius: 0.4rem;
  background: var(--informaju-branco);
  color: var(--informaju-teal-escuro);
  font-weight: 700;
  padding: 0.7rem 1.2rem;
  text-decoration: none;
}

.grid a:hover {
  text-decoration: underline;
}

@media (max-width: 48rem) {
  .grid {
    grid-template-columns: 1fr;
    gap: 1rem;
  }
}
```

### `src/components/Footer/Footer.jsx`

Usa a marca branca e informa a ausência de destinos institucionais.

```jsx
import Container from '../Container/Container.jsx';
import Logo from '../Logo/Logo.jsx';
import styles from './Footer.module.css';

export default function Footer() {
  return (
    <footer className={styles.footer}>
      <Container className={styles.inner}>
        <Logo inverse />
        <p>Informações institucionais e destinos de links pendentes de definição.</p>
      </Container>
    </footer>
  );
}
```

### `src/components/Footer/Footer.module.css`

Aplica o teal escuro e um layout simples e responsivo.

```css
.footer {
  background: var(--surface-brand-dark);
  color: var(--informaju-branco);
  padding-block: 3rem;
}

.inner {
  display: flex;
  align-items: start;
  justify-content: space-between;
  gap: 2rem;
}

.inner p {
  max-width: 18rem;
  margin: 0;
  font-size: 0.9rem;
}

@media (max-width: 48rem) {
  .inner {
    flex-direction: column;
  }
}
```

### `src/pages/LandingPage/LandingPage.jsx`

Compõe as onze regiões em ordem, adiciona o link para pular ao conteúdo e define o `main`.

```jsx
import Header from '../../components/Header/Header.jsx';
import Hero from '../../components/Hero/Hero.jsx';
import Problem from '../../components/Problem/Problem.jsx';
import TrustedGuide from '../../components/TrustedGuide/TrustedGuide.jsx';
import HowItWorks from '../../components/HowItWorks/HowItWorks.jsx';
import Sources from '../../components/Sources/Sources.jsx';
import Audience from '../../components/Audience/Audience.jsx';
import About from '../../components/About/About.jsx';
import Governance from '../../components/Governance/Governance.jsx';
import FinalCTA from '../../components/FinalCTA/FinalCTA.jsx';
import Footer from '../../components/Footer/Footer.jsx';

export default function LandingPage() {
  return (
    <>
      <a className="skip-link" href="#conteudo">
        Pular para o conteúdo
      </a>
      <Header />
      <main id="conteudo">
        <Hero />
        <Problem />
        <TrustedGuide />
        <HowItWorks />
        <Sources />
        <Audience />
        <About />
        <Governance />
        <FinalCTA />
      </main>
      <Footer />
    </>
  );
}
```

### `src/app/App.jsx`

Substitua a versão provisória pelo componente de página.

```jsx
import LandingPage from '../pages/LandingPage/LandingPage.jsx';

export default function App() {
  return <LandingPage />;
}
```

Agora execute `npm run format`, `npm run format:check` e `npm run build`. Inicie `npm run dev` e verifique a página.

Faça o commit desta etapa:

```powershell
git add src/components/Governance src/components/FinalCTA src/components/Footer src/pages/LandingPage src/app/App.jsx
git commit -m "feat: compor landing page completa"
```

**O que explicar no vídeo:** A parte inferior da prancha não está completa. O código usa placeholders visíveis e registra que CTA e footer são provisórios. Com todas as seções prontas, a página passa a compô-las na ordem aprovada.

## 6. Verificar a página e documentar o que você fez

Esta etapa é obrigatória antes de dizer que a landing page está concluída. Abra a prévia local e compare lado a lado com a prancha. A cópia isolada usada para conferir a sintaxe passou no build, mas isso não substitui sua verificação da página no navegador.

| Largura | O que observar                                                                          |
| ------- | --------------------------------------------------------------------------------------- |
| 1440px  | ordem, proporções, superfície, hierarquia, logo, percurso, ilustrações e CTA do header  |
| 390px   | menu, empilhamento, espaçamentos, legibilidade e correspondência com a miniatura mobile |
| 320px   | ausência de rolagem horizontal e de texto cortado                                       |

Teste também Tab, Shift+Tab, Enter, Espaço e Escape no menu, as quatro âncoras do header, o CTA do Hero, zoom de 200%, foco visível e movimento reduzido. O botão do menu deve fechar ao clicar em um item e ao pressionar Escape. Se algo falhar, corrija antes do commit final.

O handoff pede `README.md`, `docs/ARQUITETURA.md`, `docs/DECISOES-TECNICAS.md`, `docs/APRENDIZADO.md`, `docs/VALIDACAO.md` e `docs/PENDENCIAS.md`. Crie esses arquivos nesta ordem:

### `README.md`

Substitua o texto de preparação por instruções reais: requisitos Node `^20.19.0 || >=22.12.0`, `npm ci`, `npm run dev`, `npm run build`, `npm run preview`, `npm run format:check`; explique que `src/content/landingContent.js` guarda os textos e `src/assets/brand` guarda os SVGs. Informe que o projeto ainda não foi publicado.

### `docs/ARQUITETURA.md`

Desenhe a árvore real de pastas usando `tree src /F` no PowerShell ou o explorador do VS Code. Explique o fluxo `index.html → main.jsx → App.jsx → LandingPage.jsx → seções`. `Container` e `Logo` são reutilizados; cada seção tem sua pasta e CSS Module. O conteúdo fica separado da apresentação. Diga por que não há roteador, backend, estado global nem componentes genéricos para cada tag: a página é única e quase estática.

### `docs/DECISOES-TECNICAS.md`

Registre React e Vite, JavaScript com JSX, npm, CSS Modules, Source Sans 3 local, SVGs do handoff e as versões exatas de `package.json`. Copie para esse documento a comparação Tailwind/CSS Modules acima, com os dois exemplos de botão. Explique que CSS Modules foi escolhido para manter os estilos próximos das seções e facilitar ajustes visuais; Tailwind exigiria aprender sua sintaxe durante a reprodução da prancha. Anote também que a publicação no GitHub Pages depende da URL real do repositório.

### `docs/APRENDIZADO.md`

Faça um guia com estes exemplos reais: `main.jsx` monta React; `LandingPage.jsx` compõe seções; `hero.title` sai de `landingContent.js` e aparece no `h1`; `navigation.map` cria links com `key`; `Logo` recebe a prop `inverse`; `Header` usa `useState` para abrir o menu, `useRef` para devolver o foco e eventos `onClick`/`onKeyDown`. Explique JSX, props, composição, lista, renderização condicional, evento, estado, CSS Module e build em linguagem simples. Diga que `useEffect`, Context, reducer, roteador e backend não foram necessários.

Inclua três exercícios com resultado esperado: (1) alterar `hero.description` e ver a frase nova; (2) criar um pequeno destaque em `About` usando a lista `highlights` e ver o bloco reaproveitar o mesmo estilo; (3) ajustar um breakpoint em `Audience.module.css` e conferir 320px. Para o exercício 2, depois volte a copy aprovada antes de publicar.

### `docs/VALIDACAO.md`

Registre **somente resultados observados**: data, Node/npm usados, comandos e saída, larguras verificadas, capturas de tela, teste de teclado, zoom, contraste e diferenças visuais que você corrigiu. Use uma tabela `Verificação | Resultado | Evidência | Pendência`. Se ainda não testou algo, escreva `não verificado`; não transforme o build da cópia isolada em teste da sua implementação.

### `docs/PENDENCIAS.md`

Copie as lacunas reais de `docs/handoff/PENDENCIAS.md`: política literal pendente, nomes/cargos/instituições, CTA final e footer cortados, destinos de links, trechos ilegíveis, master vetorial original e ilustrações não entregues separadamente. Marque os placeholders da página como provisórios.

Depois de preencher e revisar a documentação, salve as capturas em `docs/screenshots/`, execute `npm run format:check` e `npm run build` de novo e faça o commit:

```powershell
git add README.md docs src
git commit -m "docs: registrar arquitetura aprendizado e validação"
```

## Modelos para digitar na etapa 6

Os blocos abaixo dão um texto inicial completo para os documentos. Atualize os resultados observados e a árvore real antes do commit de documentação. O documento de validação começa com campos pendentes de propósito.

### Texto de `README.md`

```markdown
# InformAju

Landing page de apresentação do InformAju, construída com React, Vite, JavaScript e CSS Modules. Os assets da marca e a referência visual vieram do handoff em `docs/handoff/`.

## Requisitos

Node.js compatível com `^20.19.0 || >=22.12.0` e npm. A máquina usada na preparação tinha Node 24.14.1 e npm 11.15.0.

## Rodar localmente

1. Execute `npm ci` para instalar exatamente o lockfile.
2. Execute `npm run dev` e abra o endereço indicado.
3. Execute `npm run build` para gerar `dist/`.
4. Execute `npm run preview` para inspecionar o build local.
5. Execute `npm run format:check` para conferir formatação.

## Organização

`src/content/landingContent.js` guarda textos e listas; `src/components/` guarda as seções e peças reutilizáveis; `src/styles/` guarda tokens e estilos globais; `src/assets/brand/` guarda os SVGs. Cada seção usa seu próprio `.module.css`. O favicon está em `public/`.

Para mudar texto, edite `landingContent.js` e confira a prancha original. Para trocar a marca, atualize os SVGs mantendo a mesma geometria entre variantes. A política de governança, responsáveis e parte inferior da página ainda têm pendências em `docs/PENDENCIAS.md`.

Este repositório não está publicado no GitHub Pages.
```

### Texto de `docs/ARQUITETURA.md`

```markdown
# Arquitetura

Fluxo: `index.html` recebe o app; `src/main.jsx` importa fonte e styles e monta `App`; `App` renderiza `LandingPage`; `LandingPage` compõe as seções na ordem da referência.

`src/content/landingContent.js` separa textos de apresentação. Cada seção em `src/components/` tem um JSX e um CSS Module na mesma pasta. `Container` compartilha a largura das seções e `Logo` centraliza a escolha do SVG claro ou branco. `src/styles/tokens.css` guarda cores e valores compartilhados; `global.css` guarda regras básicas, como foco visível.

A página é única e quase estática. Por isso, não usamos roteador, backend, estado global, Context ou componentes genéricos para cada tag. O estado local existe apenas no menu mobile do Header.

Confira a árvore real no explorador do VS Code antes de finalizar este documento.
```

### Texto de `docs/DECISOES-TECNICAS.md`

```markdown
# Decisões técnicas

Escolhemos React 19.3.0, Vite 8.3.1 e JavaScript com JSX. O npm e o `package-lock.json` fixam o conjunto de dependências. Source Sans 3 é carregada localmente por `@fontsource-variable/source-sans-3` 5.3.0. A formatação usa Prettier 3.9.9. CSS Modules funcionam nativamente no Vite.

## Tailwind CSS e CSS Modules

Tailwind descreve aparência por classes utilitárias no JSX, com variantes de responsividade e estado. Ele ajuda a compor rápido, mas aumenta a quantidade de classes para ler durante a gravação. CSS Modules deixam regras locais num `.module.css` ao lado de cada componente. Para esta página, isso facilita comparar estrutura e aparência com a prancha e depurar cada seção. A escolha principal é CSS Modules.

Exemplo Tailwind de botão: `<a className="rounded bg-teal-900 px-5 py-3 text-white" href="#como-funciona">Ver como funciona</a>`.

Exemplo CSS Modules no JSX: `<a className={styles.cta} href="#como-funciona">Ver como funciona</a>`. No CSS local, `.cta` usa `background: var(--informaju-teal-escuro)` e `color: var(--informaju-branco)`.

Tokens globais mantêm consistência de cores; CSS Modules isolam os estilos de seção. Não há biblioteca de componentes, roteador, analytics, autenticação ou biblioteca de estado porque nenhuma dessas necessidades aparece nesta landing page.

Links e botões seguem sua função: âncoras navegam para destinos reais; o botão do menu altera estado. O CTA e o footer inferiores são provisórios porque a referência está cortada. A configuração `VITE_BASE` permite ajustar a URL base quando houver repositório real para GitHub Pages.
```

### Texto de `docs/APRENDIZADO.md`

```markdown
# Aprendizado

## Do ambiente à tela

Node executa as ferramentas de desenvolvimento. npm instala as versões do lockfile. Vite inicia o servidor com `npm run dev` e gera o build com `npm run build`. React renderiza os componentes no elemento `#root` de `index.html`. `npm run preview` mostra localmente a versão gerada em `dist/`.

## Como a página é composta

`src/main.jsx` monta `App`; `App` chama `LandingPage`; `LandingPage` coloca as seções na ordem aprovada. Um componente é uma função que devolve JSX, sintaxe parecida com HTML. Props passam dados entre componentes: `Logo` recebe `inverse`, e `Container` recebe `children` e, opcionalmente, a tag `as`.

Um texto percorre este caminho: `hero.title` em `src/content/landingContent.js` → importação em `Hero.jsx` → expressão `{hero.title}` dentro do `h1` → título no navegador. Para mudar a frase, edite o conteúdo, salve e confira a tela.

Listas como `navigation` e `howItWorks.steps` usam `map` para criar elementos. Cada item tem uma `key` estável. O JSX combina conteúdo e marcação; o CSS Module importado como `styles` fornece nomes de classes locais.

O menu mobile é a interação da página. Em `Header.jsx`, `useState(false)` começa fechado. O clique no botão altera `isOpen`; o atributo `hidden` remove os links da navegação por teclado quando o menu está fechado. Escape chama `closeMenu` e `useRef` devolve o foco ao botão. Não foi necessário `useEffect`, Context, reducer, roteador, backend ou estado global.

## Exercícios

1. Altere `hero.description`. Resultado: o parágrafo do Hero muda sem editar `Hero.jsx`.
2. Acrescente temporariamente um item em `about.highlights`. Resultado: um terceiro destaque aparece com a mesma estrutura e estilo. Depois restaure a copy aprovada.
3. Ajuste um breakpoint em `Audience.module.css` e abra a página em 320px. Resultado: conteúdo legível sem rolagem horizontal.

## Glossário

Componente: parte reutilizável da interface. Prop: dado recebido por um componente. Estado: dado que muda durante a interação. JSX: sintaxe da interface em JavaScript. Token: valor visual compartilhado. CSS Module: estilo local de um componente. Build: arquivos finais gerados pelo Vite. Commit: registro de uma etapa no Git.
```

### Texto inicial de `docs/VALIDACAO.md`

```markdown
# Validação

Data: [preencher após execução]. Implementação digitada a partir do roteiro: [sim/não].

| Verificação                    | Resultado      | Evidência ou ajuste                   |
| ------------------------------ | -------------- | ------------------------------------- |
| `npm run format:check`         | Não verificado | Preencher com a saída real            |
| `npm run build`                | Não verificado | Preencher com a saída real            |
| Desktop 1440px                 | Não verificado | Captura em `docs/screenshots/`        |
| Mobile 390px                   | Não verificado | Captura em `docs/screenshots/`        |
| Largura 320px                  | Não verificado | Registrar se houve rolagem horizontal |
| Menu por teclado e Escape      | Não verificado | Registrar comportamento observado     |
| Âncoras e CTA                  | Não verificado | Registrar destinos conferidos         |
| Zoom 200% e foco visível       | Não verificado | Registrar problemas e correções       |
| Contraste e movimento reduzido | Não verificado | Registrar método e resultado          |

Compare com `docs/handoff/referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`. Anote diferenças reais e correções. O CTA final e o footer continuam provisórios porque não aparecem completos na prancha.
```

### Texto de `docs/PENDENCIAS.md`

```markdown
# Pendências

- Política de governança: manter exatamente `[Política de governança — conteúdo pendente de definição]` até receber o texto aprovado.
- Líderes e responsáveis: nomes, cargos e instituições não confirmados.
- CTA final e footer: direção visual descrita, mas copy e composição completas não aparecem na imagem.
- Links institucionais, acessibilidade, termos, privacidade e contato: destinos ou documentos não fornecidos.
- Trechos pequenos ou cortados da prancha: não completar por adivinhação.
- Master vetorial 1B.2: não recuperado; SVGs atuais são reconstruções consistentes.
- Ilustrações editáveis: não recebidas separadamente; a implementação usa aproximações em CSS/SVG que precisam de comparação visual.
```

## 7. Publicação futura no GitHub Pages

Esta etapa é opcional e depende do nome real do repositório. O `vite.config.js` já aceita `VITE_BASE`. Para um repositório de projeto, como `https://usuario.github.io/informaju/`, o valor é `/informaju/`; para um domínio próprio ou repositório `usuario.github.io`, é `/`. Na hora de publicar, configure um workflow do GitHub Actions que rode `npm ci`, `npm run build` e publique `dist`. Revise as versões das ações na documentação oficial antes de criar o workflow. Não crie links institucionais ou política de governança para preencher a publicação. [Guia do Vite](https://vite.dev/guide/static-deploy.html#github-pages) · [Guia do GitHub](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).

## Glossário curto

- **Componente:** função que devolve uma parte da interface.
- **JSX:** sintaxe parecida com HTML usada nos componentes React.
- **Prop:** dado passado de um componente para outro.
- **Estado:** dado que muda durante a interação, como o menu aberto.
- **CSS Module:** CSS com nomes locais ao componente.
- **Token:** valor de design reutilizável, como uma cor.
- **Build:** geração dos arquivos finais em `dist/`.
- **Commit:** registro de uma etapa do trabalho no Git local.

## Limites honestos do roteiro

Os blocos de código formam uma implementação inicial compilável. A fidelidade final depende da comparação visual com a prancha em desktop e mobile e dos ajustes que você fizer durante a gravação. CTA final e footer só têm direção geral no handoff; copy e links continuam pendentes. O master da marca não foi recebido; os SVGs são reconstruções documentadas no pacote. Nenhuma política de governança foi inventada.
