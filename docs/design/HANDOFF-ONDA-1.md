# Handoff de UI/UX — InformAju, Onda 1

**Versão:** 1.1.0  
**Data:** 06/11/2026  
**Decisor de produto e design:** Gabriel Vacirca  
**Estado:** consolidação das telas aprovadas; implementação ainda depende de autorização própria.

## 1. Como usar este pacote

Leia este guia, abra as referências visuais e consulte o contrato ao conectar os dados. As telas representam o desenho aprovado de busca/listagem e detalhes, compartilhado por Web e Mobile. Os estudos interativos são material de design, não aplicações React/Flutter prontas nem evidência de integração com a API.

| Material | Referência |
|---|---|
| Busca e resultados — abrir no navegador | [BUSCA-WEB-MOBILE-v1.1.0.html](prototipos/BUSCA-WEB-MOBILE-v1.1.0.html) |
| Detalhes e seus estados — abrir no navegador | [DETALHES-WEB-MOBILE-v1.1.0.html](prototipos/DETALHES-WEB-MOBILE-v1.1.0.html) |
| Fonte visual aprovada da busca | [Fragmento v1.1.0 — logo Acesso](prototipos/BUSCA-WEB-MOBILE-v1.1.0.fragment.html) |
| Fonte visual aprovada dos detalhes | [Fragmento v1.1.0 — logo Acesso](prototipos/DETALHES-WEB-MOBILE-v1.1.0.fragment.html) |
| Aprovação da busca/listagem | [REVISAO-BUSCA-ONDA-1.md](REVISAO-BUSCA-ONDA-1.md) |
| Aprovação dos detalhes | [REVISAO-DETALHES-ONDA-1.md](REVISAO-DETALHES-ONDA-1.md) |
| Logo e instruções de uso | [Acesso — opção A escolhida por Gabriel](identidade/acesso-v1.0.0/README.md) |
| Valores de referência, legíveis por ferramentas | [handoff/tokens-onda-1.json](handoff/tokens-onda-1.json) |
| Evidências das verificações do estudo | [handoff/VERIFICACOES.md](handoff/VERIFICACOES.md) |

Os arquivos para navegador incluem a estrutura necessária à visualização. A fonte de texto é carregada pelo Google Fonts; sem conexão, pode aparecer uma fonte substituta. A logo contém letras em curvas e não depende dessa conexão. Os seletores de cenário e as legendas “Web”/“Mobile” pertencem à apresentação do estudo: não entram nas telas do cidadão.

### Precedência e limites

Aplicar a [Baseline](../development/BASELINE-DE-DESENVOLVIMENTO.md), as decisões aprovadas e o [contrato v1.0.0 / ADR-021](../development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md). Este handoff consolida o visual, sem alterar requisitos, API, papéis ou publicação humana. Em caso de divergência entre uma simplificação demonstrativa e o contrato, prevalece o contrato; registrar e resolver a divergência antes de implementar uma solução diferente do visual aprovado.

Gabriel aprovou a busca/listagem com “aprovado” e os detalhes com “está aprovado”. Essas aprovações não encerram as issues de código, não publicam o conteúdo dos exemplos e não autorizam iniciar implementação nesta conversa.

## 2. Direção e identidade

**Acolhimento com sobriedade**, leitura confortável, ações explícitas e uma identidade reconhecível nos dois canais. A landing institucional será tratada futuramente a partir desta direção; seu layout antigo não rege estas telas.

### Cores

