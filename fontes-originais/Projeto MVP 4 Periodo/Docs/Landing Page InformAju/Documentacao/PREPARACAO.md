# Preparação do ambiente

> Registro histórico da primeira etapa. A landing page já foi implementada; consulte `../README.md` e `ARQUITETURA.md` para o estado atual.

Esta etapa prepara o projeto sem escrever código da aplicação.

## Decisões

- **React + Vite:** exigidos pelo handoff e adequados a um site estático que pode ser publicado no GitHub Pages.
- **JavaScript com JSX:** reduz o número de conceitos iniciais para acompanhar a construção em vídeo. A decisão pode ser revista antes da implementação.
- **CSS Modules:** estilos locais junto de cada componente facilitam relacionar JSX e CSS durante a gravação e permitem ajustar a referência visual com precisão. Tailwind CSS permanece documentado como alternativa no handoff; a comparação didática completa fica para a implementação.
- **npm:** já instalado; as dependências têm versões fixas e `package-lock.json` registra a resolução exata.
- **Fonte:** Source Sans 3 instalada localmente pelo pacote `@fontsource-variable/source-sans-3` (OFL-1.1). O roteiro mostra como importá-la no ponto de entrada, sem depender de conexão com uma CDN.
- **GitHub Pages:** nenhuma publicação foi configurada. O `base` depende do nome final do repositório: `/` para domínio próprio/repositório de usuário, ou `/<repositorio>/` para repositório de projeto.

## Pastas

`src/app` receberá a composição da aplicação; `src/pages/LandingPage` a página; `src/components` as seções e peças reutilizáveis; `src/content` os textos; `src/styles` os estilos globais e tokens; `src/assets/brand` as marcas em SVG; `public` o favicon; `docs/handoff` o material original.

Os arquivos `.gitkeep` apenas permitem que o Git registre as pastas vazias. Eles serão removidos conforme os arquivos reais forem criados.

## Git local

O repositório foi iniciado na branch `main`. Nenhum remoto ou commit foi criado. O Git deste computador tem e-mail global, mas ainda não tem `user.name`; defina o nome de autoria desejado antes do primeiro commit.

## Referência e pendências

A prancha em `docs/handoff/referencias/landing-page/` é a referência visual principal. O handoff é material de especificação, não uma ordem para implementar agora: a solicitação atual interrompe o trabalho após a preparação. Consulte `docs/handoff/PENDENCIAS.md` antes de escrever conteúdo, sobretudo a política de governança e a parte inferior da página que não está visível integralmente.
