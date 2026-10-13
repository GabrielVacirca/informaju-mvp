# Proposta: Autorização e Auditoria de Conteúdo no MVP

**Versão:** 0.7.0
**Status:** papéis e responsáveis do MVP aprovados; pacote técnico abaixo proposto para validação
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

## Pacote técnico para validação da Tarefa 2 — ainda não aprovado

As escolhas a seguir tornam implementáveis as regras já aprovadas sem pressupor serviço de identidade externo ou microserviços. São propostas, não alterações do modelo lógico aprovado. Após validação, serão registradas em ADR e incorporadas à extensão do modelo lógico antes de qualquer migração de banco.

### 1. Entrada e recuperação da conta interna

- A conta interna usa e-mail individual e senha própria. Não existe cadastro público, conta compartilhada ou permissão inicial implícita.
- Gabriel convida pela área Web: informa e-mail e, quando cabível, os papéis `EDITOR_DE_CANDIDATA` e/ou `REVISOR_DE_CONTEUDO`, confirma a ação, e o sistema envia um link de uso único com expiração de 24 horas. Um novo convite invalida o anterior; revogação ou expiração impede ativação. Os papéis só se tornam utilizáveis após a ativação. Nenhum convite concede `ADMIN_DE_CONTEUDO` no MVP.
- A pessoa abre o link, define sua senha e ativa a conta. Tokens de convite e recuperação são aleatórios, armazenados apenas como hash e jamais exibidos novamente ou registrados em log. O e-mail serve para entrega; o provedor ainda será escolhido na etapa de infraestrutura.
- A primeira conta de Gabriel é criada por procedimento de implantação restrito e auditável, com senha definida por ele; nunca por credencial padrão no código. Se o e-mail não estiver operacional, convites e recuperação ficam indisponíveis — não se habilita cadastro público como atalho.
- Recuperação de senha usa link de uso único, validade de 30 minutos, resposta indistinguível para e-mail conhecido ou desconhecido e limitação de tentativas. Ao concluir, invalida sessões anteriores. Recuperação não cria nem altera papéis.
- Senhas são armazenadas com algoritmo de hash adaptativo suportado pelo componente de segurança do backend, nunca em texto puro ou criptografia reversível. Parâmetros concretos serão fixados e testados na escolha da versão de Spring Security.

### 2. Sessão e autorização

- O backend usa sessão autenticada mantida no servidor e cookie `Secure`, `HttpOnly` e `SameSite` apropriado ao fluxo Web. HTTPS é obrigatório fora do desenvolvimento local. Requisições que alteram estado exigem proteção CSRF; logout invalida a sessão no servidor.
- Proposta de expiração: 30 minutos de inatividade e 8 horas de duração máxima da sessão. A expiração é aplicada no servidor; a interface apenas a comunica.
- Cada operação protegida verifica conta ativa e papéis atuais no backend. Concessão/revogação passa a valer na operação seguinte, mesmo em sessão aberta. Não se confia em papel armazenado apenas no navegador ou congelado no login.
- A conta de IA/automação não recebe nenhum destes papéis; a API pública só lê versões publicadas. Negação é o padrão quando falta identidade ou papel.

| Operação Web interna | `ADMIN_DE_CONTEUDO` | `EDITOR_DE_CANDIDATA` | `REVISOR_DE_CONTEUDO` |
|---|---:|---:|---:|
| Convidar, desativar conta e conceder/revogar papéis | Sim | Não | Não |
| Consultar fila e detalhes de candidatas | Sim | Sim | Sim |
| Corrigir candidata e vincular fonte oficial | Não | Sim | Não |
| Publicar ou rejeitar candidata | Não | Não | Sim |

Os papéis são cumulativos *somente quando concedidos separadamente*. Assim, Gabriel poderá administrar e revisar porque terá ambos, não porque `ADMIN_DE_CONTEUDO` herda a revisão. A desativação de uma conta bloqueia toda operação protegida e não apaga o histórico anterior.

### 3. Dados e trilha de decisão