| Papel | Valor | Uso |
|---|---|---|
| Teal principal | `#0B6B6B` | Símbolo, ação Buscar e ações principais. |
| Teal escuro | `#084F4F` | Nome da marca, foco e estados de maior contraste. |
| Teal suave | `#E6F3F1` | Ação de detalhes e área das referências oficiais. |
| Coral | `#FF7A5C` | Acento do aviso real de falha da fonte, acompanhado de texto e ícone. |
| Texto principal | `#1F2933` | Conteúdo de leitura, títulos e explicações. |
| Texto secundário | `#46534F` | Órgão, ajuda e identificação de referência; continuar legível. |
| Superfície | `#F7FAF9` | Fundo da tela. |
| Branco | `#FFFFFF` | Cabeçalho, campos e cards. |
| Divisórias | `#D7DEDC` | Separação discreta entre conteúdos. Não usar para identificar sozinho um campo ou foco. |
| Borda de campo | `#7B8985` | Contorno dos campos e outras delimitações funcionais. |
| Superfície neutra | `#F0F3F2` | Rodapé e mensagens neutras. |
| Fundo de aviso de fonte | `#FFF0EB` | Acompanhamento suave do acento coral. |

Os tokens originais também preservam teal claro `#3BB3AD` e neutro claro `#F6F9F8`; não é necessário forçar seu uso nesta Onda. A existência de uma cor na paleta não garante contraste em qualquer combinação. Não aplicar texto branco sobre coral ou teal claro sem conferir o par. Mensagens não dependem só da cor.

### Tipografia e medidas

| Elemento | Referência na escala padrão |
|---|---|
| Família | Source Sans 3; substituta sans-serif. |
| Corpo e ações | 18 px equivalentes, peso 400; ações em 600. |
| Campo de busca e seu rótulo | 20 px; rótulo em 600. |
| Título principal Web / Mobile | 32 / 28 px, peso 700, entrelinha 1,2. |
| Títulos de seções e cards | 24 px, peso 600, entrelinha 1,35. |
| Entrelinha do corpo | 1,6. |
| Identificação Aracaju/SE | 16 px; não reduzir conteúdo essencial a legenda. |
| Campo e botões principais | Altura mínima 56 px; crescer quando o texto precisar. |
| Área de interação geral | Mínimo 48 × 48 px na Web ou dp no Mobile. |
| Botão Buscar | Texto centralizado nos dois eixos; mínimo de 112 px de largura na referência Web. |
| Recuo de botão | 12 px vertical / 18 px horizontal. |
| Recuo do conteúdo Web / Mobile | 36 × 28 px / 28 × 20 px. |
| Recuo de card Web / Mobile | 24 / 20 px. |
| Separação entre campo e botão | 12 px; no Mobile ficam empilhados. |
| Seções dos detalhes | 24 px de respiro vertical e divisórias neutras. |
| Cantos | 6 px nos controles; 8 px nos cards e área de fontes. |

Essas medidas documentam o estudo aprovado. Em Flutter, preservar a hierarquia com dp e sp e respeitar a escala de texto do sistema; não converter cegamente cada px em dimensão física nem desativar a escala para caber. Na Web, usar dimensões de texto relativas e permitir zoom/refluxo. Alturas são mínimas, não caixas fixas que cortam texto.

### Logo

Usar [informaju-horizontal.svg](identidade/acesso-v1.0.0/mestres/informaju-horizontal.svg) nos cabeçalhos e [informaju-simbolo.svg](identidade/acesso-v1.0.0/mestres/informaju-simbolo.svg) em aplicações compactas. Gabriel escolheu a opção A — Acesso em 06/11/2026. Larguras de referência: 188 px Web e 164 px Mobile, com altura proporcional.

O [kit e guia de uso](identidade/acesso-v1.0.0/README.md) reúne versões em cores, preto, branco e uma cor, composições, PNGs transparentes e ícones. Os SVGs novos contêm curvas preenchidas, sem máscara ou fonte externa. Conferir a importação no Flutter na implementação. Não deformar ou redesenhar as curvas.

As visualizações v1.1.0 atualizam somente as duas imagens de logo de cada estudo; mantêm os textos, estilos e comportamentos da v1.0.0. As versões anteriores e a identidade Equilíbrio ficam preservadas como histórico. A escolha da logo não amplia a autorização para implementar o produto.

## 3. Componentes e comportamento

