# Proposta técnica: primeiro conector de fonte oficial — Acessar o CRAS

**Versão:** 0.1.0  
**Status:** proposta técnica de especificação documental do conector; baseada no recorte priorizado no ADR-026 e na pesquisa CRAS v0.1.0; licença/reuso, atribuição, dados municipais operacionais e publicação NÃO aprovadas  
**Atualizado em:** 20/10/2026  
**Base:** Baseline, restrições, edital original (pág. 7), ADR-001, ADR-003, ADR-004, ADR-016, ADR-017, ADR-018, ADR-020, contratos do primeiro corte v1.0.0 (ADR-021), ADR-025, ADR-026 e pesquisa CRAS v0.1.0.

---

## 1. Identificação e Delimitação do Escopo

### 1.1 Identificação da Fonte Oficial Primária
- **Nome do Serviço no Catálogo:** `Acessar o Centro de Referência da Assistência Social (CRAS)`
- **URL Primária de Estudo:** `https://www.gov.br/pt-br/servicos/acessar-o-cras-centro-de-referencia-da-assistencia-social`
- **Órgão Responsável pela Ficha:** Ministério do Desenvolvimento e Assistência Social, Família e Combate à Fome (MDS) — Esfera Federal.
- **Órgão Gestor da Execução Municipal:** Secretaria Municipal da Família e da Assistência Social de Aracaju (Semfas) — Esfera Municipal.
- **Interface Técnica de Leitura:** Scraping de documento HTML público via HTTP GET. *Não foi encontrada API pública documentada nesta pesquisa.*

### 1.2 Delimitação Estrita do Serviço
O conector restringe-se a capturar e estruturar a orientação pública sobre o acesso geral ao CRAS enquanto porta de entrada da Proteção Social Básica do SUAS: o que é a unidade, a quem se destina, orientações documentais gerais e etapas de atendimento.

**Fronteiras e limites explícitos de orientação (`limitesOrientacao`):**
1. O conector e o catálogo **não realizam agendamento de atendimento** nem garantem atendimento imediato ou reserva de vaga.
2. O conector **não trata do serviço de "Inscrever-se no Cadastro Único"** ou de atualização cadastral, que constituem serviços e fichas com regras documentais e fluxos próprios.
3. O conector **não concede nem calcula elegibilidade a benefícios assistenciais** (como Bolsa Família ou Benefício de Prestação Continuada - BPC).
4. O conector **não acessa nem coleta dados cadastrais de cidadãos**, prontuários, CPFs, formulários restritos ou áreas que exijam login governamental.

---

## 2. Condições de Acesso, Licença e Atribuição

### 2.1 Acesso Anônimo e Robots.txt
- A leitura da ficha federal ocorre de forma anônima e pública.
- O arquivo `robots.txt` do domínio `gov.br`, conferido na pesquisa de 19/20 de outubro de 2026, não estabelece bloqueio ao caminho `/pt-br/servicos/`.
- A ausência de bloqueio no `robots.txt` não equivale a autorização irrestrita de uso e não dispensa políticas conservadoras de carga de rede.

### 2.2 Regime de Licença (CC BY-ND 3.0) — Pendência Institucional
- As páginas de serviço do portal GOV.BR informam em seus termos de uso e rodapé a licença **Creative Commons Atribuição-SemDerivações 3.0 Não Adaptada (CC BY-ND 3.0)**.
- **Tratamento documental:** As condições de reutilização, reprodução integral versus parcial, necessidade de atribuição e simplificação em linguagem cidadã permanecem como **pendência formal de verificação institucional prévia** antes de qualquer decisão de publicação de conteúdo.
- **Salvaguarda mandatória:** A extração para a preparação de candidata no backend captura os trechos oficiais literais e estruturados estritamente para suporte à análise humana. Preservar trechos literais na candidata **não resolve, por si só**, as condições jurídicas de publicação. É expressamente vedada a aplicação de transformações automáticas ou simplificações textuais via IA na ingestão deste conector enquanto a verificação da licença permanecer pendente.

---

## 3. Mapeamento de Conteúdo e Contratos do Primeiro Corte

