# Arquitetura do InformAju

Esta pasta reúne os documentos de arquitetura do projeto.

## Política de versionamento documental

- Cada documento possui versão, status e data de atualização no início.
- Alterações de conteúdo, relações, decisões ou escopo exigem aumento de versão e registro no `CHANGELOG.md`.
- Enquanto o repositório Git do produto não estiver inicializado, este changelog preserva a trilha de decisões localmente.
- Quando o repositório for iniciado, o Git será o histórico técnico autoritativo; as versões documentais continuarão indicando marcos de leitura e aprovação.

## Documentos

- `MODELO-DE-DOMINIO.md`: entidades e relações de negócio do InformAju.
- `MODELO-LOGICO-DE-PUBLICACAO.md`: proposta de entidades, estados, integridade e auditoria da publicação.
- `ESPEC-POLITICA-DE-PUBLICACAO.md`: proposta de estados, revisão humana e publicação do catálogo.
- `CHANGELOG.md`: histórico das versões da documentação de arquitetura.

## Convenção de versões

- `0.x`: modelo em descoberta e consolidação.
- `1.0`: modelo aprovado para iniciar a implementação.
- `1.x`: evolução compatível com o modelo aprovado.
- `2.0+`: alteração estrutural incompatível ou mudança relevante de escopo.
