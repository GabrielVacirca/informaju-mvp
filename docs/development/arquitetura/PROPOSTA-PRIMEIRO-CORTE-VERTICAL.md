# Especificação: Primeiro corte vertical do catálogo

**Versão:** 1.0.0
**Status:** pacote funcional aprovado por Gabriel, decidindo pela equipe, em 13/10/2026
**Atualizado em:** 13/10/2026
**Base:** Baseline (Onda 1), backlog MVP-01/02/03, restrições RB-01 a RB-07 e RT-01/02/03/04/06/07, ADR-001/002/004/014/016/017/018/019, mapa de módulos v1.0.2 e checkpoint de governança v1.0.0.

## 1. Objetivo

Permitir que uma pessoa 50+ em Aracaju ou um familiar encontre um serviço por nome ou palavra-chave, compreenda sua explicação básica e confira a fonte oficial. Um corte vertical é uma jornada pequena de ponta a ponta, não a entrega inteira do MVP.

Web e Mobile compartilham o mesmo comportamento de negócio, sem exigir telas idênticas. Esta especificação é funcional: não escolhe endpoints, banco, frameworks de testes, pastas ou layout visual.

## 2. Estado das decisões e limites

### Decisões anteriores preservadas

- Somente a versão publicada vigente é consultável pelo cidadão; candidata, evidência de edição e histórico interno não são expostos.
- Toda publicação, inclusive a primeira, exige revisão humana autorizada. O corte consome conteúdo publicado, não aprova nem contorna o fluxo interno.
- Consultar o catálogo não dispara coleta externa em tempo real.
- Falha registrada da fonte vinculada preserva a orientação publicada e produz o aviso aprovado no ADR-017. Não há prazo em dias aprovado para outro aviso.
- Aracaju é o recorte operacional; serviços estaduais/federais precisam ter utilidade local verificável.
- IA real por API continua obrigatória dentro das cinco ondas do MVP. Busca por necessidade (Onda 4) e orientação em linguagem simples (Onda 5) não são retiradas do MVP por ficarem fora deste primeiro corte.
- Áudio e checklist são incrementos posteriores ao MVP.

### Comportamento aprovado para este corte

- Consulta pública sem conta ou login; não solicitar idade, CPF, localização precisa ou outros dados pessoais para pesquisar.
- Busca textual por nome e explicação básica publicada, sem exigir conhecimento do nome do órgão. Não consultar a internet ou usar IA para responder a esta busca.
- Tratar maiúsculas/minúsculas, espaços externos e acentos de modo equivalente. Correção automática de erros, sinônimos inteligentes e interpretação de necessidade não são compromissos deste corte.
- Nome correspondente tem prioridade sobre ocorrência apenas na explicação; empates têm ordenação estável. O mecanismo técnico e limites de página ficam para a Tarefa 6.
- Detalhes mínimos: nome, explicação básica, órgão responsável, aplicabilidade regional registrada, fonte(s) oficial(is) e data de publicação. Não apresentar data de coleta como data de atualização do conteúdo.
- Mostrar em blocos documentos, etapas e atendimento quando já existirem na versão publicada, conforme MVP-02; isso não conclui os fluxos dedicados das ondas seguintes nem autoriza inventar dados ausentes.

**Premissa para a verificação futura:** existe ao menos um serviço com versão publicada e fonte vinculada. A seleção do serviço e do primeiro conector permanece pendente. Esta premissa não afirma que já existe catálogo funcional ou dados reais aprovados. Testes poderão usar dados sintéticos explicitamente identificados.

## 3. Jornada aprovada

1. A pessoa informa nome ou palavra-chave e solicita a pesquisa.
2. A interface apresenta estado de carregamento e depois resultados ou mensagem de ausência de correspondência.
3. Cada resultado mostra nome, explicação breve e órgão; a pessoa consegue abrir detalhes sem depender apenas de ícone ou cor.
4. Os detalhes mostram os blocos mínimos, suas referências oficiais e a data de publicação identificada com esse significado.
5. Uma referência com URL oficial utilizável oferece ação identificada, como “Consultar fonte oficial — [órgão]”. Sem URL utilizável, mostrar a referência disponível sem inventar link ou botão inoperante.
6. Ao voltar dos detalhes, preservar termo e contexto dos resultados. A forma técnica dessa preservação fica para os contratos e a interface.

