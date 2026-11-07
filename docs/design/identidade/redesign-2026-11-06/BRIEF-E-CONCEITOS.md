# InformAju — exploração de logo com logo-design

**Data:** 06/11/2026  
**Estado:** novos conceitos em avaliação; não substituem a logo Equilíbrio aprovada.  
**Decisor:** Gabriel Vacirca.

## Brief

InformAju organiza o acesso a informações oficiais de serviços públicos para pessoas 50+ de Aracaju e familiares que as apoiam. A marca precisa transmitir acolhimento, sobriedade, clareza e proximidade. Deve identificar um produto próprio, sem parecer um órgão governamental ou um assistente de IA genérico.

Premissas desta exploração: preservar nome, público, Source Sans 3 e a família teal/coral já estabelecida; avaliar primeiro a forma em uma cor; preservar a versão atual e as telas aprovadas. Não há evidência de reconhecimento público consolidado da marca: a continuidade é de decisões do projeto, não uma alegação sobre pesquisa com usuários.

Problemas técnicos a revisar na versão anterior: uso de máscara para recortar a faixa central e necessidade de conferir os contornos/aberturas em 16–32 px. A nova exploração usa geometrias preenchidas e evita depender de máscara, filtros, imagem raster ou fonte instalada nos arquivos vetoriais.

## Estratégia e pesquisa de referência

A biblioteca da skill foi consultada para educação, letra A, espaço negativo e letterforms exemplares. Foram estudados arquivos Pagekit, Patreon e Logstash como exemplos de contorno/espaço negativo; nenhum traçado foi copiado. A busca por termos de assistência/comunidade e por ponte não trouxe correspondências verificadas; essa parte da análise usa o contexto do próprio InformAju, não resultados inventados da biblioteca.

Clichês a evitar: mãos sustentando pessoas, coração, pessoa universal de acessibilidade, brasão/selo governamental, bolha de chatbot e circuito/estrela de IA. O nome e a simplicidade do símbolo devem sustentar a identidade.

Mapa de palavras: informação → clareza/orientação; Aracaju → A/identidade local; acolhimento → espaço aberto/proximidade; autonomia → caminho/passagem; confiança → estabilidade/legibilidade.

## Lista de ideias e seleção

1. A com uma passagem central, redesenhado com dois contornos sólidos — **selecionado: Acesso**.
2. A com um pórtico rígido e arco circular — descartado nesta rodada por proximidade com construção/imobiliário.
3. Duas margens curvas que se aproximam sem fechar o caminho — **selecionado: Encontro**.
4. Mãos simplificadas formando A — descartado como clichê de assistência.
5. i de informação dentro de balão — descartado por parecer chatbot.
6. Monograma ia com letras próprias e contraforma aberta — **selecionado: Próximo**.
7. Nome com ligatura entre m e A — descartado por risco à leitura do nome.
8. Página dobrada que forma i — descartado por associação estreita a documentos.
9. Marcador de mapa com A — descartado por sugerir localização como função principal.
10. Onda isolada — descartado por perder a referência ao nome e se aproximar de turismo.

Acesso favorece continuidade; Encontro testa uma identidade abstrata e compacta; Próximo testa um monograma mais tipográfico. O risco de “ia” ser lido como inteligência artificial será considerado, pois o InformAju não deve ser identificado apenas por essa tecnologia.

## Construção inicial

- Acesso: letra A em duas partes preenchidas, apex arredondado, passagem curva e arco inferior aberto; contornos nativos em canvas 256 × 256.
- Encontro: duas margens em L com cantos circulares, raio externo 72 e interno 32, opostas por rotação de 180°, com abertura entre as terminações.
- Próximo: i e a desenhados como formas próprias; haste de 36 unidades, ponto circular e contraforma ampla no a. Nenhum texto vivo no símbolo.
- Composição do nome: contornos já existentes de Source Sans 3, normalizados e mantidos iguais entre os conceitos para não confundir a avaliação do símbolo com uma troca de tipografia.

As iterações ficam preservadas como v1/v2. Os resultados da auditoria e as pranchas fazem parte da exploração, não constituem aprovação de exclusividade, registro de marca ou validação com pessoas 50+.

## Resultado das duas rodadas

Na v1, a inspeção apontou mudanças de direção no arco inferior de Acesso e espaço a melhorar nas aberturas de Encontro e Próximo. A v2 substituiu as junções do arco inferior por curvas tangentes, ampliou as aberturas das margens, separou mais o ponto do i e abriu a contraforma do a.

Auditorias estruturais dos símbolos v2: Acesso 100, Encontro 100 e Próximo 99. São pontuações do script de auditoria, não notas de qualidade do design. O monograma recebeu uma observação informativa sobre diferença entre margens superior/inferior; seu equilíbrio óptico deve ser retomado se for escolhido. Nenhum dos novos símbolos utiliza máscara, filtro, raster ou texto vivo.

A folha de testes v2 foi aberta no Chrome: 114 imagens carregadas sem falhas. Foram inspecionados a escala de 16–256 px, pixelização em 16/32/48 px, uma cor, branco sobre escuro, espelhamento, rotação, desfoque, contextos e comparação com três referências da biblioteca. Os painéis de preto original sobre preto são deliberadamente ilegíveis: demonstram por que a versão inversa branca é necessária; não se afirma bom contraste em todas as combinações.

Acesso é a recomendação por manter continuidade com o A e a passagem já escolhidos por Gabriel. Encontro é mais abstrato e pode exigir maior exposição para ser associado ao nome. Próximo é legível, mas a leitura “ia” pode remeter à tecnologia de inteligência artificial, uma associação que não representa sozinha o propósito do produto.

## Arquivos de avaliação

- [Prancha para decisão](conceitos-apresentacao.png), com comparação da logo atual e da proposta A.
- [Folha de testes](testes-v2.html).
- [Auditoria v1](auditoria-v1.json) e [auditoria v2](auditoria-v2.json).
- [Registro de renderização](verificacao-renderizacao.json).
- SVGs de símbolo e composição horizontal, separados por conceito e por iteração.

## Direção escolhida

Em 06/11/2026, Gabriel respondeu “A” ao convite para finalizar a direção escolhida com o kit completo. A opção A — Acesso passa a ser a direção da marca. O [kit Acesso v1.0.0](../acesso-v1.0.0/README.md) e as telas v1.1.0 materializam essa escolha; os conceitos e a identidade anterior permanecem como histórico. Isso não autoriza código do produto nem publicação de conteúdo.
