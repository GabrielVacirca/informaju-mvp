# Modelo Lógico de Publicação e Governança de Conteúdo

**Versão:** 1.0.6
**Status:** validado por Gabriel
**Atualizado em:** 13/10/2026
**Escopo:** política de publicação aprovada no ADR-004. Este documento ainda não define SQL, tipos físicos ou framework de persistência.

## 1. Objetivo

Converter a política de publicação em estruturas de dados e regras que possam ser implementadas depois no banco relacional. O foco é representar versão de serviço, autorização, decisão humana, histórico e falhas de fonte sem misturar esses conceitos.

## 2. Relações lógicas principais

```mermaid
erDiagram
    SERVICO ||--o{ VERSAO_SERVICO : possui
    VERSAO_SERVICO ||--o{ REFERENCIA_FONTE : comprova
    FONTE_OFICIAL ||--o{ REFERENCIA_FONTE : sustenta
    FONTE_OFICIAL ||--o{ EVENTO_MUDANCA : origina
    EVENTO_MUDANCA ||--o| VERSAO_SERVICO : gera_candidata

    USUARIO_INTERNO ||--o{ REVISAO_CONTEUDO : realiza
    VERSAO_SERVICO ||--o| REVISAO_CONTEUDO : recebe
    VERSAO_SERVICO ||--o{ TRANSICAO_VERSAO : registra
    USUARIO_INTERNO o|--o{ TRANSICAO_VERSAO : executa

    FONTE_OFICIAL ||--o{ COLETA_FONTE : recebe
    COLETA_FONTE ||--o{ EVENTO_MUDANCA : informa
```

## 3. Estruturas e campos conceituais

| Estrutura | Finalidade | Campos lógicos principais |
|---|---|---|
| `SERVICO` | Identidade duradoura do serviço público. | `id`, `nome`, `identificador`, `status` |
| `VERSAO_SERVICO` | Conteúdo de um serviço em determinado momento. | `id`, `servico_id`, `numero`, `estado`, `evento_origem_id`, `criada_em`, `publicada_em`, `substituida_em` |
| `FONTE_OFICIAL` | Página, API, documento ou canal oficial. | `id`, `orgao_id`, `nome`, `url`, `tipo`, `status` |
| `REFERENCIA_FONTE` | Evidência de que uma versão usa determinada fonte. | `id`, `versao_servico_id`, `fonte_id`, `trecho_ou_secao`, `data_na_fonte` |
| `COLETA_FONTE` | Tentativa de consultar uma fonte. | `id`, `fonte_id`, `iniciada_em`, `concluida_em`, `resultado` |
| `EVENTO_MUDANCA` | Resultado relevante de coleta: alteração, falha ou ambiguidade. | `id`, `fonte_id`, `coleta_id`, `tipo`, `status_processamento`, `ocorrido_em` |
| `USUARIO_INTERNO` | Membro da equipe que pode operar conteúdo interno. | `id`, `nome`, `email`, `ativo`, `papel` |
| `REVISAO_CONTEUDO` | Decisão final de revisão de uma versão. | `id`, `versao_servico_id`, `revisor_id`, `resultado`, `justificativa`, `decidida_em` |
| `TRANSICAO_VERSAO` | Histórico de cada mudança de estado da versão. | `id`, `versao_servico_id`, `estado_anterior`, `estado_novo`, `executada_por_id`, `justificativa`, `ocorrida_em` |

**Extensão pendente de modelagem:** o campo singular `USUARIO_INTERNO.papel` representa a revisão, mas não expressa separadamente a gestão de revisores aprovada no ADR-006. Como Gabriel terá as duas capacidades no início do MVP, a representação de permissões deverá ser refinada antes do esquema físico. O núcleo de publicação aprovado permanece válido.

**Extensão pendente após ADR-009:** o modelo ainda não representa o encaminhamento para correção, cada edição da candidata, sua autoria/evidência e a confirmação especializada. Esses atos não são uma `REVISAO_CONTEUDO` final nem uma `TRANSICAO_VERSAO` de publicação. Refinar antes do esquema físico sem permitir alteração direta de versão `PUBLICADA`.

**Extensão pendente após ADR-010:** `USUARIO_INTERNO.papel` único também não expressa os três papéis independentes `ADMIN_DE_CONTEUDO`, `EDITOR_DE_CANDIDATA` e `REVISOR_DE_CONTEUDO`. Uma conta pode acumular papéis concedidos explicitamente. O esquema físico e a trilha de concessão/revogação ainda serão definidos na Tarefa 2.

**Limite definido no ADR-011:** a permissão `EDITOR_DE_CANDIDATA` vale para todas as candidatas da fila do MVP; não é necessária relação de atribuição entre editor e candidata. Cada edição continua exigindo registro de autoria, evidência e proteção contra sobrescrita concorrente, ainda a modelar.

**Limite definido no ADR-012:** cada correção salva precisa de referência à fonte oficial que a comprova, inclusive quando reutilizar fonte já associada à candidata. O modelo lógico ainda precisa distinguir a referência da correção da referência geral da versão e registrar os campos alterados e quem editou. Isso não altera a regra de imutabilidade da versão `PUBLICADA`.

