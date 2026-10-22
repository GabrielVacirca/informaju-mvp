# Arquitetura do InformAju

Esta pasta reúne os documentos de arquitetura do projeto.

**Retomada — 20/10/2026:** CRAS priorizado no ADR-026; pesquisa em `PESQUISA-PRIMEIRO-CONECTOR-CRAS.md` v0.1.0 e escolhas técnicas v0.4.2. Próximo passo documental: especificar conector, mantendo coleta/reuso e confirmação local pendentes. Proposta da fila v0.1.0 continua não aprovada. Handoff: `../../tasks/HANDOFF-2026-10-20.md` v0.1.0. Indicações anteriores de conector pendente referem-se ao bloco anterior, não revogam a priorização.

## Política de versionamento documental

- Cada documento possui versão, status e data de atualização no início.
- Alterações de conteúdo, relações, decisões ou escopo exigem aumento de versão e registro no `CHANGELOG.md`.
- O Git é o histórico técnico autoritativo; este changelog e as versões documentais indicam marcos de leitura e aprovação.

## Documentos

- `MODELO-DE-DOMINIO.md`: entidades e relações de negócio do InformAju.
- `MODELO-LOGICO-DE-PUBLICACAO.md`: modelo aprovado de entidades, estados, autorização, integridade e auditoria da publicação (v1.2.0), incluindo cardinalidade evento/serviços e salvaguardas do ADR-020.
- `ESPEC-POLITICA-DE-PUBLICACAO.md`: política aprovada de estados, revisão humana e publicação do catálogo.
- `PROPOSTA-TRIAGEM-REVISAO.md`: regra aprovada de alocação da revisão e detalhes técnicos de triagem ainda em proposta.
- `PROPOSTA-AUTORIZACAO-AUDITORIA.md`: especificação aprovada de acesso, credenciais, sessão, correção e auditoria da Tarefa 2; nome histórico do arquivo preservado.
- `PROPOSTA-AVISO-DESATUALIZACAO.md`: especificação aprovada do aviso quando uma fonte fica indisponível (v1.0.0); nome histórico do arquivo preservado. Prazo para aviso diferente por tempo sem verificação foi adiado.
- `CHECKPOINT-MODELO-GOVERNANCA.md`: checkpoint v1.0.0 encerrado por Gabriel, decidindo pela equipe; redações históricas alinhadas e pendências preservadas. Não equivale ao checkpoint de arquitetura de referência.
- `PROPOSTA-MAPA-DE-MODULOS.md`: mapa v1.0.2 de capacidades e dependências aprovado por Gabriel, decidindo pela equipe, na Tarefa 4 (ADR-018), com revisão de edição própria definida no ADR-019; sem validação coletiva adicional pendente para esses documentos e com nome histórico preservado. Não libera implementação.
- `CHANGELOG.md`: histórico das versões da documentação de arquitetura.
- `PROPOSTA-PRIMEIRO-CORTE-VERTICAL.md`: especificação funcional v1.0.0 da Tarefa 5 (pesquisa, detalhes e fonte oficial), aprovada por Gabriel, decidindo pela equipe; nome histórico preservado. Não retira IA das ondas do MVP nem antecipa contratos ou implementação.
- `PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md`: contratos v1.0.0 da Tarefa 6, após aprovação explícita da v0.3.1 por Gabriel (ADR-021), mantendo pendências; nome histórico preservado. Aprovação documental, não teste/implementação ou escolha de banco/fila.
- `REVISAO-CONTRATOS-PRIMEIRO-CORTE.md`: reconciliação v0.2.2 dos três ciclos documentais, com registro de aprovação humana posterior; não afirma nova revisão independente ou testes de runtime. Sem quarto ciclo automático.
- `CHECKPOINT-ARQUITETURA-DE-REFERENCIA.md`: checkpoint v1.0.0 de encerramento documental da Fase 2, aprovado expressamente por Gabriel; consolida artefatos/fluxos e mantém pendências/gates. Permite seguir à Tarefa 7, não implementar.
- `ESCOLHAS-TECNICAS-MVP.md`: registro parcial v0.4.1 da Tarefa 7; decisões dos ADR-022 a 025 preservadas e proposta técnica da fila v0.1.0 disponível, sem aprovação de parâmetros/schema/recuperação por inferência. Sem implementação ou teste de runtime afirmados.
- `PROPOSTA-PROCESSAMENTO-DURAVEL.md`: pacote técnico v0.1.0 da fila, ainda NÃO aprovado; estados, reservas/retomada, geração, confirmação transacional, retries/pausas, parâmetros iniciais e PD-01 a PD-12. Não entrega coletor, schema ou autorização de implementação.

## Convenção de versões

- `0.x`: modelo em descoberta e consolidação.
- `1.0`: modelo aprovado para iniciar a implementação.
- `1.x`: evolução compatível com o modelo aprovado.
- `2.0+`: alteração estrutural incompatível ou mudança relevante de escopo.
