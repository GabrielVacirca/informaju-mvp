# Escolhas técnicas do MVP

**Versão:** 1.0.0
**Status:** Tarefa 7 concluída no nível documental; escolhas técnicas do MVP aprovadas por Gabriel, decidindo pela equipe (ADR-022 a ADR-031); implementação concreta e testes de runtime mantêm gates para as fases seguintes
**Atualizado em:** 20/10/2026
**Base:** Baseline, restrições, edital original (página 7), checkpoint de arquitetura v1.0.0 e contratos do primeiro corte v1.0.0.

## 1. Estado atual, sem inferências de aprovação

| Área | Estado | Escolha/limite aprovado |
|---|---|---|
| Frontend Web | Aprovado por Gabriel | React 19 com TypeScript, Vite e Tailwind CSS, orientado à acessibilidade 50+ (ADR-030). |
| Frontend Mobile | Aprovado por Gabriel | Flutter 3.29+ com Dart 3.7+ (ADR-022 e ADR-030). Área interna restrita à Web (ADR-014). |
| Backend | Aprovado por Gabriel | Eclipse Temurin 21 LTS (`21.0.12.1+1`), Spring Boot 4.1.1, Hibernate 7.4.5.Final pelo BOM, pgJDBC 42.7.14 e Apache Maven (ADR-024 e ADR-030). |
| Banco principal | Aprovado por Gabriel | PostgreSQL 18.6 com extensão oficial `pg_trgm` e índice GIN na coluna normalizada de busca (ADR-023, ADR-024 e ADR-031). |
| Atualização/eventos | Aprovado por Gabriel | Fila técnica durável no PostgreSQL, processador Java/Spring no monólito, sem broker externo no MVP (ADR-025 e ADR-027 baseados na proposta técnica v0.1.0). |
| IA do produto | Aprovado por Gabriel | Google Gemini API (`gemini-2.5-flash` / Free Tier) via Spring AI para descoberta por necessidade (Onda 4) e simplificação (Onda 5), sem inventar dados ou publicar (ADR-029). |
| Primeiro conector | Aprovado por Gabriel | Especificação técnica de "Acessar o CRAS" aprovada (ADR-026 e ADR-028 baseados em `PROPOSTA-CONECTOR-CRAS.md` v0.1.0), com salvaguardas formais de licença e atendimento local. |
| Hospedagem | Aprovado por Gabriel | Ambiente local via `docker-compose.yml`; Nuvem do piloto via AWS Student (EC2 conteinerizada + S3/CloudFront) com Budget Alert a $0 (ADR-031). |
| Infraestrutura de acesso/segurança | Desenho aprovado | Preservar login próprio, convites, sessão no servidor e papéis independentes (ADR-016). |

## 2. Contexto informado por Gabriel

- A equipe já trabalhou com React/JavaScript e Flutter. O nível de domínio, disponibilidade de integrantes e capacidade operacional não foram medidos.
- Priorizar opções gratuitas. Isso é diretriz de seleção, não garantia de custo zero, crédito estudantil ou autorização de cobrança.
- Recursos AWS/Firebase/Oracle não puderam ser confirmados; considerar como candidatos, não infraestrutura disponível.
- A intenção de Gemini é apoiar tanto a equipe quanto uma funcionalidade do produto. A assinatura Google AI Pro e a Gemini API têm benefícios/cotas/cobranças distintos; modelo, acesso, créditos elegíveis e teto de consumo do produto precisam de avaliação própria. Assinatura para auxiliar desenvolvimento não cumpre sozinha a IA do MVP.

Essas informações orientam propostas futuras. Flutter, PostgreSQL, pacote-base e direção da fila interna foram aprovados nos ADR-022 a 025; não registrar compra, ativação de serviço, recurso provisionado ou teste executado sem evidência.

## 3. Flutter: efeito da decisão

React Web e Flutter Mobile consomem o mesmo backend/contrato, sem duplicar autorização, governança ou verdade do catálogo. Cada canal tem apresentação e integração de interface próprias; acessibilidade 50+ e comportamento funcional precisam ser verificados em ambos. A área interna permanece só Web. Não desenvolver dois aplicativos Mobile (Flutter e React Native) para ampliar o ecossistema sem nova necessidade/aprovação.

Versões, bibliotecas e estratégia de build serão definidas no pacote técnico apropriado, sem escolher por memória ou instalar dependências antes dos gates. A aprovação do framework não é prova de aplicativo funcionando, desempenho superior ou validação com usuários.

## 4. PostgreSQL: efeito e limites da decisão

Gabriel aprovou PostgreSQL como banco principal após pesquisa/comparação, não pelo exemplo antigo do modelo ou nome da nuvem. Licença sem taxa e caminho documentado de indexação para busca por trecho fundamentam a escolha; hospedagem gratuita e desempenho superior não foram demonstrados. `pg_trgm` pode ser avaliado para acelerar comparação literal; não aprova similaridade, correção de digitação ou FULLTEXT como troca de semântica. Termos curtos continuam aceitos pelo contrato e exigem medição.

