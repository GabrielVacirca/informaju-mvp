# Contratos do primeiro corte vertical

**Versão:** 1.0.0
**Status:** contratos v0.3.1 aprovados integralmente por Gabriel, decidindo pela equipe, em 14/10/2026; pendências documentadas preservadas (ADR-021)
**Atualizado em:** 14/10/2026
**Base:** Baseline, restrições, especificação do primeiro corte v1.0.0 (CV-01 a CV-12), mapa de módulos v1.0.2, modelo lógico v1.2.0, autorização/auditoria v1.0.0 e ADR-004/016/017/018/019/020.

## 1. Alcance e estado das decisões

Um contrato define o que uma operação recebe, devolve e pode alterar. Não é implementação. Web e Mobile usam o mesmo contrato público; operações entre módulos são chamadas dentro do monólito, não serviços de rede independentes.

**Aprovado anteriormente:** consulta sem login; busca por nome/explicação publicada; prioridade ao nome; acentos/caixa equivalentes; detalhes, fontes e datas coerentes; blocos adicionais quando já publicados; publicação humana da revisão exata; papéis independentes e vigentes; aviso somente por falha registrada da fonte vinculada. Nenhuma dessas regras é reaberta aqui.

**Aprovado neste pacote — ADR-021:** REST/JSON, rotas/formatos, limites de entrada, paginação, desempate, erros, operações internas CI-01 a CI-14 e critérios CT-01 a CT-24. Gabriel aprovou explicitamente a v0.3.1, mantendo as pendências; esta versão 1.0.0 registra a aprovação sem alterar o comportamento. Aprovação é do desenho documental, não de software executado. Nome histórico do arquivo preservado.

**Aprovado anteriormente — ADR-020:** comparar base pública analisada antes de publicar; evento pode gerar candidatas de vários serviços com unicidade evento/serviço; classificação ausente/inválida bloqueia publicação; falha interna dos metadados gera 503 nos detalhes. As quatro decisões e os pedidos de correção anteriores não aprovaram sozinhos o pacote; a aprovação integral veio pela resposta explícita de Gabriel em 14/10/2026, após v0.3.1 e explicação dos limites.

**Premissa:** o futuro backend consegue ler conteúdo publicado e metadados operacionais de fontes registradas. Isso não afirma que banco, dados reais, conectores ou testes já existam. IA real continua obrigatória nas cinco ondas do MVP; seus endpoints serão especificados para as ondas de IA, não por este contrato.

## 2. Convenções aprovadas

- HTTP com JSON UTF-8; sucesso público retorna `data` e `meta`. Erros retornam `error`, nunca sucesso com erro oculto dentro de `data`.
- Campos em camelCase; códigos/enums em UPPER_SNAKE; objetos retornados são projeções explícitas, não entidades Hibernate serializadas.
- IDs são strings opacas não vazias, com até 128 caracteres ASCII de letras, números, hífen e sublinhado. Consumidores não inferem sequência, órgão ou permissões pelo ID. Tipo físico e geração ficam para a modelagem posterior.
- Instantes são strings ISO 8601 em UTC com `Z`. `publicadaEm` nunca é substituída por data de coleta. Data de calendário declarada na fonte usa `AAAA-MM-DD`, sem inventar horário; quando ausente, `null`.
- Campos escalares opcionais retornam `null`; listas sem itens retornam `[]`. Omissão de conteúdo opcional não significa “não há requisitos” ou “não há atendimento”. Não se enviam valores fictícios para completar formato.
- Texto de conteúdo é texto simples, não HTML executável. URLs oficiais confirmadas usam apenas esquemas HTTP/HTTPS, sem credenciais embutidas; protocolos executáveis ou locais são recusados. O backend do InformAju usa HTTPS fora do desenvolvimento local. Consultas públicas não recebem URL para coletar ou validar em tempo real.
- Extensões compatíveis adicionam campos opcionais; consumidores toleram campos novos, mas não estados desconhecidos como sucesso. Alterar significado/tipo ou remover campo exige proposta de evolução, sem manter múltiplas versões por conveniência.

## 3. API pública de leitura

| Operação | Entrada | Sucesso | Falhas previstas |
|---|---|---|---|
| `GET /api/v1/servicos` | Query `termo`, `pagina`, `tamanhoPagina`; sem body e sem login. | 200: `data: ResumoServico[]`, `meta: MetaBusca`. | 400, 422, 429, 500, 503. |
| `GET /api/v1/servicos/{servicoId}` | ID no caminho; sem body e sem login. | 200: `data: DetalheServico`, `meta: {requestId: string}`. | 400, 404, 429, 500, 503. |

Não há parâmetros públicos de `estado`, `versaoId`, revisão interna ou papel. Parâmetros desconhecidos são recusados com 400; não abrem consulta a candidatas. Não há escrita pública nestas rotas. A fonte oficial é fornecida nos detalhes, sem endpoint de redirecionamento aberto, proxy ou coleta sob demanda.

### 3.1 Busca e paginação

| Campo | Tipo e regra |
|---|---|
| `termo` | String obrigatória. Entrada decodificada em Unicode válido tem limite bruto de 2048 pontos de código; exceder gera 422 `TERMO_MUITO_LONGO` antes da normalização. Depois da normalização definida abaixo, comprimento de 1 a 200 pontos de código; vazio gera 422 `TERMO_OBRIGATORIO`, excesso gera 422 `TERMO_MUITO_LONGO`. Limites contratuais aprovados, não medidas validadas. |
| `pagina` | Inteiro decimal de 1 a 1000, base 1; padrão 1. Formato inválido gera 400; número menor que 1 ou maior que 1000 gera 422 `VALOR_FORA_DO_LIMITE`, antes de consulta ao banco. Máximo 1000 aprovado como limite contratual, não medida de desempenho validada. |
| `tamanhoPagina` | Inteiro de 1 a 50; padrão 20. Formato inválido gera 400; fora do intervalo gera 422. |

Correspondência aprovada: primeiro validar Unicode, limite bruto e caracteres vedados. Na entrada original decodificada, antes de NFD ou case folding, exigir ao menos um ponto de código que não pertença à categoria M nem à propriedade White_Space; entrada vazia ou composta só por marcas/espaços gera 422 `TERMO_OBRIGATORIO`, sem consultar o catálogo. Essa verificação anterior impede que uma marca isolada vire letra durante o case folding.

Depois, aplicar NFD, case folding Unicode padrão independente da localidade do dispositivo, NFD novamente, remoção das marcas Unicode de categoria M, colapso de sequências de espaços Unicode em espaço ASCII e remoção de espaços externos. Manter também a validação do resultado final (não vazio e até 200 pontos de código) antes de consultar: a verificação original não substitui a final. Nome/explicação publicados recebem a mesma normalização para comparação, sem modificar texto exibido; a validação de entrada da consulta não modifica conteúdo publicado. Representações canonicamente equivalentes, como `é` e `e` seguido de U+0301, têm o mesmo termo normalizado e limite funcional; a proteção bruta separada pode recusar entradas exageradas. Caracteres das categorias Cc/Cf são recusados com 422 `TERMO_INVALIDO`, exceto os que pertencem à propriedade White_Space, tratados pelo colapso de espaços. Não remover caracteres invisíveis de formato silenciosamente. A versão/tabela Unicode será fixada e testada no backend na preparação técnica; clientes não definem semânticas diferentes.

