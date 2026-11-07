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

**Evolução posterior (alinhamento documental em 13/10/2026):** para publicação no MVP, prevalece o ADR-004: toda candidata, inclusive a primeira, exige decisão humana autorizada. “Governança por exceção” não autoriza publicação automática. Critérios de triagem e descarte de ruído técnico ainda precisam de validação; o texto original acima fica preservado como histórico.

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

## ADR-018 - Fronteiras dos módulos do monólito

**Status:** aprovado para o MVP por Gabriel, decidindo pela equipe

**Data:** 13/10/2026

### Contexto

A Tarefa 4 precisa separar coleta, preparação, conteúdo público, acesso interno e decisão humana sem criar microserviços. Gabriel validou explicitamente a divisão apresentada no mapa v0.2.0, mantendo contratos e tecnologias para etapas posteriores.

### Decisão

Adotar os seis módulos e a direção de dependências descritos em `arquitetura/PROPOSTA-MAPA-DE-MODULOS.md`, agora v1.0.1: `fontes`, `catalogo`, `atualizacao`, `acessos`, `governanca` e `orientacao-ia`. O nome histórico do arquivo é preservado.

`catalogo` é o único escritor do conteúdo, revisões e estados das versões; `governanca` conduz o fluxo humano de correção e decisão. O comando protegido de publicação valida decisão humana, revisão exata e autorização vigente. Decisão e promoção da versão se confirmam juntas ou não se confirmam. Coleta e IA não publicam; consulta pública e IA não leem candidatas.

### Alternativas consideradas

- Misturar coleta e publicação: não adotado, pois enfraquece a revisão humana obrigatória.
- Separar em microserviços ou criar módulos próprios de busca/auditoria: não adotado no MVP; o mapa mantém um processo e responsabilidades locais explícitas.

### Consequências e limites

- Operações internas explícitas substituem escrita direta em dados de outros módulos; publicação, correção e processamento idempotente precisam de contratos e testes verificáveis nas etapas seguintes.
- Contratos ficam para a Tarefa 6; tecnologias para a Tarefa 7. Não foram aprovados endpoints, tabelas, estrutura de pastas ou mecanismo de fila.
- Após a aprovação inicial, Gabriel declarou explicitamente que decide pela equipe e confirmou a aprovação destes documentos em 13/10/2026. A validação do mapa e deste ADR está aprovada pela equipe por decisão de Gabriel, sem exigir aprovação separada de cada integrante. Não se registra reunião como realizada. O checkpoint de governança não foi encerrado por esta confirmação dos módulos; checkpoint de arquitetura de referência e implementação continuam pendentes.

**Evolução posterior:** Gabriel aprovou também o encerramento do checkpoint de governança, registrado em `arquitetura/CHECKPOINT-MODELO-GOVERNANCA.md` v1.0.0. A versão atual do mapa é v1.0.2, com os mesmos limites aprovados. O checkpoint de arquitetura de referência permanece pendente.

## ADR-019 - Revisão de candidata editada pelo próprio revisor

**Status:** aprovado para o MVP por Gabriel, decidindo pela equipe

**Data:** 13/10/2026

### Contexto

Os papéis podem coexistir por concessão explícita, mas isso não definia se uma pessoa poderia decidir sobre uma candidata que ela própria corrigiu. Gabriel aprovou explicitamente permitir essa atuação em mudanças rotineiras com evidência clara e auditoria.

Em 13/10/2026, Gabriel esclareceu que decide pela equipe e confirmou a aprovação deste ADR; não há validação coletiva adicional pendente para esta decisão. Isso não afirma que ocorreu reunião ou revisão independente.

### Decisão

Uma pessoa com `EDITOR_DE_CANDIDATA` e `REVISOR_DE_CONTEUDO`, ambos explicitamente concedidos e vigentes nas respectivas operações, pode corrigir e aprovar a mesma candidata no MVP quando a mudança for rotineira, a evidência oficial for clara e edição e decisão permanecerem auditáveis. A decisão continua vinculada à revisão exata da candidata; não há publicação automática após edição.

Casos sensíveis ou ambíguos continuam exigindo confirmação qualificada, conforme ADR-005 e ADR-009. Esta permissão não dispensa essa confirmação nem presume competência pelo acúmulo de papéis. Sem evidência ou confirmação suficiente, a candidata permanece pendente. Gabriel continua sendo o único revisor inicial; este ADR não concede a ele ou a outra pessoa o papel de editor automaticamente.

### Alternativas consideradas

- Exigir outra pessoa para toda candidata editada: não adotado para mudanças rotineiras no MVP, pois ampliaria a dependência operacional da equipe inicial.
- Permitir sem distinguir complexidade ou evidência: não adotado; casos sensíveis preservam a exigência de confirmação qualificada.

### Consequências e limites

- A revisão de edição própria reduz dependência de um segundo revisor em correções rotineiras, mas mantém o risco de menor independência da conferência; fonte oficial, histórico e revisão exata continuam obrigatórios.
- Classificação detalhada da triagem e representação da confirmação qualificada ainda precisam de validação. Nenhuma delas é presumida por este ADR.

## ADR-020 - Salvaguardas após revisão dos contratos do primeiro corte

**Status:** quatro decisões aprovadas por Gabriel, decidindo pela equipe; contrato integral revisado ainda em proposta

**Data:** 13/10/2026

### Contexto