| Componente visual | Composição e comportamento |
|---|---|
| Cabeçalho | Logo e contexto Aracaju/SE; pode reorganizar os itens em espaço reduzido. |
| Busca | Título, introdução, indicação de acesso sem cadastro, rótulo, campo, ajuda e ação Buscar. Enter no campo e ativação do botão realizam a mesma ação. |
| Feedback de busca | Mensagem próxima da busca e resultado da ação; erro de entrada associado ao campo. |
| Card | Nome completo, explicação breve publicada, órgão e ação descritiva. Uma coluna, altura conforme o conteúdo e sem cortes artificiais de títulos. |
| Paginação | Página atual/total e ações anterior/próxima. Sem rolagem infinita. Desabilitar destinos inexistentes. |
| Detalhes | Retorno, título, órgão, aplicabilidade e seções abertas. |
| Referência oficial | Nome, órgão da fonte, conteúdo sustentado e link quando informado; múltiplas referências continuam distinguíveis. |
| Aviso de fonte | Identifica qual fonte falhou, usa a data da versão e mantém o conteúdo público. |
| Rodapé | Explica que o atendimento é feito pelo órgão responsável. |

Nenhuma biblioteca de componentes é escolhida por este documento. Os nomes acima são papéis de interface, não nomes obrigatórios de classes ou arquivos.

### Busca e resultados

Textos aprovados: título “Encontre um serviço público”; introdução “Encontre informações sobre serviços em Aracaju.”; informação “Não precisa de cadastro.”; rótulo “Qual serviço você procura?”; ajuda “Digite o nome ou uma palavra sobre o serviço.”; ações “Buscar”, “Ver detalhes do serviço”, “Página anterior” e “Próxima página”.

Nova busca inicia na primeira página. Campo vazio mantém o foco no campo e apresenta “Digite uma palavra para buscar.”. Ao concluir uma consulta, anunciar o resultado e conduzir o foco ao contexto dos resultados conforme a interação, sem reposicionar silenciosamente o usuário durante a digitação. O nome acessível da ação do card deve incluir o texto visível e identificar o serviço; por exemplo, “Ver detalhes do serviço: Atendimento no CRAS”.

| Estado | Apresentação e recuperação |
|---|---|
| Inicial | Campo vazio e ajuda, sem resultados inventados ou catálogo carregado sem termo. |
| Carregando | Mensagem de espera e ação em andamento; não gerar envios repetidos. |
| Com resultados | Total coerente com a resposta, cards e paginação. |
| Sem correspondência | Explicar que a busca não encontrou resultado e sugerir conferir/reduzir o termo. |
| Catálogo sem publicação | Informar ausência de serviços publicados, sem confundir com pesquisa sem correspondência. |
| Página fora do resultado | Explicar possível mudança do conjunto e oferecer primeira página. |
| Falha de consulta/rede | Mensagem humana e nova tentativa preservando o termo. |
| Limite contratual de navegação | Respeitar `hasProxima` e `maxPagina`; orientar refinar quando o limite for atingido. Não gerar página impossível. Esse caso é contratual, sem uma nova tela visual específica aprovada nesta amostra. |

**A amostra tem quatro exemplos e dois cards por página apenas para demonstrar a navegação.** A API mantém padrão de 20 itens, intervalo de 1 a 50, página base 1 e limite 1000. Não fixar “4 serviços”, “2 páginas”, os textos dos exemplos ou a ordem da amostra no produto.

### Detalhes

Ordem aprovada: retorno, nome e órgão, aplicabilidade, aviso quando existente, “O que é?”, “Para quem é?”, “O que levar?”, “Como buscar atendimento?”, “Onde buscar atendimento?”, fontes e limites da orientação. Os três blocos adicionais só aparecem quando há itens publicados.

