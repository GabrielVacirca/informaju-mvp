# Decisões de Arquitetura - InformAju

Este registro guarda decisões técnicas e de produto que orientam a implementação. Uma decisão aprovada só deve ser alterada com registro do motivo, impacto e nova aprovação da equipe.

## ADR-001 - Catálogo validado como fonte de dados do MVP

**Status:** aprovado

**Data:** 02/10/2026

### Contexto

O InformAju orienta pessoas com 50 anos ou mais sobre serviços locais e governamentais. O produto precisa apresentar informações compreensíveis, verificáveis e vinculadas a fontes oficiais. Uma busca livre na internet não oferece controle suficiente sobre atualização, procedência e consistência das respostas, especialmente no prazo do MVP.

### Decisão

O MVP usará um catálogo limitado e validado de serviços reais de Aracaju.

Cada serviço do catálogo terá, quando aplicável:

- nome e categoria;
- descrição em linguagem direta;
- órgão ou instituição responsável;
- requisitos e documentos;
- etapas e próximos passos;
- canais, locais, horários e forma de atendimento;
- URL ou referência da fonte oficial;
- data de atualização e origem da atualização.

A Inteligência Artificial poderá relacionar a necessidade descrita pela pessoa usuária a serviços do catálogo e simplificar a orientação. Ela não será usada para criar informações de serviço sem base no catálogo e nas fontes oficiais registradas.

### Consequências

**Benefícios**

- maior confiabilidade e rastreabilidade;
- possibilidade de exibir a fonte e a data de atualização;
- escopo viável para a primeira entrega;
- comportamento de IA mais controlado e testável;
- melhor aderência ao público 50+ e à política de governança já aprovada.

**Custos e limites assumidos**

- o MVP não cobre todos os serviços de Aracaju;
- a equipe precisa selecionar as fontes e as regras de validação iniciais;
- a expansão do catálogo depende de conectores automatizados e de uma rotina de governança, não de cadastro manual item a item.

### Impacto na próxima etapa

A arquitetura deverá incluir um modelo de dados para catálogo, fontes e atualização; uma API para Web e Mobile; e uma integração de IA que use apenas dados recuperados desse catálogo.

## ADR-003 - Pipeline automatizada de ingestão e governança de dados

**Status:** aprovado

**Data:** 02/10/2026

### Contexto

Um catálogo mantido por digitação manual pela equipe de desenvolvimento não escala e não é o modelo operacional desejado para o InformAju. Fontes oficiais podem oferecer APIs, dados estruturados, páginas de serviço ou documentos atualizados em ritmos diferentes.

### Decisão

O catálogo será alimentado por uma pipeline de dados automatizada. A equipe de desenvolvimento constrói a plataforma; ela não atua como cadastradora rotineira de cada serviço.

A pipeline terá estas etapas:

1. **Registro de fontes:** lista de órgãos, URLs, APIs e regras de uso aprovadas.
2. **Coleta automatizada:** conectores consultam APIs oficiais e demais interfaces permitidas em frequência definida por fonte.
3. **Normalização:** os dados coletados são convertidos para o modelo do InformAju: serviço, órgão, etapas, requisitos, canais, locais e fonte.
4. **Validação:** regras verificam estrutura, origem, links, campos obrigatórios, atualidade e diferenças em relação à versão publicada.
5. **Versionamento e publicação:** cada coleta produz uma versão candidata; o catálogo público usa apenas versões publicadas.
6. **Governança por exceção:** mudanças de alto impacto, fontes novas, falhas de validação ou alterações ambíguas são encaminhadas para revisão. A rotina não pressupõe reescrita manual de todo o catálogo.

Uma IA poderá apoiar extração, classificação e simplificação, mas não poderá inventar fonte, serviço, requisito ou atualização ausente.

### Consequências

**Benefícios**

- o catálogo pode crescer sem depender de digitação manual;
- atualizações repetitivas podem ser automatizadas;
- a origem e a versão de cada informação continuam auditáveis;
- mudanças em fontes oficiais podem ser comparadas antes de afetar respostas ao usuário.

