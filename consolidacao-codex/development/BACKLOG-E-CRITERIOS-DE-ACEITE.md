# Backlog de Produto e Critérios de Aceite - InformAju

**Base:** `BASELINE-DE-DESENVOLVIMENTO.md` e Sequenciador aprovado na Lean Inception.

Este backlog descreve o comportamento esperado do produto. A divisão em tarefas técnicas, endpoints, telas e testes será definida após a arquitetura de referência.

## Convenções

- **MVP:** necessário para a primeira versão apresentada e validada.
- **Incremento:** planejado no Sequenciador, mas posterior ao MVP.
- A referência oficial, a data de atualização e a linguagem acessível são requisitos transversais; não são elementos decorativos.

## Onda 1 - localizar e verificar

### MVP-01 - Buscar serviços por nome ou palavra-chave

**História:** como pessoa usuária, quero pesquisar um serviço por nome ou palavra-chave para iniciar minha busca sem conhecer a estrutura dos órgãos públicos.

**Critérios de aceite:**

1. A pessoa pode informar um termo de busca.
2. O sistema apresenta resultados relacionados ao termo ou informa claramente quando não houver resultado.
3. Cada resultado identifica o serviço de maneira compreensível.
4. A pessoa consegue abrir os detalhes de um resultado.
5. A busca continua legível e utilizável em Web e Mobile.

### MVP-02 - Consultar detalhes do serviço

**História:** como pessoa usuária, quero consultar os detalhes de um serviço para entender o que ele é e se atende à minha necessidade.

**Critérios de aceite:**

1. A tela apresenta o nome e uma explicação clara do serviço.
2. As informações são organizadas em blocos fáceis de localizar.
3. A pessoa pode acessar documentos, etapas, atendimento e fontes quando essas informações existirem.
4. O produto não apresenta como certeza um dado que não possua fonte ou atualização verificável.

### MVP-03 - Consultar fonte oficial

**História:** como pessoa usuária, quero ver a fonte oficial da informação para conferir sua procedência e continuar o atendimento no canal correto.

**Critérios de aceite:**

1. Cada informação orientativa relevante indica sua fonte oficial correspondente.
2. A fonte identifica órgão ou instituição e disponibiliza destino utilizável quando existir link oficial.
3. O produto deixa claro que o InformAju não substitui o canal oficial.
4. Links ou referências não confirmados não são apresentados como fonte oficial.

## Onda 2 - preparar e agir

### MVP-04 - Consultar documentos e requisitos

**História:** como pessoa usuária, quero ver os documentos e requisitos necessários para me preparar antes de buscar atendimento.

**Critérios de aceite:**

1. O sistema apresenta documentos e requisitos associados ao serviço, quando disponíveis.
2. A informação é distinguida de recomendações ou observações.
3. A origem da informação pode ser conferida na fonte oficial.
4. A ausência de requisitos conhecidos é comunicada sem inventar exigências.

### MVP-05 - Consultar etapas e próximos passos

**História:** como pessoa usuária, quero entender as etapas e os próximos passos para saber o que fazer depois.

**Critérios de aceite:**

1. O sistema apresenta uma sequência clara de etapas ou próximos passos.
2. A linguagem evita termos técnicos desnecessários.
3. Cada orientação é vinculada ao serviço e à fonte correspondente.
4. O sistema informa quando uma etapa depende de confirmação no canal oficial.

### MVP-06 - Compartilhar orientação

**História:** como familiar cuidador ou pessoa usuária, quero compartilhar uma orientação para apoiar outra pessoa sem perder a referência da fonte.

**Critérios de aceite:**

1. A pessoa consegue iniciar o compartilhamento de uma orientação de serviço.
2. O conteúdo compartilhado identifica o serviço e mantém a referência da fonte oficial.
3. O compartilhamento não expõe dados pessoais do usuário.

## Onda 3 - acessar o atendimento

### MVP-07 - Localizar canal ou local de atendimento

**História:** como pessoa usuária, quero saber onde acessar o serviço para escolher o canal de atendimento adequado.

**Critérios de aceite:**