“Para quem é?” deve apresentar conteúdo já publicado compatível com essa pergunta, sem cálculo de elegibilidade, extração heurística ou texto gerado na consulta. O contrato não define um campo autônomo chamado `publico`: organizar o texto disponível em `explicacao`/`aplicabilidade.descricao` sem fabricar dados nem duplicar parágrafos para preencher o desenho. Se o conteúdo não sustentar a seção, resolver sua composição editorial antes da entrega do serviço real.

As seções ficam abertas e os textos inteiros permanecem legíveis. Documentos/requisitos usam lista; etapas mantêm a sequência publicada; atendimento apresenta somente canais, endereços e horários disponíveis. A ausência de um bloco não autoriza afirmar que não existem documentos ou atendimento.

| Estado | Apresentação |
|---|---|
| Conteúdo completo | Explicação, aplicabilidade, blocos existentes e fontes. |
| Somente informações básicas | Omitir blocos sem itens publicados; manter explicação e referências. |
| Fonte sem tentativa registrada | Informação neutra, sem selo de verificação e sem alerta de falha inventado. |
| Última coleta de uma fonte falhou | Manter orientação; aviso só da referência afetada. |
| Referência sem URL | Nome e órgão permanecem; não exibir link vazio. |
| Carregando | Mensagem textual e opção de voltar. |
| Serviço não disponível | Mesmo tratamento público para inexistente e sem versão publicada; não revelar estados internos. |
| Falha na leitura dos detalhes/metadados | Mensagem temporária, nova tentativa e nenhum corpo parcial. |
| Excesso de consultas | Orientar aguardar; respeitar `Retry-After` quando fornecido, sem inventar prazo. |

Texto do aviso de falha, conforme ADR-017:

> Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em **[data]**. Confirme as informações no canal oficial antes de seguir.

A data é a publicação da versão exibida. Não é a última coleta, atualização do órgão ou garantia de atualidade. Falha da fonte com metadados legíveis mantém conteúdo (200); falha ao ler os próprios detalhes/metadados do InformAju é indisponibilidade (503), sem conteúdo parcial. Nenhum alerta por passagem de dias foi aprovado.

### Retorno e links

Guardar termo, página, posição local e card acionado. Ao abrir os detalhes, focar o título. Ao voltar, restaurar foco e posição no contexto anterior. Se uma nova publicação alterar os resultados, respeitar o contrato: pode ser necessário recarregar, sem prometer snapshot congelado nem acesso a versões internas.

Links Web externos têm descrição do destino e aviso de nova aba. O Mobile deve comunicar a saída para o navegador/canal externo segundo a interação da plataforma; não copiar literalmente “nova aba” se esse não for o comportamento real. Não bloquear o retorno padrão do sistema. Telefonar, mapa, áudio e compartilhamento não ganham novas ações por inferência deste handoff.

## 4. Relação com a API aprovada

| Parte da interface | Dados de referência |
|---|---|
| Pesquisa e navegação | `termo`, `pagina`, `tamanhoPagina`; validação e normalização pertencem ao contrato/backend. |
| Card | `nome`, `explicacaoBreve`, `orgao.nome`, `servicoId`; não gerar novo resumo. |
| Total e botões de página | `meta.totalItens`, `pagina`, `totalPaginas`, `hasProxima`, `maxPagina`, `hasLimiteNavegacao`, `situacao`. |
| Título e explicação do detalhe | `nome`, `explicacao`, `orgao`, `aplicabilidade`. |
| Documentos/requisitos | `blocos` de tipo `DOCUMENTOS_REQUISITOS`, itens e evidências. |
| Como buscar atendimento | `blocos` de tipo `ETAPAS`, respeitando `ordem`. |
| Onde buscar atendimento | `blocos` de tipo `ATENDIMENTO`; não deduzir telefone/mapa de texto arbitrário. |
| Referências | `referencias`, `referenciaIds`, `camposSustentados`, `url` e `urlOficial` confirmadas. |
| Data | `publicadaEm`, rotulada como publicação no InformAju; `dataNaFonte` somente quando informada e com rótulo próprio. |
| Aviso | `referencias[].verificacao`, `aviso` e fonte afetada. |
| Limites da orientação | `limitesOrientacao`, conteúdo publicado. |

