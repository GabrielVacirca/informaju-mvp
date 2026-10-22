# Proposta: Pacote técnico do processamento durável

**Versão:** 0.1.0
**Status:** proposta da Tarefa 7; direção do ADR-025 aprovada, detalhes deste pacote NÃO aprovados
**Atualizado em:** 16/10/2026
**Base:** Baseline, restrições, modelo lógico v1.2.0, mapa de módulos v1.0.2, contratos v1.0.0 e ADR-020 a 025.

## 1. Objetivo, alcance e premissas

Detalhar como preparar atualizações em segundo plano, retomando falhas sem duplicar efeitos confirmados. Fila técnica não é fila de revisão humana; nenhum trabalho deste mecanismo publica conteúdo.

**Aprovado:** PostgreSQL como armazenamento durável, processador Java/Spring no monólito, sem broker externo no MVP; evento/intenção confirmados juntos; contratos e controles de publicação preservados.

**Em proposta:** estados, campos lógicos, protocolo de reserva/renovação/finalização, parâmetros iniciais e retomada operacional abaixo. Não há SQL, DDL, migração, projeto Java ou instalação nesta entrega. Modelo físico, mecanismo concreto dos contextos transacionais e testes ainda serão elaborados nos gates apropriados.

**Hipóteses do piloto:** primeira implantação com uma instância do backend e volume limitado ainda não medido. O desenho não depende de exclusividade em memória: reinício/duas instâncias temporárias precisam ser seguros por reserva e geração no banco. Não se promete desempenho, hospedagem gratuita ou execução contínua.

**Recorte inicial:** fila após registro do evento da fonte, até preparar candidatas por serviço. Agendamento/coleta antes de existir o evento, regras do primeiro conector e recuperação da própria tentativa de coleta ainda exigem especificação; esta proposta não declara essa parte implementável/pronta. Chamada de IA na preparação depende de escolha e política próprias, não é habilitada por esta fila.

## 2. Trabalhos e responsabilidades

| Tipo proposto | Identidade estável | Efeito permitido |
|---|---|---|
| `ANALISAR_EVENTO` | Tipo + `eventoOrigemId`. | Ler snapshot/evento imutáveis, normalizar, identificar todos os destinos e preparar suas entradas/evidências. Confirmar plano CI-12, material de preparação e trabalhos filhos juntos. Não criar candidata antes de definir os destinos com segurança. |
| `PREPARAR_DESTINO` | Tipo + `eventoOrigemId` + `servicoId`. | Usar plano fechado e entrada/evidência persistidas para CI-02; criar/associar candidata e conclusão do destino, sem publicar. |

Fontes registra evento e intenção `ANALISAR_EVENTO` na mesma unidade transacional. Alteração/inclusão válida pode seguir à preparação; falha/ambiguidade não gera candidata automaticamente. Falta de mapeamento ou evidência suficiente mantém pendência, não autoriza assumir conteúdo/rotina ou descartar ruído com regra não validada.

O processador pertence à infraestrutura interna e aciona operações controladas de fontes/atualização/catálogo. Somente cada módulo escreve seus dados de negócio, como no mapa aprovado. A fila não consulta/altera tabelas alheias diretamente, não cria módulo de negócio universal e não recebe papéis de conteúdo.

Na finalização de `ANALISAR_EVENTO`, plano imutável, preparação por destino e trabalhos filhos são persistidos antes/junto do estado concluído do trabalho pai. Falha nessa unidade desfaz o conjunto. Material normalizado fica sob controle de atualização e suas evidências referenciam fontes; o catálogo continua dono do conteúdo candidato/público. Schema desse material ainda é pendente.

`ANALISAR_EVENTO` concluído significa encaminhamento técnico completo, não evento global concluído. CI-13/14 continuam a fonte de progresso dos destinos: S1 pronto e S2 pendente/pausado não tornam o evento completo. Nenhum destino é retirado do plano para esconder falha.

## 3. Estados e dados lógicos