## 4. Estados alternativos e falhas

| Situação | Comportamento aprovado |
|---|---|
| Campo vazio ou apenas espaços | Solicitar um nome ou palavra-chave; não interpretar como erro do servidor nem listar todo o catálogo implicitamente. |
| Nenhuma correspondência | Informar que nenhum serviço do catálogo foi encontrado para o termo e permitir alterar a busca; não afirmar que o serviço público não existe. |
| Catálogo sem conteúdo publicado | Informar que ainda não há informações publicadas disponíveis para consulta; não mostrar candidatas como alternativa. |
| Serviço sem versão pública no momento de abrir | Informar que a orientação não está disponível no catálogo e oferecer retorno à busca; não afirmar encerramento do serviço pelo órgão. |
| Falha de rede ou do InformAju | Exibir mensagem de falha e permitir tentar novamente, preservando o termo. Não apresentar como “nenhum resultado”. |
| Última coleta da fonte vinculada falhou | Manter detalhes publicados e mostrar o aviso aprovado, identificando a fonte afetada e sua referência oficial. Falha de uma fonte não é atribuída às demais. |
| Nunca houve coleta ou coleta não foi executada | Não apresentar ausência de coleta como falha ou disparar aviso arbitrário por tempo. |
| Nova candidata aguardando revisão | Continuar mostrando a publicada anterior, sem revelar texto, referência nova ou evidência interna da candidata. |
| Publicação muda entre busca e detalhes | Detalhes usam uma única versão publicada vigente no momento da leitura; não misturam texto, fontes e datas de revisões diferentes. Uma leitura pode concluir com a versão pública que era vigente quando começou. |

O aviso por falha conserva o texto aprovado: “Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em [data]. Confirme as informações no canal oficial antes de seguir.” Uma coleta posterior bem-sucedida remove esse aviso daquela fonte, sem publicar automaticamente mudanças. O resultado da abertura do site oficial no dispositivo não é confundido com o estado registrado da coleta do backend.

## 5. Critérios de aceite aprovados

| ID | Condição verificável | Rastreio |
|---|---|---|
| CV-01 | Um termo correspondente ao nome ou à explicação básica retorna o serviço publicado; variações somente de acento, caixa ou espaços externos não mudam a correspondência. | MVP-01; pacote funcional aprovado |
| CV-02 | Resultados identificam serviço e órgão, permitem abrir detalhes e não contêm candidatas ou dados internos. | MVP-01; ADR-004/018 |
| CV-03 | Nome exato precede ocorrência apenas na explicação; resultados empatados mantêm ordem estável para o mesmo conjunto de dados. | Regra de busca aprovada |
| CV-04 | Campo vazio, ausência de correspondência, catálogo vazio e falha de rede possuem mensagens distinguíveis, sem falsa informação sobre a existência do serviço público. | MVP-01; RB-03/04/06 |
| CV-05 | Detalhes mostram nome e explicação, órgão, aplicabilidade, fontes e data de publicação da mesma versão; blocos adicionais só usam conteúdo publicado disponível. | MVP-02/03; ADR-004 |
| CV-06 | Cada orientação relevante tem referência oficial correspondente; URLs não confirmadas e referências de candidatas não são mostradas como fonte oficial. Sem link utilizável, não se inventa destino. | MVP-03; RB-05 |
| CV-07 | Data de publicação é rotulada corretamente; data na fonte, quando existente, é distinguida. Não existe promessa de verificação atual apenas porque a orientação foi publicada. | Requisito transversal do backlog; ADR-017 |
| CV-08 | Falha de coleta mostra aviso somente da fonte vinculada afetada, mantendo conteúdo e referência; sucesso posterior remove o aviso sem publicar a candidata. Ausência de coleta não equivale a falha. | ADR-017 |
| CV-09 | Voltar dos detalhes preserva termo e contexto; tentar novamente após falha não exige redigitar o termo. | Comportamento de navegação aprovado |
| CV-10 | A jornada pode ser percorrida por teclado na Web; controles têm identificação acessível, foco perceptível e estados comunicáveis por tecnologias assistivas em Web/Mobile. Redimensionamento de texto não oculta informações ou ações. | Público 50+; MVP-01; qualidade aprovada para o corte |
| CV-11 | Consultas públicas não executam coleta ou chamada à IA; indisponibilidade da fonte externa não impede ler o catálogo enquanto o InformAju está disponível. | ADR-018; mapa aprovado |
| CV-12 | A consulta funciona sem conta de cidadão e sem solicitação dos dados pessoais listados na seção 2; a área interna permanece separada. | Minimização e acesso público aprovados para o corte |