Usar apenas a versão pública vigente retornada. Não transformar `null` em dado fictício nem expor IDs técnicos, erros brutos, revisão interna ou logs ao cidadão. A aprovação visual não atesta que o endpoint de detalhes já esteja implementado.

## 5. Adaptação e acessibilidade

Manter a mesma hierarquia nos dois canais, com ajuste de disposição: campo e ação lado a lado quando houver espaço; empilhados em telas estreitas e no Mobile. Cards e detalhes permanecem em uma coluna. Não fixar alturas de textos, cards ou seções. Reorganizar o cabeçalho e permitir quebra de rótulos.

**O painel de comparação do protótipo não é o layout do produto.** Sua grade Web/Mobile lado a lado, larguras proporcionais e ponto de quebra pertencem ao estudo. A largura máxima de conteúdo da aplicação desktop não foi congelada nesta aprovação; definir a solução técnica mantendo leitura confortável e fidelidade visual, sem converter a grade comparativa em duas colunas de serviços.

- Rótulos persistentes e nomes acessíveis que incluam o texto visível; não depender do placeholder ou de ícone.
- Teclado completo, ordem lógica e foco visível; usar controles nativos/semânticos no canal correspondente.
- Erros associados ao campo e comunicados às tecnologias assistivas; atualizações de estado anunciadas sem ler toda a página novamente.
- Ampliação, refluxo e escala de texto sem corte ou sobreposição; alvos preservados ao crescer o texto.
- Corpo textual com contraste adequado, títulos hierárquicos e cor acompanhada por texto/ícone quando transmitir estado.
- Na implementação, verificar leitores de tela e gestos nativos no aplicativo real; aparência equivalente não comprova semântica Flutter.

Esses critérios complementam a [skill local de acessibilidade 50+](../../.agent/skills/acessibilidade-50-mais/SKILL.md) e a documentação funcional. As verificações já realizadas no estudo e seus limites estão em [VERIFICACOES.md](handoff/VERIFICACOES.md). Não há declaração de conformidade WCAG completa.

## 6. Conteúdo e preparação da implementação

Todos os exemplos são demonstrações visuais apoiadas em fontes oficiais. Não são um catálogo público aprovado. Os colchetes representam documentos, etapas, atendimento ou datas ainda não preenchidos; não são mensagens para o cidadão no produto.

“Cartilha do MDS” refere-se ao folheto de janeiro de 2026 sobre programas sociais e a Ouvidoria, usado para explicar vulnerabilidade social. Não é um manual do CRAS de Aracaju. Sua identificação mais descritiva foi sugerida, mas não foi aplicada silenciosamente aos snapshots aprovados; considerar o nome real de cada referência no conteúdo publicado.

| Pendência | Tratamento |
|---|---|
| Conteúdo local real | Evidência oficial e revisão humana antes de exibir documentos, canais, endereços, horários e regras. |
| Composição editorial dos campos | Conferir rótulos e conteúdo real, inclusive a seção “Para quem é?”, sem alterar o contrato por conveniência visual. |
| Texto ampliado e navegadores | Ampliar a verificação para zoom nativo e plataformas de destino. |
| TalkBack, VoiceOver e pessoas 50+ | Permanecem adiados por Gabriel; executar no ambiente real em etapa própria. |
| Importação da logo no Flutter | Conferir escala e qualidade do SVG Acesso no importador; o mestre novo não utiliza máscara. |
| Autorização de implementação | Aguardar decisão de Gabriel sobre a próxima fatia; este pacote não a concede. |

Quando a implementação for autorizada, usar este pacote junto das issues #8/#9 (busca) e #11/#12 (detalhes), mantendo a dependência da API de detalhes na #10. Executar a fatia autorizada, conectar dados reais, realizar os testes do projeto e submeter o resultado à revisão humana. Nenhuma issue é encerrada apenas por este handoff.
