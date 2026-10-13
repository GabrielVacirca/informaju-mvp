# Proposta: Autorização e Auditoria de Conteúdo no MVP

**Versão:** 0.6.5
**Status:** papéis e responsáveis do MVP aprovados; controles detalhados em proposta
**Atualizado em:** 13/10/2026
**Base:** ADR-004 a ADR-015 e modelo lógico de publicação 1.0.6.

## Limites de confiança

A interface administrativa, as chamadas à API, as coletas de fontes e as respostas da IA são entradas distintas. Uma tela que esconde o botão de publicar não concede segurança: o backend precisa conferir a identidade e a permissão em cada operação protegida.

O conteúdo público, as credenciais internas e o histórico de decisões são os dados que precisam de proteção. As ações críticas são conceder ou revogar papéis de conteúdo, corrigir candidata e publicar ou rejeitar uma versão candidata.

## Regra já aprovada

- Gabriel, como Product Owner, concede e revoga `REVISOR_DE_CONTEUDO` para contas internas do MVP.
- Gabriel também pode revisar, publicar ou rejeitar conteúdo durante a fase inicial do MVP. Sua permissão de revisão é temporária, sem data de expiração automática definida.
- No início do MVP, Gabriel é a única conta humana autorizada a decidir publicações e rejeições de conteúdo. Nenhuma outra conta recebe `REVISOR_DE_CONTEUDO` por padrão.
- Só uma conta interna ativa e autorizada pode publicar ou rejeitar conteúdo.
- Uma nova versão pública sempre exige decisão humana; agente de IA e automação não recebem permissão de publicar.
- A conta interna usa login próprio do InformAju; revisão e decisão de conteúdo acontecem em uma área interna da aplicação, sem edição operacional de arquivos no GitHub.
- A área interna contempla encaminhamento para correção especializada, aprovação e rejeição de candidatas. A correção não concede ao stakeholder poder de publicação (ADR-009).
- A correção no MVP cabe a integrante autorizado da equipe, por conta interna com acesso restrito. Não haverá conta de stakeholder externo nem papel permanente por domínio de serviço.
- Gabriel é o único `ADMIN_DE_CONTEUDO` inicial. Ele concede e revoga `EDITOR_DE_CANDIDATA` e `REVISOR_DE_CONTEUDO` para contas internas; apenas ele possui o segundo papel no início do MVP.
- Os papéis podem coexistir na mesma conta, mas nenhum herda automaticamente as capacidades do outro. O administrador de conteúdo não é administrador geral do produto.
- Qualquer conta ativa com `EDITOR_DE_CANDIDATA` pode corrigir qualquer candidata da fila; não há atribuição obrigatória por candidata (ADR-011).
- Cada correção salva exige referência à fonte oficial comprobatória, que pode ser uma fonte existente da candidata se sustentar o ajuste (ADR-012).
- O comentário textual do editor é opcional em cada correção; não se confunde com a justificativa obrigatória de rejeição (ADR-013).
- A área interna de administração, correção e decisão de conteúdo fica apenas na aplicação Web no MVP; não será implementada no Mobile (ADR-014).
- Novas contas internas só podem entrar por convite de Gabriel; não há cadastro público nem autoatribuição de papéis (ADR-015).

Gerir acessos, corrigir candidatas e revisar conteúdo são capacidades independentes. Quando Gabriel deixar de atuar como revisor, sua permissão de gestão permanece. Outros revisores poderão ser autorizados explicitamente por ele no futuro.

## Controles propostos para implementação