**Limites assumidos**

- nem toda fonte pública terá uma API útil; conectores precisam respeitar interfaces e regras de uso de cada órgão;
- automação não é garantia de que toda informação está correta no instante em que muda; o produto deve exibir data de fonte e de última sincronização;
- a governança passa a ser uma função de qualidade e exceção, não de lançamento manual de dados.

## ADR-002 - Aracaju como recorte operacional do catálogo inicial

**Status:** aprovado

**Data:** 02/10/2026

### Contexto

O InformAju é uma solução regional. O público e a validação do MVP estão concentrados em Aracaju. Um catálogo genérico de serviços brasileiros não daria à pessoa usuária informações úteis sobre atendimento, órgãos e canais que ela encontra no seu cotidiano.

### Decisão

O catálogo inicial será curado para Aracaju.

Serviços estaduais e federais podem entrar quando tiverem atendimento, canal, exigência ou orientação relevante para pessoas em Aracaju. Cada registro deverá informar seu alcance administrativo e regional:

- municipal, estadual ou federal;
- Aracaju como cidade de atendimento ou público atendido;
- órgão responsável;
- canais locais ou digitais de atendimento, quando aplicáveis.

As fontes prioritárias serão canais oficiais da Prefeitura de Aracaju, do Governo de Sergipe, de órgãos estaduais e de órgãos federais que atendam o público local.

### Consequências

- A busca e a IA devem priorizar resultados aplicáveis a Aracaju.
- O modelo de dados precisa guardar local, município, órgão, canal e abrangência do serviço.
- Serviços de alcance nacional não entram apenas por serem conhecidos; precisam ter orientação útil e verificável para o contexto local.

## ADR-004 - Publicação com revisão humana autorizada

**Status:** aprovado

**Data:** 03/10/2026

### Contexto

O catálogo precisa ser atualizado a partir de fontes oficiais sem expor automaticamente ao cidadão uma alteração mal interpretada, ambígua ou inadequada ao contexto local. A equipe também utilizará agente especializado no GitHub para auxiliar revisão de código, mas revisão de software e validação de conteúdo público são responsabilidades diferentes.

### Decisão

No MVP, toda alteração de conteúdo de serviço será publicada somente após revisão humana de integrante autorizado. A pipeline automatizada cria versões candidatas; o catálogo público, a busca e a IA usam somente versões publicadas.

Essa autorização será concedida por contas internas da equipe com o papel `REVISOR_DE_CONTEUDO`. Rejeições exigem justificativa obrigatória; publicações registram automaticamente revisor, data, versão e fonte, com comentário opcional. Não haverá conta de cidadão apenas para revisão de conteúdo no MVP.

Uma indisponibilidade da fonte mantém a última versão publicada acessível, acompanhada do aviso “Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em [data]. Confirme as informações no canal oficial antes de seguir.” O agente de GitHub pode auxiliar a revisão de código enviado, mas não publica ou aprova conteúdo público em nome da equipe.

Os estados e as transições estão detalhados em `arquitetura/ESPEC-POLITICA-DE-PUBLICACAO.md`.

### Consequências

- maior controle e rastreabilidade sobre informações públicas;
- custo operacional de revisão humana para cada alteração do catálogo no MVP;
- separação explícita entre governança de conteúdo e qualidade do código;
- necessidade futura de mecanismo de autorização e de registro de decisões.
- A expansão para outras cidades será uma etapa posterior, não uma premissa do MVP.

## ADR-005 - Revisão proporcional à complexidade da mudança

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

Uma fonte pode alterar vários documentos ao mesmo tempo. Exigir uma pessoa especialista para confirmar toda correção simples tornaria a revisão humana do catálogo difícil de sustentar no MVP.

### Decisão

Um integrante autorizado com o papel `REVISOR_DE_CONTEUDO` pode validar sozinho uma mudança rotineira quando a evidência oficial for clara. Mudanças sensíveis ou ambíguas ficam pendentes até confirmação por alguém com conhecimento do tema ou pelo órgão responsável. Nenhuma candidata é publicada automaticamente.

