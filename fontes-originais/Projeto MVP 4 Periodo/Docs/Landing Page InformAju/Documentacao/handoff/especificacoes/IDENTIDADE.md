# Identidade e uso dos SVGs

## Procedência e fidelidade

Prancha base: “InformAju 1B.2 — Equilibrada / versão refinada”. A menção “A1B.2” no pedido é tratada como referência à mesma prancha, cujo título visível é 1B.2.

O símbolo foi vetorizado da imagem completa do ícone (`02-referencia-simbolo-completo.png`), usando o detalhe ampliado mais recente (`04-detalhe-risco-prioritario.png`) como referência visual da passagem central. O wordmark foi vetorizado da assinatura principal da prancha, preservando suas formas em contornos, em vez de redigitar o nome com uma fonte aproximada.

A imagem completa tem baixa resolução (182 × 120px, com símbolo de aproximadamente 65 × 57px). Contornos são uma reconstrução suavizada dos pixels disponíveis. Isso não recupera com certeza as curvas Bézier e métricas do desenho original. As assinaturas recompõem a relação visual da prancha e não devem ser declaradas réplicas matematicamente exatas do master.

Todas as aplicações derivam do mesmo contorno do símbolo e do mesmo wordmark. O risco é espaço transparente entre duas massas; ele revela qualquer fundo. Não foi desenhado como um traço branco por cima da marca. Os SVGs não contêm imagens raster embutidas, textos dependentes de fontes, scripts ou referências externas.

As cores são sólidas segundo os HEX impressos na prancha. Variações de iluminação, textura ou gradiente presentes no raster não foram interpretadas como novos tokens. Versões em preto, branco e cinza correspondem às aplicações monocromáticas da prancha. O cinza `#888888` foi amostrado/aproximado visualmente; não interpretar a legenda “60%” como equivalência colorimétrica certificada.

## Paleta

| Papel | HEX | Origem |
|---|---|---|
| Teal principal | #0B6B6B | Prancha |
| Teal claro | #3BB3AD | Prancha |
| Teal suave | #E6F3F1 | Prancha |
| Teal escuro | #084F4F | Prancha |
| Coral / accent | #FF7A5C | Prancha |
| Neutro claro | #F6F9F8 | Prancha |
| Neutro escuro | #1F2933 | Prancha |
| Superfície da landing page | #F7FAF9 | Chat LandingPage |
| Branco | #FFFFFF | Superfície e versão inversa |

Fonte da interface: Source Sans 3 (regular, semibold, bold). O wordmark vetorizado não depende dessa fonte instalada. Os arquivos de fonte da interface não estão incluídos; o desenvolvedor deve obter a fonte da distribuição oficial e documentar licença/carregamento.

## Aplicações

- Horizontal principal: símbolo teal e nome teal escuro sobre fundo claro.
- Horizontal branca: ambos brancos sobre fundo escuro/fotográfico com contraste suficiente.
- Vertical: uso secundário, preservando alinhamento central.
- Símbolo: aplicações compactas; não substitui o nome quando o contexto não identifica a marca.
- Ícone claro/escuro: quadrado arredondado com o mesmo símbolo. O favicon usa a variante escura.
- Monocromáticas: formas idênticas, preenchimentos preto, branco ou cinza.

Não distorça por CSS, altere o risco, aplique contorno ou substitua as curvas. Defina uma dimensão e deixe a outra automática. Centralize a seleção das variantes em um componente `Logo`, se isso simplificar o código.

A prancha indica mínimos de largura de 80px para assinatura, 24px para símbolo e 16px para favicon. Trate-os como referências herdadas, verifique legibilidade na renderização real e prefira uma assinatura maior no header. Na área de proteção, a prancha menciona a altura do símbolo como unidade x, mas seu diagrama não permite reconstruir métricas exatas: preserve respiro generoso e não invente uma régua certificada. A etiqueta de proporção 2,4x também não coincide inequivocamente com a extensão visível do wordmark na prancha; a reconstrução prioriza a aparência da assinatura principal.