Gabriel trouxe o parecer de uma sessão separada sobre os contratos v0.1.0. A conferência documental identificou lacunas de publicação concorrente, procedência da decisão, classificação, cardinalidade, vínculos de evidência, metadados e paginação. Após apresentação das quatro recomendações de negócio, Gabriel respondeu explicitamente “concordo”.

### Decisão

1. Se a versão pública de um serviço mudar desde a análise, bloquear a publicação da candidata e exigir nova conferência. Comparar a base pública esperada transacionalmente, inclusive a ausência de versão na primeira publicação; a revisão exata da candidata continua obrigatória.
2. Um evento de fonte pode gerar candidatas para vários serviços. Para o mesmo evento/serviço, não duplicar candidata sob reentrega. O modelo lógico passa a v1.2.0 com cardinalidade evento → zero ou várias versões candidatas, substituindo expressamente o limite de uma candidata por evento da v1.1.0.
3. Classificação ausente ou não válida para a revisão bloqueia publicação, sem impedir correção autorizada ou rejeição motivada. Ausência nunca significa rotina; edição que afete os fundamentos invalida classificação/confirmação. Triagem detalhada não é aprovada por esta regra mínima.
4. Falha interna ao consultar os metadados das fontes torna os detalhes temporariamente indisponíveis, com 503. Não apresentar essa falha como indisponibilidade da fonte oficial. Falha externa registrada da fonte, com metadados disponíveis, continua retornando conteúdo publicado e aviso.

### Alternativas consideradas

- Uma candidata ativa por serviço: não escolhida como política geral; a proteção aprovada compara a versão pública analisada.
- Um evento por serviço: não escolhido; o evento da fonte pode afetar serviços distintos.
- Tratar classificação ausente como rotina: não permitido.
- Exibir conteúdo com novo estado público de verificação indisponível: não escolhido para este corte, para evitar ampliar o comportamento público agora.

### Consequências e limites

- Novas publicações podem invalidar análises abertas de outras candidatas do serviço; nova conferência não pode ser substituída por retry cego.
- O modelo lógico incorpora apenas as regras expressamente aprovadas. Contratos de comprovação transacional, transformação de evidências e limite numérico de páginas permanecem propostas técnicas na v0.2.0 dos contratos.
- A concordância não aprova integralmente a Tarefa 6, tecnologias, triagem completa ou checkpoint de arquitetura de referência. Não há implementação ou testes de runtime.

**Evolução posterior:** em 14/10/2026 Gabriel aprovou explicitamente os contratos v0.3.1, mantendo as pendências, conforme ADR-021. A limitação de aprovação do ADR-020 acima é preservada como histórico; a aprovação integral não é inferida dela.

## ADR-021 - Contratos do primeiro corte vertical

**Status:** aprovado por Gabriel, decidindo pela equipe; checkpoint de arquitetura ainda pendente

**Data:** 14/10/2026

### Contexto

A Tarefa 5 definiu pesquisa, detalhes e fonte oficial para Web/Mobile. A Tarefa 6 refinou entradas/saídas e as operações internas que preservam a revisão humana. Gabriel trouxe pareceres de três ciclos; o terceiro resultou no ajuste delimitado de U+0345. Após explicação do pacote e dos limites, ele aprovou explicitamente os contratos v0.3.1, mantendo as pendências e pedindo preparar o checkpoint sem implementação.

### Decisão

Adotar os contratos v0.3.1, registrados como v1.0.0 em `arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md`, com nome histórico preservado:

- REST/JSON, consultas públicas de pesquisa/detalhes e projeções somente de conteúdo publicado; mesma interface de negócio para Web/Mobile.
- Busca por trecho de nome/explicação, prioridade ao nome, equivalência textual e validação Unicode antes/depois de normalizar. Limites aprovados: 2048 pontos de código na entrada original, 200 normalizados; 20 itens por página por padrão, máximo 50 por pedido e página máxima 1000. São limites de contrato, não resultados de medição.
- Formatos de conteúdo, referências, datas, transparência de coleta e erros; fonte oficial indisponível difere de falha interna do InformAju.
- Semântica de persistência de snapshot: a persistência de blocos complexos e referências em snapshots da versão publicada (campo textual/documento `conteudo_detalhes_json`) adota o modelo de documentos por snapshot; o schema desse JSON é estritamente governado e versionado pelos DTOs de saída deste contrato (`BlocoPublicado`, `ItemPublicado`, `ReferenciaPublica`), prevenindo quebras de contrato retrocompatíveis.
- Operações CI-01 a CI-14, incluindo classificação vigente, comparação vinculada à análise, confirmação transacional protegida de decisão/correção, evidências/IDs locais e retomada de evento por destino.
- Cenários CT-01 a CT-24 como obrigações de verificação futura, não como testes já executados.

### Alternativas consideradas

- Adiar a aprovação integral e abrir outro ciclo automático: não adotado; o ciclo foi encerrado e Gabriel aprovou o conjunto com os limites informados.
- Reduzir os controles a convenções de interface/chamada ou validar apenas a revisão candidata: não adotado; desenho exige procedência humana, participação da auditoria, base pública, classificação vigente e autorização atual.
- Antecipar banco/fila/bibliotecas e implementação: não autorizado; tecnologias seguem para preparação técnica e o checkpoint tem aprovação separada.

### Consequências e pendências preservadas

