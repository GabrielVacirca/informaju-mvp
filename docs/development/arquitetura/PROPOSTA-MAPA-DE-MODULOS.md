# Mapa de capacidades e módulos do monólito

**Versão:** 1.0.2
**Status:** divisão e dependências aprovadas por Gabriel, decidindo pela equipe, em 13/10/2026 (ADR-018)
**Atualizado em:** 13/10/2026
**Base:** Baseline, ADR-001/003/004/010/016/017, modelo lógico v1.1.0 e `CHECKPOINT-MODELO-GOVERNANCA.md`.

## Objetivo e premissas

Dividir o único backend Java/Spring do MVP por responsabilidades de negócio, para que coleta de fontes, publicação e consulta não se misturem. Estas são **fronteiras aprovadas por Gabriel, decidindo pela equipe**, não criação de microserviços, pastas, endpoints, tabelas ou ferramentas de mensageria. React Web e Mobile são clientes do backend, não módulos internos dele. A revisão do código no GitHub é outro fluxo, fora do runtime do InformAju. O nome histórico do arquivo é preservado. A versão 1.0.1 registra a confirmação explícita de que Gabriel decide pela equipe; não exige validação adicional dos integrantes para este mapa, mas não libera implementação nem encerra os checkpoints pendentes.

## Mapa aprovado por Gabriel, decidindo pela equipe

| ID estável | Responsabilidade e dados sob seu controle | Depende de | Não pode fazer |
|---|---|---|---|
| `fontes` | Registrar fontes oficiais e configuração de coleta; consultar fontes externas; guardar tentativa, snapshot e evento de mudança/falha. | Nenhum outro módulo de negócio. | Alterar versão pública ou decidir conteúdo. |
| `catalogo` | Ser o único escritor da identidade de serviço, conteúdo e revisão da candidata, versões, referências estáveis a fontes e estados; oferecer busca/detalhes **somente da versão publicada**. | `fontes` para metadados/estado das fontes vinculadas e `acessos` para validar autorização no comando protegido de publicação. | Aceitar publicação direta da coleta, da IA ou de cliente público. |
| `atualizacao` | Coordenar normalização, validação e preparação de candidatas a partir de eventos de fontes; descartar ruído técnico auditável conforme triagem futura. | `fontes` e `catalogo`. | Publicar uma candidata ou converter automaticamente um evento ambíguo em fato público. |
| `acessos` | Autenticar contas internas, convites, sessões e papéis vigentes; registrar auditoria de concessão/revogação e informar autorização à operação Web interna. | Nenhum outro módulo de negócio. | Corrigir ou publicar conteúdo por possuir dados de identidade. |
| `governanca` | Gerir fila de revisão, solicitar correções de candidata ao `catalogo`, registrar edição/evidência e decisão humana; conduzir a transação que promove a revisão aprovada no catálogo. | `catalogo`, `fontes` e `acessos`. | Conceder a si próprio papéis, publicar sem revisor vigente ou alterar versão já publicada. |
| `orientacao-ia` | Relacionar necessidade em linguagem natural a serviços publicados e simplificar orientação, sempre com fonte e limites do produto. | Leitura pública de `catalogo`. | Ler candidata, coletar diretamente como verdade ou criar/publicar informação de serviço. |

`fontes` e `acessos` podem ser desenvolvidos independentemente. `catalogo` consulta ambos por operações internas de leitura; nenhum deles chama `catalogo`, portanto não há ciclo. `atualizacao` e `governanca` usam operações controladas do catálogo; `orientacao-ia` lê apenas a visão pública. As dependências não exigem chamadas entre serviços: todos os módulos residem no mesmo processo e usam o banco relacional do produto. `ADMIN_DE_CONTEUDO`, `EDITOR_DE_CANDIDATA` e `REVISOR_DE_CONTEUDO` são três concessões independentes, sem herança; inicialmente Gabriel é o único administrador e revisor, conforme ADR-007/010/016.

## Duas travessias para testar os limites

**Consulta pública:** Web/Mobile → `catalogo` (busca/detalhe da versão publicada + fonte e data **referenciadas por aquela versão**) → resposta. `orientacao-ia` pode usar essa mesma leitura pública para orientar, mas não vê candidatas. Nenhuma consulta pública aciona coleta em tempo real. `catalogo` consulta `fontes` para o aviso apenas com os IDs das fontes vinculadas à versão publicada e usa a última tentativa de coleta **comparável à mesma fonte oficial**; trocar o órgão, serviço ou documento de referência exige nova identidade de fonte, sem reinterpretar versões antigas. Mudanças de configuração técnica que preservem a mesma fonte oficial não mudam essa identidade. Esse resultado mais recente é metadado operacional permitido para transparência, conforme ADR-017; não substitui conteúdo, data de publicação ou referências da versão, nem revela snapshot, candidata ou fonte nova ainda não aprovada.