1. A API identifica quem fez o pedido e confere a permissão atual em toda ação de revisão, publicação, rejeição, concessão ou revogação. A interface não é a fonte de autoridade.
2. Ao conceder ou revogar o papel, registrar quem executou, quem foi afetado, qual permissão mudou e quando. Não apagar registros de decisões tomadas antes de uma revogação.
3. Publicação e rejeição registram o revisor, a versão, a data, a decisão e a fonte usada. Rejeição exige justificativa; publicação permite comentário opcional.
4. Uma revogação impede novas decisões a partir da próxima operação protegida, inclusive se a pessoa ainda estiver com uma sessão aberta.
5. Tentativas negadas de executar ações protegidas ficam registradas para diagnóstico, sem armazenar credenciais ou conteúdo sensível desnecessário no log.
6. Se Gabriel estiver indisponível, a equipe define uma substituição de responsabilidade em decisão posterior; nenhuma conta recebe gestão de acesso por inferência.
7. Representar separadamente `ADMIN_DE_CONTEUDO`, `EDITOR_DE_CANDIDATA` e `REVISOR_DE_CONTEUDO`. O campo único `USUARIO_INTERNO.papel` no modelo lógico aprovado precisa ser refinado antes de escolher o esquema físico; administrar ou corrigir não autoriza publicar.
8. O login próprio deverá proteger credenciais, limitar tentativas abusivas e manter sessões controladas. A escolha técnica de armazenamento de senha, recuperação e duração de sessão será especificada antes de implementar.
9. Separar a capacidade de corrigir candidatas da de publicar/rejeitar. Antes de salvar edição pela interface, conferir a autorização no backend e a presença de fonte oficial vinculada à correção; registrar autor, data, campos anteriores e novos e fonte utilizada. Guardar comentário textual quando fornecido, sem exigi-lo. A forma de guardar o histórico de edições ainda precisa ser modelada.
10. Na decisão final, apresentar a Gabriel uma lista curta: fonte oficial acessível, correspondência entre campos corrigidos e evidência, registro da confirmação especializada quando exigida e ausência de dúvida relevante. Em caso de dúvida, manter a candidata pendente; não tratar a confirmação do stakeholder como publicação automática.

## Cenários para verificar quando houver código

| Cenário | Resultado esperado |
|---|---|
| Pessoa sem papel de revisor tenta publicar por chamada direta à API | Pedido recusado; candidata e versão pública não mudam. |
| Gabriel concede papel a integrante da equipe | A nova permissão passa a valer e a concessão fica registrada. |
| Gabriel revoga papel enquanto há sessão aberta | Novas decisões são recusadas; decisões anteriores permanecem auditáveis. |
| Revisor autorizado rejeita candidata | Rejeição só conclui com justificativa e identificação do revisor. |
| Agente de IA tenta publicar | Operação recusada; o agente não recebe identidade com esse poder. |
| Gabriel deixa de revisar, mas continua PO | Sua permissão de revisão é revogada por decisão explícita; a gestão de revisores continua disponível e o histórico de publicações anteriores permanece. |
| Stakeholder corrige candidata sem permissão de publicação | Correção e evidência são registradas; versão pública não muda e a decisão final continua com Gabriel. |
| Pessoa sem permissão tenta corrigir candidata pela API | Operação recusada; candidata e histórico não mudam. |
| Editor autorizado corrige candidata sem atribuição individual | Correção permitida, com identificação do editor e evidência; conteúdo público permanece igual. |
| Editor tenta salvar correção sem fonte oficial vinculada | Salvamento recusado; candidata e conteúdo público não mudam. |
| Editor salva correção com fonte oficial, mas sem comentário textual | Salvamento permitido; a fonte e o antes/depois continuam auditáveis. |
| Editor tenta conceder papel a outra conta ou publicar | Ambas as operações são recusadas; nenhum acesso ou versão pública muda. |
| Gabriel revoga `EDITOR_DE_CANDIDATA` durante sessão aberta | Nova correção é recusada; correções anteriores continuam auditáveis. |
| Pessoa tenta cadastrar conta interna sem convite | Operação recusada; nenhum papel é concedido. |
| Gabriel encontra contradição entre correção e fonte | Publicação não ocorre; candidata permanece pendente de esclarecimento. |

## Detalhes técnicos ainda não escolhidos

- detalhes de credenciais, sessão e recuperação de acesso do login próprio;
- entrega, validade, ativação e revogação de convites, além do provisionamento inicial da conta de Gabriel;
- representação de permissões e concessões no banco;
- eventual substituto do Product Owner;
- formato da correção de candidata e histórico de edições no modelo lógico;
- interface para Gabriel conceder/revogar o papel já definido e controle de edições concorrentes da mesma candidata.

Esses pontos não alteram a responsabilidade aprovada no ADR-006. Serão definidos antes da implementação.