- Tarefa 6 concluída no nível documental. Implementação concreta de transações/recibos, concorrência, Unicode, custo da busca e retenções precisa de escolha técnica e comprovação; não se afirma segurança ou funcionamento em runtime.
- Triagem completa, confirmação qualificada, descarte de ruído, reconciliação de mudanças no mapeamento de destinos e detalhes residuais de acesso/implantação continuam pendentes. Caminhos não especificados não podem receber comportamento permissivo presumido.
- IA real permanece dentro das cinco ondas do MVP; contratos de IA e funcionalidades das ondas seguintes ainda precisam de especificação própria. Este corte não é o MVP inteiro.
- Preparar `arquitetura/CHECKPOINT-ARQUITETURA-DE-REFERENCIA.md` como proposta para decisão de Gabriel. A aprovação da Tarefa 6 não aprova o checkpoint, a preparação tecnológica ou a implementação do produto. Não há commit/push autorizado por esta decisão.

## ADR-022 - Flutter para o aplicativo Mobile do MVP

**Status:** aprovado por Gabriel, decidindo pela equipe; escolha parcial da Tarefa 7

**Data:** 14/10/2026

### Contexto

O item 7.2 do edital permite React Native ou Flutter para Mobile, mantendo React obrigatório na Web. Gabriel informou experiência da equipe com React/JavaScript e Flutter. Foi discutida a possibilidade de React Native para aproximar o ecossistema, esclarecendo que compartilhamento de conhecimento/lógica não significa reutilização automática das telas. Após essa comparação e conferência do edital original, Gabriel respondeu explicitamente “flutter”.

### Decisão

Usar Flutter para o aplicativo Mobile do InformAju no MVP, com Dart. React permanece na aplicação Web, inclusive na área interna de conteúdo; não substituir a Web por Flutter Web. O backend permanece Java/Spring Boot/Hibernate, com API e regras críticas compartilhadas pelos canais, conforme contratos v1.0.0 e decisões anteriores.

Somente a consulta pública e as funcionalidades Mobile previstas no Sequenciador são deste canal. Administração, correção e publicação de conteúdo continuam somente na Web, sem autoridade de publicação para IA.

### Alternativa considerada

- React Native: permitido pelo edital e compatível com conhecimento de React/JavaScript; poderia compartilhar lógica independente de plataforma, mas exigiria aprender seus componentes e fluxos Mobile. Não escolhido para este MVP após confirmação de Gabriel. Esta decisão não afirma inferioridade técnica ou vantagem de nota/desempenho do Flutter.

### Consequências e pendências

- Aproveitar a familiaridade informada com Flutter; a velocidade de entrega é expectativa, não resultado medido.
- Compartilhar contratos/API, comportamento e identidade do produto com a Web; não presumir compartilhamento direto de código JavaScript/telas React com Dart/widgets Flutter.
- Versões de Flutter/Dart, bibliotecas, estrutura, alvos/ambiente de build, testes e distribuição ainda precisam de definição. Não instalar ou criar o aplicativo por esta aprovação.
- Banco, mecanismo de eventos, abordagem/provedor/modelo de IA, primeiro conector, hospedagem e parâmetros residuais continuam pendentes. Prioridade de opções gratuitas informada por Gabriel não comprova créditos estudantis nem define orçamento/cobrança da API.
- A Tarefa 7 não está concluída. Tarefas 8/9, Manual e pronto-para-desenvolver mantêm seus gates; nenhuma implementação, commit ou push autorizado.

### Referências