Comparar a expressão normalizada inteira como trecho do nome ou explicação. Não é busca semântica, correção de digitação nem expansão de sinônimos. Resultados ordenam por: nome exato, trecho no nome, trecho somente na explicação; depois nome normalizado e ID estável. Não há parâmetro de ordenação arbitrária neste corte. U+0301 e U+0345 isolados, ou sequências somente de marcas/espaços, resultam em 422 `TERMO_OBRIGATORIO` pela verificação anterior, sem consulta ao catálogo. Tamanho em bytes da requisição inteira é limite de transporte a definir na implantação, não substitui os dois limites de texto.

**Evidência documental do ajuste:** nas tabelas oficiais Unicode 17.0.0, U+0345 é categoria Mn e o case folding comum o transforma em U+03B9, categoria Ll. Conferido em [CaseFolding.txt](https://www.unicode.org/Public/17.0.0/ucd/CaseFolding.txt) e [UnicodeData.txt](https://www.unicode.org/Public/17.0.0/ucd/UnicodeData.txt). A consulta a essas tabelas confirma o contraexemplo, não é teste do produto nem escolha aprovada da versão Unicode do futuro backend.

`MetaBusca` contém `requestId: string`, `pagina: integer`, `tamanhoPagina: integer`, `totalItens: integer >= 0`, `totalPaginas: integer >= 0`, `hasProxima: boolean`, `situacao: RESULTADOS | SEM_CORRESPONDENCIA | CATALOGO_SEM_PUBLICACAO | PAGINA_FORA_DO_RESULTADO`.

Também retorna `maxPagina: 1000` e `hasLimiteNavegacao: boolean`, verdadeiro quando `totalPaginas > maxPagina`. `totalPaginas` informa o total matemático real; `hasProxima` só é verdadeiro se a próxima página existir e não ultrapassar 1000. No limite, a interface oferece refinar a busca, não uma navegação impossível. Página válida além das existentes continua sendo 200 com lista vazia; página fora do domínio é 422. Custo de busca por trecho, contagem e offset deverá ser medido antes de liberar implementação desse acesso; teto e 429 não são prova de consulta barata. Se inviável, propor cursor/novo limite, sem relaxar silenciosamente o contrato.

Catálogo vazio tem precedência sobre ausência de correspondência; zero correspondências em catálogo com publicados gera `SEM_CORRESPONDENCIA`. Página além das existentes, quando há correspondências, retorna 200 com `data: []` e `PAGINA_FORA_DO_RESULTADO`; não é falha de rede. `hasProxima` é falso nesses estados. Total e itens de cada resposta pertencem à mesma leitura do catálogo. Páginas consultadas em momentos diferentes podem refletir novas publicações; não se promete snapshot congelado de toda a navegação. Web/Mobile preservam termo, página e posição local ao voltar; se o conjunto mudou, podem recarregar, sem acessar versões internas.

### 3.2 Formatos de conteúdo

| Tipo | Campos e regras |
|---|---|
| `ResumoServico` | `servicoId: Id`, `versaoPublicadaId: Id`, `nome: string não vazia`, `explicacaoBreve: string não vazia`, `orgao: Orgao`, `publicadaEm: Instant`. Tudo pertence à versão pública lida. `explicacaoBreve` é texto aprovado, não resumo novo gerado por IA em consulta. |
| `Orgao` | `orgaoId: Id`, `nome: string não vazia`, `esfera: MUNICIPAL | ESTADUAL | FEDERAL`. Não confundir órgão responsável pelo serviço com órgão de cada fonte. |
| `Aplicabilidade` | `municipio: "Aracaju"`, `uf: "SE"`, `descricao: string não vazia` com utilidade local publicada e verificável. Não é cálculo de elegibilidade do cidadão. |
| `DetalheServico` | `servicoId: Id`, `versaoPublicadaId: Id`, `nome: string não vazia`, `explicacao: string não vazia`, `orgao: Orgao`, `aplicabilidade: Aplicabilidade`, `publicadaEm: Instant`, `referencias: ReferenciaPublica[]` com ao menos uma referência, `blocos: BlocoPublicado[]`, `limitesOrientacao: string não vazia`. |
| `ReferenciaPublica` | `referenciaId: Id`, `fonteId: Id`, `nome: string não vazia`, `orgaoNome: string não vazia`, `url: string ou null`, `trechoOuSecao: string ou null`, `dataNaFonte: CalendarDate ou null`, `camposSustentados: string[] não vazia`, `verificacao: VerificacaoFonte`. Identidade, referência e vínculo de evidência pertencem à publicada; estado de verificação é metadado operacional separado. |
| `BlocoPublicado` | `tipo: DOCUMENTOS_REQUISITOS | ETAPAS | ATENDIMENTO`, `itens: ItemPublicado[] não vazia`. Só existe bloco quando há itens publicados; detalhes básicos seguem fora desses blocos. |
| `ItemPublicado` | `itemId: Id`, `ordem: integer >= 1`, `texto: string não vazia`, `referenciaIds: Id[] não vazia`, `urlOficial: string ou null`. IDs apontam para referências da mesma resposta. Texto reúne apenas dados publicados do bloco, sem pressupor esquema físico ou concluir fluxos dedicados futuros. |

> [!NOTE]
> **Semântica de Domínio vs JSON de Snapshots:**
> Em conformidade com a arquitetura evolutiva do InformAju, a persistência de blocos complexos e referências em snapshots imutáveis de versões publicadas (campo `conteudo_detalhes_json`) adota o modelo de documentos por snapshot. O schema desse JSON é estritamente governado e versionado pelos DTOs de saída deste contrato (`BlocoPublicado`, `ItemPublicado`, `ReferenciaPublica`), garantindo que alterações estruturais de domínio não provoquem quebras de contrato retrocompatíveis.

`camposSustentados` identifica caminhos lógicos do conteúdo (`nome`, `explicacao`, `explicacaoBreve`, `orgao`, `aplicabilidade.descricao`, `limitesOrientacao` ou `blocos/{itemId}`). Deve cobrir toda orientação relevante apresentada, inclusive a explicação breve da busca; fonte não é apenas um selo genérico no rodapé. Itens de atendimento podem explicar canal, endereço e horário apenas quando publicados com evidência. `urlOficial` só aparece quando confirmada e sustentada pelas referências; caso contrário fica `null`.

`versaoPublicadaId` permite ao cliente reconhecer mudança de conteúdo; não concede consulta pública de versão histórica. O detalhe usa sempre a publicada vigente no início da leitura e pode terminar com ela mesmo se uma publicação acontecer durante a resposta, conforme CV-05. Não mistura nome de uma revisão com fontes ou datas de outra. Não há persistência offline ou cache com promessa de atualidade neste pacote; respostas públicas usam `Cache-Control: no-store`, a revisar explicitamente se cache for necessário.

### 3.3 Transparência da verificação

`VerificacaoFonte` tem `estado: SEM_TENTATIVA | ULTIMA_TENTATIVA_SUCESSO | ULTIMA_TENTATIVA_FALHOU`, `tentativaRegistradaEm: Instant ou null`, `ultimaVerificacaoBemSucedidaEm: Instant ou null`, `aviso: AvisoFonte ou null`.

`AvisoFonte` tem `codigo: FALHA_DE_FONTE`, `fonteId: Id` e `mensagem: string` com o texto aprovado no ADR-017 e a data de publicação daquela versão. É não nulo somente em `ULTIMA_TENTATIVA_FALHOU`. Sem tentativa registrada com resultado, o estado é `SEM_TENTATIVA`; em coleta ainda em curso, permanece o último resultado registrado, sem inventar sucesso ou falha. Registro da tentativa com resultado e respectivo evento de falha precisa ser consistente e rastreável. A ordem da última tentativa é estável por fonte, não pela ordem em que uma resposta de rede atrasada chega ao consumidor.

O módulo `fontes` só informa estado de fonte de identidade comparável vinculada àquela versão. Mudança de órgão/serviço/documento exige nova identidade, não reinterpretação silenciosa da referência antiga. Sucesso não garante que conteúdo novo foi publicado, nem significa que toda a orientação está atualizada. A ausência de coleta não dispara aviso em dias. Metadados não expõem snapshot, erro técnico bruto, evento interno ou fonte nova ainda não aprovada.

`ULTIMA_TENTATIVA_SUCESSO` significa somente êxito em consultar a fonte. `FALHA_DE_VALIDACAO` e `ALTERACAO_AMBIGUA` posteriores à consulta bem-sucedida são eventos internos de conteúdo; não geram `ULTIMA_TENTATIVA_FALHOU` nem aviso de fonte indisponível. Uma falha de coleta registrada gera o estado de falha; erro ao ler seu registro não é uma nova falha de coleta.

Conforme ADR-020, se CI-01 não fornecer de modo confiável os metadados de qualquer fonte vinculada, os detalhes retornam 503 `CONSULTA_INDISPONIVEL`, sem corpo parcial, `SEM_TENTATIVA` fictício ou omissão silenciosa de aviso. A interface comunica falha temporária do InformAju e oferece tentar novamente. A busca, que não consulta esses metadados neste contrato, pode continuar disponível. Sem tentativa só é informado quando a leitura válida do registro comprova ausência. Fonte externa indisponível com metadados legíveis continua 200 com conteúdo e aviso, como no ADR-017.

### 3.4 Exemplo de busca vazia — dados sintéticos

```json
{
  "data": [],
  "meta": {
    "requestId": "req-exemplo",
    "pagina": 1,
    "tamanhoPagina": 20,
    "totalItens": 0,
    "totalPaginas": 0,
    "maxPagina": 1000,
    "hasLimiteNavegacao": false,
    "hasProxima": false,
    "situacao": "SEM_CORRESPONDENCIA"
  }
}
```

Este exemplo descreve formato, não serviços reais nem uma API já disponível.

## 4. Erros previsíveis

Formato único: `error: {code: string, message: string, requestId: string, details: DetalheErro[]}`; `DetalheErro` contém apenas `field: string` e `code: string`. Sem valores recebidos, stack trace, SQL, credencial, candidata ou cópia integral do termo. `code` é estável; `message` é legível e pode evoluir sem alterar o código.

| HTTP | Códigos e significado |
|---|---|
| 400 | `REQUISICAO_INVALIDA`, `PARAMETRO_DESCONHECIDO`: sintaxe, ID, parâmetros duplicados ou formato inválidos. |
| 401 | `AUTENTICACAO_NECESSARIA`: operação interna protegida sem sessão válida. Nunca obrigatório para leitura pública. |
| 403 | `ACESSO_NEGADO`: conta inativa, papel insuficiente ou defesa CSRF recusada; não retorna conteúdo protegido. |
| 404 | `SERVICO_NAO_DISPONIVEL`: ID válido sem versão pública; indistinguível de ID inexistente na API pública. Não revela que há candidata. |
| 409 | `REVISAO_CONFLITANTE`, `BASE_PUBLICA_CONFLITANTE`, `CLASSIFICACAO_PENDENTE`, `CLASSIFICACAO_CONFLITANTE`, `PLANO_EVENTO_CONFLITANTE`, `ESTADO_CONFLITANTE`, `OPERACAO_EM_ANDAMENTO`: conflito interno, base alterada, classificação ausente/inválida/substituída, plano de destinos divergente ou mesma intenção ainda em execução. |
| 422 | `TERMO_OBRIGATORIO`, `TERMO_MUITO_LONGO`, `TERMO_INVALIDO`, `VALOR_FORA_DO_LIMITE`, `EVIDENCIA_OBRIGATORIA`, `JUSTIFICATIVA_OBRIGATORIA`, `CHAVE_REUTILIZADA_COM_DADOS_DIFERENTES`: formato interpretável, mas dados incompatíveis com a operação. |
| 429 | `LIMITE_DE_REQUISICOES`: limitação de abuso; `Retry-After` em segundos quando calculável. Valores e mecanismo ficam para implantação, sem inventar meta agora. |
| 500 | `ERRO_INTERNO`: falha inesperada do InformAju; detalhes sensíveis não chegam ao cliente. |
| 503 | `CONSULTA_INDISPONIVEL`: leitura do próprio InformAju indisponível; não confundir com fonte oficial indisponível. |

Falha da fonte externa com catálogo disponível continua sendo 200 com conteúdo e aviso. Falha de rede no dispositivo não tem corpo HTTP e é tratada como estado local, preservando o termo. Sem correspondência não é 404/503. Erro ao ler metadados operacionais não é registrado falsamente como falha da fonte oficial.

## 5. Contratos internos mínimos do monólito

São operações lógicas, não endpoints públicos nem escolha de classes. O contexto autenticado é construído por infraestrutura confiável a partir da sessão; autor, papéis e concessões não são aceitos como afirmações no payload. Na confirmação da operação, `acessos` valida conta/papel vigente. Automações não são convertidas em principal humano.

| ID e provedor | Consumidor e entrada | Saída e garantias |
|---|---|---|
| CI-01 `fontes.consultarVerificacao` | `catalogo`: conjunto de `fonteIds: Id[]` extraído das referências da versão pública lida. | Um estado por ID solicitado, com último resultado comparável e correlação interna ao evento. Nenhum conteúdo coletado ou fonte extra vai à resposta pública. ID inválido ou falha interna não vira “sucesso de coleta”. |
| CI-02 `catalogo.prepararCandidata` | `atualizacao`: `eventoOrigemId: Id`, `planoEventoId: Id`, `servicoId: Id`, `conteudoNormalizado: ConteudoCandidataEntrada`, `referenciasOficiais: EvidenciaCorrecao[]`. Serviço deve pertencer ao plano fechado CI-12; conteúdo/evidências novos usam chaves locais para itens. | `{candidataId: Id, revisaoAtual: integer >= 1, resultado: CRIADA | JA_ASSOCIADA, mapaItensCriados: MapeamentoItem[]}`. Evento válido de inclusão/alteração; falha/ambiguidade não cria candidata automaticamente. Cria só `CANDIDATA` e registra conclusão desse destino no catálogo atomicamente. Não conclui o evento inteiro nem altera a pública. |
| CI-03 `catalogo.consultarCandidata` | `governanca`: contexto humano e `candidataId: Id`. Exige algum papel interno permitido para leitura na matriz aprovada. | Conteúdo candidato atual, estado, revisão e evidências/histórico para fila/edição. Não é leitura vinculada à análise nem substitui a comparação retornada por CI-07 para decidir; não reutilizar na API pública/IA. |
| CI-04 `governanca.corrigirCandidata` → CI-11/10 de `catalogo` | Contexto humano; `candidataId: Id`, `revisaoEsperada: integer >= 1`, `alteracoes: Alteracao[] não vazia`, `evidencias: EvidenciaCorrecao[] não vazia`, `comentario: string ou null`, `chaveIntencao: Id`. | `{edicaoId: Id, candidataId: Id, revisaoAnterior: integer, revisaoAtual: integer, mapaItensCriados: MapeamentoItem[]}`. Exige editor vigente, revisão e fonte oficial. CI-11 calcula plano sem salvar conteúdo; governança grava histórico; CI-10 confirma conteúdo/revisão/vínculos somente com recibo de auditoria, atomicamente. Não há outro comando de escrita de correção exposto pelo catálogo. |
| CI-05 `governanca.decidirCandidata` → CI-08 de `catalogo` | Contexto humano; `candidataId: Id`, `analiseId: Id`, `revisaoEsperada: integer >= 1`, `basePublicaEsperada: BasePublica`, `resultado: PUBLICAR | REJEITAR`, `evidenciasConsultadas: Evidencia[] não vazia`, `justificativa: string ou null`, `classificacaoId: Id ou null`, `confirmacaoQualificadaId: Id ou null`, `chaveIntencao: Id`. | `{decisaoId: Id, candidataId: Id, revisaoDecidida: integer, estadoFinal: PUBLICADA | REJEITADA, decididaEm: Instant}`. Exige revisor vigente, análise registrada e revisão exata. Publicação compara base e exige classificação válida; rejeição exige justificativa. Recebe o resultado de CI-08, não altera tabelas do catálogo diretamente. |
| CI-06 `acessos.validarOperacao` | `catalogo` na confirmação protegida, ou limite de entrada de `governanca`: contexto confiável e `operacao: CONSULTAR_CANDIDATA | CORRIGIR_CANDIDATA | DECIDIR_CANDIDATA`. | Valida pessoa, conta ativa e papel vigente; falta de autoridade recusa. Não devolve credenciais nem concede papel. Resultado preliminar não é passe permanente e não substitui validação serializada no momento da gravação. |
| CI-07 `governanca.iniciarRevisao` → `catalogo` | Contexto humano; `candidataId: Id`, `revisaoEsperada: integer >= 1`, `chaveIntencao: Id`. Exige papel vigente de revisor, com a mesma validação protegida da capacidade de decidir em CI-06. | `{analiseId: Id, candidataId: Id, revisaoAtual: integer, basePublicaAnalisada: BasePublica, estado: EM_REVISAO, comparacao: ComparacaoAnalise}`. Conteúdo/evidências e base são capturados na mesma leitura, registrados como snapshot da análise pela governança e devolvidos integralmente nessa resposta. Revisão incorreta/estado decidido é conflito. Nova análise em `EM_REVISAO` registra comparação nova sem duplicar transição. |
| CI-08 `catalogo.confirmarDecisaoHumana` | Somente participação no fluxo CI-05: `contextoHumano: ContextoConfiavel`, `recibo: ReciboDecisaoTransacional`, `unidadeTrabalho: ContextoTransacional`. Não aceita substituto JSON do recibo. | Resultado final de CI-05. Verifica procedência transacional, conteúdo da decisão, análise, base, revisão, evidência, classificação, estado e autorização vigente antes de alterar estado/versão. Recibo inexistente, fabricado, de outra transação/pessoa/operação ou não ligado ao registro da decisão é recusado. |
| CI-09 `governanca.registrarClassificacao` | Contexto de revisor vigente; `analiseId: Id`, `candidataId: Id`, `revisaoEsperada: integer`, `classificacaoAnteriorEsperada: ReferenciaClassificacao`, `classe: ROTINEIRA_CLARA | SENSIVEL_OU_AMBIGUA`, `evidencias: Evidencia[] não vazia`, `fundamentacao: string não vazia`, `chaveIntencao: Id`. | `{classificacaoId: Id, analiseId: Id, revisaoClassificada: integer, classe: enum, classificacaoSubstituidaId: Id ou null}`. Registro imutável e troca atômica da referência vigente da candidata; concorrência ou referência esperada antiga gera 409. Substituição invalida a anterior para publicar, preservando histórico. Não é decisão de publicação nem permite classificação humana presumida de automação. |
| CI-10 `catalogo.confirmarCorrecaoAuditada` | Apenas fluxo CI-04: `contextoHumano: ContextoConfiavel`, `plano: PlanoCorrecao`, `recibo: ReciboEdicaoTransacional`, `unidadeTrabalho: ContextoTransacional`. | Resultado de CI-04. Recusa plano/recibo fabricado, auditoria ausente ou divergente, pessoa/intenção/transação erradas, revisão antiga ou editor revogado. Confirma revisão/conteúdo/vínculos somente com participação real do escritor de histórico de governança; versão publicada não muda. |
| CI-11 `catalogo.planejarCorrecao` | Governança em CI-04, contexto de editor vigente e os mesmos dados de conteúdo/evidência/intenção. | `PlanoCorrecao` opaco, restrito à unidade de trabalho: candidata/revisões, autor/intenção, transformação antes/depois, evidências remapeadas e mapa de IDs criados. Não grava conteúdo, revisão ou fonte pública; não confirma transação de correção sozinho. IDs são reservados pelo servidor, não escolhidos pelo cliente. |
| CI-12 `fontes.fixarDestinosEvento` | `atualizacao`: `eventoOrigemId: Id`, `servicoIds: Id[] distintos e não vazio`, `mapeamentoRef: string não vazia` que identifica a configuração/evidência usada para mapear o evento. | `{planoEventoId: Id, eventoOrigemId: Id, servicoIds: Id[], mapeamentoRef: string}` imutável, persistido antes de executar destinos. Repetir o mesmo plano devolve o mesmo ID; conjunto/ref diferentes no mesmo evento geram 409 `PLANO_EVENTO_CONFLITANTE`, sem substituir o plano. |
| CI-13 `atualizacao.consultarProgressoEvento` | `eventoOrigemId: Id`, acesso operacional interno confiável; lê plano de fontes e registros CI-14 do catálogo. | `{eventoOrigemId: Id, planoEventoId: Id ou null, estado: PENDENTE_PLANO | EM_PROCESSAMENTO | CONCLUIDO, destinos: ProgressoDestino[]}`. Evento só está concluído com plano fechado válido e todos os destinos concluídos. Resultado é projeção derivada, não flag aceita do worker. |
| CI-14 `catalogo.consultarProcessamentoDestinos` | `atualizacao`: `eventoOrigemId: Id`, `planoEventoId: Id`, `servicoIds: Id[]` do plano. Não é operação pública nem de IA. | Um `ProgressoDestino` por serviço: `{servicoId: Id, estado: PENDENTE | CONCLUIDO, candidataId: Id ou null}`. Somente conclusão gravada com a associação CI-02 pode ter `CONCLUIDO`; ausência de registro é pendência, falha de leitura é erro interno. Não há consulta de conteúdo candidato por esse contrato. |

Tipos internos:

- `BasePublica`: união explícita `{estado: SEM_PUBLICADA}` ou `{estado: PUBLICADA, versaoPublicadaId: Id}`. `null` ou campo omitido não significam primeira publicação. Base de análise é registrada pelo servidor em CI-07 e devolvida à pessoa junto da comparação; a enviada em CI-05 deve coincidir com esse registro, não ser substituída silenciosamente pela mais recente.
- `RegistroAnalise`, sob controle de `governanca`: ID, pessoa, candidata/revisão, base pública e snapshot imutável de `ComparacaoAnalise`. CI-07 registra nova análise quando necessária; primeira publicação tem base `SEM_PUBLICADA`. Reanálise exige nova conferência humana, não só trocar o ID de base para contornar conflito.
- `ComparacaoAnalise`: `candidata: {candidataId: Id, revisao: integer, conteudo: ConteudoCandidata, referencias: Evidencia[]}`, `base: {estado: SEM_PUBLICADA}` ou `{estado: PUBLICADA, versaoPublicadaId: Id, conteudo: ConteudoCandidata, referencias: Evidencia[], publicadaEm: Instant}`, `diferencas: DiferencaCampo[]` calculadas pelo servidor com caminho, antes/depois. O snapshot inclui itens/IDs e vínculos de evidência, não apenas um hash. Sem base publicada, diferenças são inclusões. ID/revisão/base do envelope coincidem com os da comparação; não compor comparação com leituras posteriores de CI-03.
- `ReferenciaClassificacao`: união `{estado: AUSENTE}` ou `{estado: PRESENTE, classificacaoId: Id}`. Referência vigente é projeção mutável sob controle de governança, separada dos registros históricos imutáveis; troca/invalidação não apaga o registro anterior.
- `ReciboDecisaoTransacional`: referência opaca, não serializável como entrada HTTP/evento, à decisão escrita por `governanca` na unidade de trabalho atual. Seu descritor imutável contém decisão/intenção, pessoa, análise, candidata/revisão, base esperada, resultado, evidências, classificação/confirmação aplicáveis e justificativa. Procedência depende do registro transacional de participação descrito abaixo, não de uma string “originado em governanca”.

- `ConteudoCandidata`: nome, explicação, explicação breve, órgão, aplicabilidade, limites da orientação e blocos normalizados; dados externos validados, nunca tratados como instruções. A explicação breve integra a revisão humana, não uma síntese criada após publicação. O schema de escrita e validações de domínio devem impedir gravar campos de autorização, estado público, autoria ou datas de decisão.
- `ConteudoCandidataEntrada`: mesmos campos de conteúdo, mas cada item novo declara `chaveLocal` em vez de `itemId`/`referenciaIds`; esses IDs/vínculos são gerados pelo catálogo a partir das evidências de entrada. Campos de autoria, estado, papéis, datas de decisão e IDs persistentes de itens novos são recusados.
- `Evidencia`: `fonteId: Id`, `trechoOuSecao: string ou null`, `camposSustentados: string[] não vazia`. IDs de fonte precisam existir e estar cadastrados como oficiais; indicar uma URL nova não cadastra/aprova a fonte automaticamente. Referência estruturalmente válida não comprova verdade do texto: revisor confere correspondência humana com a evidência.
- `Alteracao`: união de operações explicitadas na seção 5.2; campos escalares e operações de itens são separados. Estado, autor, permissões e troca de identidade de item existente nunca são editáveis. Antes/depois e IDs persistentes de itens novos são calculados pelo servidor.

CI-07 é a única fonte da comparação usada para decisão neste pacote. A interface substitui a comparação antiga pela resposta completa antes de habilitar ação associada ao novo `analiseId`; durante carregamento/erro, a comparação anterior não é associada ao novo ID. Não se registra “conteúdo efetivamente lido pelo humano” como certeza: o servidor identifica o snapshot entregue; a confirmação humana se refere explicitamente a ele. Retry da mesma intenção CI-07 devolve o snapshot original, não troca a base sob o mesmo ID. Se a base/candidata mudar depois, as verificações finais geram conflito e exigem nova análise, sem remendar só o ID.

### 5.1 Procedência da decisão e fronteira protegida — desenho aprovado

Separar a orquestração CI-05 da confirmação CI-08. A infraestrutura neutra de unidade de trabalho mantém um registro de participantes fixado na composição do monólito: apenas o escritor de decisão de `governanca` recebe a capacidade de registrar uma decisão humana e obter um recibo. Essa capacidade não é parte de DTO, método público de emissão genérica ou parâmetro declarando o módulo de origem.

Fluxo verificável:

1. CI-05 recebe pedido de decisão da sessão humana validada e carrega, por operações próprias, a análise, classificação e evidências registradas. Não aceita autoria, papéis ou recibo enviados pelo cliente.
2. `governanca` grava sua decisão ainda não confirmada na transação corrente, usando seu próprio escritor. A unidade de trabalho só emite o recibo após esse participante registrar a gravação real, seu identificador e o descritor imutável ligado à intenção e pessoa. Não emite recibo por simples apresentação de IDs/dados pelo chamador.
3. CI-08 verifica no registro da unidade corrente a identidade do recibo, participante emissor, existência da gravação pendente, digest do descritor, pessoa/analise/intenção e ausência de reutilização. Descritor é fornecido como projeção transacional validada; `catalogo` não consulta/escreve diretamente nas tabelas de governança nem chama esse módulo. Não há dependência de negócio reversa.
4. `catalogo` valida os fatos sob seu controle e autorização em `acessos`: candidata, revisão, estado, referência/evidência vinculada, base pública atual e conta/papel vigente. Classificação e confirmação têm de coincidir com as referências registradas e vinculadas àquela análise/revisão, não com flags do payload. As validações preliminares de governança não substituem esses controles.
5. Só então registra a transição e troca da pública no próprio escritor, consumindo o recibo na mesma unidade. Falha de qualquer participante desfaz decisão e promoção; recibo deixa de valer com fim/rollback da transação. A confirmação final só ocorre se os participantes de decisão e catálogo concluírem juntos.

Uma chamada direta a CI-08 com DTO fabricado, recibo de transação encerrada ou contexto de automação é recusada, mesmo com IDs reais de candidata/revisor. A arquitetura confia no código de infraestrutura/participantes autorizados do próprio backend; não pretende resistir a comprometimento arbitrário do processo. O mecanismo concreto de identidade do recibo, restrição de construção e participação transacional precisa ser escolhido e testado na preparação técnica, sem presumir que anotação, nome de classe ou convenção verbal bastem. O desenho lógico foi aprovado no ADR-021; as quatro decisões anteriores do ADR-020 não constituíam essa aprovação integral.

#### Classificação vigente e substituição

Existe no máximo uma referência de classificação vigente por candidata, válida somente para sua revisão/análise. CI-09 compara `classificacaoAnteriorEsperada` com essa referência sob serialização comum à decisão/correção; sem referência, a entrada deve declarar `AUSENTE`, não presumir valor padrão. Se outra classificação foi registrada, o pedido antigo gera 409 `CLASSIFICACAO_CONFLITANTE`. Caso coincida, grava C2 e troca a referência de C1 para C2 na mesma transação, preservando ambos no histórico. Só C2 pode embasar nova publicação; C1 não fica reutilizável por continuar tendo revisão/análise corretas.

CI-05 registra no recibo a classificação vigente validada pelo escritor de governança e sua referência/geração; CI-08 exige esse registro de validação como participante da unidade de trabalho. A serialização por candidata permanece até o commit, cobrindo CI-09, correção, reanálise e decisão: validação de C1 antes de C2 não pode ser usada para confirmar depois de C2. Se C2 vencer, publicação com C1 é recusada; se publicação vencer, CI-09 posterior encontra versão decidida e é recusada, sem modificar a decisão histórica. Cliente não transmite a referência vigente como prova de si própria.

Nova classificação também invalida confirmações qualificadas ligadas à anterior, mesmo quando conserva a classe; reanálise/edição invalida a referência vigente para publicação na mesma transação. Uma classificação posterior numa análise velha não reativa esse registro: CI-09 exige análise/revisão/base ainda válidas. Casos contraditórios não coexistem como alternativas publicáveis. Esse registro mínimo está aprovado na Tarefa 6; não conclui a política detalhada de triagem.

#### Correção com participação obrigatória do histórico

CI-04 usa a mesma infraestrutura neutra de participação, com operação e capacidade específicas de edição, não o recibo de decisão:

1. Após reservar/verificar a intenção, governança pede CI-11. O catálogo valida revisão e conteúdo/evidência, calcula antes/depois e IDs novos em `PlanoCorrecao`, mantendo serialização da candidata até o final. O plano não altera dados; revisão/estado/papel serão verificados novamente na confirmação.
2. O escritor de histórico de governança registra `EDICAO_CANDIDATA` e referências de evidência para o plano, incluindo autor da sessão, candidata, revisões anterior/nova, antes/depois, fonte e comentário opcional. Registra também a invalidação de análise/classificação/confirmação para publicação. Tudo ainda pertence à transação não confirmada.
3. Somente após esse participante registrar a gravação real, a infraestrutura emite `ReciboEdicaoTransacional`: identidade opaca ligada ao `edicaoId`, plano/digest, pessoa, candidata/revisões, intenção, evidência e unidade corrente. Não é construtível por DTO, afirmação de autor ou recibo de decisão.
4. CI-10 verifica identidade/procedência do recibo e igualdade exata entre plano e registro de auditoria, incluindo remapeamento de itens, além da conta/editor vigente, revisão e estado sob os controles do catálogo. Só então aplica plano e aumenta revisão; commit exige participação de histórico/invalidação e catálogo. Auditoria indisponível, ausente/divergente ou falha posterior desfaz toda a edição.

Não existe porta alternativa de alteração de candidata que aceite apenas editor, fonte e revisão. CI-11 isolado não salva; CI-10 direto sem recibo de histórico válido é recusado. Recibo não pode trocar decisão por edição, pessoa, plano ou transação; termina com commit/rollback. O catálogo recebe a projeção comprovada pelo contexto transacional, sem consultar tabelas de governança ou criar dependência reversa. Recibo e plano são desenhos aprovados a verificar na preparação técnica, não software existente.

CI-04 pode corrigir `CANDIDATA` ou `EM_REVISAO`; correção aumenta a revisão e invalida decisão sobre número anterior. Para CI-05, a passagem a `EM_REVISAO` ocorre por CI-07, operação interna humana protegida com transição auditada antes da confirmação final; candidata já decidida é conflito. Não há publicação apenas por abrir a tela ou clicar em “corrigir”.

CI-05/08 não aceitam flag “já autorizado” ou `revisorId` arbitrário. Para publicar, CI-08 compara também a base pública registrada na análise com a atual, sob a mesma serialização da troca da pública; diferença gera 409 `BASE_PUBLICA_CONFLITANTE`, sem confirmação de decisão final ou transição. Duas candidatas A/B analisadas sobre V0 não podem ambas substituir V0: após publicar B, A exige nova análise sobre B, inclusive quando as duas primeiras análises tinham base `SEM_PUBLICADA`. Rejeição motivada não altera a pública e não exige que sua base permaneça vigente; ainda exige candidata/revisão exatas. Revogação, edição e publicação são serializadas: se revogação/edição vencer, a decisão antiga é recusada; se a decisão vencer, permanece auditada e a operação posterior respeita o novo estado.

O acúmulo de editor e revisor permite revisar edição própria apenas nas condições do ADR-019. A aprovação do ADR-020 exige classificação registrada e válida para a análise/revisão: ausência, vínculo errado ou fundamento invalidado gera 409 `CLASSIFICACAO_PENDENTE`. Regra conservadora aprovada neste pacote: toda edição de conteúdo/evidência invalida análise, classificação e confirmação anteriores para publicação; nova revisão exige nova análise/classificação, sem reaproveitamento automático. Mudança da base pública também exige reanálise e classificação vinculada à nova análise. Correção autorizada e rejeição motivada continuam possíveis.

`ROTINEIRA_CLARA` exige registro humano CI-09 com fonte/evidência clara, não inferência a partir de `confirmacaoQualificadaId = null`. `SENSIVEL_OU_AMBIGUA` exige também confirmação qualificada registrada para os mesmos fundamentos, análise e revisão. `confirmacaoQualificadaId` aponta para registro existente, não um checkbox que dispensa conferência. A triagem detalhada e o schema completo da confirmação permanecem pendentes; até sua especificação/validação, esses casos não são declarados prontos para implementação ou publicação. CI-09 é registro mínimo aprovado, não aprovação automática da triagem inteira.

### 5.2 Transformação de correção em referências publicáveis — desenho aprovado

Entrada de `Alteracao` é união discriminada, sempre com `chaveAlteracao: Id` local única dentro da intenção:

| Operação | Campos específicos permitidos |
|---|---|
| `ALTERAR_CAMPO` | `campo: nome | explicacao | explicacaoBreve | orgao | aplicabilidade | limitesOrientacao`, `novoValor` do tipo do campo. Não aceitar substituir `blocos` inteiros por essa operação. |
| `ADICIONAR_ITEM` | `tipoBloco: enum`, `chaveLocal: Id` temporária, `ordem: integer >= 1`, `texto: string não vazia`, `urlOficial: string ou null`. Não recebe `itemId` persistente. |
| `ALTERAR_ITEM` | `itemId: Id` existente na revisão esperada e campos de conteúdo/ordem/URL a alterar; omissão conserva, `null` só para campo anulável. Identidade e bloco de origem não são alteráveis. |
| `REMOVER_ITEM` | `itemId: Id` existente na revisão esperada; registro antes/depois e evidência de remoção obrigatórios. |
| `SUBSTITUIR_ITEM` | `itemId: Id` a remover e descrição de novo item como em `ADICIONAR_ITEM`, com `chaveLocal` nova; não reutiliza identidade do removido. |

`EvidenciaCorrecao` contém `fonteId: Id`, `trechoOuSecao: string ou null` e `alvos: AlvoEvidencia[] não vazio`. Alvos são união explícita: `{tipo: CAMPO, campo: enum}`, `{tipo: ITEM_EXISTENTE, itemId: Id}`, `{tipo: ITEM_NOVO, chaveLocal: Id}` ou `{tipo: REMOCAO, chaveAlteracao: Id}`. A evidência de uma substituição cobre tanto a remoção quanto o item novo. O alvo de remoção fica no histórico, não vira caminho de item inexistente na nova revisão.

CI-11 valida todas as operações/alvos antes de aplicar: chaves locais únicas e dentro da mesma intenção, fontes existentes, nenhum alvo desconhecido e no máximo uma operação por item existente/campo escalar. Itens novos não recebem identidade persistente do cliente. Para cada `chaveLocal`, o servidor reserva um ID novo distinto em `PlanoCorrecao` e remapeia atomicamente evidências `ITEM_NOVO` para esse ID; só após a confirmação os caminhos publicáveis usam `blocos/{itemId}`. `MapeamentoItem` é `{chaveLocal: Id, itemId: Id}`; CI-04 retorna a lista para o cliente atualizar a edição. Chaves locais podem ser reutilizadas em outra intenção, nunca se tornam identidade pública ou referência a item de outra candidata.

Retry da mesma intenção confirmada retorna o mesmo resultado/mapa, sem novos IDs. Alterar operação, chave local ou evidência sob a mesma intenção é payload diferente e gera 422. Falha/rollback não confirma item nem fonte ativa; chaves reservadas sem efeito não autorizam publicação. CI-02, ao criar candidata normalizada, usa a mesma regra de IDs atribuídos pelo catálogo e alvos locais de itens novos (sem permitir remoções); a associação evento/serviço idempotente devolve o mapa originalmente confirmado, para não depender de IDs adivinhados pela pipeline.

CI-04 deve tratar alterações e evidências como uma única transformação da revisão:

- Evidência enviada cobre todos os campos/itens alterados, inclusive `explicacaoBreve`; não basta referência apenas no histórico, exceto alvos de remoção que comprovam o ato sem apontar conteúdo inexistente. Campos sem vínculo suficiente impedem salvar a transformação, com 422 `EVIDENCIA_OBRIGATORIA`.
- Na nova revisão, `catalogo` cria/associa referências estáveis da candidata para as evidências recebidas e substitui os vínculos dos campos alterados. Vínculos antigos só permanecem em campos inalterados que ainda sustentam; não acompanham automaticamente texto substituído.
- Identidade do item é mantida quando o mesmo item é corrigido; remoção elimina seus vínculos ativos. Substituição por item distinto gera novo ID e evidências próprias. Referência sem uso na nova revisão sai do conjunto publicável, permanecendo no histórico anterior; não se apaga histórico.
- Todos os `referenciaIds` dos itens resolvem para referências da mesma revisão, sem órfãos; `camposSustentados` cobre o conteúdo orientativo da nova revisão, sem caminhos de itens removidos. Texto e links de atendimento não recebem origem por proximidade visual.
- O servidor calcula a associação antes/depois e emite `edicaoId`; governança registra autoria, comentário e evidência de edição na mesma unidade transacional. Ao publicar, CI-08 verifica essa integridade e congela o conteúdo/vínculos daquela revisão. Fonte estruturalmente oficial ainda precisa de conferência humana do sentido do texto.

Não criar URL, trecho ou evidência para preencher lacuna. Uma transformação que perde a cobertura de um campo relevante é recusada, em vez de expor referência antiga enganosa.

### 5.3 Repetições e resultado desconhecido

- CI-02 usa chave estável por evento/serviço, permitindo que um evento de fonte afete serviços distintos sem duplicar candidata para o mesmo par. Gravar conclusão do destino/associação e candidata é atômico sob unicidade; não marca evento inteiro como concluído. Reentrega concorrente encontra o mesmo resultado/mapa de IDs. Mesmo par com conteúdo incompatível é conflito, não sobrescrita de candidata editada.
- CI-04/05/07/09 recebem `chaveIntencao` criada uma vez pela origem para a intenção humana e reutilizada em retries. Escopo: pessoa autenticada, operação e chave; hash dos dados inclui candidata, revisão, análise/base/classificação/referência anterior esperada e os campos de conteúdo/decisão/evidência/chaves locais presentes naquela operação. Não inclui recibo, plano ou IDs transacionais/persistentes novos gerados pelo servidor. Unicidade e confirmação são atômicas com os efeitos; não usar “verificar e depois inserir” sem exclusão concorrente. CI-08 participa da intenção CI-05; CI-10/11 participam da intenção CI-04, sem criar efeito/intenção independente.
- Mesma intenção concluída devolve o resultado original sem nova edição/decisão, após validar acesso vigente. Mesma chave com dados diferentes gera 422; duplicata em execução gera 409. Estado desconhecido por timeout não autoriza nova chave nem nova publicação: consultar/repetir a mesma intenção até determinar o resultado. Se não for determinável, falhar de forma fechada e exigir reconciliação, sem adivinhar que não houve efeito.
- Metadados da intenção precedem qualquer efeito e são confirmados com o efeito no banco do monólito. Tentativa abortada não deixa publicação parcial. Replays após revogação não divulgam dados protegidos nem reexecutam efeito.
- Retenção precisa cobrir a maior janela de reentrega, recuperação e reconciliação; não se escolhe prazo em horas aqui. Implantação deverá definir essa janela antes de expirar chaves; intenção de resultado desconhecido nunca é descartada para liberar repetição.

### 5.4 Destinos de evento e retomada parcial — desenho aprovado

Antes de CI-02, atualização identifica o conjunto completo de serviços afetados usando mapeamento registrado e fixa o plano CI-12 por operação própria de fontes. Se não for possível estabelecer o conjunto completo, permanece `PENDENTE_PLANO`; zero destinos não significa automaticamente processamento concluído ou descarte autorizado. Regras de descarte e tratamento de mudanças no próprio mapeamento continuam na triagem pendente. Falha de coleta/ambiguidade não ganha plano de candidatas automaticamente.

CI-12 compara destinos como conjunto canônico de IDs, não pela ordem da lista. CI-02 consulta o plano registrado em fontes e verifica ID, evento e associação do serviço; uma lista/flag passada pelo worker não comprova plano fechado. Conteúdo original por destino e sua evidência permanecem ligados à deduplicação do evento/serviço, inclusive sob reentrega concorrente.

Depois de fechado, o plano é imutável e suas associações de evento/serviço são independentes. O catálogo guarda cada conclusão de destino junto da candidata correspondente na mesma transação CI-02. `status_processamento` global do evento, citado no modelo lógico, deve refletir a projeção CI-13, não ser alterado para concluído ao terminar um destino. Se for materializado em fontes para operação, só pode copiar o resultado derivado de todos os destinos; valor materializado antigo nunca basta para pular a recuperação. Atualização usa as operações de fontes/catálogo; nenhum escreve diretamente em tabelas alheias e fontes não chama catálogo.

Exemplo: E tem plano fechado `[S1, S2]`. Após S1 confirmar, S1 está `CONCLUIDO`, S2 está `PENDENTE` e E está `EM_PROCESSAMENTO`. Se houver queda, a retomada carrega o mesmo plano e lê CI-14: não duplica S1 e tenta S2. E só passa a `CONCLUIDO` após confirmar S2. Falha/ambiguidade de S2 mantém pendência e diagnóstico, não sucesso fictício. Rejeitar depois uma candidata já criada não desfaz a conclusão da preparação daquele destino; a decisão humana é outro estado/fluxo.

Não se altera a lista para retirar serviço que falhou e declarar sucesso. Mudança real dos destinos de um plano fechado requer reconciliação explícita/auditável a especificar antes de permitir essa operação; contrato atual a recusa. A disponibilidade de mapeamento correto é premissa a verificar no primeiro conector, não garantia de descobrir todos os serviços em qualquer página oficial. Progresso global exige leitura confiável; falha ao ler plano/destinos não produz `CONCLUIDO`.

HTTP da área interna, autenticação/convites/recuperação, telas da fila e triagem completa não são desenhados integralmente neste pacote. Os contratos lógicos acima definem o limite que seus futuros adaptadores deverão respeitar; não criam rota pública de escrita nem autorizam uso administrativo no Mobile.

## 6. Limites de confiança e proteção

| Limite/ameaça | Controle previsto |
|---|---|
| Cliente tenta pedir candidata ou inserir estado de publicação | Allowlist de parâmetros/retornos; separar leitura pública de leitura interna; recusar campos desconhecidos. |
| Cliente ou evento falsifica pessoa/papel/decisão | Contexto de sessão confiável, autorização vigente no comando protegido e automação sem papel humano. |
| Conteúdo externo injeta instruções/HTML/URL perigosa | Schema validado na entrada, texto simples escapado na apresentação, URLs permitidas; nunca executar conteúdo externo ou consultar URL enviada à busca. |
| Repetição/conflito substitui revisão analisada | Revisão esperada, unicidade da intenção, transação e serialização contra edição/revogação. |
| Histórico privado ou dados pessoais vazam | DTO público explícito; erros mínimos; não registrar termo bruto, cookies, tokens ou payloads completos em telemetria. |
| Busca muito grande ou tráfego abusivo | Limites de termo/página e respostas 429; parâmetros de infraestrutura ficam pendentes. |

Fonte oficial indisponível é dado operacional; falha de autorização é recusa; erro do próprio backend é falha do sistema. Não misturar os três casos. Sessão no servidor e defesa CSRF das ações internas preservam o ADR-016. A lista de origens Web autorizadas, retenção dos logs e proteção administrativa são escolhas futuras, não permissões inferidas.

## 7. Critérios de verificação futura

| ID | Cenário de contrato | Rastreio |
|---|---|---|
| CT-01 | Busca por nome/explicação, acentos/caixa equivalentes, prioridade e desempate estáveis; vazio, parâmetros inválidos e limites com erros previstos. | CV-01/03/04 |
| CT-02 | Catálogo vazio, ausência de correspondência e página excedida distinguíveis de falha; totais e itens coerentes dentro da resposta. | CV-04/09 |
| CT-03 | Serviço com apenas candidata retorna 404 público, sem divulgar sua existência interna; campos privados não aparecem em busca/detalhes. | CV-02/05; ADR-004 |
| CT-04 | Dados, fontes, blocos e datas de uma resposta pertencem à mesma versão, inclusive sob publicação concorrente. | CV-05/06/07 |
| CT-05 | Referências cobrem orientação relevante; link ausente não gera destino falso; cliente não interpreta texto como HTML executável. | CV-06/10 |
| CT-06 | Falha/sucesso/ausência de tentativa por fonte vinculada produzem aviso correto sem coleta síncrona; mudar configuração técnica não reinterpreta identidade oficial. | CV-08/11; ADR-017 |
| CT-07 | Busca/detalhes não exigem login; área interna exige sessão e papel atual; administração/edição não herdam publicação e IA/evento não publica. | CV-12; ADR-016/018 |
| CT-08 | Edição com revisão antiga ou fonte inexistente é recusada; edição válida grava revisão e auditoria juntas, sem alterar a pública. | CI-04; ADR-016 |
| CT-09 | Publicação direta sem decisão humana ou após revogação é recusada; promoção parcial é impossível; decisão só promove a revisão analisada. | CI-05/06; ADR-016/018 |
| CT-10 | Reentrega concorrente do evento não duplica candidata; retry de intenção não duplica edição/decisão; chave com dados diferentes falha e timeout não permite efeito novo presumido. | Mapa aprovado; CI-02/04/05 |
| CT-11 | Edição própria rotineira exige ambos os papéis; caso sensível sem confirmação qualificada permanece pendente. | ADR-005/019 |
| CT-12 | Erros públicos não contêm termo, stack trace, segredos ou candidata; falha externa com catálogo disponível retorna conteúdo e aviso, não 503 fictício. | CV-04/08; minimização |
| CT-13 | A/B analisadas sobre a mesma base: publicação de B impede publicação de A até nova análise; mesmo teste com base `SEM_PUBLICADA`. Rejeição motivada de A não remove B. | ADR-020; CI-05/08 |
| CT-14 | CI-08 com DTO fabricado, recibo de outra transação/pessoa, rollback ou sem gravação de decisão é recusado; perda de auditoria impede a promoção. Nenhum acesso direto a tabelas de outro módulo é necessário. | CI-08; ADR-018 |
| CT-15 | Classificação ausente, automática, de revisão/análise errada ou invalidada por edição bloqueia publicação; correção/rejeição motivada continuam possíveis. Reanálise sobre base nova não reaproveita classificação silenciosamente. | ADR-020; CI-09 |
| CT-16 | Fonte nova em correção substitui vínculos dos campos alterados; remoção/substituição de item não deixa referência órfã; explicação breve da busca também possui cobertura de evidência na revisão publicada. | Seção 5.2; CV-06 |
| CT-17 | Falha interna de CI-01 retorna 503 nos detalhes, não `SEM_TENTATIVA`/aviso de falha oficial; coleta bem-sucedida com validação falha/ambiguidade não mostra fonte indisponível. | ADR-017/020 |
| CT-18 | Página 0, negativa ou >1000 gera 422 sem consulta; página de formato inválido gera 400; página válida além dos resultados gera 200 vazio. No teto, `hasProxima` é falso e a interface orienta refinar; custo de busca/contagem será medido separadamente. | Limite aprovado da seção 3.1 |
| CT-19 | C1 rotineira é substituída por C2 sensível na mesma candidata/revisão/análise: decisão com C1 falha. Corrida CI-09/08 tem ordem serial e não permite C1 confirmar após C2; duas trocas com a mesma referência anterior não vencem juntas. | Classificação vigente, seção 5.1 |
| CT-20 | CI-10 direto com editor válido, fonte e revisão corretos, mas sem recibo de histórico, falha; recibo de decisão não vale como edição. Falha/divergência no histórico/invalidação desfaz conteúdo/revisão, sem perda silenciosa de auditoria. | CI-04/10/11; ADR-016/018 |
| CT-21 | Tela com comparação de V0 inicia análise sobre V1: CI-07 fornece comparação completa de V1 e a interface substitui a antiga antes de vincular nova ação. Retry devolve snapshot original; publicação posterior gera conflito, não mudança silenciosa da comparação sob o mesmo ID. | CI-07; ADR-020 |
| CT-22 | Adição/substituição associa evidência por chave local e confirma ID gerado pelo servidor; alvos inexistentes/chaves duplicadas são recusados. Remoção conserva evidência histórica sem vínculo ativo órfão; retry devolve o mesmo mapa. | CI-02/04/11; seção 5.2 |
| CT-23 | E tem destinos S1/S2: queda após S1 não conclui E; retomada não duplica S1 e processa S2. Plano desconhecido/vazio ou leitura falha não gera conclusão; lista divergente não apaga destino pendente. | CI-12/13/14; seção 5.4 |
| CT-24 | U+0301, U+0345 e combinações somente de marcas/espaços são recusados na entrada original antes do case folding, sem consulta. Verificação final ainda recusa resultado normalizado vazio. `é` composto/decomposto tem aceitação/correspondência equivalentes nos limites funcionais 200/201. Entrada >2048 é recusada antes de normalização, controles vedados não somem silenciosamente. | Seção 3.1; equivalência aprovada |

A omissão do termo bruto em telemetria inclui sanitizar a query string nos logs HTTP de aplicação/infraestrutura; usar GET não autoriza guardar a URL completa da busca em logs. CI-07 também precisa de teste de revisão, autorização e repetição sem transição duplicada.

Houve conferência documental e reconciliação dos materiais de três ciclos trazidos por Gabriel: v0.1.0, v0.2.0 e um complemento delimitado sobre U+0345 na v0.3.0. O último material repete os seis achados antigos e identifica o contraexemplo Unicode novo; não afirma nova conferência integral dos outros cinco pontos. A v0.3.1 corrigiu somente a ordem dessa validação e foi posteriormente aprovada integralmente por Gabriel, com pendências mantidas. A versão 1.0.0 não afirma nova revisão independente, teste automatizado, chamada real à API ou execução de subagente nesta sessão. A reconciliação dos pareceres está em `REVISAO-CONTRATOS-PRIMEIRO-CORTE.md` v0.2.1, como registro histórico de revisão, não da aprovação posterior.

O terceiro ciclo encerrou esta revisão iterativa. Não iniciar quarto ciclo automaticamente. Gabriel aprovou o pacote sem afirmar testes executados; contratos executáveis e testes de implementação continuam para a preparação autorizada do produto, com limitações da triagem explícitas.

## 8. Aprovação em um único pacote e próximos limites

**Registro humano:** em 14/10/2026, Gabriel declarou: “Aprovo os contratos v0.3.1 da Tarefa 6, mantendo as pendências documentadas. Vamos preparar o checkpoint de arquitetura de referência, sem iniciar implementação.” A aprovação pela equipe, por decisão dele, abrange o desenho técnico e as seis correções: classificação vigente, correção auditada, comparação vinculada à análise, IDs locais, retomada por destino e validação Unicode antes/depois da normalização. ADR-021 registra o lote. A Tarefa 6 está concluída no nível de contrato documental.

A busca por trecho da expressão inteira e os comportamentos de limites de página foram aprovados neste pacote, sem interpretar frases como necessidades. Isso não substitui a busca com IA das ondas 4/5 do MVP. Alterar esse comportamento exige nova proposta e aprovação, não ajuste silencioso de implementação.

Triagem detalhada, registro completo da confirmação qualificada, tecnologias, OpenAPI/schema executável e testes de runtime permanecem pendentes. A aprovação deste pacote apenas autoriza preparar o checkpoint de arquitetura de referência, que continua sujeito a aprovação própria; não autoriza implementação.