A versão PostgreSQL 18.6 e a matriz documental do backend foram aprovadas no ADR-024. Extensão, colunas normalizadas, índices, provedor e comprovação de integração permanecem pendentes. Não criar banco/migrações nem presumir configuração de transação segura por padrão; autorização, revisão exata, base pública e auditoria precisam ser implementadas/verificadas conforme contratos.

## 5. Pacote-base aprovado e significado da validação

Gabriel aprovou a matriz em 15/10/2026: Temurin 21 LTS (build conferido `21.0.12.1+1`), Boot 4.1.1, Hibernate 7.4.5.Final gerenciado, pgJDBC 42.7.14 e PostgreSQL 18.6. A mudança do driver 42.7.13 do BOM para 42.7.14 é exceção explícita por correções de segurança, não atualização indiscriminada. Fontes e limites estão no ADR-024.

**Validação futura** é testar esse conjunto no ambiente/código do InformAju quando autorizados: compilação, inicialização, conexão/TLS, persistência, transações/concorrência, busca e falhas. Não é instalação já realizada, garantia de funcionamento ou nova escolha de versões implícita. Se um problema exigir rever decisão aprovada, apresentar revisão fundamentada; não enfraquecer testes ou reverter driver silenciosamente. Reconferir patches/suporte antes de instalar; versões não são recomendação eterna.

## 6. Fila interna: direção aprovada, detalhes pendentes

Gabriel aprovou em 16/10/2026 persistir a fila técnica no PostgreSQL e processá-la no próprio backend Java/Spring, sem RabbitMQ/broker externo no MVP. Isso evita outro serviço de mensageria, não elimina hospedagem nem garante operação gratuita. Eventos/intenção serão confirmados juntos; reentregas não duplicam candidatas e destinos pendentes são retomados pelos contratos existentes. Processador nunca publica e não substitui a fila humana de revisão.

WAL/armazenamento permanentes, reserva/retomada, finalização protegida, concorrência limitada, transações curtas e retries precisam de implementação e teste. Não escolher tempos, SQL/schema ou biblioteca adicional por inferência. Backend parado/suspenso pausa execução, e perda do banco exige recuperação/backup; durabilidade não é disponibilidade contínua. Detalhes e fontes estão no ADR-025.

## 7. Conclusão da Tarefa 7 e próximos passos

**Conclusão em 20/10/2026:** a Tarefa 7 está concluída documentalmente com a aprovação em lote dos ADR-027 a ADR-031 por Gabriel, decidindo pela equipe:
- ADR-027: mecanismo de fila durável no PostgreSQL / Spring Boot aprovado com base em `PROPOSTA-PROCESSAMENTO-DURAVEL.md` v0.1.0;
- ADR-028: especificação técnica do conector CRAS aprovada com base em `PROPOSTA-CONECTOR-CRAS.md` v0.1.0;
- ADR-029: Google Gemini API (`gemini-2.5-flash` / Free Tier) via Spring AI aprovada para Ondas 4 e 5;
- ADR-030: React 19 + TypeScript + Vite + Tailwind (Web), Flutter 3.29+ / Dart 3.7+ (Mobile) e Maven (Backend);
- ADR-031: extensão `pg_trgm` com índice GIN no PostgreSQL e infraestrutura local (Docker Compose) e nuvem do piloto (AWS Student / EC2 + S3/CloudFront com Budget Alert).

**Próximos passos:**
1. Tarefa 8: Setup do repositório, esqueleto de pastas do monólito conforme o mapa de módulos aprovado (ADR-018) e pipeline CI básico.
2. Tarefa 9: Elaboração do Manual de Desenvolvimento do InformAju.
3. Checkpoint "Pronto para Desenvolver": quebra do Primeiro Corte Vertical em tarefas pequenas para codificação pela equipe. Implementação concreta e testes de runtime permanecem bloqueados até esse checkpoint.

## 8. Fontes de distinção entre hipótese e recurso real

- [AWS Educate](https://aws.amazon.com/education/awseducate/): treinamento/laboratórios; não comprova hospedagem permanente da equipe.
- [Firebase — planos](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans): limites e cobrança dependem de plano/serviço; não substitui requisitos do edital.
- [Oracle Cloud Free Tier](https://docs.oracle.com/en-us/iaas/Content/FreeTier/freetier.htm): condições de trial/Always Free; não garante disponibilidade para a conta da equipe.
- [Google AI plans e API](https://ai.google.dev/gemini-api/docs/google-ai-plans#limitations-and-compatibility): distinguir benefícios de assinatura, API e créditos elegíveis. Não presumir integração gratuita/ilimitada.

Fontes consultadas em 14/10/2026; preços, cotas e elegibilidade deverão ser reconferidos antes de escolha/ativação. Nenhuma conta da equipe foi acessada por ferramenta nesta etapa.

Para PostgreSQL: [licença](https://www.postgresql.org/about/licence/), [pg_trgm](https://www.postgresql.org/docs/18/pgtrgm.html#PGTRGM-INDEX) e [suporte de versões](https://www.postgresql.org/support/versioning/), conferidos em 14/10/2026; aprovação do banco registrada no ADR-023 em 15/10/2026. Nenhuma medição de desempenho ou implantação foi feita.
