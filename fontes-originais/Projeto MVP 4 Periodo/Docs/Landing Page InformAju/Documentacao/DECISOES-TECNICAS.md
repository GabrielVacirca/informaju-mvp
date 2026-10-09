# Decisões técnicas

## Base

React 19.3.0 e Vite 8.3.1 entregam uma página única que pode ser compilada como site estático. JavaScript com JSX reduz conceitos iniciais para o estudo deste projeto; TypeScript pode ser introduzido depois, se o código ganhar modelos de dados ou funcionalidades maiores. npm 11.15.0 foi o gerenciador usado; `package-lock.json` registra a resolução exata. O Node usado na validação foi 24.14.1.

Source Sans 3 é servida localmente por `@fontsource-variable/source-sans-3` 5.3.0 (licença OFL-1.1). Isso evita depender de uma CDN para a tipografia. Os SVGs 1B.2 recebidos são o **master operacional da identidade InformAju v1.0**. Eles foram usados diretamente e não foram redesenhados nesta revisão. A procedência histórica continua documentada no handoff.

## Tailwind CSS ou CSS Modules

| Critério                 | Tailwind CSS                                                  | CSS Modules                                             |
| ------------------------ | ------------------------------------------------------------- | ------------------------------------------------------- |
| Escrita                  | Classes utilitárias no JSX                                    | Regras em `.module.css` junto do componente             |
| Aprendizado              | Requer aprender utilitários, variantes e configuração de tema | Usa CSS comum e importação de classes locais            |
| Leitura do JSX           | Muitas escolhas visuais ficam no atributo `className`         | A estrutura visual fica mais limpa; detalhe está no CSS |
| Responsividade e estados | Variantes como `md:` e `hover:`                               | Media queries e pseudoclasses de CSS                    |
| Tokens                   | Tema do Tailwind e/ou variáveis CSS                           | Variáveis globais em `tokens.css`                       |
| Depuração                | Inspecionar utilitários aplicados                             | Inspecionar o nome de classe gerado e seu módulo        |

O mesmo botão, em duas abordagens:

```jsx
// Exemplo conceitual de Tailwind; Tailwind não está instalado no projeto.
<a className="rounded bg-[#084f4f] px-5 py-3 text-white" href="#como-funciona">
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
  border-radius: 0.4rem;
  background: var(--informaju-teal-escuro);
  color: var(--informaju-branco);
  padding: 0.7rem 1.3rem;
}
```

Escolhemos **CSS Modules** para ajustar cada seção à prancha com CSS conhecido e estilos locais fáceis de localizar. O Vite reconhece `.module.css` sem uma dependência adicional. O projeto segue essa abordagem, com apenas tokens e fundamentos globais. [Documentação do Vite](https://vite.dev/guide/features.html#css-modules) · [Documentação do Tailwind](https://tailwindcss.com/docs/styling-with-utility-classes)

## Outras escolhas

- HTML semântico, um `h1`, link para pular ao conteúdo, âncoras reais e foco visível.
- Menu mobile com `useState` e `useRef`; fecha com Escape ou clique em link. O `hidden` evita links invisíveis na navegação por teclado.
- Ilustrações de interface são decorativas, construídas com CSS e SVG. Elas não simulam um serviço funcional.
- Os percursos em `src/assets/decorative/` são SVGs novos para a página; não fazem parte do logo.
- O PDF aprovado foi copiado sem alteração para `public/docs/politica-governanca-informaju-v1.pdf` e é aberto em nova aba com `noopener noreferrer`.
- Sem roteador, biblioteca de estado, biblioteca de componentes, analytics, backend ou autenticação: nada disso é necessário para esta landing page.
- O `base` do Vite aceita `VITE_BASE` para publicação futura no GitHub Pages; nenhum remoto ou workflow foi criado.