Esta decisão define quem pode concluir a revisão; os critérios precisos de classificação e o desenho da fila ainda serão especificados. Veja `arquitetura/PROPOSTA-TRIAGEM-REVISAO.md`.

### Consequências

- Correções claras podem ser resolvidas pela equipe autorizada sem especialista para cada item.
- Casos sensíveis ou incertos podem permanecer pendentes e aumentar a fila; o tamanho desse trabalho precisa ser medido no piloto.
- A última versão publicada permanece disponível enquanto a nova candidata aguarda decisão.

## ADR-006 - Gestão de revisores pelo Product Owner

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

O catálogo só pode receber novas versões públicas após decisão de integrante autorizado. A equipe precisa saber quem pode conceder e retirar essa autorização.

### Decisão

Gabriel, como Product Owner, é o responsável por conceder e revogar o papel `REVISOR_DE_CONTEUDO` nas contas internas do MVP. A concessão e a revogação não ficam disponíveis para qualquer revisor e não podem ser executadas por um agente de IA em nome da equipe.

Durante a fase inicial do MVP, Gabriel também pode atuar como `REVISOR_DE_CONTEUDO`, inclusive para decidir publicações. Essa permissão de revisão é temporária e poderá ser retirada por decisão explícita dele, preservando sua responsabilidade de gerir os revisores. Não há data de expiração definida nesta decisão.

### Consequências

- A gestão de permissões tem um responsável definido.
- Gestão de revisores e revisão de conteúdo devem ser permissões independentes, para que Gabriel possa deixar de publicar sem perder a gestão de acessos.
- O sistema deverá permitir identificar o responsável por cada alteração de permissão e manter o histórico de decisões de conteúdo já tomadas.
- O método de autenticação e a representação detalhada das permissões ainda serão especificados na Tarefa 2.

## ADR-007 - Responsáveis iniciais pelas duas revisões

**Status:** aprovado por Gabriel para a fase inicial do MVP

**Data:** 13/10/2026

### Contexto

Revisar uma alteração de código enviada ao GitHub e aprovar uma alteração de informação pública são decisões diferentes. A equipe ainda não distribuiu essas responsabilidades entre vários integrantes.

### Decisão

- **Código:** Gabriel é o revisor humano inicial. Um modelo de IA auxilia na análise do código enviado, apontando problemas e sugestões. A decisão humana de aceitar ou solicitar correções fica com Gabriel nesta fase.
- **Conteúdo informativo:** Gabriel é, por enquanto, a única pessoa autorizada a revisar, publicar ou rejeitar versões candidatas do catálogo. A IA pode preparar comparações e evidências, mas não toma a decisão de publicação.
- A ampliação do grupo de revisores depende de concessão explícita de acesso por Gabriel, conforme ADR-006.

### Consequências

- O custo e a capacidade de revisão humana ficam concentrados em Gabriel no início do MVP; a fila precisa ser medida e priorizada.
- Revisão de código e revisão de conteúdo mantêm registros, critérios e permissões próprios.
- A integração do agente de revisão ao GitHub ainda precisa ser configurada e verificada; esta decisão registra responsabilidades, não afirma que a automação já esteja ativa.

## ADR-008 - Login próprio e revisão de conteúdo no InformAju

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

O responsável pelo conteúdo precisa conferir alterações de serviços em uma interface compreensível. A forma de entrar nessa interface e o local onde ela aparece são escolhas diferentes do fluxo de revisão de código no GitHub.

### Decisão

A revisão de conteúdo terá login próprio de conta interna do InformAju e será feita em uma área interna da aplicação. O revisor poderá consultar a fonte, comparar a candidata com a versão publicada e tomar a decisão pela interface do produto, sem editar arquivos do repositório para operar o catálogo.

O login do GitHub não será usado como autenticação da área de conteúdo no MVP. A decisão não define ainda se a interface interna estará na aplicação Web, Mobile ou em ambas, nem se o revisor poderá editar o texto da candidata antes de publicar.