O conector gera dados compatíveis com o tipo de entrada `ConteudoCandidataEntrada` da operação interna `catalogo.prepararCandidata` ([CI-02](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L135)), associando evidências formais do tipo `EvidenciaCorrecao`.

### 3.1 Mapeamento dos Campos de Conteúdo

| Campo no Contrato | Tipo | Mapeamento / Conteúdo Extraído | Regra de Evidência |
|---|---|---|---|
| `nome` | String | `"Acessar o Centro de Referência da Assistência Social (CRAS)"` | Sustentado pelo título `h1` da ficha oficial. |
| `explicacaoBreve` | String | Síntese extraída do conceito fundamental da introdução da fonte oficial: unidade pública de acolhimento socioassistencial para indivíduos e famílias em situação de vulnerabilidade. | Sustentado pela introdução da ficha oficial; obrigatório para busca pública. |
| `explicacao` | String | Conteúdo textual informativo extraído da seção "O que é?" da fonte oficial. | Sustentado pela seção "O que é?". |
| `orgao` | Objeto `Orgao` | Nome: `"Ministério do Desenvolvimento e Assistência Social, Família e Combate à Fome"`; Esfera: `FEDERAL`. | Sustentado pelo metadado de autoria da página federal. |
| `aplicabilidade` | Objeto `Aplicabilidade` | Município: `"Aracaju"`, UF: `"SE"`. Descrição: `"Em Aracaju, os serviços da Proteção Social Básica do SUAS executados no CRAS são de competência da Secretaria Municipal da Família e da Assistência Social (Semfas)."` | Sustentado pela competência institucional municipal mapeada na pesquisa. |
| `limitesOrientacao` | String | Declaração textual das restrições: orientação informativa sobre acesso à unidade; não constitui agendamento, inscrição cadastral ou garantia de benefício. | Fixado pelas salvaguardas de governança e pelo escopo delimitado. |

### 3.2 Mapeamento dos Blocos Publicáveis

1. **Bloco `DOCUMENTOS_REQUISITOS`:**
   - Extrai itens da seção "Quem pode utilizar este serviço?" e dos requisitos documentais gerais da ficha (ex.: documentos de identificação pessoal dos membros familiares, comprovante de residência quando aplicável).
   - Cada item possui `ordem`, `texto` descritivo não vazio e vínculo à evidência da respectiva subseção da fonte oficial.
2. **Bloco `ETAPAS`:**
   - Extrai as etapas sequenciais informadas no portal:
     - Etapa 1: Localização e procura do CRAS de referência do território.
     - Etapa 2: Acolhida inicial, escuta e atendimento socioassistencial.
   - Cada etapa contém descrição textual e vinculação com os trechos oficiais correspondentes.
3. **Bloco `ATENDIMENTO`:**
   - **Sem dados operacionais preenchidos na candidata.**
   - *Justificativa contratual e factual:* A pesquisa confirmou a competência da Semfas, mas não validou uma lista oficial, atualizada e estruturada de endereços, horários ou telefones das unidades de CRAS em Aracaju.
   - Conforme as convenções da Seção 2 e Seção 3.2 dos contratos do primeiro corte, blocos só são instanciados quando há itens publicados e não se preenchem dados fictícios para completar formato. O bloco `ATENDIMENTO` permanecerá sem itens operacionais até que haja validação formal de uma fonte municipal oficial.

---

## 4. Estratégia Técnica de Coleta e Extração

### 4.1 Transporte e Protocolo
- **Protocolo:** Requisição HTTP GET direta via cliente nativo (`java.net.http.HttpClient` do Temurin 21 LTS).
- **Sem headless browser:** A pesquisa comprovou que a ficha federal entrega seu conteúdo completo no HTML inicial sem requerer renderização de JavaScript.
- **Cabeçalhos de Requisição:**
  - `Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8`
  - `Accept-Charset: utf-8`
  - `User-Agent: InformAju-Coletor/0.1 (+https://github.com/informaju/informaju-mvp)`
- **Timeouts:** Timeout de conexão de 10 segundos; timeout de resposta/leitura de 15 segundos.