1. O sistema apresenta canal presencial, digital ou telefônico quando a fonte fornecer essa informação.
2. A pessoa entende se o canal é físico ou digital.
3. Endereços, links e contatos são exibidos apenas quando vinculados a uma fonte confirmada.

### MVP-08 - Consultar horário e forma de atendimento/agendamento

**História:** como pessoa usuária, quero ver como e quando sou atendida para me preparar adequadamente.

**Critérios de aceite:**

1. O sistema mostra horário, modalidade de atendimento e exigência de agendamento quando houver dados oficiais.
2. A data de atualização permite avaliar a atualidade da informação.
3. O produto orienta a confirmação no canal oficial quando houver possibilidade de alteração.

## Onda 4 - acessibilidade e descoberta por necessidade

### MVP-09 - Visualizar data de atualização

**História:** como pessoa usuária, quero ver quando uma informação foi atualizada para avaliar se ela ainda pode ser usada.

**Critérios de aceite:**

1. Informações de serviço exibem a data de atualização disponível.
2. A data é legível e tem significado compreensível para o usuário.
3. Quando não existir data confiável, o sistema não inventa uma data.

### MVP-10 - Ajustar tamanho do texto

**História:** como pessoa usuária, quero aumentar ou reduzir o texto para ler a orientação com conforto.

**Critérios de aceite:**

1. A pessoa consegue ajustar o tamanho do texto sem quebrar a tela ou ocultar conteúdo.
2. O ajuste é perceptível, reversível e acessível por teclado e leitor de tela no Web.
3. A hierarquia de títulos, botões e informações continua compreensível.

### MVP-11 - Encontrar serviço a partir da necessidade

**História:** como pessoa usuária, quero descrever o que preciso com minhas próprias palavras para descobrir qual serviço procurar.

**Critérios de aceite:**

1. A pessoa pode escrever uma necessidade em linguagem comum.
2. O produto sugere serviços ou caminhos relacionados à necessidade.
3. A resposta deixa claro que é uma orientação e apresenta acesso às fontes oficiais usadas.
4. O produto não cria dados públicos, direitos ou procedimentos sem base confiável.
5. Casos sem correspondência suficiente recebem uma orientação clara de próximo passo, sem falsa certeza.

## Onda 5 - compreender e explorar

### MVP-12 - Receber orientação em linguagem simples

**História:** como pessoa usuária, quero receber uma explicação simples para compreender as informações do serviço.

**Critérios de aceite:**

1. A orientação simplifica o conteúdo sem alterar o sentido da informação de origem.
2. A pessoa consegue distinguir orientação simplificada de fonte oficial.
3. A resposta informa a fonte ou permite acessá-la diretamente.
4. A orientação preserva limites, condições e exceções relevantes do serviço.
5. O comportamento segue a política de governança e o planejamento de IA aprovados.

### MVP-13 - Explorar serviços por categoria

**História:** como pessoa usuária, quero explorar serviços por categoria para descobrir opções quando não sei o nome do serviço.

**Critérios de aceite:**

1. O sistema apresenta categorias compreensíveis e navegáveis.
2. Cada categoria conduz a serviços ou resultados relacionados.
3. A navegação permite voltar e refinar a descoberta sem perder o contexto.

## Incremento posterior

### INC-01 - Ouvir orientações em áudio

Permite ouvir uma orientação para apoiar pessoas com dificuldade de leitura, preservando a mesma origem e os mesmos limites do conteúdo textual.

### INC-02 - Gerar checklist de preparação

Permite organizar documentos, requisitos e próximos passos de um serviço em uma lista de preparação vinculada à fonte oficial.

## Dependências de produto

| Capacidade | Depende de |
|---|---|
| Detalhes, documentos, etapas, atendimento e atualização | Catálogo de serviços e fontes confiáveis. |
| Busca por termo e categorias | Catálogo de serviços com indexação e categorização. |
| Busca por necessidade e linguagem simples | Catálogo/fonte estruturada, política de governança e integração de IA. |
| Compartilhamento | Página ou representação estável da orientação e da fonte. |
| Áudio e checklist | Informações de serviço estruturadas e orientações aprovadas. |