**Evolução posterior:** o ADR-009 resolveu a necessidade de correção da candidata antes da publicação e definiu acesso interno restrito para integrante da equipe. A plataforma continua pendente.

**Evolução posterior:** o ADR-014 limitou a área interna à aplicação Web no MVP; a pendência de plataforma acima fica preservada apenas como histórico.

### Consequências

- A aplicação precisará autenticar contas internas e autorizar ações no backend; a interface sozinha não concede permissão.
- Credenciais e recuperação de acesso exigem desenho seguro antes da implementação.
- A área interna de conteúdo é separada do code review no GitHub.

## ADR-009 - Correção especializada da candidata e decisão final de publicação

**Status:** aprovado por Gabriel para o MVP; detalhes de implementação pendentes

**Data:** 13/10/2026

### Contexto

A coleta pode produzir uma candidata com texto incompleto ou incorreto. Gabriel quer que a interface permita corrigir e decidir, mas não pretende assumir pessoalmente correções que exijam conhecimento especializado de serviços e documentos públicos.

### Decisão

A área interna permitirá encaminhar uma candidata para correção, além de aprová-la ou rejeitá-la. Quando a correção exigir conhecimento do assunto, um stakeholder qualificado deverá conferir e ajustar a candidata com base em fonte verificável. Essa correção não altera a versão já publicada nem publica automaticamente a candidata. Gabriel continua como único responsável humano pela decisão final de publicação ou rejeição na fase inicial, conforme ADR-007.

A conferência final de Gabriel será curta e baseada em evidências: identificar a fonte oficial, conferir se os campos alterados correspondem à evidência, verificar o registro da correção especializada quando exigido e interromper a publicação se houver contradição ou dúvida. Uma leitura apenas visual, sem essas verificações, não é suficiente para aprovar informação pública.

### Consequências e pendências

- A correção de candidata, a confirmação técnica do stakeholder e a decisão final de Gabriel são atos distintos, rastreáveis e com permissões separadas; o detalhe dessas permissões será definido na Tarefa 2.
- A correção fica pendente enquanto não houver pessoa qualificada ou evidência adequada; nesse período permanece a última versão publicada.
- O stakeholder não recebe permissão de publicar por participar da correção.
- Para o MVP, a pessoa designada para corrigir será integrante da equipe, com conta interna e acesso restrito à correção de candidatas. Não será criado acesso externo nem uma estrutura permanente de especialistas por área.
- A designação será feita conforme cada caso. Ser da equipe, por si só, não comprova domínio de todo serviço: sem evidência oficial suficiente ou conhecimento para resolver uma dúvida sensível, a candidata continua pendente até confirmação pelo órgão ou pessoa competente.
- A forma de conceder a permissão de correção, representar seu histórico e escolher a plataforma da área interna ainda precisa ser especificada antes da implementação.

**Evolução posterior:** o ADR-010 define quem concede e revoga o acesso de correção e a separação entre os papéis internos. Permanecem pendentes o esquema físico, a designação por caso e a plataforma.

**Evolução posterior:** o ADR-011 elimina a designação obrigatória por caso no MVP. O trecho sobre designação acima fica preservado como histórico da proposta anterior.

## ADR-010 - Administração restrita dos papéis de conteúdo no MVP

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

O MVP terá uma pessoa da equipe corrigindo candidatas e Gabriel decidindo publicações. É necessário controlar quem recebe cada acesso sem confundir administração, edição e revisão.

### Decisão

Gabriel terá o papel `ADMIN_DE_CONTEUDO` e será o único responsável inicial por conceder e revogar os papéis internos `EDITOR_DE_CANDIDATA` e `REVISOR_DE_CONTEUDO`. `EDITOR_DE_CANDIDATA` permite corrigir candidatas na área interna, mas não publicar ou rejeitar. `REVISOR_DE_CONTEUDO` permite a decisão final de publicação ou rejeição; inicialmente só Gabriel o terá, conforme ADR-007.