### 4.2 Parsing do DOM e Isolamento Editorial
- A análise léxica e sintática do HTML será executada isolando os blocos estruturais do container principal de conteúdo (identificado pelas classes semânticas e IDs do Plone/CMS do GOV.BR).
- **Exclusões obrigatórias:** Menus de navegação, breadcrumbs, barras globais de acessibilidade, caixas de avaliação de serviço, widgets de compartilhamento em redes sociais e carimbos de data/hora técnicos gerados pelo servidor Web.
- **Extração estruturada:** Para cada campo e item, são extraídos o texto limpo (espaços colapsados, tags HTML removidas) e eventuais links absolutos oficiais referenciados.

---

## 5. Detecção de Mudanças e Fingerprint Estruturado

### 5.1 Cálculo do Fingerprint de Conteúdo
Para evitar falsos positivos decorrentes de mudanças em elementos de navegação ou carimbos técnicos da página, o conector calcula um digest criptográfico SHA-256 sobre a estrutura canônica dos dados úteis extraídos:

$$\text{Fingerprint} = \text{SHA-256}(\text{Nome} \parallel \text{ExplicacaoBreve} \parallel \text{Explicacao} \parallel \text{Requisitos[]} \parallel \text{Etapas[]} \parallel \text{URLs\_Oficiais[]})$$

A serialização canônica inclui o texto normalizado e as URLs absolutas dos links que fundamentam os itens. Uma alteração em um link oficial ou na ordem de uma etapa modifica o fingerprint estruturado.

### 5.2 Comportamento em Coletas Bem-Sucedidas
- **Caso $\text{Fingerprint}_{\text{novo}} = \text{Fingerprint}_{\text{anterior}}$:**
  - A fonte foi consultada e seu conteúdo permanece idêntico.
  - Registra a tentativa como `ULTIMA_TENTATIVA_SUCESSO`.
  - Não gera novo evento na pipeline e não duplica candidatas no catálogo.
- **Caso $\text{Fingerprint}_{\text{novo}} \neq \text{Fingerprint}_{\text{anterior}}$:**
  - Identificada alteração editorial ou estrutural no serviço oficial.
  - Registra `ULTIMA_TENTATIVA_SUCESSO` no registro de fontes.
  - Emite evento de atualização para processamento durável, fixando o plano de destinos ([CI-12](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L145)) e preparando a nova candidata ([CI-02](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L135)).

---

## 6. Distinção Rigorosa de Falhas (Conformidade com CT-17 e Seção 3.3)

Em estrita consonância com o ADR-017, ADR-020 e os contratos aprovados (CT-06, CT-17 e Seção 3.3), o conector estabelece distinção absoluta entre falhas externas de transporte e falhas internas de validação:

### 6.1 Falha de Transporte / Acesso à Fonte Externa
- **Condições:** Erro de resolução de DNS, timeout de rede, conexão recusada, resposta com status HTTP diferente de 200 (ex.: 404, 500, 502, 503).
- **Tratamento Contratual:**
  - A tentativa é registrada com insucesso de comunicação.
  - O estado da fonte transita para `ULTIMA_TENTATIVA_FALHOU`.
  - A API pública de detalhes de serviços passa a exibir o aviso público `FALHA_DE_FONTE` ([ADR-017](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/DECISOES-DE-ARQUITETURA.md)), mantendo os dados da versão publicada acessíveis.

### 6.2 Falha de Validação Estrutural / Parsing Interno
- **Condições:** A requisição HTTP retorna com status 200 (transporte bem-sucedido), porém os seletores do DOM não encontram os blocos editoriais essenciais (ex.: mudança drástica de layout ou reestruturação do CMS do GOV.BR).
- **Tratamento Contratual:**
  - A consulta externa foi concluída com sucesso; logo, o estado de verificação registra `ULTIMA_TENTATIVA_SUCESSO`.
  - O processamento interno registra um evento de `FALHA_DE_VALIDACAO`.
  - **Efeito mandatório:** Conforme a Seção 3.3 e o critério CT-17, **NÃO gera `ULTIMA_TENTATIVA_FALHOU` e NÃO gera aviso público de fonte indisponível** para a pessoa cidadã.
  - Interrompe a geração da candidata e grava diagnóstico na fila técnica interna para investigação da equipe de desenvolvimento, preservando integralmente a versão publicada vigente.

