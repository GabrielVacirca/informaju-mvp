# Especificação: Política de Publicação do Catálogo

**Identificador:** `publication-governance`  
**Versão:** 0.1.10
**Status:** aprovada pela equipe  
**Atualizado em:** 13/10/2026
**Base:** ADR-001, ADR-003, regras RN-02, RN-03, RN-08 e RN-09.

## 1. Objetivo

Definir como o InformAju transforma uma alteração encontrada em fonte oficial em conteúdo público confiável.

O objetivo é proteger a confiança da pessoa usuária: uma automação pode detectar, coletar e preparar uma mudança, mas apenas uma pessoa autorizada pode aprovar sua publicação. A busca, a API e a IA consultam exclusivamente versões publicadas.

## 2. Decisões consolidadas nesta especificação

1. No MVP, **nenhuma alteração de serviço é publicada automaticamente**, inclusive correções de link e horário.
2. Apenas integrante **autorizado** pode revisar e publicar uma versão candidata.
3. O agente especializado no GitHub auxilia na revisão de **código enviado pela equipe**, conforme a área afetada pelo push. Ele não substitui a revisão humana de conteúdo público, não aprova versões do catálogo e não publica informações para cidadãos.
4. Se uma fonte oficial ficar indisponível, o InformAju mantém a última versão publicada e exibe aviso de possível desatualização, com a data da versão disponível.
5. A autorização do MVP será feita por contas internas da equipe com o papel `REVISOR_DE_CONTEUDO`; não haverá conta de cidadão apenas para esta finalidade.
6. Rejeitar uma versão exige justificativa obrigatória. Publicar registra automaticamente revisor, data, versão e fonte; comentário adicional de publicação é opcional.
7. A primeira inclusão de um serviço também gera uma versão candidata a partir de uma coleta válida e exige revisão humana autorizada antes de aparecer publicamente.
8. A candidata pode ser encaminhada para correção especializada antes da decisão final. Corrigir candidata não equivale a publicar, não altera a versão pública e deve preservar a evidência e a autoria da correção (ADR-009).
9. Cada correção salva exige referência à fonte oficial que sustenta o ajuste; não basta alterar o texto e transferir toda a pesquisa ao revisor (ADR-012).
10. O comentário textual do editor é opcional na correção. Isso não modifica a exigência de justificar uma rejeição (ADR-013).

## 3. Escopo

### Inclui

- criação de versões candidatas a partir de alterações detectadas;
- estados e transições de publicação;
- autorização de revisão humana;
- registro de quem decidiu, quando e por quê;
- manutenção do último conteúdo publicado diante de falha externa;
- aviso de possível desatualização para a pessoa usuária.

### Não inclui

- definição de tela administrativa, login, perfis técnicos ou fornecedor de autenticação;
- escolha de fila, cache, banco de dados ou ferramenta de coleta;
- implementação do agente de revisão de código no GitHub;
- substituição da política de governança de IA aprovada pela equipe;
- alteração manual recorrente de informações pela equipe de desenvolvimento.

## 4. Estados de uma versão de serviço

| Estado | Significado | Visível para a pessoa usuária? |
|---|---|---|
| `CANDIDATA` | Versão criada pela pipeline após uma alteração válida ser identificada. Aguarda encaminhamento para revisão. | Não. |
| `EM_REVISAO` | Versão sendo conferida por integrante autorizado. | Não. |
| `PUBLICADA` | Versão aprovada e em uso pelo catálogo público, busca e IA. | Sim. |
| `REJEITADA` | Versão analisada e recusada, com motivo registrado. | Não. |
| `SUBSTITUIDA` | Versão que já foi publicada, mas deixou de ser a atual após outra publicação. É preservada para histórico. | Não como conteúdo atual; disponível internamente para auditoria. |

## 5. Fluxo e transições permitidas

```text
alteração detectada em fonte oficial
            ↓
      versão CANDIDATA
            ↓  integrante autorizado inicia a análise
       EM_REVISAO
        ↙          ↘
REJEITADA       PUBLICADA
                    ↓ nova versão aprovada
              SUBSTITUIDA
```

Regras de transição:

1. Uma mudança detectada só cria versão candidata se a coleta e a validação estrutural tiverem êxito.
2. Apenas integrante autorizado move uma versão de `CANDIDATA` para `EM_REVISAO`, de `EM_REVISAO` para `PUBLICADA` ou de `EM_REVISAO` para `REJEITADA`.
3. Ao publicar uma versão, a versão `PUBLICADA` anterior do mesmo serviço passa para `SUBSTITUIDA`.
4. Uma versão `REJEITADA` não pode ser publicada; uma nova coleta poderá gerar outra candidata.
5. Toda transição registra data, estado anterior e novo estado. As transições humanas registram a pessoa responsável e a decisão; a rejeição exige justificativa, enquanto o comentário na publicação é opcional. A criação automática de candidata não tem pessoa responsável.
6. Encaminhamento e correção ocorrem enquanto a candidata ainda não está publicada; não criam um novo estado público nem dispensam a decisão final de revisor autorizado. A representação detalhada desses atos e do histórico de edição ainda depende de refinamento do modelo lógico.

