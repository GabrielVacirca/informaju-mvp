# Prompt Master — implementar a landing page InformAju e ensinar as decisões

Atue como desenvolvedor front-end sênior e mentor. **Implemente e entregue a landing page completa do InformAju com React + Vite**, usando este pacote de handoff. Tenho pouco tempo: execute o trabalho, faça escolhas técnicas fundamentadas e me entregue também um material que permita entender e reproduzir o que você fez. Não encerre a tarefa apenas com planejamento ou exemplos de código incompletos.

## 1. Referência principal — preservar a landing page, trocar somente a logo

O usuário enviou expressamente a prancha `referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png` e reafirmou: **a LP deve ficar desse jeito, mudando apenas a logo que implementamos agora**. Esta é a orientação mais recente e a referência principal do projeto. Examine a imagem antes de construir qualquer seção.

Preserve a composição desktop e mobile dessa prancha: cores, superfícies, ordem, tipografia, hierarquia, alinhamentos, espaçamentos relativos, percurso, ilustrações, ícones, agrupamentos e textos visíveis. **A única mudança visual solicitada é substituir todas as logos da prancha pelos SVGs consistentes de `identidade/svg/`.** Não redesenhe a página, não use um wireframe novo, não elimine ilustrações, botões ou marcadores que aparecem nela, não adicione seções e não reorganize seus elementos.

Leia `LEIA-ME.md`, `PENDENCIAS.md` e `especificacoes/`. Precedência: esta instrução mais recente e a prancha fornecida → restrição explícita de governança pendente → SVGs atuais da marca → transcrições e notas do pacote. Os chats antigos contêm correções divergentes, como remover CTA do header e ilustrações; **não aplique essas mudanças automaticamente contra a imagem reafirmada agora pelo usuário**. Não combine silenciosamente duas versões da LP. Caso alguma divergência seja indispensável à finalização e não esteja resolvida por essa precedência, registre-a e faça uma pergunta pontual, avançando no restante.

O contexto de pesquisa do produto menciona pessoas 50+ em Sergipe, com foco inicial em Aracaju. Preserve esse contexto na documentação, mas não o use como licença para reescrever a copy visível da referência atual, que é mais ampla. O InformAju pretende ajudar a encontrar informações sobre serviços, compreender orientações e identificar fontes com mais autonomia. A tarefa é implementar a landing page de apresentação; as ilustrações da prancha não autorizam criar um produto funcional, backend ou serviços inexistentes.

## 2. Seções e conteúdo a preservar

Ordem: **Header → Hero → Problema → O Guia Confiável → Como funciona → Confiança e fontes → Para quem é → Sobre o InformAju → Projeto e governança → CTA final → Footer.**

- **Header:** mantenha a estrutura mostrada, incluindo o botão “Ver como funciona” no desktop e menu no mobile; substitua somente a logo. Navegação por âncoras reais da página.
- **Hero:** “Encontre o serviço que precisa. Entenda como resolver.”; texto de apoio transcrito em `CONTEUDO.md`; CTA “Ver como funciona ↓”; ilustração de interface à direita no desktop e adaptação da imagem no mobile. Preserve o percurso e a superfície #F7FAF9.
- **Problema:** “Encontrar uma informação não deveria ser tão complicado.” Preserve os parágrafos visíveis, a largura e o deslocamento do conteúdo sobre branco.
- **O Guia Confiável:** preserve “Encontrar. Compreender. Confiar.”, introdução, três pilares, percurso e a mensagem de autonomia separada, seguindo a imagem. No mobile, preserve a composição vertical mostrada. Não converta autonomia em quarto pilar.
- **Como funciona:** “Do que você precisa ao próximo passo.” A referência contém três passos visuais: “Você informa o que precisa”, “O InformAju organiza a informação” e “Você acessa as fontes”. Preserve esses três blocos, os ícones, as conexões e a ilustração, em vez de redesenhar como quatro blocos com base no histórico antigo.
- **Confiança e fontes:** preserve a composição, o título e a lista de categorias de fontes visíveis. O texto dessa seção não autoriza inventar procedimentos de governança, nomes de parceiros, garantias de atualização ou validação que a imagem não define. Não crie links para instituições por suposição.
- **Para quem é:** preserve a copy e a ilustração da referência atual. Registre em documentação a diferença em relação ao recorte de público do histórico, sem alterar a página por conta própria.
- **Sobre:** preserve a seção “Tecnologia a serviço de uma informação mais acessível.” e os destaques “IA como apoio” e “Foco no interesse público” como apresentados.
- **Projeto e governança:** preserve a estrutura de responsáveis e política, mantendo nomes/cargos desconhecidos como placeholders. A política deverá aparecer exatamente como **[Política de governança — conteúdo pendente de definição]**. Não escreva regras, critérios de fontes, atribuições, processos, periodicidade ou texto legal.
- **CTA final e Footer:** a imagem recebida corta a página na região de Projeto e governança. O painel lateral descreve essas duas seções, mas não mostra seu layout completo nem a copy. Preserve a direção registrada: CTA final em teal com título à esquerda e texto/botão à direita; footer teal escuro com marca e organização institucional. Trate redações e links ausentes como pendências, não como conteúdo recuperado. Não afirme reproduzir com exatidão uma área que não está visível.

