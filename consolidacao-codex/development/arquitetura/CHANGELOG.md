# Changelog de Arquitetura

## [1.0.18] - 2026-10-13

### Em análise

- Checkpoint documental da Fase 1 v0.1.0: separação de entidades e revisão humana conferidas; aprovação coletiva e alinhamento de redação antiga continuam pendentes.
- Mapa de capacidades/módulos v0.2.0 proposto para a Tarefa 4. A revisão adversarial e uma segunda opinião explicitaram atomicidade, autorização no comando de publicação, leitura interna separada, identidade de fonte e idempotência; autorrevisão ficou como decisão aberta. Limites entre fontes, catálogo, atualização, acessos, governança e orientação por IA ainda não foram aprovados; não há escolha de endpoints, banco ou fila.

## [1.0.17] - 2026-10-13

### Aprovado

- ADR-017 e especificação do aviso de possível desatualização v1.0.0: Gabriel aprovou o comportamento por falha registrada da fonte, preservando última versão pública, data e referência oficial.
- Tarefa 3 concluída no nível de arquitetura; checkpoint de governança permanece para revisão da equipe antes da Fase 2.
- Requisitos e regras v0.1.1 anotam que a pergunta sobre prazo de desatualização foi adiada, sem criar uma métrica arbitrária.

### Adiado conscientemente

- Nenhum limiar em dias ou segundo aviso por ausência prolongada de verificação foi definido. A equipe ainda não dispõe de dados para sustentar essa métrica; futura decisão exigirá evidência e revisão documentada.

## [1.0.16] - 2026-10-13

### Proposto para validação

- Proposta do aviso de possível desatualização v0.1.0: preserva o texto já aprovado e especifica gatilho pela última coleta da fonte vinculada, identificação da fonte afetada, retirada do aviso após coleta bem-sucedida e critérios de aceite para Web/Mobile. A Tarefa 3 permanece pendente de aprovação.

## [1.0.15] - 2026-10-13

### Aprovado

- ADR-016 e especificação de autorização/auditoria v1.0.0: Gabriel aprovou o pacote técnico apresentado na versão 0.7.0, incluindo prazos de convite, recuperação e sessão.
- Modelo lógico v1.1.0: múltiplos papéis, convite, correção com fonte, revisão exata da candidata e trilha de auditoria, preservando o núcleo de publicação v1.0.6.
- Tarefa 2 concluída no nível de arquitetura; Tarefa 3 é a próxima decisão da fase.

### Pendente

- Escolhas de implantação do ADR-016 (e-mail, banco, hash, retenção de logs, proteção adicional do administrador e substituição de Gabriel), triagem detalhada e aviso público de desatualização.

## [1.0.14] - 2026-10-13

### Proposto para validação

- Pacote técnico da Tarefa 2 na proposta de autorização e auditoria v0.7.0: convites, ativação e recuperação, sessão e matriz de papéis, histórico de correções/decisões e proteção contra edição concorrente.
- Critérios de aceite verificáveis e riscos residuais registrados. Nenhuma nova decisão foi marcada como aprovada; o modelo lógico aprovado ainda não foi alterado.

## [1.0.13] - 2026-10-13

### Aprovado

- ADR-015: contas internas só entram por convite de Gabriel, sem cadastro público ou concessão automática de papéis.

### Pendente

- Detalhar ativação, recuperação e provisionamento inicial de conta, além de esquema de papéis, sessões e auditoria.

## [1.0.12] - 2026-10-13

### Aprovado

- ADR-014: área interna de administração, correção e publicação disponível somente na aplicação Web no MVP; o Mobile permanece para consulta pública.

### Pendente

- Definir como contas internas são criadas; detalhar esquema de papéis, credenciais, sessão, histórico e concorrência de edições.

## [1.0.11] - 2026-10-13

### Aprovado

- ADR-013: comentário textual do editor é opcional na correção; fonte oficial e histórico do antes/depois permanecem obrigatórios.

### Pendente

- Histórico e concorrência de edições, esquema de papéis, credenciais e plataforma da área interna.

