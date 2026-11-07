# Busca e resultados — design aprovado

**Versão:** 1.0.0  
**Data:** 06/11/2026  
**Decisor:** Gabriel Vacirca  
**Estado:** design da busca e listagem Web/Mobile aprovado por Gabriel em 06/11/2026, incluindo a composição com vários resultados e a paginação demonstrada.

## Registro de aprovação

Após avaliar a revisão com vários cards, títulos longos e paginação explícita nos dois canais, Gabriel respondeu “aprovado” ao pedido de fechamento do design da busca e listagem Web/Mobile. Esta versão registra sua decisão, com os limites e as verificações abaixo preservados.

A [referência visual aprovada](prototipos/BUSCA-WEB-MOBILE-v1.0.0.fragment.html) preserva o fragmento interativo apresentado na conversa. É material de design para revisão, não implementação React ou Flutter. O arquivo inclui acessos demonstrativos aos detalhes; a aprovação se limita à busca/listagem e às transições de ida e volta, sem aprovar o desenho das telas de detalhes.

## Direção estabelecida

Gabriel definiu acolhimento com sobriedade, mesma identidade para Web e Mobile e independência do layout da landing anterior. Escolheu a direção de logo Equilíbrio e solicitou sua aplicação e preservação no projeto. Os arquivos estão em [identidade/equilibrio/](identidade/equilibrio/README.md).

Em seguida, pediu o refinamento da introdução, da explicação de termos e da navegação acessível. A preparação do fechamento foi seguida de sua aprovação explícita da busca/listagem, incluindo a nova paginação.

## Composição aprovada

- Cabeçalho com logo e contexto Aracaju/SE.
- Título “Encontre um serviço público”.
- Introdução “Encontre informações sobre serviços em Aracaju.”
- Informação separada: “Não precisa de cadastro.”
- Campo com rótulo persistente “Qual serviço você procura?”, ajuda e botão Buscar centralizado.
- Cards em uma coluna, com nome completo, explicação breve, órgão responsável e ação “Ver detalhes do serviço”.
- Paginação explícita: “Página N de M”, “Página anterior” e “Próxima página”. Ações sem destino ficam desativadas.
- Nova busca começa na primeira página. Voltar dos detalhes preserva termo, página, posição e foco no card de origem.
- Não incluir login público, filtros de categoria, IA semântica, áudio ou atalhos de outras ondas nesta revisão.

## Identidade e leitura

Paleta teal/neutros e Source Sans 3. Corpo de leitura equivalente a 18 px na escala padrão, títulos entre 24 e 32 px, entrelinha do corpo 1,6 e controles principais com altura mínima de 56 px. Textos completos podem ocupar várias linhas. Bordas neutras, sem sombras decorativas; teal concentrado na marca e nas ações. Medidas da aplicação da logo constam na pasta da identidade.

## Estados contemplados

Inicial, carregando, resultados, ausência de correspondência, catálogo sem publicação, página fora do resultado e falha de consulta. Campo vazio recebe mensagem textual associada e mantém o foco. Falha de consulta oferece nova tentativa preservando o termo. Página fora do resultado oferece retorno à primeira página.

O contrato continua sendo a referência para os limites de navegação e entradas. A amostra visual tem quatro exemplos e dois cards por página apenas para demonstrar a paginação. **O padrão aprovado da API continua sendo 20 itens por página; a demonstração não altera o contrato nem define o tamanho final da página de produto.**

## Conteúdo demonstrativo

Exemplos: atendimento no CRAS, inscrição no Cadastro Único, Serviço de Proteção e Atendimento Integral à Família e Serviço de Convivência e Fortalecimento de Vínculos. As explicações se apoiam na [página oficial do MDS sobre o CRAS](https://www.gov.br/mds/pt-br/acoes-e-programas/SUAS/unidades-de-atendimento/centro-de-referencia-de-assistencia-social-cras), consultada em 06/11/2026.

A existência desses exemplos no estudo não afirma publicação no catálogo do InformAju, disponibilidade operacional atual de uma unidade específica ou aprovação editorial de todos os textos. Documentos, endereços, horários e detalhes locais continuam dependentes de evidência e revisão humana. A ordem e o total de quatro resultados pertencem à demonstração, não a uma chamada real à API.

## Verificação realizada

Estudo visual executado no Chrome com Playwright em ambiente isolado. Paginação por teclado, limites desativados, nova busca na primeira página e retorno ao card/página corretos foram verificados. Estados de busca conferidos em larguras de 1120 e 320 px, com escala de texto normal e duplicada: sem rolagem horizontal nos casos testados, com áreas de interação de pelo menos 48×48 px.

A ampliação foi simulada aumentando a fonte raiz e reduzindo a largura disponível; não representa teste de zoom nativo em todos os navegadores. A representação Mobile é um estudo Web, não o aplicativo Flutter. TalkBack, VoiceOver e testes com pessoas 50+ foram adiados por Gabriel. Não há declaração de conformidade WCAG completa.

## Limites do fechamento

Esta revisão fecha o design da busca/listagem das issues #8 e #9. As issues de implementação não são declaradas concluídas por essa aprovação. O fechamento não aprova automaticamente os detalhes (#11/#12), o conteúdo público, nem autoriza código de implementação. Os detalhes receberam aprovação posterior própria em [REVISAO-DETALHES-ONDA-1.md](REVISAO-DETALHES-ONDA-1.md); ambos estão consolidados no [handoff da Onda 1](HANDOFF-ONDA-1.md).