| Estado | Significado e saída |
|---|---|
| `AGUARDANDO` | Trabalho persistido, elegível somente após `disponivelEm`. Pode ser reservado. |
| `EM_EXECUCAO` | Existe uma reserva com proprietário, geração e validade. Pode renovar, confirmar, reagendar ou pausar sob o protocolo. Expiração não é sucesso. |
| `CONCLUIDO` | O efeito técnico e sua evidência de conclusão confirmaram junto com o estado. Não é estado de publicação. Não reexecutar para responder a retry. |
| `PAUSADO` | Excedeu tentativas ou exige diagnóstico/validação. Preserva identidade, entrada e histórico; não entra em retry automático. Retomada técnica restrita, nunca publicação. |

Campos lógicos: `trabalhoId`, `tipo`, chave estável, `eventoOrigemId`, `servicoId` quando aplicável, `planoEventoId`, referência imutável da entrada e seu hash, estado, `criadoEm`, `disponivelEm`, proprietário, geração, validade da reserva, início/limite da tentativa, ciclo de retomada, tentativas no ciclo/total, resultado técnico confirmado e último código de falha. Instantes usam banco como autoridade e apresentação UTC. Não são tipos/nomes de tabelas SQL aprovados.

Cada chave de trabalho é única por operação de origem; inserir/encontrar é atômico sob unicidade. Mesma chave e entrada equivalente devolve o mesmo trabalho; dados diferentes são conflito, não sobrescrita. Hash usa representação canônica da entrada lógica, excluindo proprietário, geração e timestamps de tentativa. Entrada/evento/plano não são substituídos para reprocessar erro silenciosamente.

Payloads mínimos contêm IDs/hashes/referências validadas, não credenciais, código a executar ou método arbitrário. Tipos e handlers são registrados estaticamente no backend. Dados coletados e saída de IA são dados não confiáveis, nunca instruções de execução.

## 4. Protocolo de execução proposto

| Operação interna | Entrada principal | Garantia/resultado |
|---|---|---|
| PF-01 Registrar intenção | Evento persistido, tipo permitido e referência/hash de entrada. | Trabalho junto do registro de origem. Idempotência por chave; nada de envio somente em memória após commit. |
| PF-02 Reservar próximo | Instância técnica confiável com capacidade livre. | Em transação curta, seleciona um elegível, bloqueia sua linha, incrementa geração/contador e registra proprietário/validade. Retorna contexto interno não serializável com trabalho, geração e limites, sem autoridade humana. |
| PF-03 Renovar | Contexto da tentativa corrente. | Sob bloqueio, só renova se estado/proprietário/geração coincidirem, reserva ainda válida e limite total da tentativa não vencido. Reserva expirada não é ressuscitada, mesmo sem sucessor. |
| PF-04 Confirmar resultado | Contexto corrente e resultado tipado do handler registrado. | Bloqueia trabalho e valida novamente antes de executar efeitos internos. Efeito/progresso/próximas intenções e `CONCLUIDO` confirmam juntos; falha desfaz tudo. |
| PF-05 Registrar falha/recuperar | Contexto ainda válido para registrar falha, ou operação de recuperação sob bloqueio que comprove reserva expirada. | Reagenda/pausa preservando histórico, sem marcar efeito como concluído. Recuperação invalida a geração antiga antes de mudar estado; contexto expirado não ganha poder de gravar por ser o último proprietário conhecido. Tentativa antiga não pode reagendar, pausar ou renovar a nova. |

### Reserva, relógio e concorrência

Seleção inicial proposta: um trabalho por vez, ordenado por disponibilidade, criação e ID, com `FOR UPDATE SKIP LOCKED` em transação curta. Não há promessa de FIFO global: bloqueios, retries e paralelismo podem mudar ordem. `SKIP LOCKED` é só para disputar trabalhos, nunca filtro de leitura pública consistente.

Reserva e seu contador são confirmados antes do processamento. Proprietário identifica a instância/início do processo; geração é monotônica por trabalho e aumenta em toda aquisição/retomada que invalide o contexto anterior. Não confundir geração de tentativa com a chave idempotente do efeito (evento/serviço), que permanece estável.

Após adquirir bloqueio, consultar tempo atual do banco para conferir expiração. Não usar relógio do dispositivo/worker, `now()` do início da transação ou timestamp obtido antes de esperar pelo lock como prova de reserva ainda válida. PostgreSQL distingue `clock_timestamp()` de timestamps fixos de transação/comando; essa diferença deve ser preservada na futura implementação/teste.

