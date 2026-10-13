# Tarefas: Consolidação Arquitetural

**Plano associado:** `plan.md`  
**Status:** em andamento — Tarefas 1 e 2 aprovadas; Tarefa 3 pendente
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

**Observação operacional:** a regra de alocação foi aprovada para o MVP no ADR-005. A classificação precisa e o desenho da fila permanecem em proposta em `development/arquitetura/PROPOSTA-TRIAGEM-REVISAO.md`.

## Tarefa 2: Autorização e auditoria de conteúdo

**Status:** aprovada por Gabriel em 13/10/2026; especificação v1.0.0 e ADR-016

**Descrição:** definir o mínimo necessário para reconhecer quem pode revisar, publicar ou rejeitar uma versão e registrar essa decisão.

**Critérios de aceite:**

- [x] Gabriel, como PO, foi definido como responsável por conceder e revogar o papel de revisor.
- [x] Gabriel pode revisar e publicar temporariamente, sem perder a capacidade de administrar revisores quando encerrar essa atuação.
- [x] Gabriel é a única pessoa inicialmente autorizada a revisar e publicar conteúdo; IA não decide publicações.
- [x] Foi escolhido login próprio do InformAju e revisão de conteúdo pela interface interna do produto.
- [x] A área interna de conteúdo foi limitada à aplicação Web no MVP.
- [x] Contas internas serão criadas por convite de Gabriel, sem cadastro público.
- [x] Foi decidido que a candidata poderá ser encaminhada para correção especializada antes da decisão final de Gabriel.
- [x] A equipe define detalhes de credenciais, sessão e representação de permissões no nível lógico, deixando provedor e parâmetros de infraestrutura para a Tarefa 7.
- [x] A correção cabe a integrante da equipe com conta interna e acesso restrito no MVP.
- [x] Gabriel, como administrador de conteúdo, concede e revoga os papéis de editor de candidata e revisor de conteúdo.
- [x] Qualquer editor autorizado pode corrigir qualquer candidata; não haverá designação obrigatória por caso.
- [x] Cada correção salva exige fonte oficial comprobatória vinculada.
- [x] Definir esquema lógico de múltiplos papéis e interface para concessão/revogação; modelar histórico e concorrência das edições.
- [x] Comentário textual adicional à fonte é opcional em cada correção.
- [x] Publicação e rejeição podem ser atribuídas a uma pessoa e data.
- [x] A decisão preserva justificativa conforme regra aprovada.

**Registro:** o pacote técnico v0.7.0 foi aprovado e convertido na especificação v1.0.0, ADR-016 e modelo lógico v1.1.0. Os itens residuais de implantação estão documentados para a Tarefa 7; a Tarefa 3 é a próxima nesta fase.

**Verificação:** revisão da equipe contra ADR-004 e especificação de publicação.

**Dependências:** Tarefa 1.

**Arquivos produzidos:** `development/DECISOES-DE-ARQUITETURA.md` (ADR-006) e `development/arquitetura/PROPOSTA-AUTORIZACAO-AUDITORIA.md`.

**Escopo estimado:** pequeno.

## Tarefa 3: Aviso de possível desatualização

**Status:** especificação v0.1.0 em proposta para validação; não aprovada

**Descrição:** definir os dados e a linguagem que informarão a indisponibilidade de uma fonte sem retirar a última orientação válida.

**Critérios de aceite:**

- [ ] O aviso explica a limitação sem afirmar que o serviço deixou de existir.
- [ ] A data e a fonte continuam acessíveis.
- [ ] O cenário é rastreável ao evento de falha.

**Verificação:** revisão de conteúdo com personas e critérios de aceite MVP-08 e MVP-09.

**Dependências:** Tarefa 1.

**Arquivos previstos:** especificação de publicação e documentação de experiência do usuário.

**Proposta para validação:** `development/arquitetura/PROPOSTA-AVISO-DESATUALIZACAO.md`. O texto do aviso já constava da política aprovada; gatilho, múltiplas fontes e critérios de exibição estão submetidos em conjunto.

**Escopo estimado:** pequeno.

## Checkpoint: Modelo e governança

- [ ] Tarefas 1 a 3 aprovadas pela equipe.
- [ ] Arquitetura ainda respeita revisão humana obrigatória.
- [ ] Perguntas abertas resolvidas ou registradas para decisão posterior.