## 4. Estados separados por responsabilidade

### Estado de `VERSAO_SERVICO`

| Estado | Uso |
|---|---|
| `CANDIDATA` | Conteúdo preparado pela pipeline e ainda não revisado. |
| `EM_REVISAO` | Conteúdo em análise por revisor autorizado. |
| `PUBLICADA` | Única versão consultada publicamente para aquele serviço. |
| `REJEITADA` | Candidata recusada, com justificativa obrigatória. |
| `SUBSTITUIDA` | Versão antes publicada, preservada para histórico. |

### Tipo de `EVENTO_MUDANCA`

| Tipo | Uso |
|---|---|
| `ALTERACAO_DETECTADA` | A fonte mudou e pode gerar uma candidata. |
| `INCLUSAO_INICIAL` | A primeira coleta válida permite preparar a primeira versão candidata de um serviço. |
| `FALHA_DE_COLETA` | Não foi possível consultar a fonte. |
| `FALHA_DE_VALIDACAO` | Conteúdo coletado não atende validações mínimas. |
| `ALTERACAO_AMBIGUA` | Diferença encontrada, mas sem segurança para gerar conteúdo candidato. |

O estado de uma versão não representa erro da fonte. Assim, uma falha não transforma uma versão publicada em rejeitada ou desatualizada; ela gera um evento próprio e o aviso ao cidadão é calculado a partir desse evento.

## 5. Regras de integridade do modelo

1. Cada `VERSAO_SERVICO` pertence a um único `SERVICO` e seu número é único dentro daquele serviço.
2. Um serviço possui no máximo uma versão no estado `PUBLICADA` ao mesmo tempo.
3. Uma versão `PUBLICADA` não tem seu conteúdo alterado; nova informação cria outra versão.
4. `USUARIO_INTERNO.papel` precisa ser `REVISOR_DE_CONTEUDO` e a conta precisa estar ativa para publicar ou rejeitar.
5. Uma `REVISAO_CONTEUDO` registra apenas o resultado final `PUBLICAR` ou `REJEITAR` de uma versão.
6. `REVISAO_CONTEUDO.justificativa` é obrigatória quando o resultado for `REJEITAR`; em publicação é opcional.
7. Toda troca de estado gera `TRANSICAO_VERSAO`; transições feitas pela automação, como criação de candidata, não possuem pessoa executora. Transições de revisão e decisão exigem pessoa autorizada.
8. `EVENTO_MUDANCA` de falha ou ambiguidade não cria versão automaticamente.
9. Busca e IA filtram versões por `PUBLICADA` e usam suas `REFERENCIA_FONTE` como evidência.
10. O aviso de possível desatualização é exibido quando a fonte referenciada pela versão publicada teve falha na última tentativa de coleta registrada. A interface mostra fonte e data de publicação disponíveis.
11. A inclusão inicial de um serviço segue o mesmo controle: primeira coleta válida, evento `INCLUSAO_INICIAL`, versão `CANDIDATA` e publicação apenas após revisão humana autorizada.

## 6. Fluxos representados pelo modelo

### Alteração válida

```text
COLETA_FONTE bem-sucedida
→ EVENTO_MUDANCA(ALTERACAO_DETECTADA)
→ VERSAO_SERVICO(CANDIDATA)
→ TRANSICAO_VERSAO
→ revisor autorizado inicia e conclui a revisão
→ REVISAO_CONTEUDO(PUBLICAR ou REJEITAR)
→ nova TRANSICAO_VERSAO
```

### Fonte indisponível

```text
COLETA_FONTE com falha
→ EVENTO_MUDANCA(FALHA_DE_COLETA)
→ nenhuma versão é modificada
→ interface calcula aviso para a versão publicada afetada
```

### Inclusão inicial

```text
primeira COLETA_FONTE válida
→ EVENTO_MUDANCA(INCLUSAO_INICIAL)
→ primeira VERSAO_SERVICO(CANDIDATA)
→ revisão humana autorizada
→ PUBLICADA ou REJEITADA
```

## 7. Decisões deixadas para o modelo físico

- tipo do identificador e das datas;
- nomes de tabelas, colunas e índices;
- como garantir tecnicamente “uma única versão publicada”;
- autenticação das contas internas e armazenamento seguro de credenciais;
- mecanismo técnico que calcula o aviso de possível desatualização.

## 8. Aprovação e próximos detalhamentos

O modelo lógico e a inclusão inicial sob revisão humana foram aprovados por Gabriel em 13/10/2026. Esta aprovação cobre entidades, estados e regras lógicas; não escolhe ainda SQL, índices, migrations, tela administrativa nem mecanismo de autenticação.

A alocação das revisões foi definida no ADR-005: um revisor autorizado pode decidir mudanças rotineiras com evidência clara; casos sensíveis ou ambíguos exigem confirmação antes de publicar. Os critérios de triagem e o desenho da fila permanecem em proposta separada: `PROPOSTA-TRIAGEM-REVISAO.md`.

**Registro de revisão:** a revisão adversarial independente planejada para esta modelagem não foi concluída porque o ambiente do revisor atingiu limite de uso. A aprovação humana não equivale a uma revisão adversarial independente.
