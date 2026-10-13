# Tarefas: Consolidação Arquitetural

**Plano associado:** `plan.md`  
**Status:** em andamento — Tarefa 1 aprovada; Tarefa 2 em preparação
**Atualizado em:** 13/10/2026

## Tarefa 1: Modelo lógico de publicação

**Status:** aprovada por Gabriel em 13/10/2026

**Descrição:** evoluir o modelo conceitual para representar estados de versão, transições, eventos de mudança e histórico.

**Critérios de aceite:**

- [x] Estados da versão e do evento não se confundem.
- [x] Histórico de versões e publicação humana são representáveis.
- [x] O modelo não depende de publicação automática.

**Verificação:** revisão da equipe no diagrama e rastreio com a especificação aprovada.

**Dependências:** nenhuma.

**Arquivos produzidos:** `development/arquitetura/MODELO-LOGICO-DE-PUBLICACAO.md`.

**Escopo estimado:** pequeno.

**Observação operacional:** o volume de revisão e a necessidade de especialistas foram levantados após a aprovação do modelo. A proposta está em `development/arquitetura/PROPOSTA-TRIAGEM-REVISAO.md` e ainda não foi aprovada.

## Tarefa 2: Autorização e auditoria de conteúdo

**Descrição:** definir o mínimo necessário para reconhecer quem pode revisar, publicar ou rejeitar uma versão e registrar essa decisão.

**Critérios de aceite:**

- [ ] A equipe define como identifica integrantes autorizados no MVP.
- [ ] Publicação e rejeição podem ser atribuídas a uma pessoa e data.
- [ ] A decisão preserva justificativa conforme regra aprovada.

**Verificação:** revisão da equipe contra ADR-004 e especificação de publicação.

**Dependências:** Tarefa 1.

**Arquivos previstos:** documento de modelo lógico e decisão de arquitetura, se necessário.

**Escopo estimado:** pequeno.

## Tarefa 3: Aviso de possível desatualização

**Descrição:** definir os dados e a linguagem que informarão a indisponibilidade de uma fonte sem retirar a última orientação válida.

**Critérios de aceite:**

- [ ] O aviso explica a limitação sem afirmar que o serviço deixou de existir.
- [ ] A data e a fonte continuam acessíveis.
- [ ] O cenário é rastreável ao evento de falha.

**Verificação:** revisão de conteúdo com personas e critérios de aceite MVP-08 e MVP-09.

**Dependências:** Tarefa 1.

**Arquivos previstos:** especificação de publicação e documentação de experiência do usuário.

**Escopo estimado:** pequeno.

## Checkpoint: Modelo e governança

- [ ] Tarefas 1 a 3 aprovadas pela equipe.
- [ ] Arquitetura ainda respeita revisão humana obrigatória.
- [ ] Perguntas abertas resolvidas ou registradas para decisão posterior.
