# Layout e aceite — prancha enviada pelo usuário

Referência única: `referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`.

**Preservar a LP; substituir somente a logo.** A adaptação técnica para HTML/CSS responsivos não autoriza novo design. Não utilizar as referências reconstruídas anteriormente, que foram retiradas da entrega.

## Estrutura visual observável

| Região | Direção da prancha |
|---|---|
| Header e Hero | Superfície #F7FAF9; conteúdo à esquerda e ilustração à direita; percurso suave; header desktop com CTA; mobile com menu |
| Problema | Branco; conteúdo editorial deslocado para centro/direita; percurso apenas na transição |
| O Guia Confiável | #F7FAF9; declaração, três pilares e autonomia separada; percurso discreto; composição vertical no mobile |
| Como funciona | Branco; texto à esquerda e ilustração à direita no desktop; três passos visuais com ícones/conexões; passos em coluna no mobile |
| Confiança e fontes | #F7FAF9; texto à esquerda e lista de fontes à direita |
| Para quem é | Branco; texto e ilustração simples de pessoas; conteúdo da imagem preservado |
| Sobre o InformAju | #F7FAF9; texto à esquerda e dois destaques à direita |
| Projeto e governança | Branco; dois blocos para líderes e política; composição compacta no mobile; conteúdo de governança pendente |
| CTA final | Só descrito no painel: teal, percurso discreto, título à esquerda, texto e botão à direita |
| Footer | Só descrito no painel: teal escuro, marca e organização de links institucionais; destinos ausentes não devem ser inventados |

A página tem onze regiões contando Header e Hero separadamente. O painel da prancha conta dez entradas porque agrupa Header + Hero.

Viewports indicados: desktop 1440px e mobile 390px. O PNG contém miniaturas; é necessário reconstruir as proporções para o viewport real. Fonte: Source Sans 3. Os espaçamentos devem ser comparados visualmente com a prancha, sem impor as medidas de wireframes antigos quando divergirem dela.

## Critérios de aceite

- Mesma composição, paleta, ordem, hierarquia e direção das ilustrações da referência.
- Logos antigas substituídas pelos SVGs consistentes em todas as ocorrências.
- Risco com geometria única, vazado transparente e sem distorção.
- Conteúdo visível preservado; legendas externas e painel lateral não entram na UI.
- CTA do header desktop, Hero ilustrado e três passos visuais mantidos conforme a orientação mais recente.
- Governança literalmente pendente; nenhum nome, cargo, instituição, política ou link inventado.
- Trechos cortados/ilegíveis e áreas inferiores ausentes documentados como pendências.
- React + Vite com lockfile e instruções reproduzíveis.
- Tailwind versus CSS Modules explicado e decisão aplicada consistentemente.
- Cada componente em sua pasta, com organização proporcional à landing page.
- Conteúdo semântico, controles reais, âncoras funcionais, menu acessível e foco visível.
- Verificação visual em 1440px/390px, comportamento a 320px, teclado, zoom e contraste.
- Build e checks executados; resultados e limitações registrados sem afirmar testes não realizados.
- Material de aprendizado cobrindo arquitetura, padrões usados, React, ambiente e decisões reais.

Não inventar a parte inferior da página como se fosse reprodução exata de uma imagem recebida. Uma composição provisória baseada no resumo deve estar identificada como provisória no relatório de entrega.