Os critérios de acessibilidade não antecipam um botão próprio de ajuste de texto (MVP-10, Onda 4). A meta de 95% das respostas em até 3 segundos consta como proposta em outro documento: não é convertida em requisito aprovado por esta especificação. Não se presume aprovação integral de `REQUISITOS-DE-QUALIDADE-E-REGRAS-DE-NEGOCIO.md`.

## 6. Responsabilidades e dependências

- `catalogo`: busca e leitura pública coerente da versão vigente, conteúdo e referências.
- `fontes`: metadados operacionais da coleta das fontes vinculadas para o aviso; não fornece conteúdo novo diretamente à consulta pública.
- Web/Mobile: interação, legibilidade, mensagens e acesso à referência oficial.
- `atualizacao`, `governanca` e `acessos`: sustentam a preparação/publicação autorizada fora desta jornada. Esta especificação não define suas telas ou triagem.
- `orientacao-ia`: não executada neste corte; usará somente a visão pública nas ondas de IA do MVP.

O detalhe de campos, identificadores, erros, paginação e operações internas/públicas pertence à Tarefa 6. Estratégia de indexação, banco, framework Mobile e infraestrutura pertencem à preparação técnica. Não há comandos de build/teste, estrutura de código, estilo de implementação ou ferramentas de teste definidos nesta etapa; serão documentados após os checkpoints, sem inventar comandos executáveis agora.

## 7. Verificação e aprovação

Nesta etapa, conferir documentalmente os critérios contra Baseline, backlog, ADRs e mapa de módulos; não afirmar testes de runtime. Depois da implementação autorizada, verificar os cenários em Web e Mobile com dados publicados/sintéticos controlados, testes de ausência de vazamento de candidata, falhas distintas e acessibilidade. A verificação com pessoas 50+ não foi realizada.

**Registro de aprovação:** Gabriel respondeu explicitamente “aprovo o pacote” em 13/10/2026, após apresentação da proposta v0.1.0. Como ele declarou que decide pela equipe, o pacote funcional fica aprovado pela equipe por decisão dele. O nome histórico do arquivo é preservado.

1. Consulta pública sem login e sem coleta de dados pessoais desnecessários.
2. Busca por nome e explicação publicada, com prioridade ao nome, equivalência de acentos/caixa e sem IA neste corte.
3. Documentos, etapas e atendimento apresentados quando já publicados, sem exigir dados ausentes ou considerar concluídas as funcionalidades dedicadas das ondas seguintes.

Mensagens, navegação, leitura coerente e critérios CV-01 a CV-12 integram o pacote aprovado. A Tarefa 5 está concluída no nível funcional; isso não aprova a Tarefa 6, tecnologias, as funcionalidades das outras ondas ou o checkpoint de arquitetura de referência. IA real continua obrigatória nas cinco ondas do MVP. A aprovação documental não é evidência de implementação ou de testes executados. Nenhum código será criado antes dos gates do projeto.
