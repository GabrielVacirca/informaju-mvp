# InformAju — logo Acesso v1.0.0

**Direção escolhida por Gabriel Vacirca em 06/11/2026:** opção A — Acesso. O A mantém uma passagem aberta entre informação e cidadão. Esta entrega preserva a geometria da proposta `acesso-v2`, a paleta teal e o nome em contornos de Source Sans 3.

![Logo principal](png/informaju-horizontal.png)

## Arquivos

| Uso | Arquivo |
|---|---|
| Cabeçalhos Web/Mobile | [Horizontal SVG](mestres/informaju-horizontal.svg) · [PNG transparente](png/informaju-horizontal.png) |
| Composição vertical | [SVG](mestres/informaju-vertical.svg) · [PNG transparente](png/informaju-vertical.png) |
| Símbolo separado | [SVG](mestres/informaju-simbolo.svg) · [PNG transparente](png/informaju-simbolo.png) |
| Nome separado | [SVG](mestres/informaju-nome.svg) · [PNG transparente](png/informaju-nome.png) |
| Fundos escuros | [Horizontal branca](variantes/horizontal-white.svg) · [Símbolo branco](variantes/simbolo-white.svg) |
| Uma cor | [Horizontal teal](variantes/horizontal-mono-0b6b6b.svg) · [Horizontal preta](variantes/horizontal-black.svg) |
| Ícones de aplicativo e navegador | [Ícone 512](icones/icon-512.png) · [Maskable 512](icones/maskable-512.png) · [Favicon ICO](icones/favicon.ico) · [Favicon SVG](icones/favicon.svg) |
| Apresentação e aplicações ilustrativas | [Abrir apresentação](apresentacao.html) · [Prancha principal](apresentacao/slide-03.png) |
| Cores para ferramentas | [paleta.json](paleta.json) |

`variantes/` contém preto, branco e teal para as quatro composições. `icones/` também contém favicons PNG de 16/32/48 px, Apple Touch 180 px e ícones 192/512 px. Prefira SVG para escala livre e PNG quando o destino exigir bitmap. Os mestres não usam texto vivo, imagem incorporada, filtro ou máscara.

## Uso e proporções

- Horizontal é a composição principal. Nas telas da Onda 1: largura de 188 px na Web e 164 px no Mobile, com altura automática. O nome continua completo.
- Reserve ao redor da área visível da marca pelo menos **1/8 da altura visível do símbolo**. Nenhum texto, borda ou imagem deve invadir esse espaço. A margem interna do arquivo não substitui a conferência dessa área.
- Orientação técnica inicial: horizontal a partir de 144 px; vertical a partir de 180 px; nome separado a partir de 128 px; símbolo a partir de 24 px. O favicon usa 16 px em contexto próprio. Conferir o resultado no destino, sobretudo impressão; não foi validado tamanho mínimo impresso.
- Em fundo branco ou superfície clara, use a versão principal. Em fundo teal ou muito escuro, use a versão branca. Em reprodução de uma tinta, use preto ou teal. Evite fotos e fundos que confundam a passagem interna.
- Preserve a proporção e os contornos. Não estique, gire, adicione efeitos, contornos ou novas curvas; não recomponha o nome digitando uma fonte. Não use coral na logo nesta versão.

## Cores e tipografia

| Papel | HEX | RGB |
|---|---|---|
| Símbolo / versão de uma cor | `#0B6B6B` | 11, 107, 107 |
| Nome na versão principal | `#084F4F` | 8, 79, 79 |
| Versão inversa | `#FFFFFF` | 255, 255, 255 |
| Acento da interface, fora da logo | `#FF7A5C` | 255, 122, 92 |

CMYK em `paleta.json` é aproximação matemática, sem perfil ICC ou prova gráfica. Pantone não foi definido. Impressão exige conferência com a gráfica.

O nome reutiliza os contornos tipográficos de Source Sans 3 presentes no projeto. A família é distribuída sob [SIL Open Font License 1.1 pela Adobe](https://github.com/adobe-fonts/source-sans/blob/release/LICENSE.md); os SVGs não redistribuem o arquivo de fonte. A interface continua usando Source Sans 3.

## Aplicação e acessibilidade

As telas de busca e detalhes v1.1.0 substituem apenas as duas imagens de logo de cada estudo. As versões v1.0.0 e a identidade Equilíbrio foram preservadas. O [handoff da Onda 1](../../HANDOFF-ONDA-1.md) aponta para os arquivos atuais.

Em imagens da marca, usar alternativa textual “InformAju”. Quando um link levar ao início, seu nome acessível deve indicar esse destino. Não repetir uma descrição decorativa da forma. O tamanho da logo não substitui a área mínima de interação de 48 × 48 px/dp de eventual link. Conferir o SVG no importador Flutter e as interfaces com leitores de tela na implementação.

As seis aplicações da apresentação são exemplos de identidade, não novas telas, funcionalidades, parcerias ou materiais oficiais. `site.webmanifest` e `head-snippet.html` são exemplos de integração com caminhos relativos ao diretório de ícones: ajustar ao destino quando houver implementação. Sua presença no kit não configura nem publica um PWA.

## Verificações e histórico

As duas rodadas do conceito, com testes de escala, preto/branco, inversão e comparação, estão no [registro de exploração](../redesign-2026-11-06/BRIEF-E-CONCEITOS.md). O [registro do kit](VERIFICACOES.md) distingue as verificações realizadas das pendências. A auditoria SVG é estrutural; não é validação de exclusividade da marca ou de usabilidade com pessoas 50+.

Esta entrega é de identidade e documentação de design. Não contém implementação React/Flutter, não publica informações de serviços e não amplia as autorizações do projeto.
