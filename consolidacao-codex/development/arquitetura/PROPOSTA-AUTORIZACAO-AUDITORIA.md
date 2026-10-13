# Proposta: Autorização e Auditoria de Conteúdo no MVP

**Versão:** 0.4.0
**Status:** responsabilidades e login próprio aprovados; controles detalhados em proposta
**Atualizado em:** 13/10/2026
**Base:** ADR-004, ADR-005, ADR-006, ADR-007, ADR-008 e modelo lógico de publicação 1.0.2.

## Limites de confiança

A interface administrativa, as chamadas à API, as coletas de fontes e as respostas da IA são entradas distintas. Uma tela que esconde o botão de publicar não concede segurança: o backend precisa conferir a identidade e a permissão em cada operação protegida.

O conteúdo público, as credenciais internas e o histórico de decisões são os dados que precisam de proteção. As ações críticas são conceder ou revogar o papel de revisor e publicar ou rejeitar uma versão candidata.

## Regra já aprovada

- Gabriel, como Product Owner, concede e revoga `REVISOR_DE_CONTEUDO` para contas internas do MVP.
- Gabriel também pode revisar, publicar ou rejeitar conteúdo durante a fase inicial do MVP. Sua permissão de revisão é temporária, sem data de expiração automática definida.
- No início do MVP, Gabriel é a única conta humana autorizada a decidir publicações e rejeições de conteúdo. Nenhuma outra conta recebe `REVISOR_DE_CONTEUDO` por padrão.
- Só uma conta interna ativa e autorizada pode publicar ou rejeitar conteúdo.
- Uma nova versão pública sempre exige decisão humana; agente de IA e automação não recebem permissão de publicar.
- A conta interna usa login próprio do InformAju; revisão e decisão de conteúdo acontecem em uma área interna da aplicação, sem edição operacional de arquivos no GitHub.

Gerir revisores e revisar conteúdo são capacidades independentes. Quando Gabriel deixar de atuar como revisor, sua permissão de gestão permanece. Outros revisores poderão ser autorizados explicitamente por ele no futuro.

## Controles propostos para implementação

1. A API identifica quem fez o pedido e confere a permissão atual em toda ação de revisão, publicação, rejeição, concessão ou revogação. A interface não é a fonte de autoridade.
2. Ao conceder ou revogar o papel, registrar quem executou, quem foi afetado, qual permissão mudou e quando. Não apagar registros de decisões tomadas antes de uma revogação.
3. Publicação e rejeição registram o revisor, a versão, a data, a decisão e a fonte usada. Rejeição exige justificativa; publicação permite comentário opcional.
4. Uma revogação impede novas decisões a partir da próxima operação protegida, inclusive se a pessoa ainda estiver com uma sessão aberta.
5. Tentativas negadas de executar ações protegidas ficam registradas para diagnóstico, sem armazenar credenciais ou conteúdo sensível desnecessário no log.
6. Se Gabriel estiver indisponível, a equipe define uma substituição de responsabilidade em decisão posterior; nenhuma conta recebe gestão de acesso por inferência.
7. Representar separadamente as permissões de `GERIR_REVISORES` e `REVISOR_DE_CONTEUDO`. O campo único `USUARIO_INTERNO.papel` no modelo lógico aprovado precisa ser refinado antes de escolher o esquema físico, pois Gabriel poderá ter ambas as capacidades.
8. O login próprio deverá proteger credenciais, limitar tentativas abusivas e manter sessões controladas. A escolha técnica de armazenamento de senha, recuperação e duração de sessão será especificada antes de implementar.

## Cenários para verificar quando houver código

| Cenário | Resultado esperado |
|---|---|
| Pessoa sem papel de revisor tenta publicar por chamada direta à API | Pedido recusado; candidata e versão pública não mudam. |
| Gabriel concede papel a integrante da equipe | A nova permissão passa a valer e a concessão fica registrada. |
| Gabriel revoga papel enquanto há sessão aberta | Novas decisões são recusadas; decisões anteriores permanecem auditáveis. |
| Revisor autorizado rejeita candidata | Rejeição só conclui com justificativa e identificação do revisor. |
| Agente de IA tenta publicar | Operação recusada; o agente não recebe identidade com esse poder. |
| Gabriel deixa de revisar, mas continua PO | Sua permissão de revisão é revogada por decisão explícita; a gestão de revisores continua disponível e o histórico de publicações anteriores permanece. |

## Detalhes técnicos ainda não escolhidos

- detalhes de credenciais, sessão e recuperação de acesso do login próprio;
- representação de permissões e concessões no banco;
- eventual substituto do Product Owner;
- localização da área interna na Web, no Mobile ou em ambos;
- possibilidade de corrigir o texto de uma candidata na interface antes de aprová-la.

Esses pontos não alteram a responsabilidade aprovada no ADR-006. Serão definidos antes da implementação.
