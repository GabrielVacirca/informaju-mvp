# Pesquisa: primeiro conector de fonte oficial — CRAS

**Versão:** 0.1.0
**Status:** pesquisa documentada; CRAS priorizado por Gabriel no ADR-026, especificação técnica e publicação NÃO aprovadas
**Atualizado em:** 20/10/2026
**Recorte:** orientação para público 50+ e familiares em Aracaju; comparação inicial assistência social versus saúde municipal.

## 1. Resultado e alcance

Priorizar a ficha **Acessar o Centro de Referência da Assistência Social (CRAS)** do GOV.BR/MDS para especificar o primeiro conector. Gabriel aprovou a priorização em 20/10/2026, mantendo pendências de coleta, reuso e confirmação local. Este documento preserva o levantamento de 19/20 de outubro; não é conteúdo publicado do catálogo nem um conector implementado.

**Confirmado por leitura:** ficha pública com descrição/etapas e data informada, sem necessidade de login para ler; conteúdo presente no HTML de resposta. **Não confirmado:** API pública documentada, permissão suficiente para toda transformação/republicação, vigência de cada orientação, lista de unidades/horários/regras atuais de Aracaju e viabilidade de extração robusta testada.

## 2. Evidências e comparação

| Fonte oficial e responsável | Data editorial informada | Acesso/verificação | Uso no levantamento e limite |
|---|---|---|---|
| [Acessar o CRAS — GOV.BR/MDS](https://www.gov.br/pt-br/servicos/acessar-o-cras-centro-de-referencia-da-assistencia-social) | Última Modificação: 14/07/2026 | Leitura em 19/10; HTTP direto confirmado em 20/10/2026, status 200, HTML com descrição/etapas. | Fonte primária priorizada. Blocos “O que é?”, “Quem pode utilizar”, “Etapas” e “Outras Informações” existem; não importar como garantia de direito, espera ou condição municipal. |
| [Inscrever-se no Cadastro Único — GOV.BR/MDS](https://www.gov.br/pt-br/servicos/inscrever-se-no-cadastro-unico-para-programas-sociais-do-governo-federal) | Última Modificação: 15/12/2025 | Leitura em 19/10/2026. | Alternativa com conteúdo mais longo e várias situações documentais. Não confundir requisitos de inscrição com acesso geral ao CRAS. Não escolhida neste lote. |
| [Novo ponto do CadÚnico no Bugio — Prefeitura/Semfas](https://www.aracaju.se.gov.br/noticias/118277/prefeitura-de-aracaju-amplia-acesso-ao-cadastro-unico-com-novo-ponto-de-atendimento-no-bugio) | Publicação: 15/07/2026 | Leitura de conteúdo no navegador em 19/10/2026. | Evidência complementar de contexto municipal; notícia não é ficha completa/vigência atual confirmada. Endereço/horário não foram aprovados para catálogo. |
| [Atualização cadastral na saúde — Prefeitura/Ascom-SMS](https://www.aracaju.se.gov.br/noticias/107140/saude-de-aracaju-reforca-necessidade-de-usuarios-atualizarem-dados-cadastrais-nas-unidades) | Publicação: 25/09/2024 | Leitura no navegador em 19/10/2026. | Alternativa de saúde; falta fonte mais específica/confirmação de orientação vigente. Não concluir desatualização só pela idade ou importar dados de pacientes. |
| [Página institucional da Semfas — Prefeitura de Aracaju](https://www.aracaju.se.gov.br/secretarias/assistencia_social) | Data editorial não localizada na apresentação consultada; copyright não é atualização. | Leitura da apresentação em 20/10/2026. | Texto identifica atuação municipal em assistência social/SUAS. A aba de unidades não teve seus registros de atendimento validados; não afirmar cadastro local completo. |
| [Página institucional da Saúde — Prefeitura de Aracaju](https://www.aracaju.se.gov.br/secretarias/saude) | Data editorial não localizada na apresentação consultada. | Leitura da apresentação em 20/10/2026. | Competência institucional; não é ficha validada de acesso inicial à USF. |

As datas acima são declaradas pelas fontes, não garantia de correção atual. Não foram publicados requisitos, valores, endereços, horários ou dados pessoais no InformAju. Não transformar esta pesquisa em aprovação da página inteira.

## 3. Achados técnicos úteis para não repetir pesquisa

- Na página CRAS do GOV.BR, HTTP GET retornou `text/html;charset=utf-8`, título correto e texto do serviço, sem executar JavaScript. Isso embasa estudar um coletor HTML em Java; não aprova biblioteca/seletores ou prova resiliência a mudança de layout.
- Em duas notícias municipais testadas em 19/10, HTTP retornou status 200 e o mesmo HTML inicial de aplicação, sem o corpo das notícias. O conteúdo apareceu após renderização no navegador. Não interpretar HTML vazio como serviço inexistente nem declarar API a partir de chamadas internas não documentadas.
- As duas notícias tinham ETag e Last-Modified iguais na resposta inicial. O Last-Modified observado em 19/10/2026 era do shell técnico, não prova de atualização editorial dos artigos. Não usar esse cabeçalho isolado como data de atualização do serviço.
- As URLs históricas de perguntas frequentes/saúde no domínio Transparência apresentaram erro de transporte na ferramenta em 19/10. Isso não demonstra indisponibilidade geral do portal ou falha do serviço público; evitar reproduzir o erro como dado do catálogo.
- [AjuInteligente](https://ajuinteligente.aracaju.se.gov.br/#/protocolo), indicado pelo portal municipal, foi apenas consultado em área pública: categorias e solicitações. Não houve login, envio de formulário ou confirmação de API de leitura utilizável para o recorte. Não é o conector escolhido.
- Conteúdo de menus, avaliações, widgets, notícias relacionadas e cabeçalhos técnicos não é automaticamente conteúdo do serviço. A futura especificação precisa delimitar blocos/exclusões e evidências; não criar regra genérica de descarte de mudanças relevantes.
- Leitura no navegador de pesquisa não escolhe navegador automatizado ou linguagem extra para o backend. Java/Spring/Hibernate e PostgreSQL permanecem a base aprovada.

## 4. Coleta e reuso: pendências explícitas

- [robots.txt GOV.BR](https://www.gov.br/robots.txt), lido em 19/10/2026, declara acesso padrão às áreas anônimas e não trouxe bloqueio específico à ficha `/pt-br/servicos/...` consultada. Isso não é licença nem substitui limites de carga/termos; reconferir antes de operacionalizar.
- `/robots.txt` do portal municipal principal retornou 404 no teste de 19/10. Ausência de arquivo não significa aprovação de qualquer automação.
- O rodapé das fichas GOV.BR e os [termos de uso](https://www.gov.br/pt-br/termos-de-uso) consultados informam [CC Atribuição-SemDerivações 3.0](https://creativecommons.org/licenses/by-nd/3.0/deed.pt_BR). Resolver atribuição, reprodução/simplificação e eventual autorização necessária antes de publicação. Não houve análise jurídica ou autorização obtida por ferramenta.
- Não coletar dados cadastrais identificados, prontuários, CPF, área autenticada ou solicitações; somente orientação pública de serviço. Não seguir links locais/executáveis ou enviar formulários.

## 5. Especificação a redigir na próxima sessão — ainda não aprovada

1. Delimitar “Acessar o CRAS”, sem prometer inscrição no CadÚnico, benefício ou atendimento garantido.
2. Mapear campos mínimos do primeiro corte e fonte por bloco; distinguir MDS como autor da ficha e responsabilidade/condições municipais comprovadas. Não atribuir órgão/local por inferência.
3. Registrar aplicabilidade a Aracaju e pendências de canal/unidade/horário; só completar dados locais com fonte municipal validada.
4. Resolver condições de coleta/reuso, atribuição e eventual contato/autorização; não confundir aprovação de Gabriel com autorização do fornecedor/órgão.
5. Propor leitura HTTP/HTML, validação de retorno, identidade da fonte, blocos/fingerprint, datas e estratégia de normalização; definir falhas e mudança de layout sem conteúdo inventado.
6. Propor frequência/limites/timeouts e integração de evento/candidata à fila; a fila proposta começa após evento e não especifica toda a coleta.
7. Definir cenários documentais de teste antes de código; aprovar a especificação em lote e respeitar os gates de desenvolvimento.

Nenhum nome de biblioteca, SQL, cronograma de coleta, API ou dado operacional de atendimento é aprovado por este checklist. IA real permanece nas ondas do MVP, mas não é autorização para simplificar automaticamente fonte com condições de uso não resolvidas.
