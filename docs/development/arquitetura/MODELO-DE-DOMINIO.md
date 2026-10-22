# Modelo de Domínio - InformAju

**Versão:** 0.1.3

**Status:** em consolidação com a equipe

**Atualizado em:** 13/10/2026

**Propósito:** explicar os conceitos principais do InformAju e suas relações antes da criação de tabelas, classes Java, endpoints ou telas.

## 1. Como ler este documento

Este é um modelo conceitual. Uma entidade representa algo importante para o negócio; ela poderá virar uma ou mais tabelas no banco relacional e classes no Spring Boot, mas ainda não define campos físicos, tipos de coluna ou código. A escolha entre PostgreSQL, MySQL e MariaDB continua pendente (RT-04).

O modelo tem dois grupos de responsabilidade dentro do mesmo back-end:

- **Catálogo público:** dados que a pessoa usuária consulta.
- **Pipeline de atualização:** dados e eventos que mantêm o catálogo confiável.

## 2. Diagrama de entidades e relacionamentos

```mermaid
erDiagram
    CATEGORIA ||--o{ SERVICO : classifica
    ORGAO ||--o{ FONTE_OFICIAL : responsavel_por
    SERVICO ||--o{ VERSAO_SERVICO : possui
    VERSAO_SERVICO ||--o{ REQUISITO : informa
    VERSAO_SERVICO ||--o{ ETAPA : organiza
    VERSAO_SERVICO ||--o{ REFERENCIA_FONTE : comprova
    FONTE_OFICIAL ||--o{ REFERENCIA_FONTE : e_referenciada_por
    VERSAO_SERVICO ||--o{ ACESSO_SERVICO : disponibiliza
    LOCAL_ATENDIMENTO ||--o{ ACESSO_SERVICO : e_usado_em

    FONTE_OFICIAL ||--o{ CONFIGURACAO_FONTE : possui
    CONFIGURACAO_FONTE ||--o{ COLETA_FONTE : executa
    COLETA_FONTE ||--o| SNAPSHOT_FONTE : gera
    SNAPSHOT_FONTE ||--o{ EVENTO_MUDANCA : origina
    EVENTO_MUDANCA ||--o| VERSAO_SERVICO : propoe

    CATEGORIA {
        string nome
        string descricao
    }
    SERVICO {
        string nome
        string identificador
        string esfera
        string status
    }
    VERSAO_SERVICO {
        int numero
        string status_publicacao
        datetime publicada_em
        datetime revisao_prevista_em
    }
    ORGAO {
        string nome
        string esfera
    }
    FONTE_OFICIAL {
        string nome
        string url
        string tipo
    }
    REFERENCIA_FONTE {
        string trecho_ou_secao
        datetime data_na_fonte
    }
    REQUISITO {
        string descricao
        string tipo
        int ordem
    }
    ETAPA {
        string descricao
        int ordem
    }
    ACESSO_SERVICO {
        string canal
        string horario
        string agendamento
    }
    LOCAL_ATENDIMENTO {
        string nome
        string endereco
        string municipio
    }
    CONFIGURACAO_FONTE {
        string tipo_conector
        string frequencia
        string status
    }
    COLETA_FONTE {
        datetime iniciada_em
        string resultado
    }
    SNAPSHOT_FONTE {
        string hash_conteudo
        datetime coletado_em
    }
    EVENTO_MUDANCA {
        string tipo
        string impacto
        string status
    }
```

## 3. Catálogo público

### Serviço

Representa algo que a pessoa quer encontrar ou resolver, como uma orientação sobre aposentadoria, Cadastro Único ou renovação de CNH.

O serviço é a identidade duradoura. Seu nome pode continuar sendo “Renovação de CNH” mesmo que os documentos ou passos mudem ao longo do tempo.

### Versão do serviço

Representa o conteúdo daquele serviço em um momento específico. É a entidade que permite atualizar informações sem apagar o histórico.

Exemplo: a versão 3 de um serviço pode exigir um documento diferente da versão 2. A pessoa usuária vê somente a versão publicada; as versões anteriores ficam registradas para auditoria e comparação.

### Categoria

Agrupa serviços para permitir navegação quando a pessoa não sabe o nome exato do que procura. Exemplos futuros: benefícios e assistência, documentação e mobilidade, saúde e atendimento público.

### Órgão e fonte oficial

Um **órgão** é a instituição responsável, como Prefeitura de Aracaju, Detran-SE ou INSS.

Uma **fonte oficial** é o local concreto de onde a informação foi obtida: uma API, página, documento ou canal oficial do órgão.

Um serviço pode ter mais de uma fonte, e uma fonte pode apoiar mais de um serviço. A entidade `REFERENCIA_FONTE` registra essa relação e permite apontar qual trecho, seção ou dado sustenta uma orientação.

### Requisito, etapa e acesso ao serviço

Esses dados pertencem à versão do serviço porque podem mudar com o tempo.

- **Requisito:** documento, condição ou informação necessária.
- **Etapa:** próximo passo em uma sequência.
- **Acesso ao serviço:** como utilizar o serviço: canal digital, telefone ou atendimento presencial, incluindo horário e necessidade de agendamento.
- **Local de atendimento:** unidade física reutilizável por mais de um serviço, situada inicialmente em Aracaju.

## 4. Pipeline de atualização

### Configuração de fonte

Define como observar uma fonte: tipo de conector, endereço, frequência de consulta e situação de funcionamento. Ela permite que novas fontes sejam adicionadas sem modificar o núcleo do catálogo.

### Coleta e snapshot

Uma **coleta** é uma tentativa do sistema de consultar uma fonte.

Um **snapshot** é a fotografia do que foi recebido nessa tentativa, incluindo data e uma assinatura (`hash`) do conteúdo. O hash permite saber se algo mudou sem precisar interpretar o texto inteiro a cada vez.

### Evento de mudança

Quando o sistema encontra diferença entre o snapshot atual e o anterior, cria um `EVENTO_MUDANCA`.

Esse evento inicia a pipeline: normalização, validação e criação de uma versão candidata do serviço. Nem todo evento precisa publicar uma mudança imediatamente; ele pode ser classificado como seguro, relevante ou falho.

## 5. Fluxo de exemplo

1. A fonte oficial do Detran-SE publica alteração em uma orientação.
2. A configuração daquela fonte faz uma coleta programada.
3. O sistema armazena um novo snapshot e identifica que seu hash é diferente.
4. É criado um evento de mudança.
5. O processador transforma os dados no formato do InformAju.
6. O validador gera uma versão candidata para o serviço afetado.
7. Conforme a política aprovada, a versão candidata é encaminhada a uma pessoa autorizada para revisão; nenhuma alteração é publicada automaticamente no MVP.
8. A busca, a API e a IA passam a usar somente a versão publicada.

## 6. Perguntas a confirmar na próxima versão

1. Uma fonte pode alimentar vários serviços diretamente ou será necessário um mapeamento de regras por serviço?
2. Quando uma fonte afetar vários serviços, como identificar e agrupar as candidatas sem sobrecarregar a revisão?
3. Qual fonte e qual serviço serão o primeiro conector de ponta a ponta?
4. O local de atendimento deve guardar coordenadas geográficas já no MVP ou apenas endereço e município?
5. A categoria será única por serviço no MVP ou um serviço poderá pertencer a várias categorias?