## [1.0.10] - 2026-10-13

### Aprovado

- ADR-012: cada correção de candidata precisa indicar fonte oficial comprobatória, inclusive quando reutilizar uma fonte já vinculada à candidata.

### Atualizado

- Modelo lógico 1.0.6 explicita a futura referência de fonte por correção; a versão publicada continua imutável.

### Pendente

- Decidir se a correção exige justificativa textual além da fonte; detalhar histórico e concorrência de edições.

## [1.0.9] - 2026-10-13

### Aprovado

- ADR-011: qualquer editor autorizado pode corrigir qualquer candidata da fila do MVP, sem atribuição obrigatória por caso.

### Atualizado

- Modelo lógico 1.0.5 explicita que não há relação de atribuição editor–candidata; autoria e evidência de cada correção continuam necessárias.

### Pendente

- Histórico e concorrência de edições, esquema de papéis, credenciais e sessão do login próprio.

## [1.0.8] - 2026-10-13

### Aprovado

- ADR-010: Gabriel é o único administrador inicial de conteúdo e concede/revoga os papéis internos de editor de candidata e revisor de conteúdo.
- Administração, correção e publicação são capacidades distintas; o papel administrativo não equivale a acesso irrestrito nem publica por si só.

### Pendente

- Esquema físico para múltiplos papéis, trilha de concessão/revogação, designação por caso e interface administrativa.

### Atualizado

- Modelo lógico 1.0.4 registra a extensão necessária para múltiplos papéis, preservando a validação anterior do núcleo de publicação.

## [1.0.7] - 2026-10-13

### Aprovado

- Correção de candidatas por integrante designado da equipe com conta interna e acesso restrito, sem acesso externo ou estrutura fixa de especialistas no MVP.
- Gabriel mantém a decisão final; falta de conhecimento ou evidência suficiente mantém a candidata pendente.

### Pendente

- Forma de designação e concessão/revogação da permissão de correção, histórico das edições e plataforma da área interna.

## [1.0.6] - 2026-10-13

### Aprovado

- ADR-009: a candidata pode passar por correção de stakeholder qualificado antes da decisão final de Gabriel; a correção não altera a versão pública.
- Conferência final breve baseada em fonte, campos alterados e evidência da correção, sem exigir que Gabriel seja especialista no assunto.

### Pendente

- Vínculo e acesso do stakeholder, registro de edições no modelo lógico e plataforma da área interna.

### Atualizado

- Modelo lógico 1.0.3 registra explicitamente a extensão ainda necessária para encaminhamento e histórico de correções, sem alterar o núcleo já validado.

## [1.0.5] - 2026-10-13

### Aprovado

- ADR-008: login próprio para contas internas e revisão de conteúdo em área da aplicação InformAju, sem edição operacional de arquivos no GitHub.

### Pendente

- Plataforma da área interna (Web ou Mobile) e alcance da edição de versões candidatas.

## [1.0.4] - 2026-10-13

### Aprovado

- ADR-007: Gabriel é o único revisor humano inicial de código e conteúdo; o modelo de IA auxilia a revisão do código, mas não aprova publicações do catálogo.

### Atualizado

- Contexto compartilhado para outras IAs alinhado ao repositório existente e ao estágio atual de autorização e auditoria.

## [1.0.3] - 2026-10-13

### Aprovado

- Gabriel pode atuar temporariamente como revisor de conteúdo e continuar responsável por conceder e revogar revisores, sem data de expiração automática definida.

### Proposto

- Representar gestão de revisores e revisão de conteúdo como permissões independentes antes do esquema físico.

## [1.0.2] - 2026-10-13

### Aprovado

- ADR-006: Gabriel, como PO, concede e revoga o papel de revisor de conteúdo nas contas internas do MVP.

### Proposto

- Controles mínimos de autorização por operação e trilha de auditoria para permissões e decisões de conteúdo; método de login e representação física ainda não escolhidos.

## [1.0.1] - 2026-10-13

### Aprovado