Uma conta poderá acumular papéis autorizados explicitamente. Ser `ADMIN_DE_CONTEUDO` não concede automaticamente poderes de edição ou publicação: Gabriel terá também `REVISOR_DE_CONTEUDO` enquanto atuar como revisor. O papel de administrador limita-se à governança do conteúdo; não é acesso irrestrito a código, infraestrutura ou dados de cidadãos.

### Consequências e limites

- Concessões, revogações, correções e decisões precisam manter autoria e data; a API verifica o papel vigente a cada operação protegida.
- Nenhuma IA ou automação recebe qualquer desses papéis de decisão humana.
- A substituição de Gabriel como administrador, se necessária, exigirá nova decisão explícita; não haverá administrador adicional presumido.
- O modelo lógico com `USUARIO_INTERNO.papel` único precisa representar múltiplos papéis antes do esquema físico. A escolha de tabelas e telas fica para a Tarefa 2.

## ADR-011 - Fila compartilhada para editores autorizados

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

A designação obrigatória de um editor para cada candidata aumentaria o trabalho administrativo de uma equipe pequena. O papel de editor já é concedido individualmente por Gabriel.

### Decisão

Qualquer conta interna ativa com `EDITOR_DE_CANDIDATA` pode consultar e corrigir qualquer candidata da fila do MVP, sem atribuição prévia por candidata. Cada correção registra quem a fez e a evidência utilizada. O papel não permite publicar, rejeitar ou conceder acessos. Casos que exigem conhecimento não disponível ou fonte inconclusiva permanecem pendentes; acesso à fila não equivale a competência para confirmar qualquer informação.

### Consequências

- Não é necessário fluxo de distribuição ou reserva de candidatas por editor no MVP.
- O backend verifica o papel de editor na operação de correção e preserva a autoria de cada edição.
- A forma de evitar perda de edições concorrentes e representar o histórico será detalhada antes da implementação.

## ADR-012 - Fonte oficial obrigatória em cada correção de candidata

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

Gabriel fará uma conferência final breve e precisa encontrar a evidência da alteração sem refazer toda a pesquisa. Uma correção de texto sem fonte identificada dificultaria a decisão e a auditoria posterior.

### Decisão

Toda correção salva por `EDITOR_DE_CANDIDATA` deve ficar vinculada à fonte oficial que a sustenta. O editor pode reutilizar uma fonte já vinculada à candidata quando ela comprovar a mudança; caso contrário, indica a fonte correta. A interface não conclui o salvamento sem essa referência. A fonte, a autoria, o momento e os campos alterados permanecem associados ao registro da correção.

A presença de uma referência não significa que o conteúdo foi validado automaticamente: o revisor ainda confere se a evidência corresponde ao texto antes de publicar. Se a fonte estiver indisponível ou não comprovar a mudança, a candidata permanece pendente.

### Consequências

- Não é preciso repetir a pesquisa do zero em cada revisão, mas não se aceita edição sem rastreabilidade.
- A representação do histórico de edições e da referência por correção será refinada no modelo lógico antes do esquema físico.
- A exigência de uma justificativa textual adicional à fonte ainda não foi decidida.

**Evolução posterior:** o ADR-013 tornou opcional o comentário textual do editor; a fonte oficial continua obrigatória.

## ADR-013 - Comentário opcional na correção de candidata

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

Cada correção já exige fonte oficial e mantém o antes/depois, a autoria e a data. Exigir também um texto livre em toda edição aumentaria o trabalho da equipe sem acrescentar evidência em correções simples.

### Decisão

O comentário textual do editor é opcional ao salvar uma correção de candidata. Se preenchido, fica no histórico da correção. A ausência de comentário não dispensa a referência obrigatória à fonte oficial nem autoriza publicação automática.

Esta regra não altera a justificativa obrigatória para **rejeitar** uma candidata, nem o comentário opcional de **publicação** já definidos na política.

### Consequências

- A interface não bloqueia uma correção válida por falta de comentário livre.
- O revisor continua vendo fonte, campos alterados, autoria e data antes da decisão final.

