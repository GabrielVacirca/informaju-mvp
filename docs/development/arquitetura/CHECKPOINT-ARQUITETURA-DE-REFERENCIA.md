# Checkpoint: Arquitetura de referência

**Versão:** 1.0.0
**Status:** encerramento documental aprovado por Gabriel, decidindo pela equipe, em 14/10/2026; pendências/gates preservados
**Atualizado em:** 14/10/2026
**Escopo:** encerramento documental da Fase 2 do plano de consolidação, com primeiro corte definido e pendências preservadas. Não é autorização para implementar nem aprovação do MVP completo detalhado.

## 1. Base aprovada

| Artefato | Versão/decisão | O que estabelece |
|---|---|---|
| Baseline e restrições | Escopo aprovado e RT/RB | Público 50+ em Aracaju, cinco ondas do MVP, tecnologias obrigatórias e IA real por API. |
| Checkpoint de modelo e governança | v1.0.0 | Fase 1 encerrada por Gabriel; publicação humana e pendências explícitas. |
| Modelo lógico de publicação | v1.2.0; ADR-016/020 | Versões, eventos, revisão, autoria/papéis, evidências, cardinalidade e salvaguardas de publicação. |
| Mapa de módulos | v1.0.2; ADR-018 | Seis responsabilidades e dependências no mesmo backend, sem microserviços. |
| Primeiro corte vertical | v1.0.0; Tarefa 5 | Pesquisa, detalhes e fonte oficial, com CV-01 a CV-12, Web/Mobile e consulta sem login. |
| Contratos do primeiro corte | v1.0.0; ADR-021 | Interfaces públicas/internas, formatos, erros, paginação e CT-01 a CT-24 aprovados como desenho documental. |
| Aviso de fonte | v1.0.0; ADR-017/020 | Falha oficial mantém última publicada com aviso; falha interna de metadados torna detalhes temporariamente indisponíveis. |

Tarefas 1 a 6 estão aprovadas no nível documental; isso não equivale a implementação testada. Os arquivos historicamente chamados `PROPOSTA-*` acima têm status/versão aprovados próprios.

## 2. Os dois fluxos em linguagem simples

### Cidadão consulta

`Web/Mobile → catálogo publicado → resultados → detalhes → referência oficial`

- Busca por nome/explicação, com prioridade ao nome, sem login e sem consulta ao órgão em tempo real.
- Detalhes usam conteúdo, fontes e data da mesma versão publicada; candidatas/histórico interno não aparecem.
- Catálogo lê em fontes somente os metadados necessários ao aviso das referências daquela versão.
- Sem resultado não significa que o serviço público não existe. Falha de rede/backend não é apresentada como resultado vazio.
- Orientação por IA usará a visão pública nas ondas 4/5, ainda dentro da entrega do MVP; não é executada neste primeiro corte.

### Fonte muda

`fonte → coleta/evento → destinos identificados → candidatas → análise/correção → decisão humana → versão publicada`

- Fontes registra origem/coleta/evento; atualização prepara candidatas por serviço, com reentrega sem duplicação e retomada do que faltar. Não publica.
- Governança organiza a análise e entrega comparação coerente; acessos verifica pessoa/conta/papéis vigentes. Só classificação atual e válida pode embasar publicação.
- Editor autorizado corrige com fonte oficial; conteúdo e histórico se confirmam juntos e a publicada não é alterada pela correção.
- Revisor decide sobre a revisão exata e a base pública analisada. Base/revisão/classificação/papel alterados impedem promoção antiga; nova conferência quando necessária.
- Decisão humana, auditoria e promoção se confirmam juntas no monólito. Catálogo controla conteúdo/estado; governança controla registro humano. Chamadas diretas sem participação válida não podem contornar o fluxo.
- Até publicar, cidadão e IA continuam usando a publicada anterior. Rejeição motivada não remove essa publicada.

## 3. Critérios do checkpoint — aceitos na aprovação documental

