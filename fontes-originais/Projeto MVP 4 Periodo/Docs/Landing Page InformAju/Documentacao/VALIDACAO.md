# Validação local

Data: 29/09/2026. Ambiente: Windows, Node.js 24.14.1, npm 11.15.0, Chrome headless para as conferências de navegador.

## Comandos

| Verificação            | Resultado                                            |
| ---------------------- | ---------------------------------------------------- |
| `npm run format:check` | Passou; todos os arquivos suportados seguem Prettier |
| `npm run build`        | Passou com Vite 8.3.1; saída gerada em `dist/`       |
| Página no navegador    | Nenhum erro de JavaScript nas larguras testadas      |

Na revisão final, o PDF copiado para `public/docs/` manteve o mesmo SHA-256 do original e respondeu com HTTP 200 e `application/pdf` em `/docs/politica-governanca-informaju-v1.pdf`.

O build também passou com `VITE_BASE=/informaju/`: favicon, CSS e JavaScript receberam o prefixo esperado. Depois, o build local padrão foi restaurado.

## Navegador e layout

| Largura | Resultado                                                             | Captura                                   |
| ------- | --------------------------------------------------------------------- | ----------------------------------------- |
| 1440px  | Um H1, ordem das seções conferida visualmente, sem rolagem horizontal | [Desktop](screenshots/informaju-1440.png) |
| 390px   | Composição em coluna, menu funcionando, sem rolagem horizontal        | [Mobile](screenshots/informaju-390.png)   |
| 320px   | Conteúdo sem rolagem horizontal                                       | [Estreita](screenshots/informaju-320.png) |

As âncoras internas apontam para IDs existentes. Em 390 e 320 pixels, o menu estava oculto quando fechado, abriu pelo teclado, fechou com Escape, devolveu o foco ao botão e fechou após navegar por um link. A preferência por movimento reduzido mudou `scroll-behavior` para `auto` nas três larguras.

Os quatro integrantes aparecem com os papéis fornecidos, sem matrículas na página. Não há placeholders visíveis. Os dois links para a política abrem o PDF em nova aba com `rel="noopener noreferrer"`. Hero, Guia Confiável e passos usam os três novos SVGs de percurso; os SVGs da marca não foram modificados.

Razões de contraste calculadas para pares usados: título teal escuro em superfície clara **8,92:1**; texto neutro escuro em branco **14,76:1**; branco em teal escuro **9,37:1**; branco em teal principal **6,31:1**. Esses cálculos não equivalem a uma auditoria completa de acessibilidade. O coral e o teal claro não foram usados como texto pequeno.

## Comparação com o handoff e limites

As capturas foram comparadas visualmente com `handoff/referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`: ordem, alternância de superfícies, posição geral de texto e ilustrações, CTA do header, três pilares e três passos foram preservados. As ilustrações foram recriadas em CSS/SVG sem os originais editáveis; detalhes e proporções são aproximações. O mobile foi compactado após a primeira comparação para reduzir altura excessiva e conservar legibilidade.

A prancha corta a área de Projeto e governança e só descreve CTA final e footer no painel lateral. O conteúdo final dessas áreas foi fornecido posteriormente pelo usuário e aplicado sem mudar a ordem das seções. Zoom real de 200%, leitor de tela e auditoria automática de acessibilidade **não foram executados**; 320 pixels foi testado como verificação adicional de reflow. Não há alegação de conformidade ou pontuação de acessibilidade.