---

## 7. Frequência Operacional e Agendamento

### 7.1 Intervalo de Piloto
- Propõe-se um intervalo de verificação quinzenal (**15 dias**) para as rotinas de coleta do conector.
- **Classificação:** Este valor é estritamente uma **hipótese operacional para testes de piloto**, fundamentada na baixa volatilidade histórica da ficha federal. Não constitui regra de negócio definitiva e dependerá de medições práticas de desempenho e carga.

### 7.2 Desacoplamento do Aviso Público por Tempo
- Este intervalo técnico de agendamento não possui qualquer relação ou dependência com o eventual aviso público por tempo sem verificação.
- Conforme o ADR-017, a decisão sobre a criação de um segundo aviso baseado em contagem de dias permanece formalmente **adiada por falta de dados**.

---

## 8. Integração com a Fila e Pipeline de Governança

1. **Emissão de Evento e Plano de Destinos ([CI-12](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L145)):**
   - Ao detectar alteração ou ingestão inicial válida, a pipeline emite um evento e fixa o plano de destinos para o serviço correspondente ao CRAS.
2. **Submissão da Candidata ([CI-02](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L135)):**
   - Os dados estruturados são submetidos como `ConteudoCandidataEntrada`.
   - O catálogo gera as identidades estáveis de itens e referências, persistindo a candidata no estado inicial `CANDIDATA` com `revisao = 1`.
3. **Barreira de Governança (ADR-004 e ADR-026):**
   - O conector, o processador de eventos e a IA **nunca publicam conteúdo diretamente**.
   - A candidata aguarda o fluxo completo de revisão humana: abertura de análise ([CI-07](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L140)), registro de classificação ([CI-09](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L142)) e confirmação de decisão por Gabriel ([CI-05](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L138) / [CI-08](file:///c:/Users/marle/OneDrive/Desktop/informaju-mvp/docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md#L141)).

---

## 9. Critérios de Aceite Documentais do Conector

| ID | Cenário / Regra | Critério de Aceite |
|---|---|---|
| **CC-01** | Coleta com sucesso e extração estruturada | HTTP 200 processado extrai `nome`, `explicacaoBreve`, `explicacao`, `DOCUMENTOS_REQUISITOS` e `ETAPAS`, gerando entrada válida para CI-02. |
| **CC-02** | Ausência de alteração editorial | Mesma resposta com mesmo fingerprint resulta em `ULTIMA_TENTATIVA_SUCESSO` sem emitir evento CI-02 e sem duplicar candidata. |
| **CC-03** | Detecção de alteração em links ou ordem | Alteração em URL de link oficial ou acréscimo de etapa altera o SHA-256 e gera evento legítimo de nova candidata. |
| **CC-04** | Falha de transporte de rede/HTTP | Erro de conexão ou HTTP 5xx gera estado `ULTIMA_TENTATIVA_FALHOU` e habilita aviso público de falha de fonte (ADR-017). |
| **CC-05** | Falha de parsing/layout em HTTP 200 | Falha ao localizar seletores do DOM gera evento interno `FALHA_DE_VALIDACAO`, mantendo `ULTIMA_TENTATIVA_SUCESSO` e sem disparar aviso de fonte indisponível (CT-17). |
| **CC-06** | Preservação do bloco de atendimento | Candidata gerada não contém itens operacionais fictícios no bloco `ATENDIMENTO` até que haja validação oficial de fonte municipal. |
| **CC-07** | Salvaguarda de licença e IA | A ingestão preserva a literalidade dos trechos oficiais para suporte da revisão, vedando transformações ou simplificações automáticas por IA durante a coleta. |
| **CC-08** | Restrição de publicação | A candidata gerada pelo conector permanece estritamente em ambiente interno de governança; nenhuma publicação ocorre sem decisão humana autorizada. |