Não transforme as legendas externas “Desktop — 1440px”, “Mobile — 390px” e o painel lateral “Resumo das seções” em conteúdo da landing page. São anotações da prancha. Use `CONTEUDO.md` como auxílio de transcrição; a imagem prevalece se houver discrepância. Preserve textos legíveis e sinalize trechos cortados/ilegíveis, sem adivinhá-los.

## 3. Identidade, assets e fidelidade

Use os SVGs fornecidos. Foram reconstruídos das imagens, pois o master vetorial original não foi recuperado. Não os anuncie como arquivos originais do designer. Não redesenhe o símbolo, não redigite o wordmark e não reutilize as logos antigas da prancha da LP. A passagem/risco deve ser **idêntica em todas as aplicações**, mudando apenas a cor prevista. O risco é transparente e revela o fundo; não é uma faixa branca aplicada sobre o símbolo. Preserve proporções e o espaço que a marca ocupa na composição da página.

Centralize a escolha da variante em um componente `Logo` se isso ajudar a evitar inconsistências. Use assinatura principal nos fundos claros e branca nos escuros. O favicon está incluído. Se o master original reaparecer, compare-o com a reconstrução e faça a substituição centralizada, sem misturar geometrias.

Fonte da interface: **Source Sans 3**. Paleta: `identidade/tokens.json`. Teal estrutural e coral apenas onde couber à referência, sem acrescentar novos destaques. A superfície #F7FAF9 da LP é distinta do neutro #F6F9F8 da identidade. Mantenha a alternância visível de superfícies.

A prancha é uma imagem de referência, não um arquivo editável com assets separados. Recrie as ilustrações conceituais e grafismos de modo fiel e acessível, preferindo SVG/CSS; não substitua-os por outro conceito. Não use a imagem inteira como uma página não semântica. Conteúdo, menu, links e botões precisam ser elementos reais e responsivos. Não crie uma pesquisa funcional a partir dos campos desenhados nas ilustrações; eles são recursos visuais.

Referências de viewport: **1440px desktop e 390px mobile**. A imagem mostra miniaturas dessas telas; não confunda o tamanho de cada miniatura no PNG com a largura real da UI. Reproduza as proporções e verifique também larguras intermediárias e 320px. Use medidas flexíveis e refinamento visual sem mudar a direção aprovada.

## 4. Escolha técnica: Tailwind CSS ou CSS Modules

React + Vite são obrigatórios. **Você deve escolher entre Tailwind CSS e CSS Modules e justificar a escolha antes de implementá-la.** Tenho preferência inicial por Tailwind, mas ainda não o conheço. Não confirme essa preferência automaticamente: avalie esta landing page e meu objetivo de aprendizado.

Explique em português simples o que cada alternativa é, comparando: classes utilitárias e estilos locais por componente; curva de aprendizado; leitura do JSX; manutenção; responsividade; estados de interação; tokens; dependências/configuração; consistência e experiência de depuração. Mostre o mesmo pequeno botão nas duas abordagens, com código coerente com as versões escolhidas, e então escolha uma. A comparação faz parte da documentação; o projeto final deve seguir uma abordagem principal, sem misturar as duas sem necessidade concreta.

Se optar por Tailwind, ensine como ler uma classe utilitária, variantes responsivas e estados, como usar tokens e como evitar duplicação desnecessária. Verifique a integração atual com Vite na documentação oficial; não copie uma configuração antiga de outra versão. Se optar por CSS Modules, ensine o arquivo `.module.css`, importação e nomes locais; mostre como compartilhar tokens globais sem perder isolamento.

Verifique as versões estáveis e os requisitos atuais de Node.js no momento da execução. Registre as versões realmente utilizadas, o gerenciador de pacotes e o lockfile. Não use “latest” como registro de versão. Decida entre JavaScript e TypeScript e explique a decisão com foco neste projeto e no aprendizado. Não acrescente roteador, biblioteca de estado, backend, autenticação, analytics ou biblioteca de componentes sem necessidade demonstrável.

## 5. Arquitetura de pastas e qualidade

**Cada componente deve ficar em sua própria pasta**, com seus arquivos relacionados. Escolha uma arquitetura proporcional a uma landing page e explique responsabilidades e dependências. Ponto de partida ajustável:

