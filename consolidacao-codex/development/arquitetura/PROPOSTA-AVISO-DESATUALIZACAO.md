# Proposta: Aviso de possível desatualização

**Versão:** 1.0.0
**Status:** aprovada por Gabriel para o MVP em 13/10/2026; prazo por dias deliberadamente não definido (ADR-017)
**Atualizado em:** 13/10/2026
**Base aprovada:** ADR-004, `ESPEC-POLITICA-DE-PUBLICACAO.md` seção 6, modelo lógico v1.1.0 e RN-09.

## Objetivo e limite

Quando a fonte oficial vinculada a uma versão publicada não puder ser consultada, a pessoa continua vendo a última orientação publicada, mas precisa perceber que não foi possível confirmar se ela continua atual. O aviso não afirma que o serviço deixou de existir, não substitui a fonte oficial e não publica uma mudança automaticamente.

## Texto ao cidadão já aprovado

> Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em **[data]**. Confirme as informações no canal oficial antes de seguir.

`[data]` é a data de publicação da versão exibida, apresentada em formato legível (por exemplo, `13/10/2026`); não é a data da última tentativa de coleta nem promessa de que o órgão atualizou o serviço nesse dia. O nome da fonte e seu link oficial ficam visíveis junto da orientação. Se o link oficial estiver indisponível, a interface não promete que ele funcionará: a pessoa ainda pode identificar o órgão/fonte e buscar confirmação em seu canal oficial.

## Comportamento aprovado

1. O aviso aparece na página de detalhes do serviço, junto da data da versão e da fonte afetada, quando a **última tentativa registrada de coleta daquela fonte** tiver resultado de indisponibilidade/falha. A busca pública pode sinalizar discretamente que os detalhes contêm um aviso, mas não precisa reproduzir o texto completo em cada resultado.
2. Se a versão publicada tiver várias fontes, indicar qual delas não pôde ser conferida. Falha em uma fonte não transforma as outras em indisponíveis.
3. Uma coleta posterior bem-sucedida da mesma fonte remove o aviso causado pela falha anterior. Ela não publica informação nova: diferenças continuam seguindo a pipeline e a revisão humana.
4. Uma fonte sem tentativa de coleta registrada não recebe automaticamente o aviso de “falha”; a ausência de verificação será tratada de modo separado, sem inventar que houve indisponibilidade. Nenhum prazo máximo sem verificação foi aprovado para gerar aviso público diferente.
5. `FALHA_DE_VALIDACAO` ou `ALTERACAO_AMBIGUA` não são exibidas como “fonte indisponível” se a fonte pôde ser consultada. A equipe acompanha esses eventos internamente, e qualquer mensagem pública adicional exigirá decisão específica.
6. Web e Mobile mostram o mesmo estado calculado pelo backend a partir da versão publicada, suas referências oficiais e o evento de coleta mais recente de cada fonte. Nenhum canal consulta o órgão em tempo real para decidir se mostra o aviso.

## Dados mínimos e critérios de aceite

- API pública disponibiliza versão publicada, data de publicação, fonte(s) oficial(is) referenciada(s), resultado/data da última coleta relevante e indicador de aviso por fonte. O contrato exato será definido na Tarefa 6.
- Dada uma versão publicada cuja última coleta de uma fonte referenciada falhou, Web e Mobile mantêm o conteúdo e exibem o texto aprovado, data e identificação da fonte; o evento de falha é rastreável internamente.
- Se a coleta seguinte dessa fonte tiver êxito, o aviso de falha some sem que a candidata criada por eventual mudança apareça publicamente.
- Falha de uma fonte não remove o serviço da busca, não altera o estado `PUBLICADA` e não apaga histórico.
- O aviso é texto legível, visível sem depender apenas de cor/ícone, e não esconde a orientação nem o acesso à fonte. Deve ser conferido com pessoas 50+ na validação da interface.
- Se a data de publicação estiver ausente por erro de dados, a interface não inventa uma data: registra o defeito e mostra uma mensagem de limitação separada para correção pela equipe.

## Fora do escopo e decisão adiada

Gabriel aprovou o restante desta especificação, mas observou que não há dados trabalhados para fixar uma quantidade de dias sem verificação bem-sucedida. Portanto, o MVP **não exibirá um aviso público diferente apenas pela passagem do tempo**. A data da última verificação bem-sucedida pode ser acompanhada internamente para produzir evidência; qualquer limiar e texto adicionais exigem análise de dados, nova decisão e atualização desta especificação. Isso não desativa o aviso já aprovado para falha registrada da fonte e não altera a política de publicação.

Ainda não existem comandos de build/teste ou estrutura de código definidos para o produto; os testes acima serão vinculados à Web, ao Mobile e à API nas Tarefas 6 a 8. Nenhum endpoint ou esquema físico é fixado nesta proposta.
