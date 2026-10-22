# Checkpoint documental: Modelo e governança

**Versão:** 1.0.0
**Status:** encerramento aprovado por Gabriel, decidindo pela equipe, em 13/10/2026
**Atualizado em:** 13/10/2026
**Escopo:** encerramento da Fase 1 do plano de consolidação, sem aprovar a arquitetura de referência da Fase 2.

| Critério do plano | Evidência documental | Situação |
|---|---|---|
| Distinguir versão, evento de mudança, revisão e pessoa autorizada | `MODELO-LOGICO-DE-PUBLICACAO.md` v1.1.0 separa `VERSAO_SERVICO`, `EVENTO_MUDANCA`, `REVISAO_CONTEUDO` e `USUARIO_INTERNO`/`CONCESSAO_PAPEL`. | Conferido documentalmente e aceito no encerramento aprovado por Gabriel pela equipe. |
| Impedir publicação automática | ADR-004, ADR-016 e regras de integridade do modelo exigem decisão humana autorizada até na primeira publicação. | Conferido nas decisões vigentes e aceito no encerramento. Não é evidência de teste de software. |
| Aprovar ou registrar pendências | Tarefas 1 a 3 aprovadas; ADR-017 adia limiar em dias; triagem detalhada e escolhas de implantação continuam pendentes. | Gabriel aprovou o encerramento pela equipe, mantendo essas pendências explícitas. |

## Divergências históricas alinhadas

- O ADR-003 mantém a linguagem histórica de “governança por exceção”, com nota de evolução que explicita a precedência do ADR-004. `VALIDACAO-CATALOGO-INICIAL.md` foi alinhado: toda publicação, inclusive a primeira, exige revisão humana. Filtrar ruído técnico não autoriza publicação automática; seus critérios detalhados continuam pendentes.
- `MODELO-DE-DOMINIO.md` v0.1.3 passa a mencionar banco relacional sem pressupor PostgreSQL. A escolha entre PostgreSQL, MySQL e MariaDB continua aberta pela restrição RT-04.

Esses alinhamentos não substituem decisões aprovadas nem aprovam novos serviços, conectores ou tecnologias. O mapa de módulos e os ADR-018/019 já foram aprovados por Gabriel, decidindo pela equipe; Tarefa 4 concluída no nível de arquitetura.

## Registro de aprovação e limites

Após esclarecer que decide pela equipe, Gabriel respondeu “vamos” à pergunta explícita sobre aprovar também o encerramento deste checkpoint, mantendo triagem detalhada e tecnologias como pendências. O encerramento foi aprovado em 13/10/2026 por essa confirmação humana. Não foi registrada uma reunião com os integrantes, nem se afirma que todos explicaram o fluxo ou que ocorreu revisão independente.

O encerramento preserva o fluxo `fonte → evento → candidata → decisão humana → versão publicada`, a leitura somente da publicada por busca/IA e a separação entre revisão de conteúdo e code review. O limiar em dias continua adiado por falta de dados.

**Próxima etapa:** Tarefa 5 — especificar pesquisa, detalhes e consulta à fonte oficial. Tarefa 6, tecnologias e checkpoint de arquitetura de referência continuam pendentes. Este checkpoint não libera implementação de software.
