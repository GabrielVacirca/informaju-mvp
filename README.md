# InformAju - MVP Silver Economy 2026.2

Este repositório é a fonte de verdade independente de ferramenta para o projeto InformAju. Ele reúne os artefatos produzidos pela equipe, os materiais originais, a documentação consolidada e o contexto necessário para uma nova pessoa ou IA continuar o trabalho sem depender de um chat específico.

## Comece por aqui

1. Leia [AI-START-HERE.md](AI-START-HERE.md) para entender o estado atual e como continuar.
2. Leia [CONTEXT-MAP.md](CONTEXT-MAP.md) para localizar cada artefato.
3. Para desenvolvimento, use `docs/development/BASELINE-DE-DESENVOLVIMENTO.md` como referência funcional principal.
4. Para o contexto original do projeto, consulte `fontes-originais/Projeto MVP 4 Periodo/Docs/02-Contexto-e-Pesquisas/CONTEXTO_MASTER_PROJETO_MVP_SILVER_ECONOMY_2026_2.md`.

## Estado atual

- **Atualização de 20/10/2026:** Tarefas 1 a 7 concluídas no nível documental (ADR-001 a ADR-031). Fila técnica durável no PostgreSQL (ADR-027), especificação do conector CRAS (ADR-028), Google Gemini API (ADR-029), React 19/Vite/Tailwind e Flutter/Maven (ADR-030) e pg_trgm + AWS Student para o piloto (ADR-031) aprovados por Gabriel pela equipe. Registro em `docs/development/arquitetura/ESCOLHAS-TECNICAS-MVP.md` v1.0.0. Próxima etapa: **Tarefa 8** (setup de repositório, esqueleto de pastas e CI) e **Tarefa 9** (Manual da equipe) antes do checkpoint "Pronto para Desenvolver".

- Lean Inception, MVP Canvas, sequenciador, público, escopo e métricas foram definidos.
- A arquitetura de referência é um monólito modular orientado a eventos, com pipeline assíncrona para atualização de fontes oficiais.
- A política de publicação foi aprovada: mudança detectada vira versão candidata e só pessoa autorizada publica conteúdo público.
- O modelo lógico de publicação v1.2.0 foi aprovado por Gabriel em 13/10/2026: preserva revisão humana, acesso/correção/auditoria e incorpora os refinamentos de evento para vários serviços, base pública esperada e bloqueio por classificação ausente/inválida do ADR-020.

## Estrutura

- `fontes-originais/`: cópia preservada dos documentos, vídeos e materiais que estavam em `Projeto MVP 4 Período`.
- `docs/`: documentação de desenvolvimento, arquitetura, backlog, apresentação e handoff produzidos pela equipe.
- Arquivos na raiz: mapa de contexto e instruções de retomada para humanos e IAs.

## Privacidade

O repositório deve permanecer privado. Não inclua segredos, chaves de API, dados pessoais sensíveis ou credenciais em commits futuros.
