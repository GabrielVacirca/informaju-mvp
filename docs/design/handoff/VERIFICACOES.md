# Verificações do handoff visual

**Data:** 06/11/2026  
**Objeto:** estudos interativos de design, não implementação React/Flutter ou integração de API.

## Evidências preservadas

- [Logo Acesso nas telas v1.1.0](verificacao-logo-acesso.json): as duas logos carregadas em cada estudo, paginação e estados básicos de detalhes, sem erros JavaScript observados. A comparação de fonte confirmou que somente as imagens da marca mudaram; [registro](../identidade/acesso-v1.0.0/verificacao-snapshots.json).
- [Busca e paginação](verificacao-busca.json): abertura por teclado, limites da paginação, retorno ao card/página de origem, nova busca na primeira página e estados em duas larguras/duas escalas de texto.
- [Detalhes](verificacao-detalhes.json): blocos ausentes, estados de fonte, link ausente, falha de leitura sem conteúdo parcial, nova tentativa e foco/retorno.
- [Refinamento anterior de acessibilidade](verificacao-acessibilidade.json): Enter no campo, erro associado, foco de abertura/retorno, preservação de termo/posição e combinações de layout.
- [Empacotamento para navegador](verificacao-empacotamento.json): abertura dos dois arquivos do projeto, logo carregada, paginação da busca, aviso de falha da fonte e omissão de blocos ausentes. Executado após gerar os arquivos para navegador; sem erros JavaScript observados.

Os relatórios foram copiados dos resultados efetivamente gerados durante a revisão, sem afirmar teste em dispositivo Mobile. Eventuais caminhos de imagem usados nas verificações pertencem ao ambiente da revisão; os JSONs registram o que foi verificado.

## Limitações

- As verificações foram executadas em Chrome/Playwright isolado, sobre estudos Web.
- A escala de texto foi duplicada pela fonte raiz e combinada a larguras reduzidas; não é teste de zoom nativo em todos os navegadores.
- A checagem de ausência de rolagem horizontal e tamanho de alvos não comprova, sozinha, legibilidade ou ausência de todas as sobreposições.
- A semântica e os controles devem ser implementados corretamente no produto. O protótipo é referência visual e de interação, não biblioteca de componentes auditada.
- TalkBack, VoiceOver, testes do Flutter e testes com pessoas 50+ permanecem pendentes, conforme combinado com Gabriel.
- Não foi emitida declaração de conformidade WCAG integral.

Ao implementar, testar também nomes acessíveis compatíveis com o texto visível, anúncios de estados reais, zoom, retorno do navegador/sistema, textos longos, conteúdo variável, autenticação pública ausente e distinção entre falha do InformAju e falha da fonte. Não copiar os exemplos como dados reais.