## 6. Falhas e fonte indisponível

`FALHA_DE_COLETA`, `FALHA_DE_VALIDACAO` e `ALTERACAO_AMBIGUA` são estados de acompanhamento do evento de mudança, não estados públicos da versão do serviço.

Quando ocorrer falha de coleta ou indisponibilidade da fonte:

1. a última versão `PUBLICADA` permanece acessível;
2. o catálogo mostra aviso compreensível de que a fonte oficial não pôde ser atualizada na última tentativa;
3. a tela mantém a data da versão publicada e a referência da fonte;
4. o evento de falha fica registrado para acompanhamento pela equipe;
5. nenhuma versão é rebaixada ou apagada automaticamente por causa da falha.

Texto inicial do aviso ao cidadão:

> Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em **[data]**. Confirme as informações no canal oficial antes de seguir.

## 7. Relação entre revisão de conteúdo e revisão de código

| Tipo de revisão | Quem executa | Decisão que pode tomar |
|---|---|---|
| Conteúdo de serviço e fonte oficial | Integrante autorizado | Publicar ou rejeitar versão candidata. |
| Código enviado ao repositório | Equipe responsável, com auxílio de agente especializado no GitHub | Solicitar correção, aprovar ou reprovar a mudança de código conforme o fluxo do repositório. |

As duas revisões são complementares e independentes: código aprovado não torna automaticamente uma informação pública confiável; conteúdo aprovado não dispensa testes e revisão do código que o apresenta.

Na revisão de conteúdo, a correção da candidata é uma terceira responsabilidade distinta da decisão de publicação. No MVP, qualquer integrante da equipe com conta interna ativa e `EDITOR_DE_CANDIDATA` pode corrigir qualquer candidata da fila, sem atribuição individual; não há acesso externo. Gabriel, como `ADMIN_DE_CONTEUDO`, concede e revoga esse papel e o de revisor. Gabriel faz uma conferência final breve com seu papel separado `REVISOR_DE_CONTEUDO`, verificando fonte, campos afetados e confirmação especializada quando aplicável. Se faltarem evidências ou houver contradição, não publica. Quem corrigiu não ganha autoridade de publicação por isso.

Na fase inicial do MVP, Gabriel é o único revisor humano das duas frentes. A IA auxilia a revisão de código e pode preparar evidências para a revisão de conteúdo, sem decidir publicações. Veja ADR-007.

## 8. Estratégia de validação futura

Quando houver código, esta política deverá ser provada por:

| Cenário | Resultado esperado |
|---|---|
| Mudança detectada na fonte | Cria candidata; conteúdo público permanece inalterado. |
| Pessoa não autorizada tenta publicar | Operação recusada e registrada. |
| Pessoa autorizada publica candidata | Nova versão passa a pública; anterior é substituída, sem perder histórico. |
| Pessoa autorizada rejeita candidata | Conteúdo público anterior continua ativo; motivo permanece registrado. |
| Fonte indisponível | Última versão continua acessível com aviso e data. |
| IA responde sobre serviço | Usa apenas versão publicada e suas referências oficiais. |

## 9. Convenções e limites de implementação

O repositório do projeto já existe, mas a implementação funcional do MVP e seus comandos de build, teste e lint ainda não foram definidos. Quando forem criados, esta especificação será ligada a testes de unidade, integração e critérios de aceite.

- **Sempre:** preservar histórico, validar autorização e registrar transições.
- **Perguntar antes:** mudar estados, liberar publicação automática, escolher mecanismo de autorização ou alterar a política de aviso ao cidadão.
- **Nunca:** publicar conteúdo candidato, apagar versão histórica ou permitir que o agente de revisão de código aprove conteúdo público em nome da equipe.

## 10. Critérios de sucesso

Esta política estará pronta para orientar o modelo lógico quando:

1. todos os estados e transições forem aprovados pela equipe;
2. a diferença entre revisão de conteúdo e revisão de código estiver clara;
3. os cenários de indisponibilidade preservarem conteúdo e transparência para o cidadão;
4. o modelo de domínio puder representar versão, evento, autorização e histórico sem ambiguidade.

## 11. Decisões para o modelo lógico

O modelo lógico deverá representar, no mínimo:

1. conta interna e papel `REVISOR_DE_CONTEUDO`;
2. decisão de revisão com revisor, data, resultado e justificativa obrigatória em rejeições;
3. evento de indisponibilidade de fonte relacionado ao aviso exibido;
4. versão publicada e fonte utilizadas na orientação apresentada ao cidadão.