## ADR-014 - Área interna de conteúdo somente na Web no MVP

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

A operação interna de concessão de acessos, correção de candidatas e decisão de publicação precisa de uma interface. Implementá-la também no aplicativo Mobile ampliaria o escopo do MVP sem ser necessário para a consulta dos cidadãos.

### Decisão

No MVP, a área interna de administração e revisão de conteúdo existirá somente na aplicação Web do InformAju. Nela ocorrerão a gestão dos papéis de conteúdo, a correção das candidatas e a publicação ou rejeição por revisor autorizado. O aplicativo Mobile voltado ao cidadão não terá essas telas nem capacidades administrativas.

O backend continua responsável por autenticar e autorizar cada operação; não oferecer uma tela no Mobile não é um controle de segurança suficiente por si só.

### Consequências

- A equipe implementa um único fluxo de interface interna no MVP, preservando a API protegida.
- A experiência pública de consulta no Mobile permanece no escopo já definido; esta decisão só limita a operação interna.
- A eventual área interna no Mobile dependerá de nova decisão após o MVP.

## ADR-015 - Contas internas criadas por convite do administrador

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

### Contexto

A área interna é restrita à equipe. Após definir papéis diferentes para administrar, corrigir e publicar, é necessário definir como uma pessoa passa a ter uma conta interna.

### Decisão

No MVP, a entrada de novos integrantes na área interna ocorre somente por convite de Gabriel, como `ADMIN_DE_CONTEUDO`. Não haverá cadastro público nem solicitação de acesso por conta própria. O convite deve identificar a pessoa destinatária e os papéis concedidos explicitamente; aceitar o convite não adiciona papéis além dos autorizados por Gabriel.

### Consequências e limites

- Criação, aceitação e eventual revogação do convite precisam ser rastreáveis; não compartilhar uma conta entre integrantes.
- Convite não significa acesso até que a conta seja ativada; contas inativas não podem operar conteúdo.
- O mecanismo de entrega, validade, ativação de credencial e recuperação de acesso permanece para a especificação técnica da Tarefa 2.
- A conta inicial de Gabriel exigirá um procedimento de provisionamento seguro, sem autoatribuição pública do papel de administrador.

## ADR-016 - Login, autorização e auditoria da área interna

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

**Especificação aprovada:** `arquitetura/PROPOSTA-AUTORIZACAO-AUDITORIA.md`, versão 0.7.0, aprovada por Gabriel após apresentação do pacote técnico.

### Contexto

Os ADR-004 a ADR-015 exigem revisão humana de toda publicação, entrada por convite, papéis independentes e correções fundamentadas em fontes oficiais. Sem definir credenciais, sessão, histórico e concorrência, duas pessoas ou uma automação poderiam alterar ou publicar informação fora desse controle.

### Decisão

- A área interna Web usa e-mail individual, senha própria e sessão mantida pelo servidor. Somente Gabriel convida novas contas; convite de uso único expira em 24 horas, pode ser revogado e não concede `ADMIN_DE_CONTEUDO`. A conta inicial de Gabriel é provisionada de forma restrita, sem credencial padrão.
- Recuperação de senha usa link de uso único com 30 minutos de validade, resposta que não revela a existência da conta, limitação de tentativas e invalidação das sessões anteriores. Senhas e tokens não são armazenados em texto puro.
- A sessão expira após 30 minutos de inatividade ou 8 horas de duração total. Fora do desenvolvimento local, usa HTTPS, cookie protegido e defesa CSRF em operações que mudam estado. Logout invalida a sessão no servidor.
- A API confere conta ativa e papéis vigentes a cada operação protegida. Administração de convites/papéis, edição de candidata e decisão de publicação são capacidades independentes; a revogação vale na próxima operação, mesmo com sessão aberta. IA e automações não recebem esses papéis.
- Cada concessão/revogação, convite, ativação, desativação e evento crítico de segurança mantém trilha de auditoria sem segredos. Cada edição preserva autor, momento, revisão anterior e nova, campos antes/depois, fonte oficial e comentário opcional. Publicação/rejeição preservam revisor, data, revisão decidida e evidência; rejeição exige justificativa.
- Edições simultâneas usam verificação de revisão e não sobrescrevem alterações alheias. Uma decisão de publicação promove transacionalmente apenas a revisão efetivamente analisada. Falha de gravação não deixa publicação parcial ou permissão ativa sem auditoria.

