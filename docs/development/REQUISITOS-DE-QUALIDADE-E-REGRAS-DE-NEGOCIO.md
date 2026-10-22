# Regras de Negócio e Requisitos de Qualidade - InformAju

**Versão:** 0.1.1
**Status:** proposta para validação com a equipe  
**Atualizado em:** 02/10/2026  
**Base:** Sequenciador aprovado na Lean Inception, `BACKLOG-E-CRITERIOS-DE-ACEITE.md` e decisões de arquitetura.

## 1. Objetivo

Transformar decisões que hoje estão distribuídas entre jornadas, histórias e critérios de aceite em regras explícitas. Este documento ainda não substitui os testes: cada regra aprovada deverá aparecer nos critérios de aceite, nos testes automatizados e, quando necessário, nas validações do back-end.

## 2. Regras de negócio

| Identificador | Regra | Consequência para o produto |
|---|---|---|
| RN-01 | Uma orientação apresentada como informação pública deve possuir referência a pelo menos uma fonte oficial verificável. | O catálogo não publica conteúdo sem origem registrada. |
| RN-02 | A pessoa usuária consulta apenas a versão publicada mais recente de um serviço. | Conteúdo em coleta, análise ou revisão não aparece na busca pública. |
| RN-03 | Uma versão publicada não é sobrescrita: uma alteração cria uma nova versão, preservando o histórico. | É possível rastrear o que mudou e quando mudou. |
| RN-04 | Toda orientação relevante deve manter vínculo com a fonte e, quando possível, com o trecho, seção ou dado que a sustenta. | A tela do serviço permite conferir a procedência da informação. |
| RN-05 | Quando requisitos, documentos, etapas, horários ou canais não forem confirmados pela fonte, o InformAju deve comunicar a ausência da informação; não deve preencher lacunas por suposição. | A plataforma evita falsa certeza. |
| RN-06 | Endereço, telefone, link, horário ou exigência de agendamento só podem ser exibidos quando estiverem vinculados a uma fonte confirmada. | Dados de acesso ao atendimento têm origem rastreável. |
| RN-07 | A IA pode simplificar, organizar e relacionar conteúdo publicado, mas não pode inventar direito, documento, prazo, procedimento ou serviço. | A resposta de IA mostra que é orientação e preserva acesso à fonte. |
| RN-08 | Uma alteração identificada em fonte externa gera uma versão candidata; ela só se torna pública segundo uma política de validação e publicação. | Detectar uma mudança não equivale a publicar automaticamente uma informação. |
| RN-09 | Falha de coleta, fonte indisponível ou conteúdo em formato inesperado não remove a última versão publicada e gera registro para acompanhamento. | O produto continua oferecendo a última informação válida, com sua data de atualização. |
| RN-10 | O compartilhamento de orientação deve identificar o serviço e manter a referência oficial, sem incluir dados pessoais da pessoa que compartilha. | O familiar recebe uma orientação verificável e segura. |
| RN-11 | O catálogo inicial prioriza serviços úteis para residentes de Aracaju, inclusive serviços estaduais ou federais cujo acesso seja relevante na cidade. | A regionalização orienta a seleção e a apresentação do conteúdo. |

## 3. Requisitos de qualidade

Os valores mensuráveis abaixo são metas iniciais do MVP. Eles serão confirmados no planejamento técnico, de acordo com a infraestrutura escolhida e os testes realizados.

| Identificador | Necessidade de qualidade | Meta inicial para o MVP |
|---|---|---|
| RQ-01 | Acessibilidade e legibilidade | Fluxos principais utilizáveis por teclado no Web; textos redimensionáveis sem perda de conteúdo; linguagem clara e hierarquia visual perceptível. |
| RQ-02 | Desempenho da consulta | Busca e abertura de um serviço devem responder, na condição normal de uso, sem depender da consulta em tempo real ao portal externo. Meta a validar: 95% das respostas em até 3 segundos. |
| RQ-03 | Confiabilidade da informação | Toda informação pública relevante apresenta fonte e data de atualização disponível; quando a data não for confiável, essa limitação é comunicada. |
| RQ-04 | Resiliência externa | Indisponibilidade de uma fonte externa não deve interromper a consulta ao último catálogo publicado. Coletas devem usar tentativas controladas e evitar sobrecarga na origem. |
| RQ-05 | Segurança operacional | Segredos de integração ficam fora do código e dos documentos públicos; acessos internos seguem perfis definidos; entradas externas são validadas antes de processamento. |
| RQ-06 | Privacidade por minimização | O MVP não deve pedir nem guardar dados pessoais se eles não forem necessários para realizar a funcionalidade. Logs e compartilhamentos não devem expor dados pessoais. |
| RQ-07 | Rastreabilidade | Toda publicação e toda mudança de conteúdo devem poder ser relacionadas à fonte, à coleta e à versão correspondente. |
| RQ-08 | Observabilidade | A equipe consegue identificar falhas de coleta, fila acumulada, fontes com erro e publicação de novas versões por registros e métricas do sistema. |
| RQ-09 | Manutenibilidade | Módulos, decisões, contratos e instruções de execução são documentados e versionados; regras críticas possuem testes automatizados. |
| RQ-10 | Escalabilidade inicial | Muitas consultas simultâneas não devem disparar consultas repetidas às fontes externas; a leitura usa o catálogo publicado e pode usar cache. |

## 4. Relação com o modelo de domínio

As regras acima orientam diretamente o modelo conceitual atual:

| Regra | Entidades principalmente envolvidas |
|---|---|
| RN-01 e RN-04 | `VERSAO_SERVICO`, `REFERENCIA_FONTE`, `FONTE_OFICIAL`, `ORGAO` |
| RN-02 e RN-03 | `SERVICO`, `VERSAO_SERVICO` |
| RN-05 e RN-06 | `REQUISITO`, `ETAPA`, `ACESSO_SERVICO`, `LOCAL_ATENDIMENTO` |
| RN-08 e RN-09 | `CONFIGURACAO_FONTE`, `COLETA_FONTE`, `SNAPSHOT_FONTE`, `EVENTO_MUDANCA`, `VERSAO_SERVICO` |

## 5. Pontos para validação da equipe

1. Quais mudanças podem ser publicadas automaticamente? Exemplo: alteração de horário, correção de link e inclusão de documento devem seguir a mesma regra?
2. Quem, no MVP, revisa uma versão candidata que não possa ser publicada automaticamente?
3. Qual prazo torna uma informação potencialmente desatualizada para fins de alerta na interface?
4. A busca por necessidade e a linguagem simples serão entregues no MVP completo ou em incremento posterior, conforme capacidade da equipe?
5. Quais indicadores serão usados como linha de base para confirmar a meta de resposta de até 3 segundos?

**Atualização da pergunta 3 (ADR-017):** Gabriel aprovou o aviso quando a última coleta registrada da fonte falha. Um segundo aviso por mera passagem de tempo não terá limiar em dias no MVP enquanto faltarem dados de verificação; esta pergunta permanece para avaliação futura, sem bloquear a Tarefa 3.

## 6. Próxima evolução

Após a validação das questões acima, a versão 0.2.0 deste documento deverá definir a política de publicação, os estados possíveis de uma versão de serviço e os critérios técnicos de teste para cada requisito de qualidade.
