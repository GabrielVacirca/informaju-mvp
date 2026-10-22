# Validação de candidatos para o catálogo inicial

**Versão:** 0.2.0 (priorização CRAS; demais candidatos não revalidados)
**Atualizado em:** 20/10/2026

**Status:** pesquisa inicial em fontes oficiais - candidatos a curadoria

**Atualização aprovada em 20/10/2026:** Gabriel priorizou **Acessar o CRAS** como primeiro recorte de conector (ADR-026), com a ficha GOV.BR/MDS como fonte primária de estudo. Pesquisa de 19/20 de outubro preservada em `arquitetura/PESQUISA-PRIMEIRO-CONECTOR-CRAS.md` v0.1.0. A escolha não publica serviço nem aprova automaticamente seus dados; especificação, coleta/reuso/atribuição e confirmação de unidades/horários/regras de Aracaju seguem pendentes. Cadastro Único não é aprovado implicitamente com CRAS. A matriz histórica abaixo permanece como levantamento anterior, sem revalidação em lote.

**Objetivo:** verificar se existem fontes oficiais, orientações e canais suficientes para compor um catálogo regional de serviços. Esta pesquisa não transforma automaticamente um candidato em conteúdo publicado no InformAju. A inclusão exige uma pipeline de coleta e validação, com revisão humana autorizada antes de toda publicação, inclusive a primeira (ADR-004). A triagem pode reduzir ruído técnico, mas seus critérios detalhados continuam pendentes e não permitem publicação automática.

## Como ler esta matriz

- **Candidato:** tema ou serviço que pode entrar no catálogo piloto.
- **Validação encontrada:** evidência de que há uma fonte oficial e informações estruturáveis.
- **Próximo passo:** conteúdo que ainda precisa ser conferido, resumido e registrado com data de atualização.

| Candidato | Abrangência | Validação encontrada | Próximo passo de curadoria |
|---|---|---|---|
| Aposentadorias e simulação de aposentadoria | Federal, útil ao público de Aracaju | O INSS mantém categorias de aposentadorias e lista o canal Meu INSS, Central 135 e APS para diversos serviços. | Escolher um recorte inicial, como orientação para simulação ou aposentadoria por idade; registrar os limites e não calcular direito ao benefício. |
| BPC para pessoa idosa | Federal, útil ao público de Aracaju | O INSS lista o benefício assistencial ao idoso e os canais de atendimento. | Confirmar requisitos, documentos e relação com Cadastro Único exclusivamente nas páginas oficiais escolhidas. |
| Cadastro Único e CRAS | Municipal, Aracaju | A Prefeitura informa que o acesso ao Cadastro Único é feito no CRAS mais próximo e lista documentos básicos; a transparência municipal publica as unidades de CRAS. | Selecionar uma forma estável de localizar o CRAS adequado, sem publicar endereço ou horário sem data de revisão. |
| Acesso inicial à saúde pública | Municipal, Aracaju | A Carta de Serviços municipal descreve as Unidades de Saúde da Família como porta de entrada, com requisitos, cadastro, etapas e formas de atendimento; o portal municipal publica horários e serviços. | Escolher um cenário específico, por exemplo orientação para acessar a USF de referência, e validar a fonte de localização/horário. |
| Habilitação e serviços do Detran | Estadual, aplicável a Aracaju | O portal oficial do Detran-SE oferece as áreas Habilitação e Agendamento e usa acesso gov.br para parte dos serviços. | Validar a página específica do serviço de habilitação escolhido antes de cadastrar requisitos, taxas, etapas ou prazos. |

## Fontes oficiais consultadas

- [Serviços do INSS](https://www.gov.br/inss/pt-br/servicos)
- [Canais de atendimento por serviço - INSS](https://www.gov.br/inss/pt-br/canais_atendimento/servicos-por-canal-de-atendimento)
- [Portal de Serviços do Detran-SE](https://detran.se.gov.br/)
- [Perguntas frequentes da Prefeitura de Aracaju](https://transparencia.aracaju.se.gov.br/prefeitura/perguntas-frequentes/)
- [Carta de Serviços de Aracaju](https://transparencia.aracaju.se.gov.br/wp-content/uploads/secretarias/Carta_de_servico_2025.pdf)
- [Portal de Saúde da Prefeitura de Aracaju](https://transparencia.aracaju.se.gov.br/prefeitura/saude/)

## Critério para entrada no catálogo piloto

Um candidato só vira um serviço publicado quando a equipe consegue registrar:

1. fonte oficial específica;
2. órgão responsável;
3. explicação breve e compreensível;
4. requisitos, etapas ou canal de atendimento confirmados;
5. aplicabilidade para Aracaju;
6. data da última revisão feita pela equipe;
7. limite claro do que o InformAju pode orientar sem substituir o órgão responsável.

## O que a pesquisa ensina sobre a arquitetura

A informação oficial muda: horário, documento exigido, link, canal e regra podem mudar. Por isso, não é suficiente salvar somente um texto de orientação no banco. Cada serviço precisa guardar a fonte, a data da informação e a data em que a equipe revisou aquele conteúdo.

Esse registro permitirá que o produto mostre de onde vem uma orientação e sinalize conteúdo que precisa ser revisto, em vez de apresentar informação desatualizada como certeza.