O processamento/normalização e eventual I/O autorizado acontecem fora da transação de reserva/finalização. Não segurar bloqueio ou conexão transacional durante consulta externa. Renovação usa outra transação curta. Ao perder reserva/limite, interromper novas ações da tentativa e recusar qualquer gravação tardia; cancelamento de thread/requisição não é considerado proteção suficiente.

### Finalização protegida e integração com os contratos

PF-04 bloqueia o trabalho e verifica estado, proprietário, geração, hash/tipo, plano/destino e validade/limite no tempo atual do banco. Esse é o ponto de aquisição da finalização exclusiva; o bloqueio é mantido até commit/rollback, impedindo sucessor de reservar entre checagem e efeito. A transação tem duração limitada, sem I/O externo. Se o prazo da reserva passar durante essa finalização já adquirida, não há sucessor simultâneo: ele só examina o estado após o bloqueio terminar. Isso não permite iniciar uma finalização com reserva já expirada.

Somente a unidade validada emite contexto opaco de execução corrente aos handlers/participantes. No fluxo assíncrono desta proposta, escritas CI-02/CI-12 e persistência da preparação exigem essa participação; chamada direta do worker com apenas IDs/flag “já reservado” não confirma efeito. É complemento interno de integração proposto, sem editar por inferência os contratos v1.0.0 aprovados ou a API pública. Mecanismo concreto de restrição/participação será escolhido e comprovado antes de declarar o fluxo pronto.

Para `PREPARAR_DESTINO`, CI-02 grava candidata/associação/progresso e PF-04 grava resultado/estado no mesmo banco/transação, cada dono pelo próprio escritor. A chave evento/serviço e o hash da entrada original continuam protegendo contra duplicação, inclusive após edição humana posterior da candidata. Não reescrever candidata editada para repetir o evento; obter associação existente pelos contratos. Para `ANALISAR_EVENTO`, plano/preparação/filhos/conclusão do pai também são atômicos, sem dupla gravação não coordenada.

Se houver erro após algum participante gravar mas antes de confirmar a unidade, tudo é revertido. Se o commit ocorrer e a resposta se perder, consultar estado/resultado pelo mesmo trabalho/intenção em vez de emitir chave nova. `CONCLUIDO` devolve a evidência confirmada sem repetir efeitos; resultado desconhecido permanece para consulta/reconciliação, não sucesso ou falha adivinhados.

## 5. Parâmetros iniciais — propostas, não números aprovados/medidos

| Parâmetro do piloto | Padrão proposto | Justificativa/limite |
|---|---|---|
| Consulta da fila | A cada 10 segundos, fixed delay, enquanto backend ativo. | Simplicidade inicial; só reservar quando houver capacidade livre. Não é frequência de coleta da fonte ou SLA. |
| Execução simultânea | 1 trabalho por instância; reservar 1 por vez. | Evitar carga inicial não medida. Não é limite global do cluster; reservas continuam corretas com duas instâncias. |
| Validade da reserva | 2 minutos, renovação a cada 30 segundos. | Detectar abandono sem manter lock longo. Valores exigem teste de pausas/latência do ambiente. |
| Janela de processamento antes da finalização | 5 minutos. | Renovação não ultrapassa esse limite contado pelo banco; iniciar finalização depois dele é recusado. Finalização exclusiva adquirida antes do limite pode terminar dentro do orçamento transacional abaixo, sem sucessor simultâneo. |
| Orçamento de transação de reserva/finalização | Até 10 segundos; espera por locks até 1 segundo. | Controle técnico a configurar/testar no ambiente; timeout não autoriza inferir se commit ocorreu. |
| Tentativas automáticas | Até 5 reservas por ciclo, incluindo aquisições perdidas por queda. | Evitar repetição infinita; recuperação após último abandono vai a `PAUSADO`, sem sexta execução automática. |
| Esperas após falhas transitórias | 30 segundos, 2 minutos, 5 minutos e 15 minutos. | Quatro retries após a primeira tentativa; respeitar eventual espera mínima maior exigida pela dependência, sem retry agressivo. |

Reservas expiradas são examinadas no próximo ciclo com backend/banco disponíveis. A recuperação invalida a geração anterior e só agenda/reserva novamente se restarem tentativas; não basta trocar proprietário mantendo a geração. Backoff depende de horário persistido, não de `sleep` em thread como única memória da espera. Frequência de coleta, timeouts do conector/API e limites por fonte continuam em seu pacote próprio; até definidos, não liberar chamadas externas presumidas.

