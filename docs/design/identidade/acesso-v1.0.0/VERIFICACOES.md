# Verificações — kit Acesso

**Data:** 06/11/2026. **Escopo:** arquivos de identidade e estudos visuais; sem código do produto.

- [Verificação de arquivos](verificacao-arquivos.json): 23 SVGs válidos, sem texto vivo, raster, filtro ou máscara. Os quatro PNGs principais foram gerados com canal alfa. Os caminhos dos ícones no manifesto existem.
- [Auditoria dos mestres](auditoria-mestres.json): símbolo sem apontamentos. Nas composições com nome, o script identifica precisão numérica e complexidade dos contornos tipográficos; nome e vertical recebem aviso de inclinação de dois segmentos de letras. Esses segmentos pertencem aos glifos existentes de Source Sans 3 e foram preservados. As pontuações não são notas de qualidade visual.
- [Preservação](verificacao-snapshots.json): hashes dos fragmentos v1.0.0 e comparação dos fragmentos confirmam substituição somente das duas imagens de logo por estudo. A geometria do símbolo selecionado `acesso-v2` foi mantida exatamente no mestre.
- Chrome/Playwright isolado: cinco pranchas finais renderizadas e todas as imagens da apresentação carregadas. Foram inspecionadas as composições horizontal e vertical, a prancha principal com escala 16/24/32/64 px e branco sobre fundo escuro, as seis aplicações ilustrativas e os ícones de navegador/aplicativo na [prancha de ícones](icones-verificacao.png).
- [Busca/detalhes v1.1.0](../../handoff/verificacao-logo-acesso.json): imagens carregadas, paginação da busca, alerta de falha de fonte e omissão de blocos ausentes. Sem erros JavaScript observados. A busca com a nova marca foi inspecionada visualmente.

Os testes anteriores de espelhamento, rotação, escala e comparação continuam no [registro do conceito](../redesign-2026-11-06/BRIEF-E-CONCEITOS.md). Não foram repetidos testes extensivos de comportamento, pois scripts, estilos e textos dos fragmentos permaneceram iguais.

Importação Flutter, TalkBack, VoiceOver, aplicação em dispositivo real e testes com pessoas 50+ permanecem pendentes. A reprodução impressa e a exclusividade jurídica da marca não foram validadas. O kit não constitui declaração integral de conformidade WCAG.
