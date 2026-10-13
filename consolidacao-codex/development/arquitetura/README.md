# Arquitetura do InformAju

Esta pasta reúne os documentos de arquitetura do projeto.

## Política de versionamento documental

- Cada documento possui versão, status e data de atualização no início.
- Alterações de conteúdo, relações, decisões ou escopo exigem aumento de versão e registro no `CHANGELOG.md`.
- O Git é o histórico técnico autoritativo; este changelog e as versões documentais indicam marcos de leitura e aprovação.

## Documentos

- `MODELO-DE-DOMINIO.md`: entidades e relações de negócio do InformAju.
- `MODELO-LOGICO-DE-PUBLICACAO.md`: modelo aprovado de entidades, estados, autorização, integridade e auditoria da publicação (v1.1.0).
- `ESPEC-POLITICA-DE-PUBLICACAO.md`: política aprovada de estados, revisão humana e publicação do catálogo.
- `PROPOSTA-TRIAGEM-REVISAO.md`: regra aprovada de alocação da revisão e detalhes técnicos de triagem ainda em proposta.
- `PROPOSTA-AUTORIZACAO-AUDITORIA.md`: especificação aprovada de acesso, credenciais, sessão, correção e auditoria da Tarefa 2; nome histórico do arquivo preservado.
- `PROPOSTA-AVISO-DESATUALIZACAO.md`: especificação aprovada do aviso quando uma fonte fica indisponível (v1.0.0); nome histórico do arquivo preservado. Prazo para aviso diferente por tempo sem verificação foi adiado.
- `CHECKPOINT-MODELO-GOVERNANCA.md`: conferência documental da Fase 1, com divergências históricas identificadas e aprovação coletiva ainda pendente.
- `PROPOSTA-MAPA-DE-MODULOS.md`: mapa proposto de capacidades e dependências do monólito para validação na Tarefa 4; não é um ADR aprovado.
- `CHANGELOG.md`: histórico das versões da documentação de arquitetura.

## Convenção de versões

- `0.x`: modelo em descoberta e consolidação.
- `1.0`: modelo aprovado para iniciar a implementação.
- `1.x`: evolução compatível com o modelo aprovado.
- `2.0+`: alteração estrutural incompatível ou mudança relevante de escopo.