## 6. Falhas, pausas e retomada operacional

- Falha técnica transitória pode consumir retry; conexão indisponível impede gravação, portanto não se inventa mudança de estado/conclusão. Reconciliar estado ao voltar.
- Erro permanente de schema/payload, conflito de identidade/hash, falta de mapeamento/evidência ou caso ambíguo pausa com motivo distinguível (`TECNICO`, `CONFLITO` ou `VALIDACAO_NEGOCIO`), sem preencher conteúdo por suposição. Validação de negócio não é consertada por cinco chamadas iguais.
- Falha de processamento não altera metadado da fonte para “coleta falhou”: essa informação é registrada pelo coletor, não deduzida de timeout/lease/erro interno da fila. Não criar segundo aviso público ou limiar em dias.
- Após esgotar tentativas, preservar trabalho/entrada/progresso/diagnóstico em `PAUSADO`. Destino pausado continua pendente para o evento global; publicada anterior permanece disponível conforme regras de aviso já aprovadas.
- Retomada após pausa é procedimento técnico restrito e auditado, proposto para equipe responsável pela implantação, não permissão herdada de `ADMIN_DE_CONTEUDO`. Responsável/credencial/procedimento ainda precisam de definição nas Tarefas 8/9 antes de habilitar essa ação. Até lá, não criar endpoint público ou botão com poder presumido.
- Retomada autorizada conserva trabalho/chave/entrada, cria novo ciclo, reinicia só contador do ciclo, incrementa geração, preserva total/histórico e registra operador/motivo/momento. Não permite trocar plano/entrada para contornar conflito ou ganhar publicação; mudança de informação segue novo evento/decisão adequada.

## 7. Retenção, operação e limites

Não apagar trabalhos pendentes, em execução, pausados ou de resultado desconhecido para economizar espaço. Chaves/associações deduplicadoras devem durar toda a possibilidade de reentrega/reconciliação, sem expiração arbitrária agora. Arquivamento de concluídos, backups e retenção de conteúdo/snapshots exigem política própria antes de limpeza; manter evidência suficiente para não recriar candidatas antigas.

Diagnóstico mínimo: IDs de correlação, tipo/estado, geração, tempos, tentativas, motivo/código de falha e resultado; contagem pendente/pausada, idade do trabalho mais antigo, reservas expiradas e duração. Não registrar segredos, sessão, payload bruto, texto pessoal ou conteúdo completo do órgão/IA em logs. Tela operacional e alertas externos não são entregues por esta proposta.

Armazenamento deve ser permanente, com WAL/commit confiáveis; nunca tabela temporária/UNLOGGED. Backup/restore e falha do armazenamento são riscos próprios. Se o backend dormir/parar, não há execução até retornar: não prometer horário cumprido, disponibilidade contínua ou coleta faltante como falha oficial. Fila compete por recursos com catálogo; medir custo e reservar recursos de consulta antes de liberar uso.

Não há comandos de build/teste, classes, estrutura de projeto, ferramenta de migração ou SQL executável nesta etapa. O pacote-base aprovado é preservado, sem instalar dependência adicional; nomes/colunas/índices e mecanismo concreto do contexto de execução ainda serão definidos na preparação técnica. Esses limites não dispensam as garantias lógicas descritas.

## 8. Cenários obrigatórios de verificação futura