A matriz completa de operações, os critérios de aceite e o tratamento de falhas permanecem na especificação aprovada, sem duplicar aqui cada cenário.

### Alternativas consideradas

- **Cadastro público:** rejeitado por contrariar o convite obrigatório e ampliar a superfície de acesso interno.
- **GitHub como ferramenta de edição e identidade:** rejeitado para conteúdo informativo; o GitHub permanece no fluxo de código, enquanto a revisão de conteúdo ocorre no InformAju.
- **Permissão confiada apenas à interface ou à sessão inicial:** rejeitada porque revogação e chamadas diretas à API precisam ser respeitadas imediatamente.
- **Bloqueio exclusivo da candidata por editor:** não adotado no MVP; verificação de revisão evita perda silenciosa sem exigir distribuição ou reserva manual da fila.

### Consequências e limites

- O modelo lógico passa a representar múltiplos papéis, convites, correções e auditoria, preservando o núcleo de publicação já aprovado.
- Implementação ainda depende de escolher provedor de e-mail, banco, parâmetros do hash, retenção/acesso aos logs, proteção adicional da conta administrativa e procedimento de substituição de Gabriel. Nenhum desses pontos concede um segundo administrador por inferência.
- Esta decisão não implementa software nem aprova a Tarefa 3, a triagem detalhada ou qualquer publicação automática.

## ADR-017 - Aviso público condicionado à falha de fonte, sem prazo arbitrário

**Status:** aprovado por Gabriel para o MVP

**Data:** 13/10/2026

**Especificação:** `arquitetura/PROPOSTA-AVISO-DESATUALIZACAO.md` v1.0.0; o texto do aviso já constava da política de publicação aprovada.

### Contexto

O InformAju deve manter a última orientação publicada quando uma fonte oficial ficar indisponível, sem apresentá-la como certamente atualizada. A proposta da Tarefa 3 também levantou a possibilidade de um aviso diferente após muitos dias sem verificação bem-sucedida. Gabriel informou que a equipe ainda não dispõe de dados trabalhados para escolher um limiar confiável.

### Decisão

O aviso aprovado é exibido quando a última tentativa de coleta registrada de uma fonte vinculada à versão pública falhar. A interface identifica a fonte afetada, preserva conteúdo, data de publicação e acesso à referência oficial; uma coleta posterior bem-sucedida remove o aviso daquela falha sem publicar automaticamente mudanças. Web e Mobile usam o mesmo estado calculado pelo backend. Falha em uma fonte não atribui indisponibilidade às demais.

Não se define agora quantidade de dias sem sucesso de coleta para disparar outro aviso público. Ausência de coleta não será apresentada falsamente como falha. A equipe poderá acompanhar internamente a data da última verificação bem-sucedida e, depois de reunir evidências, propor um limiar e uma mensagem distintos.

### Alternativas consideradas

- **Escolher um prazo em dias agora:** adiado por falta de base empírica; geraria falsa precisão.
- **Ocultar a última orientação quando a fonte falha:** rejeitado pela política de publicação aprovada.
- **Tratar toda fonte ou todo serviço como indisponível após falha em uma referência:** rejeitado porque encobriria quais evidências foram realmente afetadas.

### Consequências

- O aviso de falha pode ser implementado e testado sem bloquear a Tarefa 3 por uma métrica ainda desconhecida.
- Um aviso por envelhecimento da informação continua fora do escopo aprovado. Se a equipe o desejar, precisará estudar frequência de coleta, criticidade das fontes e dados de operação e registrar nova decisão.
- Esta decisão não altera estados de versão nem concede publicação automática à pipeline.