- Refinar `USUARIO_INTERNO.papel` para uma relação de concessões de múltiplos papéis, com papel, titular, concedente, data de concessão e eventual revogação. Convite e estado da conta ficam separados dos papéis. O esquema físico exato virá na etapa de modelagem física.
- Cada correção gera registro imutável de autoria, data, candidata, revisão anterior e nova, campos alterados (antes/depois), fonte oficial vinculada e comentário opcional. O conteúdo publicado não é sobrescrito pela correção.
- Cada decisão de publicação/rejeição preserva revisor, data, revisão exata decidida, fonte consultada e resultado. Rejeição exige justificativa; publicação permite comentário opcional. Publicação promove apenas a revisão aprovada, de modo transacional; não promove uma revisão alterada enquanto o revisor decide.
- Concessão/revogação de papéis, convite, ativação, desativação, recuperação concluída e tentativas negadas de operações críticas geram eventos de auditoria. Registrar ator, alvo, ação, momento e resultado, sem senhas, tokens ou dados desnecessários. Histórico de conteúdo e eventos de segurança podem ter armazenamento diferente, mas ambos devem ser consultáveis por quem tiver permissão adequada.
- A área Web oferece a Gabriel tela para convidar, listar contas e papéis, conceder/revogar e desativar; ao revisor, fila, diferenças entre revisões, evidência/fonte e decisão; ao editor, edição de candidata, fonte e histórico. A interface não substitui a autorização da API.

### 4. Edições simultâneas e falhas

- A candidata tem número de revisão. Ao salvar, o editor informa a revisão que leu; se outro editor já a alterou, o salvamento é recusado com conflito e apresentação das diferenças. Não há sobrescrita silenciosa.
- Se a fonte oficial obrigatória faltar, estiver inacessível ou não sustentar o campo corrigido, a edição não segue para aprovação. A confirmação especializada necessária em caso sensível/ambíguo continua sendo uma decisão humana conforme ADR-005.
- Convite, concessão/revogação, correção e decisão são operações transacionais: falha de gravação não deixa papel ativo sem auditoria nem publicação parcial. Falha no envio do e-mail deixa o convite pendente/revogável e exige reenvio controlado; não concede acesso por si só.

### Critérios de aceite adicionais (a verificar por testes de API e interface)

1. Convite válido é ativado uma vez; expirado, revogado ou reutilizado não cria acesso. Ninguém se cadastra sem convite.
2. Recuperação de senha não revela existência da conta nem modifica papéis; sessões antigas deixam de funcionar.
3. Cada papel só executa sua coluna de ações, inclusive por chamada direta à API; papéis coexistem sem herança implícita.
4. Revogação/desativação impede a próxima ação protegida em sessão aberta; eventos anteriores continuam atribuídos ao autor original.
5. Correção sem fonte oficial é recusada; comentário vazio é aceito; edição concorrente não sobrescreve revisão nova.
6. Publicação/rejeição sempre atribuem pessoa, momento e revisão; rejeição sem justificativa falha; revisão modificada depois de aberta não é publicada por engano.
7. A versão pública permanece inalterada durante correção e rejeição; IA e automação não obtêm autorização de publicar.
8. Logs e histórico não expõem senha, token ou cookie de sessão.

### Fora do escopo e decisões residuais

Ficam fora deste MVP: cadastro público, login por GitHub/SSO, operação interna no Mobile, publicação automática e atribuição obrigatória de candidata por editor. Ainda serão definidos na escolha tecnológica/implantação: provedor de e-mail, banco relacional específico, parâmetros concretos do hash, retenção e acesso aos logs de auditoria, proteção adicional da conta administrativa (por exemplo, MFA) e procedimento formal para eventual substituto de Gabriel. Essas decisões não autorizam relaxar os controles acima nem criam um segundo administrador automaticamente. Os tempos de convite, recuperação e sessão propostos aqui também podem ser ajustados por Gabriel na validação deste pacote.

### Referências para a proposta técnica

- [OWASP — Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html): negar por padrão e verificar acesso em cada requisição.
- [OWASP — Forgot Password Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html): tokens de uso único, expiração, resposta genérica e controle de abuso.
- [OWASP — Logging Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html): trilha de ações administrativas e cuidado com dados sensíveis.
- [Spring Security — Session Management](https://docs.spring.io/spring-security/reference/servlet/authentication/session-management.html), [CSRF](https://docs.spring.io/spring-security/reference/servlet/exploits/csrf.html) e [Password Storage](https://docs.spring.io/spring-security/reference/features/authentication/password-storage.html): mecanismos disponíveis para implementar os controles no backend exigido pelo edital.