| ID | Cenário e resultado esperado |
|---|---|
| PD-01 | Falha ao registrar intenção desfaz evento aplicável; commit confirma ambos. Não existe evento confirmado desse fluxo sem intenção correspondente. |
| PD-02 | Dois consumidores disputam trabalho: apenas uma geração é reservada sob o lock. Unicidade de chave impede dois trabalhos equivalentes por corrida. |
| PD-03 | Queda após reserva e antes de efeito: expiração permite nova geração; tentativa antiga não renova, confirma, pausa ou reagenda a nova. |
| PD-04 | Renovação/finalização espera por lock e o prazo vence: verificar relógio depois do lock, não aceitar timestamp antigo. Sem finalização exclusiva adquirida antes do prazo, efeito não confirma. |
| PD-05 | Efeito/candidata gravado e falha antes do estado técnico: rollback desfaz ambos. Commit com resposta perdida é consultado e não duplica efeito. |
| PD-06 | Chamador contorna PF-04 e tenta CI-02/CI-12 sem participação de execução válida: escrita desse fluxo recusada; fila não ganha capacidade de publicar. |
| PD-07 | Pai confirma plano/filhos e cai: todos persistidos juntos ou nenhum. Preparação por destino é reusada, sem reexecutar normalização e sobrescrever entrada sob a mesma chave. |
| PD-08 | S1 confirma candidata e S2 falha: retomada não duplica S1; evento global não conclui até todos os destinos. Plano incompleto não vira sucesso. |
| PD-09 | Cinco reservas falham/expiram: trabalho pausa e não é apagado nem executado pela sexta vez automaticamente. Retomada técnica autorizada preserva identidade, geração e histórico. |
| PD-10 | Conta de administrador/editor/revisor ou requisição pública tenta operar fila por papel de conteúdo: não recebe autorização técnica implícita. Operador técnico não ganha publicação. |
| PD-11 | Falta evidência/classificação/mapeamento: manter pendência, sem publicação ou conteúdo inventado. Erro interno de fila não marca fonte oficial como indisponível. |
| PD-12 | Restart/suspensão do backend, duas instâncias, indisponibilidade do banco e recuperação: não perder trabalho confirmado em armazenamento recuperável; métricas e logs não expõem payload/segredo. Perda total do banco exige restore, não promessa de fila mágica. |

Verificação desta entrega é documental contra mapa/contratos e fontes; nenhum cenário foi executado em runtime. Recomenda-se revisão independente focada em reserva/finalização e integração entre módulos antes de aprovar o pacote, sem invocar agentes automaticamente. Esta é uma decisão nova da Tarefa 7, não reabertura automática do ciclo encerrado da Tarefa 6.

## 9. Fontes oficiais consultadas em 16/10/2026

- [PostgreSQL 18 — locking clause](https://www.postgresql.org/docs/18/sql-select.html#SQL-FOR-UPDATE-SHARE) e [row-level locks](https://www.postgresql.org/docs/18/explicit-locking.html#LOCKING-ROWS): bloqueios até fim da transação e uso de `SKIP LOCKED` para tabela semelhante a fila, não visão geral consistente.
- [PostgreSQL 18 — data/hora](https://www.postgresql.org/docs/18/functions-datetime.html#FUNCTIONS-DATETIME-CURRENT): `now()`/`transaction_timestamp()` fixos na transação versus `clock_timestamp()` corrente.
- [PostgreSQL 18 — WAL](https://www.postgresql.org/docs/18/wal-intro.html) e [UNLOGGED](https://www.postgresql.org/docs/18/sql-createtable.html): recuperação e riscos de armazenamento sem log.
- [Spring Framework — execução/agendamento](https://docs.spring.io/spring-framework/reference/integration/scheduling.html): scheduler/executor e ciclo de vida no processo; não é persistência automática do trabalho.

Fontes de biblioteca foram consultadas antes dos reinícios, incluindo recuperação de trechos oficiais por ferramenta de documentação; não repetir pesquisa é diferente de afirmar teste. Nos trechos citados não foi identificada data editorial explícita; parâmetros numéricos são escolhas iniciais propostas pelo desenho, não recomendações copiadas da documentação. Não enviar dados do projeto/credenciais a serviços de pesquisa.

## 10. Bloco único para Gabriel

**Recomendação:** validar o pacote como proposta técnica do piloto: quatro estados, reservas com geração/validade, finalização transacional, parâmetros iniciais da seção 5 e pausa após cinco tentativas com retomada técnica auditada. Não é nova aprovação da direção já aceita no ADR-025.

**Alternativa:** ajustar o conjunto ou pedir revisão independente focada nos pontos críticos antes de decidir. Não pedir tempos/campos um a um. Responsável/procedimento de retomada, conector/coleta, política de retenção/backup, schema físico e controles concretos pendentes precisam de fechamento antes de habilitar os respectivos caminhos; não serão tratados como permissões prontas.

Gabriel ainda não aprovou este pacote, seus números ou contratos complementares. A Tarefa 7 continua parcial; não iniciar implementação, instalar, provisionar ou marcar gates de pronto-para-desenvolver como concluídos.