| Critério do plano | Conferência documental disponível | Limite da evidência |
|---|---|---|
| Mudança de fonte até publicação compreensível e rastreável | Modelo v1.2.0, mapa v1.0.2, contratos v1.0.0, ADR-004/016 a 021 separam origem, destino, versão/revisão, pessoa, evidência e decisão. | Não há testes de concorrência, auditoria ou processamento executados. |
| Primeiro corte com critérios e dependências claros | CV-01 a CV-12 e CT-01 a CT-24; catálogo/fontes, publicação humana anterior e Web/Mobile explicitados. | Catálogo real, conectores, índices, aplicação e validação com pessoas 50+ ainda não existem como evidência dessa entrega. |
| Aprovação da arquitetura antes dos detalhes de implementação | Tarefas 1 a 6 aprovadas por Gabriel; encerramento deste checkpoint aprovado expressamente após apresentação dos fluxos e pendências. | Aprovação documental não é implementação testada. Tarefas 7 a 9 e pronto-para-desenvolver continuam pendentes. |

As três caixas deste checkpoint em `tasks/plan.md` são marcadas pela resposta explícita de Gabriel, não pela preparação ou aprovação anterior da Tarefa 6. Conferência documental não substitui teste de software ou prova de viabilidade do mecanismo transacional.

## 4. Pendências e gates específicos

| Pendência | Onde resolver | Proteção enquanto pendente |
|---|---|---|
| Banco, Mobile, abordagem/provedor de IA, fila/mecanismo de eventos, primeiro conector e versões de componentes | Tarefa 7, após aprovação deste checkpoint | Não presumir PostgreSQL, Flutter/React Native, provedor ou fila escolhidos; não iniciar produto. |
| Triagem detalhada, descarte de ruído, critérios sensíveis/ambíguos e registro completo da confirmação qualificada | Especificação de triagem antes de implementar/liberar esses caminhos | Ausência/invalidez bloqueia publicação; sem confirmação suficiente, caso sensível permanece pendente. Não classificar automaticamente como rotina por falta de regra. |
| Mapeamento correto de evento para serviços e reconciliação de mudança do plano de destinos | Primeiro conector e especificação de processamento | Plano incompleto mantém pendência; não retirar destino com falha para declarar evento concluído. |
| Implementação da unidade transacional/recibos, serialização, deduplicação e recuperação | Preparação técnica e testes após autorização de desenvolvimento | Não tratar nome de classe/anotação como controle; garantir participação verificável e falhar de forma fechada. |
| Schema/OpenAPI executável, modelo físico normalizado, métricas/custo de busca e contagem, índices e política Unicode | Preparação técnica dos contratos, depois da escolha tecnológica | Limites aprovados não são garantia de desempenho; mudanças contratuais precisam de nova proposta. Não inventar comandos de teste agora. |
| E-mail, hash, logs/retenções, proteção administrativa, origens Web e substituição de administrador | Residuais do ADR-016 e implantação | Não criar segundo administrador, cadastro público ou permissões implícitas. |
| Contratos de IA e detalhamento das outras ondas | Especificações progressivas antes de implementar cada capacidade | IA real continua obrigatória no MVP; não usar ausência neste corte para adiar IA para depois do MVP. |
| Textos/legibilidade com pessoas 50+, testes funcionais, segurança e runtime | Após interfaces e ambiente existirem | Não declarar essas verificações feitas nem aprovar informação pública por teste técnico. |
| Manual de Desenvolvimento e ambiente/testes/fluxo de contribuição | Tarefas 8/9 e checkpoint pronto-para-desenvolver | Arquitetura aprovada não dispensa manual/gates para começar implementação pela equipe. Configuração pessoal de ferramenta não integra o manual. |

O limiar em dias para um segundo aviso permanece deliberadamente adiado por falta de dados; não é requisito bloqueante do aviso de falha já aprovado nem é criado por este checkpoint.

## 5. Registro de aprovação e próximo passo

Em 14/10/2026, após apresentação do checkpoint e da recomendação de encerramento documental com pendências mantidas, Gabriel respondeu explicitamente “aprovo”. Como ele decide pela equipe, o conjunto fica aprovado pela equipe por decisão dele: fluxos públicos e de atualização, responsabilidades/contratos e critérios do primeiro corte, com os limites da seção 4 preservados.

Isso encerra documentalmente a Fase 2 e permite seguir à Tarefa 7 de escolhas técnicas. Não aprova tecnologia por inferência, não conclui triagem completa/confirmação qualificada, não declara software ou testes executados e não autoriza implementação do produto. Tarefas 8/9 e o checkpoint pronto-para-desenvolver continuam pendentes.

A proposta v0.1.0 é preservada no histórico documental; v1.0.0 registra esta aprovação explícita sem afirmar reunião ou revisão independente adicional. Alterações futuras de escopo/contrato/gates exigem proposta e validação humana; manter repositório privado e não fazer commit/push sem autorização.