- ADR-005: revisor autorizado decide mudanças rotineiras com evidência oficial clara; casos sensíveis ou ambíguos aguardam confirmação especializada ou do órgão responsável antes da publicação.

### Pendente

- Critérios técnicos de triagem, desenho da fila e tratamento público de mudanças relevantes ainda em revisão.

## [1.0.0] - 2026-10-13

### Aprovado

- Modelo lógico de publicação validado por Gabriel, incluindo a primeira versão candidata de um serviço após coleta válida e revisão humana antes da publicação.

### Proposto

- Triagem operacional para reduzir a fila humana quando muitas fontes mudarem; critérios e alocação de especialistas ainda aguardam decisão da equipe.

## [0.6.1] - 2026-10-13

### Corrigido

- Especificação de publicação alinhada ao ADR-004: justificativa obrigatória apenas na rejeição; comentário opcional na publicação; criação automática de candidata sem pessoa executora.
- Modelo conceitual alinhado à revisão humana obrigatória, com inclusão inicial de serviço registrada como questão em aberto.
- Referência ao estado atual do repositório atualizada na especificação.

## [0.6.0] - 2026-10-03

### Adicionado

- Proposta de modelo lógico de publicação: versões, contas internas, revisão, transições, eventos e aviso de possível desatualização.
- Tarefa 1 do plano iniciada e encaminhada para validação da equipe.

## [0.5.2] - 2026-10-03

### Alterado

- Política de publicação detalhada com papel `REVISOR_DE_CONTEUDO`, texto de aviso de indisponibilidade e regra de justificativa para rejeições.

## [0.5.1] - 2026-10-03

### Alterado

- Política de publicação marcada como aprovada pela equipe.
- ADR-004 registrado: publicação com revisão humana autorizada.
- Plano e tarefas de consolidação arquitetural registrados antes da implementação.

## [0.5.0] - 2026-10-03

### Adicionado

- Especificação proposta da política de publicação do catálogo.
- Estados de versão, revisão humana autorizada, separação entre revisão de conteúdo e código, e tratamento de fonte indisponível.

## [0.4.2] - 2026-10-03

### Adicionado

- Manual de Desenvolvimento do InformAju registrado como entrega obrigatória antes do início da implementação pela equipe.

## [0.4.1] - 2026-10-03

### Corrigido

- Registrada a definição de arquitetura como prioridade atual da consolidação, com a política de publicação do catálogo como próximo tópico.

## [0.4.0] - 2026-10-03

### Adicionado

- Acordo de trabalho com IA e pacote de contexto compartilhável para a equipe.
- Ordem de precedência, limites de atuação, pacotes de contexto e fluxo de registro de sessões.
- Roteamento inicial das skills de engenharia por etapa de desenvolvimento.

## [0.3.0] - 2026-10-02

### Adicionado

- Catálogo separado de restrições de negócio e de restrições técnicas/de entrega.
- Critério de verificação para decisões futuras de produto, arquitetura e IA.

## [0.2.0] - 2026-10-02

### Adicionado

- Primeiro conjunto explícito de regras de negócio do catálogo, da IA e da atualização automatizada.
- Requisitos iniciais de acessibilidade, desempenho, confiabilidade, segurança, privacidade, rastreabilidade, observabilidade e manutenção.
- Pontos de validação para a política de publicação e a evolução do modelo de domínio.

## [0.1.0] - 2026-10-02

### Adicionado

- Primeiro modelo conceitual do domínio do InformAju.
- Separação entre catálogo público e pipeline de atualização.
- Entidades iniciais para serviço, versões, fontes, coletas, mudanças e publicação.

### Decisões incorporadas

- Catálogo regional validado para Aracaju.
- Atualização orientada a eventos a partir de fontes oficiais.
- Monólito modular com pipeline assíncrona.

### Fora de escopo nesta versão

- Campos físicos do PostgreSQL, índices e migrations.
- Autenticação, perfis de usuário e permissões detalhadas.
- Escolha de tecnologia de fila, cache ou provedor de IA.
- Integração específica com cada fonte externa.
