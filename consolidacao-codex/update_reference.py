from pathlib import Path
import hashlib
R=Path('entrega/InformAju-handoff')

p=R/'PROMPT-MASTER.md'
s=p.read_text(encoding='utf-8')
start=s.index('## 1. Fonte de verdade')
end=s.index('## 4. Escolha técnica')
s=s[:start]+'''## 1. Referência principal — preservar a landing page, trocar somente a logo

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

'''+s[end:]
s=s.replace('A governança continuará pendente até definição.','A governança continuará pendente até definição; as áreas cortadas da prancha também devem permanecer registradas como lacunas de referência.')
s=s.replace('governança, responsáveis, texto de apoio do Hero e qualquer lacuna real','governança, responsáveis, partes cortadas da prancha e qualquer lacuna real')
p.write_text(s,encoding='utf-8')

def write(rel,content):(R/rel).write_text(content,encoding='utf-8')
write('LEIA-ME.md','''# InformAju — handoff para desenvolvimento

Atualizado em 29/09/2026 após a referência visual enviada diretamente pelo usuário.

**Regra central: a landing page deve seguir a prancha enviada, mudando apenas a logo pelas versões SVG deste pacote.** Não redesenhar, reorganizar ou substituir a composição por outra proposta. A política de governança continua pendente.

## Como usar

1. Envie este ZIP ao chat de desenvolvimento.
2. Cole o conteúdo de `PROMPT-MASTER.md`.
3. O desenvolvedor deve abrir primeiro `referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`.
4. Implementar React + Vite com a escolha explicada entre Tailwind CSS e CSS Modules, componentes em pastas próprias, validação e material de aprendizado.

## Conteúdo

- `identidade/svg/`: 16 SVGs independentes, com símbolo e wordmark em contornos, sem fontes ou imagens externas.
- `identidade/previews/catalogo.png`: conferência conjunta das variantes; demais PNGs para inspeção.
- `identidade/tokens.json` e `tokens.css`: cores e família tipográfica.
- `identidade/geometria.json`: contornos únicos compartilhados pelas variantes.
- `referencias/originais/`: quatro imagens de identidade preservadas sem edição.
- `referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`: imagem do usuário, preservada sem edição, com desktop, mobile e resumo visual.
- `especificacoes/`: identidade, conteúdo transcrito, layout/aceite e procedência.
- `PENDENCIAS.md`: lacunas reais e governança.
- `VERIFICACAO.md` e `manifesto-sha256.json`: conferência e integridade.

## Estado das referências

A prancha da LP enviada na mensagem mais recente é a fonte visual principal. As referências de layout anteriormente reconstruídas durante esta tarefa foram retiradas da entrega para evitar duas direções concorrentes. A nova orientação de preservar a imagem prevalece sobre correções divergentes encontradas nos chats antigos.

O master SVG original não foi recuperado. Os vetores deste pacote são **reconstruções consistentes dos contornos das imagens de identidade**, não arquivos originais do designer. O detalhe do risco foi observado e todas as variantes usam o mesmo desenho. As limitações estão documentadas em `especificacoes/IDENTIDADE.md`.

A referência da LP termina visualmente na seção de Projeto e governança; CTA final e footer só aparecem descritos no painel lateral. Não há imagem completa dessas duas regiões neste pacote. O desenvolvedor deve preservar a direção descrita e registrar o conteúdo faltante, sem inventar uma aprovação de detalhes não visíveis.

A política fica exatamente: **[Política de governança — conteúdo pendente de definição]**.

Este pacote é um handoff, não uma implementação React. Use `informaju-horizontal-principal.svg` em fundos claros, `informaju-horizontal-branca.svg` em fundos escuros e `informaju-favicon.svg` como favicon.
''')
write('PENDENCIAS.md','''# Pendências

| Item | Tratamento |
|---|---|
| Política de governança | Manter exatamente `[Política de governança — conteúdo pendente de definição]`. Não criar conteúdo. |
| Responsáveis e líderes | Manter nomes, cargos e instituições como placeholders até confirmação. |
| Região inferior da LP | A imagem corta a seção Projeto e governança. CTA final e footer estão somente descritos no resumo lateral; sua composição completa e copy não foram fornecidas. |
| Trechos pequenos ou cortados | Não adivinhar redações ilegíveis; usar transcrição conferida quando possível e registrar o restante. |
| Links institucionais, termos, privacidade, acessibilidade e contato | O resumo prevê organização institucional, mas não fornece destinos reais ou documentos. Não criar links mortos ou conteúdo legal fictício. |
| Master original 1B.2 | Não recuperado. SVGs reconstruídos das imagens; comparar com o original se disponibilizado. |
| Ilustrações editáveis da LP | Não recebidas separadamente. Recriar fielmente as ilustrações conceituais da prancha durante o desenvolvimento. |

## Diferenças em relação ao histórico

O histórico continha decisões como ausência de CTA do header, ausência de mockup, quatro momentos de funcionamento, copy explícita sobre pessoas 50+ e outro título de confiança. A imagem enviada agora contém escolhas diferentes. O usuário determinou expressamente preservar esta imagem e trocar apenas a logo; este pacote segue essa instrução mais recente. As diferenças estão registradas, não misturadas silenciosamente.

O contexto de pesquisa sobre pessoas 50+ em Sergipe/Aracaju permanece no material do projeto; não foi usado para reescrever a seção mais ampla mostrada na referência atual. A política continua pendente em qualquer versão.
''')
write('especificacoes/LAYOUT-E-ACEITE.md','''# Layout e aceite — prancha enviada pelo usuário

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
''')
write('especificacoes/CONTEUDO.md','''# Transcrição de apoio da prancha atual

Fonte: imagem enviada diretamente pelo usuário nesta tarefa. A imagem é a autoridade visual; esta transcrição auxilia o desenvolvimento e deve ser conferida contra ela. Não misturar com copy de versões anteriores. Quebras de linha podem se adaptar ao viewport preservando a hierarquia.

## Header

Como funciona · Para quem é · Sobre · Projeto. Botão desktop: **Ver como funciona**. No mobile: Menu.

## Hero

**Encontre o serviço que precisa. Entenda como resolver.**

Diga o que você precisa. O InformAju ajuda a encontrar informações sobre serviços locais e governamentais, entender os próximos passos e identificar as fontes das informações.

CTA: **Ver como funciona ↓**

## Problema

**Encontrar uma informação não deveria ser tão complicado.**

Ao buscar informações sobre um serviço local ou governamental, uma necessidade simples pode trazer várias perguntas: onde procurar? Qual serviço atende ao que preciso? O que preciso fazer? Essa informação é confiável?

Quando as respostas estão espalhadas ou são difíceis de compreender, descobrir o próximo passo também fica mais difícil.

## O Guia Confiável

**Encontrar. Compreender. Confiar.**

Encontrar uma informação é apenas o começo. O InformAju busca tornar mais claro o caminho entre aquilo que você precisa e o próximo passo.

- **Encontrar:** Ajudar a localizar informações e serviços relacionados à sua necessidade.
- **Compreender:** Apresentar orientações de forma mais clara e organizada.
- **Confiar:** Identificar as fontes para que você saiba de onde vêm as informações.

O resultado que buscamos: **Mais autonomia para você seguir adiante.**

## Como funciona

**Do que você precisa ao próximo passo.**

Você descreve o que precisa em linguagem simples e o InformAju organiza as informações, apresenta orientações de forma clara e indica as fontes oficiais para você seguir com mais segurança.

1. **Você informa o que precisa.** Escreva sua dúvida em linguagem simples.
2. **O InformAju organiza a informação.** Apresenta orientações claras e serviços relacionados.
3. **Você acessa as fontes.** Veja de onde vêm as informações e siga o próximo passo.

São três blocos visuais conforme a imagem reafirmada pelo usuário. A tarefa é reproduzir a apresentação, não desenvolver a ferramenta ilustrada.

## Confiança e fontes

**Informações com base em fontes oficiais.**

O InformAju prioriza informações de canais oficiais e indica as fontes correspondentes, para que você possa verificar e acessar os conteúdos diretamente.

- Sites e portais oficiais.
- Órgãos e instituições governamentais.
- Documentos e orientações públicas.
- Outras fontes oficiais relevantes.

Reprodução da copy visível não define uma política de governança nem autoriza inventar garantias adicionais ou links institucionais.

## Para quem é

**Para todas as pessoas que buscam informações.**

O InformAju é para qualquer pessoa que precise encontrar, compreender e acessar informações sobre serviços locais e governamentais de forma mais simples e segura.

Estudantes, trabalhadores, famílias, empreendedores e todas as pessoas que precisam de informações para o seu dia a dia.

Esta é a redação da prancha enviada agora; diverge do recorte 50+ do histórico. A instrução mais recente manda preservar a prancha e mudar somente a logo.

## Sobre o InformAju

**Tecnologia a serviço de uma informação mais acessível.**

O InformAju é um projeto que utiliza inteligência artificial como apoio para organizar informações, apresentar orientações de forma clara e facilitar o acesso a fontes oficiais.

**IA como apoio:** A tecnologia ajuda a organizar e apresentar informações, mas não substitui as fontes oficiais.

**Foco no interesse público:** O objetivo é tornar o acesso à informação mais simples, claro e confiável.

## Projeto e governança

**Um projeto com responsabilidade e compromisso público.**

O parágrafo inferior está cortado no arquivo recebido; não completar por suposição. Blocos: **Líderes e responsáveis** e **Política de governança**. Nomes, cargos e instituições são campos a confirmar, não pessoas fictícias a inserir.

Conteúdo obrigatório da política: **[Política de governança — conteúdo pendente de definição]**.

## CTA final e Footer

Não estão visíveis integralmente no arquivo. Sua direção visual aparece no painel lateral, mas a copy exata não foi fornecida. Manter a estrutura prevista, registrar a lacuna e evitar texto institucional ou destinos inventados.

## Fora da UI

As legendas de viewport e o resumo lateral das decisões são anotações de apresentação. Não fazem parte da página a implementar.
''')
pr=R/'especificacoes/PROCEDENCIA.md'
s=pr.read_text(encoding='utf-8')
s=s.replace('O histórico disponibilizado é parcial. Os chats acessíveis não forneceram anexos de landing page nem o ZIP/master anterior. Não foi inferido conteúdo ausente como se tivesse sido recuperado.','''O histórico disponibilizado é parcial. Após sua leitura, o usuário enviou diretamente a prancha de landing page e determinou preservá-la mudando apenas a logo. Esta mensagem é a orientação mais recente e prevalece sobre divergências dos chats antigos. O master vetorial anterior não foi recuperado.

## Referência principal da landing page

`referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`, recebida como `codex-clipboard-4a899263-61fb-4f57-8587-0d75f09d71f0.png`. Cópia byte a byte da imagem anexada pelo usuário nesta tarefa. Contém miniaturas desktop/mobile e resumo lateral; a região inferior é cortada em Projeto e governança. As referências documentais anteriormente reconstruídas foram retiradas da entrega.''')
pr.write_text(s,encoding='utf-8')

# Remove only the four superseded files generated by this task, never source files.
for n in ['composicao-1440.svg','composicao-1440.png','composicao-390.svg','composicao-390.png']:
    p=R/'referencias/landing-page'/n
    if p.exists():p.unlink()
print('Handoff atualizado para a referência enviada pelo usuário.')
