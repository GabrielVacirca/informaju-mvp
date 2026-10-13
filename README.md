# InformAju - MVP Silver Economy 2026.2

Este repositório é a fonte de verdade independente de ferramenta para o projeto InformAju. Ele reúne os artefatos produzidos pela equipe, os materiais originais, a documentação consolidada e o contexto necessário para uma nova pessoa ou IA continuar o trabalho sem depender de um chat específico.

## Comece por aqui

1. Leia [AI-START-HERE.md](AI-START-HERE.md) para entender o estado atual e como continuar.
2. Leia [CONTEXT-MAP.md](CONTEXT-MAP.md) para localizar cada artefato.
3. Para desenvolvimento, use `consolidacao-codex/development/BASELINE-DE-DESENVOLVIMENTO.md` como referência funcional principal.
4. Para o contexto original do projeto, consulte `fontes-originais/Projeto MVP 4 Periodo/Docs/02-Contexto-e-Pesquisas/CONTEXTO_MASTER_PROJETO_MVP_SILVER_ECONOMY_2026_2.md`.

## Estado atual

- Lean Inception, MVP Canvas, sequenciador, público, escopo e métricas foram definidos.
- A arquitetura de referência é um monólito modular orientado a eventos, com pipeline assíncrona para atualização de fontes oficiais.
- A política de publicação foi aprovada: mudança detectada vira versão candidata e só pessoa autorizada publica conteúdo público.
- O modelo lógico de publicação foi aprovado por Gabriel em 13/10/2026, incluindo a revisão humana da primeira versão de cada serviço.
- A divisão de revisão entre mudanças rotineiras e casos sensíveis foi aprovada para o MVP (ADR-005). Gabriel gere o papel de revisor (ADR-006) e é o único revisor humano inicial de código e conteúdo, com IA auxiliando a análise de código (ADR-007). A revisão de conteúdo terá login próprio e área interna no InformAju (ADR-008). Critérios de triagem e detalhes de autenticação e auditoria ainda precisam de definição.

## Estrutura

- `fontes-originais/`: cópia preservada dos documentos, vídeos e materiais que estavam em `Projeto MVP 4 Período`.
- `consolidacao-codex/`: documentação de desenvolvimento, arquitetura, backlog, apresentação e handoff produzidos durante a consolidação no Codex.
- Arquivos na raiz: mapa de contexto e instruções de retomada para humanos e IAs.

## Privacidade

O repositório deve permanecer privado. Não inclua segredos, chaves de API, dados pessoais sensíveis ou credenciais em commits futuros.