**Mudança de fonte:** `fontes` registra coleta/evento → `atualizacao` normaliza e pede ao `catalogo` uma candidata → `governanca`, por leitura interna autorizada da área Web, apresenta comparação/evidência e coordena a correção → revisor humano autorizado decide sobre a revisão exata → `governanca` coordena a operação de publicação/rejeição. Nessa operação única do monólito, `catalogo` só promove a revisão após validar a decisão, seu autor humano e a autorização vigente. Até a decisão, a consulta pública e a IA continuam vendo a versão publicada anterior; a leitura interna de candidatas não é reutilizável por elas.

## Fronteiras e verificações antes do código

- Cada dado tem um módulo responsável por alterá-lo; outros módulos recebem informações por operações internas explícitas, sem escrever diretamente nas tabelas alheias. O contrato exato fica para a Tarefa 6.
- A publicação é uma operação única no banco do monólito: `governanca` registra a decisão do **revisor humano identificado** e `catalogo` verifica, dentro da operação protegida, a decisão vinculada à revisão exata, fonte/evidência, estado e autorização atual daquele revisor em `acessos`. Decisão, transição de estado e troca da versão pública se confirmam juntas ou não se confirmam. Revogação e edição concorrentes são serializadas contra essa confirmação; a operação posterior perde ou é recusada. Um cliente ou módulo que tente chamar `catalogo` sem decisão válida não publica, mesmo que contorne a interface ou o fluxo usual de `governanca`. A Tarefa 6 especificará os contratos e testes desse limite.
- A correção também é uma operação coordenada, única e atômica no mesmo banco: `catalogo` grava conteúdo, referência oficial validada e nova revisão; `governanca` grava autor, antes/depois, fonte e comentário opcional. O limite de entrada verifica que a fonte existe, está cadastrada como oficial e fica vinculada à candidata e à correção; fonte nova precisa ser cadastrada/identificada antes de salvar. O revisor humano confere se a evidência realmente sustenta o texto. A checagem de `EDITOR_DE_CANDIDATA` vigente e a gravação são serializadas com eventual revogação; correção concluída após revogação é recusada. `PUBLICADA` continua imutável.
- Eventos internos desacoplam coleta e preparação de candidata, mas o mecanismo (fila, tabela/outbox ou outro) fica para a escolha técnica. Cada evento de origem tem identidade estável; registrar o processamento e criar/associar candidata ocorre atomicamente por chave de idempotência, inclusive sob reentrega concorrente. Reprocessar evento não duplica candidata nem gera publicação; o consumidor de eventos jamais promove versão pública.
- Uma falha da fonte não altera a versão publicada; `catalogo` e `orientacao-ia` continuam servindo a última orientação publicada com o aviso aplicável.
- Não há módulo separado de “auditoria” ou “busca” no MVP: são responsabilidades de `governanca`/`acessos` e `catalogo`, respectivamente. A necessidade de separação futura depende de evidência de complexidade ou escala.

## Validação e ordem de detalhamento

1. Gabriel aprovou **os seis limites e a direção das dependências** deste mapa, decidindo pela equipe. Não há validação coletiva adicional pendente para o conjunto. Se o detalhamento revelar um ciclo, propor ajuste explícito antes de fechar interfaces.
2. Gabriel confirmou que `catalogo` é o único dono da versão/estado publicado e do conteúdo corrigido da candidata, enquanto `governanca` é o único fluxo que pode solicitar correção ou publicação humana. Esta separação precisa ter um controle verificável, não apenas uma convenção verbal.
3. Decidir posteriormente, junto da triagem, quais diferenças de fonte não chegam a criar candidata e como a decisão técnica fica auditável. Não há autorização para publicação automática.
4. Gabriel aprovou a revisão de edição própria no MVP para mudanças rotineiras com evidência oficial clara e auditoria, desde que editor e revisor sejam papéis explicitamente concedidos e vigentes. Casos sensíveis ou ambíguos continuam exigindo confirmação qualificada; sem ela, permanecem pendentes. Isso não concede papel de editor automaticamente nem dispensa a revisão exata e os controles de publicação (ADR-019).
5. O checkpoint de governança foi encerrado por aprovação posterior de Gabriel, decidindo pela equipe, em `CHECKPOINT-MODELO-GOVERNANCA.md` v1.0.0; nenhuma reunião é registrada como realizada. Próximo passo: especificar o primeiro corte vertical (Tarefa 5), seguido dos contratos públicos/internos necessários (Tarefa 6). O banco, a fila, o primeiro conector, o provedor de IA e a estrutura de pastas permanecem abertos. Nenhuma implementação começa antes do checkpoint de arquitetura de referência.

## Critério de compreensão e conferência

Uma pessoa da equipe consegue apontar, para cada etapa dos dois fluxos acima, **um módulo responsável por gravar o dado** e **quem pode solicitar a operação**. Busca e IA nunca leem candidata; coleta e IA nunca publicam; edição não altera versão pública; publicação exige decisão humana vigente e revisão exata da candidata. O mapa pode ser explicado sem supor microserviços nem tecnologias ainda não escolhidas.
