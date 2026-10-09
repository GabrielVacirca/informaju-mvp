# Arquitetura

## Fluxo da página

```text
index.html
  └─ src/main.jsx (fonte, tokens, estilos globais, React)
      └─ src/app/App.jsx
          └─ src/pages/LandingPage/LandingPage.jsx
              ├─ Header
              ├─ main: Hero → Problem → TrustedGuide → HowItWorks → Sources
              │         → Audience → About → Governance → FinalCTA
              └─ Footer
```

`LandingPage` define a ordem e os landmarks. Cada seção cuida de sua marcação e estilo, sem buscar dados externos. `landingContent.js` reúne a transcrição do handoff para que o texto seja revisado sem procurar em todos os componentes.

## Pastas

```text
src/
  app/App.jsx
  pages/LandingPage/LandingPage.jsx
  components/
    Header/  Hero/  Problem/  TrustedGuide/  HowItWorks/
    Sources/  Audience/  About/  Governance/  FinalCTA/
    Footer/  Logo/  Container/
    (cada pasta contém <Nome>.jsx e <Nome>.module.css)
  content/landingContent.js
  assets/brand/ (SVGs da marca)
  assets/decorative/ (percursos SVG da página)
  styles/tokens.css
  styles/global.css
  main.jsx
```

`Logo` e `Container` seguem a mesma convenção JSX/CSS Module das seções.

| Caminho                     | Responsabilidade                                  |
| --------------------------- | ------------------------------------------------- |
| `src/app/`                  | Ponto de composição do app                        |
| `src/pages/LandingPage/`    | Ordem das seções e estrutura da página            |
| `src/components/<Nome>/`    | JSX e CSS Module da seção ou peça reutilizável    |
| `src/components/Container/` | Largura e alinhamento compartilhados              |
| `src/components/Logo/`      | Escolha centralizada da marca principal ou branca |
| `src/content/`              | Textos e listas visíveis da landing page          |
| `src/styles/`               | Tokens e regras globais de base                   |
| `src/assets/brand/`         | Vetores da identidade usados pelos componentes    |
| `src/assets/decorative/`    | Linhas de percurso; não são parte do logo         |
| `public/`                   | Favicon e PDF de governança copiados para o build  |
| `docs/handoff/`             | Pacote original preservado para conferência       |
| `docs/screenshots/`         | Capturas da implementação local                   |

O Vite transforma os arquivos `.module.css` em classes locais. Um componente importa apenas seu módulo; os tokens CSS continuam globais por serem valores compartilhados.

## Tamanho da solução

A página tem seções próprias porque cada uma tem responsabilidade e composição visual distintas. `Container` e `Logo` são compartilhados por repetição real. O único estado React está no menu mobile do `Header`. Conteúdo estático não exige Context, reducer, estado global, roteador, backend nem autenticação.
