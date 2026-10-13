# Checkpoint documental: Modelo e governança

**Versão:** 0.1.0
**Status:** conferência documental realizada; validação da equipe pendente
**Atualizado em:** 13/10/2026
**Escopo:** encerramento da Fase 1 do plano de consolidação, sem aprovar a arquitetura de referência da Fase 2.

| Critério do plano | Evidência documental | Situação |
|---|---|---|
| Distinguir versão, evento de mudança, revisão e pessoa autorizada | `MODELO-LOGICO-DE-PUBLICACAO.md` v1.1.0 separa `VERSAO_SERVICO`, `EVENTO_MUDANCA`, `REVISAO_CONTEUDO` e `USUARIO_INTERNO`/`CONCESSAO_PAPEL`. | Conferido no documento; confirmar entendimento com a equipe. |
| Impedir publicação automática | ADR-004, ADR-016 e regras de integridade do modelo exigem decisão humana autorizada até na primeira publicação. | Conferido nas decisões vigentes; confirmar com a equipe. |
| Aprovar ou registrar pendências | Tarefas 1 a 3 aprovadas por Gabriel; ADR-017 adia limiar em dias; triagem detalhada e escolhas de implantação continuam pendentes. | Aprovação coletiva não registrada; pendências identificadas, não resolvidas por inferência. |

## Divergências históricas a esclarecer na revisão

- O ADR-003 e `VALIDACAO-CATALOGO-INICIAL.md` ainda usam linguagem de “revisão por exceção”. Para **publicação de conteúdo no MVP**, prevalece o ADR-004 posterior: toda versão pública exige revisão humana. A triagem pode eliminar ruído sem criar candidata, mas não pode publicar automaticamente uma mudança relevante.
- `MODELO-DE-DOMINIO.md` cita PostgreSQL como exemplo, embora a escolha entre PostgreSQL, MySQL e MariaDB ainda esteja aberta pela restrição RT-04. Não interpretar o exemplo como decisão de tecnologia.

Essas divergências não alteram os ADRs aprovados. Antes de marcar o checkpoint como concluído pela equipe, alinhar a redação dos documentos antigos e registrar a revisão com os integrantes. Enquanto isso, a Tarefa 4 pode ser desenhada **como proposta**, sem tratar seus limites como decisão aprovada.

## Resultado esperado da reunião curta

1. A equipe explica o fluxo `fonte → evento → candidata → decisão humana → versão publicada` e confirma que busca/IA leem somente a publicada.
2. Confirma a separação entre revisor de conteúdo e agente de code review.
3. Aceita o limiar em dias como decisão adiada, sem bloquear o aviso de falha aprovado.
4. Registra eventuais objeções e a aprovação coletiva; somente então marcar as caixas do checkpoint em `tasks/plan.md` e `tasks/todo.md`.