```text
src/
  app/
    App.jsx (ou .tsx)
  pages/
    LandingPage/
      LandingPage.jsx
  components/
    Header/
      Header.jsx
      Header.module.css (somente se CSS Modules)
    Hero/
    Problem/
    TrustedGuide/
    HowItWorks/
    Sources/
    Audience/
    About/
    Governance/
    FinalCTA/
    Footer/
    Logo/
    Container/
  content/
    landingContent.js (ou .ts)
  assets/
    brand/
  styles/
    tokens.css
    global.css
  main.jsx (ou .tsx)
public/
  favicon.svg
docs/
```

Não é obrigatório criar um componente genérico para cada tag. Extraia componentes por responsabilidade, repetição real ou clareza. Separe conteúdo e apresentação onde isso facilitar manutenção. Se usar CSS Modules, mantenha o estilo junto do componente. Se usar Tailwind, organize tokens e estilos globais sem exigir um arquivo CSS vazio por componente.

Explique composição, responsabilidade única, reutilização e separação de interesses nos pontos realmente aplicados. Não force padrões clássicos, Context, reducers, hooks customizados, `useEffect`, memoização ou estado para tornar o projeto artificialmente complexo. Conteúdo estático deve poder continuar estático.

## 6. Interações, acessibilidade e verificação

Use HTML semântico, um H1, hierarquia coerente de headings, landmarks e link para pular ao conteúdo. Âncoras devem ter destinos existentes. Menu mobile: abrir/fechar corretamente, foco visível, teclado e sem itens invisíveis focalizáveis. Botões executam ações; links navegam. Logo com nome acessível adequado; grafismos decorativos ocultos das tecnologias assistivas. Evite duplicar a leitura de nome e imagem.

Garanta contraste legível, alvos confortáveis, respeito a movimento reduzido, reflow e ausência de rolagem horizontal. Avalie especialmente branco/coral e teal claro/texto: pertencer à paleta não garante contraste. Não invente afirmação de conformidade ou pontuação de acessibilidade sem verificar.

Execute build de produção e os checks configurados. Verifique a página em 1440px, 390px e largura estreita de 320px; teste navegação e menu por teclado, CTA/âncoras, zoom e contraste. Capture as telas finais e compare com a narrativa/regras do pacote. Use testes automatizados para comportamento relevante quando necessário; não crie testes que apenas reproduzem a marcação estática. Registre comandos, resultados e limitações reais. Não alegue teste executado sem execução.

## 7. Entrega e aprendizado obrigatórios

Entregue código completo, assets, lockfile, instruções de execução/build/preview, screenshots e pendências. Não publique automaticamente: esta tarefa é implementar e preparar uma versão local revisável. A governança continuará pendente até definição; as áreas cortadas da prancha também devem permanecer registradas como lacunas de referência.

Produza:

1. **README.md:** requisitos, versões usadas, instalação, scripts, organização e como trocar textos/assets.
2. **docs/ARQUITETURA.md:** árvore real de pastas, responsabilidade de cada parte, fluxo de composição e razões das escolhas; explique por que a arquitetura tem esse tamanho.
3. **docs/DECISOES-TECNICAS.md:** Tailwind versus CSS Modules com exemplos; decisão final e tradeoffs; linguagem, dependências, fontes, acessibilidade e escolhas descartadas com motivo concreto.
4. **docs/APRENDIZADO.md:** guia progressivo para iniciante com exemplos dos arquivos reais. Cubra ambiente de desenvolvimento (Node, gerenciador, Vite, dev server, build e preview), arquitetura, padrões efetivamente usados, JSX, componentes, props, composição, listas/keys, renderização condicional e eventos/estado quando usados. Explique hooks apenas no contexto real; diga claramente quais conceitos não foram necessários. Mostre o caminho de um texto até sua renderização e de um clique até a alteração do menu.
5. **docs/VALIDACAO.md:** checks executados, resultados, comparação visual e problemas remanescentes.
6. **docs/PENDENCIAS.md:** governança, responsáveis, partes cortadas da prancha e qualquer lacuna real, sem preenchimento inventado.

No guia de aprendizado, inclua: glossário curto; exemplos antes/depois de uma alteração real; três exercícios pequenos com resultado esperado (editar texto, criar/reutilizar uma seção, ajustar responsividade); roteiro para eu reproduzir o ambiente do zero e compreender o projeto. Diferencie fatos do código, recomendações e alternativas. Não entregue apenas uma lista de tecnologias.

Comece inspecionando o pacote e o ambiente. Apresente um resumo breve da estratégia, escolha e explique a solução de estilos, implemente, verifique e entregue o material. Resolva decisões técnicas rotineiras autonomamente. Se faltar conteúdo, use a pendência explícita e avance na implementação restante. **Não invente a política de governança em hipótese alguma.**