- Edital original do repositório, página 7, itens 7.1 a 7.4: Web/Mobile obrigatórios, Flutter permitido e stack base eliminatória.
- [Flutter — definição e licença](https://docs.flutter.dev/resources/faq#what-is-flutter).
- [Flutter — linguagem](https://docs.flutter.dev/resources/faq#what-language-is-flutter-written-in).
- [React Native — compartilhamento por plataforma](https://reactnative.dev/docs/platform-specific-code#native-specific-extensions-ie-sharing-code-with-nodejs-and-web), usado para comparar sem presumir telas iguais.

## ADR-023 - PostgreSQL como banco principal do MVP

**Status:** aprovado por Gabriel, decidindo pela equipe; escolha parcial da Tarefa 7

**Data:** 15/10/2026

### Contexto

O edital e a RT-04 permitem PostgreSQL, MySQL ou MariaDB como banco principal relacional normalizado. Gabriel trouxe pesquisa datada de 14/10/2026 comparando as opções para o monólito Java/Spring/Hibernate. Foi conferido o argumento central de adequação à busca literal por trecho: PostgreSQL documenta índices de `pg_trgm` para `LIKE` sem prefixo fixo. Após recomendação de aprovar apenas o banco, deixando versão, hospedagem e índices para avaliação separada, Gabriel respondeu “escolha aprovada”.

### Decisão

Adotar PostgreSQL como banco de dados principal relacional do InformAju. Preservar normalização, backend Java/Spring Boot/Hibernate, React Web, Flutter Mobile e contratos v1.0.0. A escolha do banco não altera busca literal, prioridade dos resultados, publicação humana ou controles de auditoria/concorrência.

### Alternativas consideradas

- MySQL Community e MariaDB Community: opções permitidas e viáveis, especialmente se houvesse domínio operacional ou infraestrutura comprovadamente vantajosos. Essas vantagens não foram demonstradas para esta equipe; não foram escolhidas como banco principal.
- FULLTEXT como substituto da busca por trecho: não adotado por esta decisão, pois tokenização/relevância não equivalem ao contrato aprovado. Similaridade/correção de digitação também não foi autorizada.

### Motivos e trade-offs

- Licença permissiva sem taxa de uso, respeitadas suas condições; isso não elimina custos de hospedagem, backup, atualização e operação.
- Caminho documentado para avaliar indexação da busca literal com `pg_trgm`, sem afirmar desempenho superior genérico ou benchmark do InformAju.
- Consultas sem trigramas extraíveis, especialmente termos curtos, podem exigir varredura. Não elevar silenciosamente o tamanho mínimo da busca para contornar custo: contratos aceitam termos normalizados a partir de um ponto de código.
- Recursos transacionais do banco são necessários, mas não comprovam sozinhos autorização vigente, recibos/auditoria, deduplicação ou coerência da versão; implementação e testes continuam obrigatórios.

### Pendências e alcance

- Não escolhe versão do PostgreSQL, JDK/Spring Boot/Hibernate/driver, provedor de hospedagem, instalação de extensão, tipos físicos, colunas derivadas, índices GIN/GiST ou mecanismo de eventos. `pg_trgm` é candidato técnico, não extensão já aprovada/instalada.
- Antes de fechar o pacote técnico: conferir compatibilidade das versões e disponibilidade/permissão da extensão no provedor, planejar medição de consultas curtas/contagem/paginação e definir backup/retenção/recuperação. Medições serão executadas quando houver ambiente/código autorizados, sem afirmar benchmark agora. Campos normalizados de busca são proposta a validar no modelo físico; preservar texto original e algoritmo Unicode do contrato. Se usar `LIKE`, tratar símbolos digitados como `%`/`_` literalmente, sem ampliar resultados por curinga implícito.
- Não comprova orçamento mensal zero ou créditos estudantis. Tarefa 7 continua aberta; sem migração, instalação, provisionamento ou implementação autorizados. Tarefas 8/9 e pronto-para-desenvolver mantêm seus gates; sem commit/push por esta aprovação.

### Referências e evidência

Pesquisa recebida e conferência do argumento central em 14/10/2026; aprovação humana em 15/10/2026. Não houve benchmark ou teste do banco. As páginas abaixo não foram usadas para inferir data editorial a partir de copyright, nem para aprovar a versão 18 por ser a versão da documentação consultada:

- [PostgreSQL — licença](https://www.postgresql.org/about/licence/): permissão de uso sem taxa, com condições de preservação dos avisos.
- [PostgreSQL 18 — pg_trgm, suporte a índices](https://www.postgresql.org/docs/18/pgtrgm.html#PGTRGM-INDEX): `LIKE`/`ILIKE` indexáveis sem ancoragem à esquerda; ausência de trigramas pode causar varredura completa.
- [PostgreSQL — política de versões](https://www.postgresql.org/support/versioning/): suporte de cinco anos por versão principal e cuidados de atualização. Não é prova de compatibilidade com uma versão de Hibernate ainda não escolhida.

## ADR-024 - Pacote-base de versões do backend e PostgreSQL

**Status:** aprovado por Gabriel, decidindo pela equipe; escolha documental, validação de funcionamento pendente

**Data:** 15/10/2026

### Contexto

Depois da escolha de PostgreSQL, foi pesquisada uma matriz de versões em fontes oficiais em 15/10/2026. Requisitos de Java, dependências gerenciadas do Spring Boot, compatibilidade do Hibernate e avisos do pgJDBC foram comparados. Gabriel respondeu “arpovo esse pacote base” e pediu esclarecimento sobre a expressão “validação futura preservada”. A aprovação é registrada sem presumir testes executados ou confirmação de entendimento que ele não declarou.

### Decisão

| Componente | Referência aprovada |
|---|---|
| Java | Eclipse Temurin 21 LTS; build de referência conferido `21.0.12.1+1`. |
| Spring Boot | 4.1.1, versão estável consultada. |
| Hibernate ORM | 7.4.5.Final, gerenciado pelo BOM do Spring Boot 4.1.1, sem troca manual independente. |
| Driver PostgreSQL (pgJDBC) | 42.7.14, exceção explícita ao 42.7.13 gerenciado pelo BOM consultado. |
| PostgreSQL | 18.6. |

Preservar contratos, normalização e regras de autorização/publicação já aprovados. As versões são a referência pesquisada/aprovada, não autorização de atualizar automaticamente para outra versão sem conferir suporte, segurança, compatibilidade e registrar eventual revisão.

### Exceção do driver e alternativas

O projeto pgJDBC publicou 42.7.14 em 07/10/2026 com correções de CVE-2026-107314 e CVE-2026-107315, que afetam versões anteriores sob condições específicas. Não há aplicação instalada cuja exposição se esteja afirmando. A exceção de atualização é aprovada para não congelar cegamente o padrão 42.7.13 do Boot. Não é licença para substituir as demais dependências gerenciadas arbitrariamente nem prova de integração já testada.

Java 25 LTS também aparece como compatível, mas não foi escolhido por simples novidade; Java 21 atende à matriz. Spring Boot 4.0 tem janela comunitária menor na fonte consultada, e 3.5 já encerrou suporte comunitário nela. PostgreSQL 17 seria alternativa diante de restrição real do provedor, não fallback automático aprovado. Milestones/RC/snapshots não foram escolhidos.

### O que significa validação futura

É a diferença entre **escolher o conjunto** e **comprovar seu funcionamento no projeto**. A compatibilidade documental embasa a aprovação de agora; a equipe verificará o conjunto quando ambiente/código estiverem autorizados. Não é uma nova aprovação de negócio implícita nem evidência de que algo já foi executado.

Verificações a planejar/executar no momento adequado:

- Conferir artefatos e versões efetivamente resolvidos; garantir que o driver é 42.7.14, sem cópia transitiva 42.7.13, e que Hibernate segue o BOM aprovado.
- Compilar/iniciar a aplicação e verificar conexão/autenticação/TLS no PostgreSQL do ambiente real; a exceção do driver não foi testada localmente.
- Verificar persistência/leitura via Hibernate e transações que confirmam ou desfazem tudo, incluindo histórico de conteúdo, concorrência, autorização vigente e deduplicação conforme CT-01 a CT-24.
- Testar busca/Unicode, consultas curtas, paginação/contagem, falhas e recuperação; consultar avisos de segurança da árvore de dependências. Esta pesquisa não foi auditoria completa de segurança.

Se houver incompatibilidade, investigar e apresentar correção documentada; mudanças que afetem decisões aprovadas voltam para validação humana. Não remover testes, enfraquecer controles ou retornar silenciosamente ao driver anterior para obter funcionamento aparente.

### Suporte, evidência e pendências

Segundo as fontes consultadas: Temurin 21 tem disponibilidade prevista pelo menos até dezembro/2029; Spring Boot 4.1, suporte comunitário até 31/07/2027; PostgreSQL 18, até 14/11/2030. Datas indicam política/calendário consultados, não SLA contratado. Reconferir patches/avisos antes de instalar; não afirmar que a versão pesquisada permanecerá a recomendada indefinidamente.

Tarefa 7 permanece parcial: versões Web/Mobile, ferramenta de build, eventos, conector, IA, hospedagem e parâmetros residuais continuam pendentes. Extensão/índices não são aprovados por esta matriz. Tarefas 8/9 e pronto-para-desenvolver mantêm gates; não criar projeto, instalar dependências, provisionar, fazer commit/push ou iniciar implementação por esta aprovação.

### Fontes oficiais consultadas em 15/10/2026

- [Spring Boot 4.1.1 — requisitos](https://docs.spring.io/spring-boot/4.1.1/system-requirements.html): Java 17 a 26, sem inferir compatibilidade com Java 27.
- [Spring Boot 4.1.1 — dependências](https://docs.spring.io/spring-boot/4.1.1/appendix/dependency-versions/coordinates.html) e [BOM publicado](https://repo.maven.apache.org/maven2/org/springframework/boot/spring-boot-dependencies/4.1.1/spring-boot-dependencies-4.1.1.pom): Hibernate 7.4.5.Final e pgJDBC padrão 42.7.13.
- [Spring Boot — gerações e suporte](https://api.spring.io/projects/spring-boot/generations) e [releases](https://api.spring.io/projects/spring-boot/releases): distinguir GA, snapshot e suporte comunitário/comercial. Não inferir data editorial de copyright; calendário não é teste da aplicação.
- [Hibernate ORM 7.4 — compatibilidade](https://hibernate.org/orm/releases/7.4/) e [dialetos](https://docs.hibernate.org/orm/7.4/dialect/dialect.html): Java 21, Spring Boot 4.1 e PostgreSQL a partir de 14.
- [Adoptium — suporte](https://adoptium.net/support/) e [metadados Temurin 21/Windows x64](https://api.adoptium.net/v3/assets/latest/21/hotspot?architecture=x64&image_type=jdk&os=windows&vendor=eclipse): build conferido, sem baixar binário ou escolher arquitetura do futuro servidor.
- [pgJDBC 42.7.14 — release de 07/10/2026](https://jdbc.postgresql.org/changelogs/2026-10-07-42.7.14-release/), [segurança](https://jdbc.postgresql.org/security/) e [compatibilidade de driver](https://jdbc.postgresql.org/download/): motivo da exceção, condições de impacto e requisitos declarados.
- [PostgreSQL — suporte](https://www.postgresql.org/support/versioning/) e [18.6, release de 13/08/2026](https://www.postgresql.org/docs/18/release-18-6.html): versão estável e janela de suporte. Nenhum benchmark, build ou teste de runtime foi executado.

## ADR-025 - Fila interna durável no PostgreSQL

**Status:** direção aprovada por Gabriel, decidindo pela equipe; detalhamento técnico e verificação de funcionamento pendentes

**Data:** 16/10/2026

### Contexto

A Tarefa 7 precisa escolher como executar e retomar a atualização assíncrona no monólito. PostgreSQL e o pacote-base já foram aprovados; recursos de hospedagem/créditos ainda não foram confirmados. Em 16/10/2026, foram comparados registro de trabalhos no PostgreSQL com processador Java/Spring e broker externo RabbitMQ. Após recomendação explícita da primeira opção, Gabriel respondeu “aprovo, acredito que seja a nossa melhor opção academica ao inves de adotar um serviço”.

### Decisão

Usar o próprio PostgreSQL para persistir a fila técnica de trabalhos de atualização, com processador Java/Spring no backend do monólito, sem adicionar broker externo como RabbitMQ no MVP.

- Registrar o evento e sua intenção de processamento na mesma confirmação transacional, sem depender de tarefa mantida apenas em memória após o commit. O padrão de outbox pode orientar esse registro; tabela/schema e implementação exatos ainda precisam de desenho.
- Processar por operações internas controladas dos módulos existentes, preservando os donos de dados; a infraestrutura da fila não recebe escrita irrestrita em tabelas de negócio.
- Retomar destinos pendentes conforme CI-02 e CI-12 a CI-14. Conclusão de um trabalho técnico não equivale a publicação ou conclusão do evento inteiro se ainda faltarem destinos.
- Nunca publicar automaticamente: coleta, fila, processador e IA não ganham papel humano. A fila técnica não é a fila de revisão humana da governança.

### Requisitos preservados e detalhes ainda pendentes

A solução precisa tolerar repetição de tentativa sem duplicar os efeitos confirmados. Uma tentativa que perdeu a reserva não pode confirmar sobre a tentativa nova. Registro/progresso/candidata precisam manter as garantias transacionais aprovadas; sucesso aparente só em memória não vale como conclusão persistida.

Reservas e sua recuperação, proprietário/geração de tentativa, transações curtas, finalização protegida, política de retries/pausas, limites de concorrência, intervalos de consulta, retenção e diagnóstico serão desenhados em pacote técnico antes de implementar. `FOR UPDATE SKIP LOCKED` é mecanismo candidato documentado para disputa por registros de fila; não é implementação completa ou escolha de SQL pronta por esta aprovação. Não manter bloqueio/transação longa durante coleta externa ou chamada de IA.

Após falhas persistentes, manter trabalho e diagnóstico para acompanhamento, sem descarte silencioso ou alteração da publicada. Número de tentativas, tempos e intervenções não foram escolhidos. Nenhum novo aviso por dias é criado pelo mecanismo de reserva/retry; ausência de coleta continua diferente de falha registrada da fonte.

### Alternativa considerada e trade-offs

RabbitMQ fornece confirmação de entrega/processamento, mas exigiria outro componente de execução, configuração, segurança e monitoramento. Sua própria documentação prevê reentregas e necessidade de idempotência; confirmação do broker não confirma automaticamente a transação no banco. Não foi escolhido para este MVP; eventual necessidade futura exige nova decisão, não migração silenciosa.

A opção PostgreSQL evita um serviço adicional de mensageria, não elimina backend, banco ou hospedagem. Fila e catálogo compartilharão recursos do banco, exigindo concorrência limitada e medição; não se promete menos código, desempenho superior ou custo total zero. Sem dados de volume/infraestrutura real, a adequação operacional é hipótese a verificar no piloto e nos testes.

### Durabilidade, ambiente e limites da aprovação

Persistência exige armazenamento permanente com recuperação adequada, não tabela temporária/UNLOGGED ou volume efêmero. O WAL ajuda na recuperação de crash sob configuração/armazenamento corretos; não substitui backup/restauração diante de perda do banco. Se backend estiver parado/suspenso, a fila aguarda a retomada: dados duráveis não garantem execução contínua. A hospedagem ainda precisa ser escolhida e verificada para coleta/processamento agendados.

Esta aprovação é da direção de arquitetura/tecnologia. Não aprova schema, SQL, biblioteca adicional, tempos, quantidade de workers, SLA ou detalhe de triagem por inferência. Tarefa 7 continua parcial; desenho técnico, testes de queda/reentrega/concorrência e os gates de desenvolvimento permanecem pendentes. Sem instalação, criação de tabelas, implementação, provisionamento, commit, push ou subagentes.

### Fontes oficiais consultadas em 16/10/2026

- [PostgreSQL 18 — locking clause](https://www.postgresql.org/docs/18/sql-select.html#SQL-FOR-UPDATE-SHARE): `SKIP LOCKED` documentado para reduzir disputa entre consumidores de tabela semelhante a fila; não usar sua visão incompleta como leitura geral de catálogo.
- [PostgreSQL 18 — WAL](https://www.postgresql.org/docs/18/wal-intro.html) e [tabelas UNLOGGED](https://www.postgresql.org/docs/18/sql-createtable.html): recuperação e limites de persistência; UNLOGGED não é crash-safe.
- [Spring Framework — execução/agendamento](https://docs.spring.io/spring-framework/reference/integration/scheduling.html): executor/scheduler no backend; isso sozinho não é armazenamento durável de trabalho.
- [RabbitMQ — confirmações](https://www.rabbitmq.com/docs/confirms) e [confiabilidade](https://www.rabbitmq.com/docs/reliability): publisher/consumer acknowledgements distintos e reentregas que exigem idempotência.

Não foi identificada data editorial explícita nos trechos usados; documentação não é teste de desempenho/recuperação. Nenhuma versão de RabbitMQ foi selecionada pela consulta de comparação.

## ADR-026 - CRAS como primeiro recorte priorizado de conector

**Status:** priorização aprovada por Gabriel, decidindo pela equipe; especificação do conector e condições de reutilização ainda pendentes

**Data:** 20/10/2026

### Contexto e autoria

Foram comparadas fontes oficiais de assistência social e saúde para um conector pequeno, útil ao público 50+ em Aracaju. A recomendação foi priorizar a ficha “Acessar o Centro de Referência da Assistência Social” do GOV.BR/MDS, preservando a necessidade de confirmação municipal e das condições de uso. Gabriel pediu explicitamente: “certo registre a aprovacao do cras e todo os registros faça agora”, para trocar de conversa/modelo e continuar a documentação.

### Decisão

Priorizar **Acessar o CRAS** como primeiro recorte/candidato de conector do InformAju, usando como fonte primária de estudo a ficha pública do GOV.BR/MDS:

https://www.gov.br/pt-br/servicos/acessar-o-cras-centro-de-referencia-da-assistencia-social

A ficha foi lida sem login e seu conteúdo foi confirmado no HTML retornado diretamente em 20/10/2026; informa “Última Modificação: 14/07/2026”. A fonte é federal, com utilidade local a contextualizar por fonte municipal. A página institucional da Semfas de Aracaju fornece contexto de competência municipal, não confirmação automática de todo endereço, horário, agendamento ou condição local.

Esta aprovação **não publica o serviço, não valida em lote todos os dados da página, não autoriza coleta operacional nem resolve permissões de reutilização**. Inscrição/atualização do Cadastro Único é outro recorte, não aprovado implicitamente por escolher acesso ao CRAS.

### Escopo e limites preservados

- Orientação sobre o serviço e acesso à referência oficial, nunca execução do atendimento, promessa de direito ou cadastro de cidadão.
- Coletar somente informações públicas de orientação; não acessar CPF, prontuário, cadastro de beneficiários, área autenticada ou formulários de solicitação.
- Endereços, horários, unidade adequada e regras específicas de Aracaju precisam de fonte municipal atual e validação humana antes de publicação. Não completar campos por inferência a partir da ficha federal.
- Nenhuma API pública documentada foi confirmada para este recorte no levantamento. HTML público foi a interface de leitura verificada; biblioteca, seletores, frequência, timeouts, identidade/fingerprint da fonte e tratamento de mudanças ainda são objeto da especificação.
- O rodapé GOV.BR declara CC Atribuição-SemDerivações 3.0. Reutilização, atribuição e eventual simplificação precisam de conferência específica antes de publicar; robots.txt acessível não equivale a licença. Não concluir automaticamente que toda transformação é permitida ou que todo uso é proibido.
- Aprovação do CRAS não aprova `PROPOSTA-PROCESSAMENTO-DURAVEL.md` v0.1.0. Só a direção da fila no ADR-025 está aprovada; parecer independente do pacote ainda não foi recebido nesta conversa.
- Tarefa 7 parcial, sem implementação, instalação, provisionamento, commit ou push. Demais gates de desenvolvimento mantidos.

### Alternativas e próximos passos

Cadastro Único e saúde municipal continuam candidatos futuros, sem escolha implícita. Notícias municipais ajudam a comprovar contexto, mas não substituem ficha de serviço vigente; data de notícia não é garantia de atualidade. O recorte CRAS reduz o escopo inicial e permite estudar extração de uma ficha de serviço legível por HTTP, sem prometer implementação simples ou já validada.

Detalhar a especificação do primeiro conector em proposta: campos/blocos exatos e evidências, aplicabilidade a Aracaju, condições de uso, leitura permitida, normalização, datas/identidade da fonte, frequência/limites, detecção de alteração e integração à fila/candidata. Submeter o conjunto a Gabriel antes de implementar. A pesquisa e suas lacunas estão em `arquitetura/PESQUISA-PRIMEIRO-CONECTOR-CRAS.md` v0.1.0; não refazer o levantamento inteiro sem necessidade. A proposta técnica `arquitetura/PROPOSTA-CONECTOR-CRAS.md` v0.1.0 foi aprovada no ADR-028.

## ADR-027 - Mecanismo de processamento durável e fila técnica no PostgreSQL

**Status:** aprovado por Gabriel, decidindo pela equipe

**Data:** 20/10/2026

### Contexto
O ADR-025 aprovou a direção geral de manter a fila técnica de eventos no PostgreSQL com processador Java/Spring no monólito, sem broker externo no MVP. Era necessário aprovar o pacote técnico detalhando estados, transações, concorrência, retries e diagnósticos antes da preparação de ambiente.

### Decisão
Aprovar o pacote técnico de processamento durável registrado em `arquitetura/PROPOSTA-PROCESSAMENTO-DURAVEL.md` v0.1.0 como especificação oficial da fila do monólito:

- **Estados formais:** `CRIADO`, `EM_PROCESSAMENTO`, `CONCLUIDO` e `FALHA_PERMANENTE` (pausado com diagnóstico).
- **Parâmetros do piloto:** polling de 10s para verificação de tarefas pendentes; limite de concorrência de 1 trabalho por instância; reserva exclusiva de 2 minutos com renovação periódica a cada 30 segundos; janela de corte de 5 minutos antes da aquisição de finalização exclusiva; transações curtas (máximo 10s) com espera por bloqueio de até 1s (`FOR UPDATE SKIP LOCKED`).
- **Política de tentativas:** até 5 tentativas por ciclo, com backoff exponencial (30s, 2min, 5min, 15min); persistência do erro e diagnóstico após esgotamento, sem descarte silencioso de tarefas.
- **Fronteira e limites:** a fila técnica opera estritamente nas operações internas controladas ([CI-02](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L135), [CI-12](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L145), [CI-13](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L146) e [CI-14](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L147)), sem permissão de escrita irrestrita em tabelas de negócio e sem autoridade para publicar versões no catálogo público.

## ADR-028 - Especificação técnica do conector "Acessar o CRAS"

**Status:** aprovado por Gabriel, decidindo pela equipe

**Data:** 20/10/2026

### Contexto
Após a priorização do serviço "Acessar o CRAS" no ADR-026, era necessário aprovar a especificação documental detalhada dos campos, seletores, integridade, tratamento de falhas e salvaguardas da fonte primária (GOV.BR/MDS).

### Decisão
Aprovar a especificação técnica registrada em `arquitetura/PROPOSTA-CONECTOR-CRAS.md` v0.1.0:

- **Escopo e Limites:** Orientação geral sobre o acesso ao CRAS. Explicitação em `limitesOrientacao` de que o serviço não realiza agendamento automático, não se confunde com inscrição/atualização do Cadastro Único e não concede benefícios assistenciais diretamente.
- **Mapeamento:** Extração estruturada de `nome`, `explicacaoBreve`, `explicacao`, `DOCUMENTOS_REQUISITOS` e `ETAPAS`. O bloco `ATENDIMENTO` é mantido sem dados operacionais até validação oficial de fonte municipal da Semfas em Aracaju (evitando dados fictícios).
- **Fingerprint Estruturado:** SHA-256 calculado sobre a estrutura canônica dos textos úteis concatenados e das URLs oficiais de links associados aos itens, detectando mudanças editoriais reais e alterações de links sem disparos falsos de layout.
- **Distinção Contratual de Falhas:** Erros de transporte externo (rede/HTTP != 200) registram `ULTIMA_TENTATIVA_FALHOU` e acionam aviso público de falha de fonte ([ADR-017](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/DECISOES-DE-ARQUITETURA.md)); falhas de parsing estrutural com HTTP 200 geram `FALHA_DE_VALIDACAO` interna e mantêm `ULTIMA_TENTATIVA_SUCESSO`, sem disparar aviso público de indisponibilidade (conforme CT-17).
- **Licença e Reuso:** A licença CC BY-ND 3.0 declarada no GOV.BR é classificada como pendência de verificação institucional prévia antes de qualquer publicação; vedada qualquer transformação ou simplificação automática textual por IA na ingestão do conector. Frequência quinzenal (15 dias) adotada como hipótese de piloto, sem vínculo com aviso por tempo.

## ADR-029 - Provedor, modelo e limites da IA do produto no MVP

**Status:** aprovado por Gabriel, decidindo pela equipe

**Data:** 20/10/2026

### Contexto
O edital original (pág. 7) exige a utilização de IA real via API integrada ao produto. É necessário definir o provedor, o modelo, a ferramenta de integração no backend e as salvaguardas operacionais.

### Decisão
Adotar a **Google Gemini API** como provedor oficial de IA do produto para as ondas planejadas no MVP:

- **Modelo e Acesso:** Modelo `gemini-2.5-flash` via cota de desenvolvimento gratuito (Free Tier da Gemini API), consumido pelo backend Spring Boot por meio do Spring AI (ou SDK oficial Java `google-genai`).
- **Escopo Delimitado:**
  1. *Onda 4 (Descoberta por Necessidade):* A IA interpreta a descrição de necessidade da pessoa usuária (em linguagem cotidiana) e mapeia para serviços relevantes do catálogo publicado.
  2. *Onda 5 (Orientação Simples):* A IA simplifica trechos complexos de orientação com base estrita e exclusiva nos dados do catálogo já aprovados e publicados.
- **Salvaguardas Mandatórias:** A IA nunca publica conteúdo, não altera registros de fonte oficial e é proibida de inventar requisitos, prazos, locais, documentos ou promessas de direito sem respaldo no catálogo publicado. O uso da API no produto é isolado da assinatura pessoal de chat da equipe.

## ADR-030 - Tecnologias de frontend e ferramentas de build

**Status:** aprovado por Gabriel, decidindo pela equipe

**Data:** 20/10/2026

### Contexto
Com o Flutter/Dart já aprovado para o aplicativo Mobile (ADR-022) e Java 21/Spring Boot para o Backend (ADR-024), era necessário fechar o ecossistema Web obrigatório do edital (React) e as ferramentas de build dos componentes.

### Decisão
1. **Frontend Web:** React 19 com TypeScript, empacotador Vite e estilização Tailwind CSS, com componentes orientados a contraste elevado e acessibilidade para o público 50+.
2. **Frontend Mobile:** Flutter 3.29+ com Dart 3.7+ (confirmando ADR-022).
3. **Backend Monólito:** Apache Maven como ferramenta padrão de gerenciamento de dependências e build do backend Spring Boot 4.1.1 / Java 21 LTS.

## ADR-031 - Extensão física de busca e infraestrutura de hospedagem (AWS Student)

**Status:** aprovado por Gabriel, decidindo pela equipe

**Data:** 20/10/2026

### Contexto
Era necessário definir o mecanismo físico de aceleração de busca no PostgreSQL 18.6 sem violar os contratos do primeiro corte, bem como formalizar a infraestrutura de hospedagem para desenvolvimento e piloto acadêmico.

### Decisão
1. **Busca Física no Banco:** Habilitar a extensão oficial `pg_trgm` no PostgreSQL 18.6 com índice `GIN (coluna_normalizada gin_trgm_ops)`. A extensão acelera consultas `LIKE` e `ILIKE` por trecho sem modificar em nada a semântica de correspondência exata, normalização de entrada e desempate aprovada no ADR-021.
2. **Ambiente Local de Desenvolvimento:** Orquestração completa via `docker-compose.yml` (PostgreSQL 18.6 + Spring Boot + React Web), garantindo paridade de ambiente sem custos para toda a equipe.
3. **Nuvem do Piloto (AWS Student):** Utilização de créditos acadêmicos do programa AWS Student (AWS Educate / Academy):
   - Backend e PostgreSQL conteinerizados em instância Amazon EC2 (t3.micro ou t4g.small) com volume persistente EBS, ou EC2 + AWS RDS db.t3.micro dentro da cota de créditos.
   - Frontend Web hospedado estaticamente em Amazon S3 com distribuição CloudFront (HTTPS global).
   - Configuração obrigatória de *AWS Budget Alert* a $0 para notificar imediatamente caso o consumo ultrapasse a cobertura dos créditos estudantis.
