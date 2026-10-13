# Plano de Consolidação Arquitetural: Governança de Publicação

**Versão:** 0.2.0
**Status:** Fase 1 aprovada por Gabriel; checkpoint de governança a revisar antes da Fase 2
**Atualizado em:** 13/10/2026
**Especificação de origem:** `development/arquitetura/ESPEC-POLITICA-DE-PUBLICACAO.md`

## Visão geral

Transformar a política de publicação aprovada em elementos claros de arquitetura: modelo lógico de dados, limite de autorização, responsabilidades dos módulos e primeiro corte vertical do catálogo. Este plano termina antes de criar código, banco ou interface.

## Decisões já aprovadas

- Toda versão de serviço exige revisão humana autorizada antes da publicação.
- Catálogo público, busca e IA usam exclusivamente versão publicada.
- A última versão continua disponível quando a fonte estiver indisponível, com aviso de possível desatualização.
- O agente especializado no GitHub revisa código; não aprova conteúdo público.

## Dependências

```text
política de publicação aprovada
        ↓
modelo lógico de versão, evento e autorização
        ↓
limites dos módulos do back-end
        ↓
contrato do primeiro corte vertical
        ↓
escolhas técnicas e setup do repositório
```

## Plano de trabalho

### Fase 1: Modelo lógico e governança

- [x] Tarefa 1 — Converter estados e transições em modelo lógico de dados.
- [x] Tarefa 2 — Definir a autorização mínima e a trilha de auditoria para revisão de conteúdo.
- [x] Tarefa 3 — Especificar o aviso público de possível desatualização.

### Checkpoint: Modelo e governança

- [ ] O modelo diferencia versão, evento de mudança, decisão de revisão e pessoa autorizada.
- [ ] Nenhuma regra permite publicação automática no MVP.
- [ ] A equipe aprovou as decisões abertas da especificação.

### Fase 2: Componentes e primeiro corte vertical

- [ ] Tarefa 4 — Delimitar módulos do monólito e responsabilidades entre catálogo, pipeline, IA e governança.
- [ ] Tarefa 5 — Especificar o primeiro corte vertical: pesquisar serviço, abrir detalhes e consultar fonte oficial.
- [ ] Tarefa 6 — Definir os contratos de dados necessários entre back-end, Web e Mobile para esse corte.

### Checkpoint: Arquitetura de referência

- [ ] O fluxo de uma mudança de fonte até a publicação está compreensível e rastreável.
- [ ] O primeiro corte vertical possui critérios de aceite e dependências claras.
- [ ] A equipe aprovou a arquitetura de referência antes de escolher detalhes de implementação.

### Fase 3: Preparação técnica

- [ ] Tarefa 7 — Escolher tecnologias ainda abertas: banco, framework Mobile, abordagem de IA e primeiro conector de fonte.
- [ ] Tarefa 8 — Preparar repositório, estrutura de projetos, ambiente, Git, testes e fluxo de revisão.
- [ ] Tarefa 9 — Elaborar o Manual de Desenvolvimento do InformAju antes do início da implementação pela equipe.

### Checkpoint: Pronto para desenvolver

- [ ] Repositório e ambiente definidos.
- [ ] Primeiro corte vertical planejado em tarefas implementáveis.
- [ ] Manual da equipe aprovado.

## Riscos e respostas

| Risco | Impacto | Resposta planejada |
|---|---|---|
| A autorização ficar vaga | Alto | Definir o mínimo no modelo lógico antes de desenhar qualquer tela administrativa. |
| Aviso de desatualização confundir o cidadão | Médio | Especificar texto e dados exibidos com linguagem simples antes da interface. |
| Misturar revisão de código com aprovação de conteúdo | Alto | Manter fluxos, permissões e evidências separados. |
| Volume de mudanças superar a capacidade de revisão | Alto | Filtrar mudanças técnicas, agrupar por serviço, priorizar por impacto e medir a fila em um piloto com poucas fontes. |
| Escolher tecnologia antes de fechar contratos | Médio | Adiar escolhas de biblioteca e infraestrutura até o modelo e os módulos estarem claros. |

## Decisões registradas após aprovação da especificação

- Contas internas com papel `REVISOR_DE_CONTEUDO` autorizam revisão e publicação.
- O aviso de possível desatualização exibe indisponibilidade da fonte, data disponível e orientação para confirmar no canal oficial.
- Rejeição exige justificativa; publicação preserva trilha automática de auditoria e comentário opcional.
- Um revisor autorizado pode concluir mudanças rotineiras com evidência clara; casos sensíveis ou ambíguos aguardam confirmação por pessoa com conhecimento do tema ou pelo órgão responsável (ADR-005).
- Gabriel, como PO, concede e revoga o papel `REVISOR_DE_CONTEUDO` nas contas internas do MVP (ADR-006).
- Gabriel também pode revisar e publicar temporariamente; as duas capacidades devem ser independentes para permitir revogar apenas a revisão (ADR-006).
- Na fase inicial, Gabriel é o único revisor humano de código e de conteúdo; a IA auxilia a análise do código, sem autoridade para publicar conteúdo (ADR-007).
- A revisão de conteúdo usa login próprio e área interna do InformAju; GitHub continua sendo o ambiente de revisão de código (ADR-008).
- A candidata pode ser corrigida por integrante da equipe com conta interna e papel restrito; Gabriel faz conferência final objetiva e decide a publicação no início do MVP (ADR-009).
- Gabriel é o único administrador inicial de conteúdo: concede e revoga os papéis de editor de candidata e revisor de conteúdo. Administrar, corrigir e publicar são capacidades independentes (ADR-010).
- Qualquer editor autorizado pode corrigir qualquer candidata da fila, sem atribuição individual obrigatória no MVP (ADR-011).
- Cada correção salva precisa de referência à fonte oficial que sustenta a mudança, para que a revisão final seja verificável (ADR-012).
- O comentário textual do editor é opcional, sem dispensar fonte e histórico; a rejeição continua exigindo justificativa (ADR-013).
- A área interna de administração, correção e decisão de conteúdo será Web somente no MVP; o Mobile não terá essas telas (ADR-014).
- Contas internas entram somente por convite de Gabriel; não há cadastro público (ADR-015).
- Login próprio, sessão no servidor, papéis verificados a cada operação, convite/recuperação, histórico e controle de revisão concorrente foram aprovados no ADR-016. A especificação é `PROPOSTA-AUTORIZACAO-AUDITORIA.md` v1.0.0 e o modelo lógico estendido é v1.1.0.
- O aviso por falha da fonte foi aprovado no ADR-017; não há limiar em dias para outro aviso por ausência prolongada de verificação, pois faltam dados para essa decisão.

## Próxima ação

Revisar o checkpoint de modelo e governança com a equipe e seguir para a Tarefa 4 (limites dos módulos do monólito). O prazo por dias sem verificação bem-sucedida foi adiado no ADR-017 por falta de dados; não bloqueia o aviso por falha. Classificação e fila de mudanças ainda exigem validação. Nenhuma implementação de software começa antes do checkpoint de arquitetura de referência.
