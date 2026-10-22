# Modelo Lógico de Publicação e Governança de Conteúdo

**Versão:** 1.2.0
**Status:** modelo aprovado por Gabriel; autorização/auditoria no ADR-016 e refinamentos de cardinalidade e publicação no ADR-020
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
    EVENTO_MUDANCA ||--o{ VERSAO_SERVICO : gera_candidatas

    USUARIO_INTERNO ||--o{ REVISAO_CONTEUDO : realiza
    USUARIO_INTERNO ||--o{ CONCESSAO_PAPEL : recebe
    USUARIO_INTERNO ||--o{ CONVITE_INTERNO : envia
    USUARIO_INTERNO ||--o{ EDICAO_CANDIDATA : executa
    USUARIO_INTERNO o|--o{ EVENTO_AUDITORIA : origina
    VERSAO_SERVICO ||--o{ EDICAO_CANDIDATA : recebe
    EDICAO_CANDIDATA ||--|{ REFERENCIA_EDICAO : fundamenta
    FONTE_OFICIAL ||--o{ REFERENCIA_EDICAO : comprova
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
| `VERSAO_SERVICO` | Conteúdo de um serviço em determinado momento. | `id`, `servico_id`, `numero`, `revisao_atual`, `estado`, `evento_origem_id`, `criada_em`, `publicada_em`, `substituida_em` |
| `FONTE_OFICIAL` | Página, API, documento ou canal oficial. | `id`, `orgao_id`, `nome`, `url`, `tipo`, `status` |
| `REFERENCIA_FONTE` | Evidência de que uma versão usa determinada fonte. | `id`, `versao_servico_id`, `fonte_id`, `trecho_ou_secao`, `data_na_fonte` |
| `COLETA_FONTE` | Tentativa de consultar uma fonte. | `id`, `fonte_id`, `iniciada_em`, `concluida_em`, `resultado` |
| `EVENTO_MUDANCA` | Resultado relevante de coleta: alteração, falha ou ambiguidade. | `id`, `fonte_id`, `coleta_id`, `tipo`, `status_processamento`, `ocorrido_em` |
| `USUARIO_INTERNO` | Membro da equipe que pode operar conteúdo interno. | `id`, `nome`, `email`, `ativo`, `credencial_hash` |
| `CONCESSAO_PAPEL` | Papel concedido explicitamente a uma conta; concessões e revogações permanecem rastreáveis. | `id`, `usuario_id`, `papel`, `concedido_por_id`, `concedido_em`, `revogado_por_id`, `revogado_em` |
| `CONVITE_INTERNO` | Convite individual, de uso único, para ativar conta sem cadastro público. | `id`, `email_destino`, `papeis_autorizados`, `convidado_por_id`, `token_hash`, `expira_em`, `estado`, `ativado_por_id`, `ativado_em` |
| `EDICAO_CANDIDATA` | Histórico imutável das correções de uma candidata. | `id`, `versao_servico_id`, `editor_id`, `revisao_anterior`, `revisao_nova`, `campos_antes_depois`, `comentario_opcional`, `editada_em` |
| `REFERENCIA_EDICAO` | Fonte oficial específica que sustenta uma correção. | `id`, `edicao_id`, `fonte_id`, `trecho_ou_secao` |
| `EVENTO_AUDITORIA` | Trilha de gestão de acesso e eventos críticos, sem segredos. | `id`, `ator_id`, `alvo_id`, `acao`, `resultado`, `ocorrido_em` |
| `REVISAO_CONTEUDO` | Decisão final de revisão de uma revisão exata da candidata. | `id`, `versao_servico_id`, `revisao_candidata`, `revisor_id`, `resultado`, `justificativa`, `fonte_consultada_id`, `decidida_em` |
| `TRANSICAO_VERSAO` | Histórico de cada mudança de estado da versão. | `id`, `versao_servico_id`, `estado_anterior`, `estado_novo`, `executada_por_id`, `justificativa`, `ocorrida_em` |

`USUARIO_INTERNO.papel` singular foi substituído logicamente por `CONCESSAO_PAPEL`: os três papéis são independentes e podem coexistir. `CONVITE_INTERNO` registra a entrada autorizada; os papéis só podem ser exercidos depois da ativação e enquanto a conta e a concessão estiverem ativas. O token é guardado somente como hash. A representação de recuperação de senha e sessão será detalhada no modelo físico/segurança sem criar novos poderes de conteúdo.

`EDICAO_CANDIDATA` é distinta da decisão final `REVISAO_CONTEUDO`. Cada edição tem ao menos uma `REFERENCIA_EDICAO` oficial, inclusive quando reutiliza fonte da candidata. Não há relação de designação editor–candidata no MVP. A confirmação especializada de caso sensível/ambíguo continua exigida pelo ADR-005; seu registro operacional será detalhado na especificação de triagem, sem inferir aprovação automática.

**Refinamento aprovado no ADR-020:** o mesmo evento de fonte pode gerar candidatas para serviços distintos; no mesmo par evento/serviço há no máximo uma candidata originada daquele evento. Várias candidatas do mesmo serviço, originadas de eventos diferentes, não autorizam sobrescrever uma publicação nova sem reanálise. O diagrama v1.1.0 limitava cada evento a no máximo uma candidata; essa cardinalidade foi alterada explicitamente, não por inferência do contrato. A representação física da unicidade permanece pendente.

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
4. A conta precisa estar ativa e ter concessão vigente de `REVISOR_DE_CONTEUDO` para publicar ou rejeitar. A API confere o papel vigente em toda operação protegida; `ADMIN_DE_CONTEUDO` e `EDITOR_DE_CANDIDATA` não herdam esse poder.
5. Uma `REVISAO_CONTEUDO` registra apenas o resultado final `PUBLICAR` ou `REJEITAR` de uma versão.
6. `REVISAO_CONTEUDO.justificativa` é obrigatória quando o resultado for `REJEITAR`; em publicação é opcional.
7. Toda troca de estado gera `TRANSICAO_VERSAO`; transições feitas pela automação, como criação de candidata, não possuem pessoa executora. Transições de revisão e decisão exigem pessoa autorizada.
8. `EVENTO_MUDANCA` de falha ou ambiguidade não cria versão automaticamente.
9. Busca e IA filtram versões por `PUBLICADA` e usam suas `REFERENCIA_FONTE` como evidência.
10. O aviso de possível desatualização é exibido quando a fonte referenciada pela versão publicada teve falha na última tentativa de coleta registrada. A interface mostra fonte e data de publicação disponíveis.
11. A inclusão inicial de um serviço segue o mesmo controle: primeira coleta válida, evento `INCLUSAO_INICIAL`, versão `CANDIDATA` e publicação apenas após revisão humana autorizada.
12. Uma correção só altera candidata, exige editor com papel vigente e referência à fonte oficial. O número `revisao_atual` deve corresponder ao número lido pelo editor; conflito impede sobrescrita e a edição bem-sucedida aumenta o número.
13. A decisão registra `revisao_candidata` e só promove a candidata se essa revisão ainda for a atual; revisão e promoção pública são transacionais. Rejeição exige justificativa; publicação admite comentário opcional.
14. Convite, ativação, concessão/revogação e desativação mantêm trilha de auditoria. Revogação/desativação impedem a próxima operação protegida sem apagar autoria e decisões anteriores. Eventos de auditoria não guardam senha, token nem cookie de sessão.
15. Publicação compara também a versão pública que serviu de base à análise; base diferente, inclusive primeira publicação concorrente, bloqueia a promoção e exige nova conferência. Base esperada, revisão exata e autorização são verificadas na mesma confirmação transacional.
16. Classificação ausente ou não válida para a revisão impede publicação; correção autorizada e rejeição motivada continuam possíveis. Alteração que afete fundamentos invalida classificação/confirmação. Representação detalhada da triagem continua pendente.
17. Um evento pode originar candidatas de serviços distintos, mas reentrega não duplica candidata para o mesmo evento/serviço. Isso não cria publicação automática nem permite versão com vários serviços.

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
- provedor de e-mail, persistência de sessões, recuperação de senha e política de retenção/acesso aos eventos de auditoria;
- mecanismo técnico que calcula o aviso de possível desatualização.

## 8. Aprovação e próximos detalhamentos

O núcleo do modelo lógico e a inclusão inicial sob revisão humana foram aprovados por Gabriel em 13/10/2026. A extensão de autorização, correção e auditoria reflete o pacote técnico aprovado em 13/10/2026 e registrado no ADR-016. Estas aprovações não escolhem SQL, índices, migrations, provedor de e-mail ou biblioteca concreta de autenticação.

A alocação das revisões foi definida no ADR-005: um revisor autorizado pode decidir mudanças rotineiras com evidência clara; casos sensíveis ou ambíguos exigem confirmação antes de publicar. Os critérios de triagem e o desenho da fila permanecem em proposta separada: `PROPOSTA-TRIAGEM-REVISAO.md`.

A v1.2.0 registra os refinamentos expressamente aprovados no ADR-020 após o parecer trazido por Gabriel: cardinalidade evento/serviços, conferência da base pública e bloqueio por classificação ausente/inválida. Não aprova o pacote integral de contratos v0.2.0 ou seu detalhamento técnico.

**Registro de revisão:** a revisão adversarial independente planejada para esta modelagem não foi concluída porque o ambiente do revisor atingiu limite de uso. A aprovação humana não equivale a uma revisão adversarial independente.
