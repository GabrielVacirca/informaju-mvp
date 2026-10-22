# Baseline de Desenvolvimento - InformAju

**Status:** consolidação da Lean Inception para desenvolvimento

**Objetivo deste documento:** transformar as decisões aprovadas na Lean Inception em uma referência executável para produto, arquitetura, backlog e uso de IA pela equipe.

Este documento não substitui o Canvas MVP, o Sequenciador, a política de governança ou o planejamento de IA já entregues. Ele os reúne em uma única base de trabalho para o desenvolvimento.

## 1. Precedência das fontes

Quando houver conflito entre materiais, aplicar esta ordem:

1. Edital do MVP Tópicos Integradores - Silver Economy 2026.2.
2. Decisões aprovadas pela equipe: Canvas MVP, Sequenciador, política de governança e planejamento da funcionalidade de IA.
3. Quadro de Lean Inception no Miro, usado como registro dos artefatos aprovados.
4. Handoff visual da landing page, usado para identidade, conteúdo e implementação da página institucional.
5. Conversas, rascunhos e materiais anteriores.

O handoff da landing page contém conteúdo direcionado a um público mais amplo em alguns trechos. Para requisitos de produto, escopo, métricas e avaliação, prevalece o recorte aprovado: pessoas com 50 anos ou mais, inicialmente em Aracaju.

## 2. Visão do produto

O InformAju é uma solução digital que facilita a busca, compreensão e verificação de informações sobre serviços locais e governamentais.

O MVP atende pessoas com 50 anos ou mais em Aracaju, especialmente pessoas com autonomia digital limitada e familiares que as auxiliam. O produto não substitui os canais oficiais nem garante o direito do usuário a um serviço. Ele orienta, organiza informações e direciona para fontes oficiais.

O recorte regional é operacional: busca, catálogo, atendimento e fontes devem priorizar serviços aplicáveis a Aracaju. Serviços estaduais ou federais só entram quando sua orientação tiver utilidade verificável para o público local.

## 3. Problema que o MVP resolve

Pessoas 50+ podem ter dificuldade para:

- identificar qual serviço ou órgão procurar;
- interpretar termos técnicos, documentos e instruções dispersas;
- saber quais são os próximos passos;
- verificar se uma informação é oficial, confiável e atualizada;
- realizar a busca sem depender continuamente de familiares.

## 4. Resultado que o MVP pretende validar

Validar se uma solução digital, com apoio de IA para orientação em linguagem simples e acessível, ajuda pessoas 50+ a:

- encontrar o serviço adequado;
- compreender informações, documentos e próximos passos;
- identificar a fonte oficial;
- descobrir onde e como acessar o atendimento;
- atuar com mais autonomia ou orientar um familiar.

## 5. Personas e jornadas prioritárias

### Persona primária - Dona Irene

Pessoa de 72 anos que usa celular, mas encontra dificuldade em executar sozinha tarefas digitais ligadas a serviços. Pode depender de familiares, desconfiar de informações na internet e ter dificuldade para identificar o serviço certo.

### Persona secundária - Seu Adamastor Pinéu

Pessoa 50+ com familiaridade digital limitada, preocupada com golpes e informações falsas. Busca confirmação de que uma informação é oficial, confiável e atualizada.

### Persona de apoio - familiar cuidador

Pessoa que pesquisa serviços e organiza informações para orientar um familiar 50+. Precisa descobrir rapidamente o serviço, os documentos, os próximos passos e a fonte correta.

### Jornadas a melhorar

1. Encontrar informações para se preparar corretamente para usar um serviço.
2. Encontrar e compreender informações confiáveis sobre um serviço.
3. Buscar e compreender informações para orientar um familiar.
4. Descobrir onde e como acessar um serviço presencial ou digital.

## 6. Escopo funcional aprovado

### MVP

O Sequenciador organiza o MVP nas seguintes ondas:

| Onda | Funcionalidades |
|---|---|
| 1 | Pesquisar serviços por nome ou palavra-chave; consultar detalhes do serviço; consultar fonte oficial da informação. |
| 2 | Consultar documentos e requisitos necessários; consultar etapas e próximos passos; compartilhar orientação do serviço. |
| 3 | Localizar canal ou local de atendimento; consultar horário e forma de atendimento/agendamento. |
| 4 | Visualizar data de atualização; ajustar tamanho do texto; encontrar serviço a partir da necessidade. |
| 5 | Receber orientação em linguagem simples; explorar serviços por categoria. |

### Incremento posterior ao MVP

- Ouvir orientações em áudio.
- Gerar checklist de preparação para atendimento.

## 7. Papel da Inteligência Artificial no produto

A IA é uma funcionalidade do produto e deve apoiar uma necessidade concreta: transformar a descrição livre da necessidade do usuário em orientação simples para encontrar e compreender o serviço adequado.

A IA não deve:

- substituir fontes oficiais;
- inventar direitos, documentos, prazos, locais ou procedimentos;
- apresentar informação sem indicar sua fonte quando houver informação oficial disponível;
- ser tratada como autoridade final sobre serviços públicos.

A implementação técnica detalhada da IA será definida na arquitetura, respeitando a política de governança já aprovada e o planejamento de IA entregue pela equipe.

## 8. Métricas de validação

As métricas registradas no Canvas MVP incluem:

- taxa de usuários que identificam o serviço adequado;
- taxa de usuários que identificam documentos e próximos passos;
- identificação da fonte oficial;
- taxa de conclusão da tarefa;
- tempo para completar uma tarefa;
- necessidade de ajuda durante a tarefa;
- compreensão da orientação simplificada.

## 9. Restrições de entrega e tecnologia

O edital define a base tecnológica obrigatória:

- Web: React;
- Mobile: React Native ou Flutter;
- Back-end: Java com Spring Boot e Hibernate;
- banco de dados relacional: PostgreSQL, MySQL ou MariaDB;
- IA: integração com LLM/IA generativa ou modelo clássico de Machine Learning disponibilizado por API.

A arquitetura deve suportar Web e Mobile, usar MVC no código estruturante e manter uma base relacional normalizada.

## 10. Limites explícitos do produto

- O InformAju não é um canal oficial do governo.
- O InformAju não executa diretamente o serviço público no lugar do órgão responsável.
- O InformAju não substitui sites, portais e canais oficiais.
- O InformAju não garante que o usuário tenha direito a determinado serviço.
- A landing page institucional não é a implementação funcional do MVP.

## 11. Definição de pronto para uma funcionalidade

Uma funcionalidade do MVP só estará pronta quando:

1. atender a uma funcionalidade e jornada desta baseline;
2. tiver critérios de aceite verificáveis;
3. respeitar a acessibilidade necessária ao público 50+;
4. expuser fontes, atualização e limites da orientação quando aplicável;
5. tiver implementação revisada, testada e integrada pela equipe;
6. tiver sua decisão e comportamento relevantes documentados no repositório.

## 12. Próxima etapa da consolidação

Converter este escopo em:

1. backlog de produto e critérios de aceite;
2. arquitetura de referência;
3. modelo inicial de dados e contratos de API;
4. fluxo de contribuição, revisão e uso de IA pela equipe;
5. primeiro corte vertical do produto.
