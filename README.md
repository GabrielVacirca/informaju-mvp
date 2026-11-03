# InformAju - MVP Silver Economy 2026.2

Este repositório é a fonte de verdade independente de ferramenta para o projeto InformAju. Ele reúne os artefatos produzidos pela equipe, os materiais originais, a documentação consolidada e o contexto necessário para uma nova pessoa ou IA continuar o trabalho sem depender de um chat específico.

## Comece por aqui

1. Leia [AI-START-HERE.md](AI-START-HERE.md) para entender o estado atual e como continuar.
2. Leia [CONTEXT-MAP.md](CONTEXT-MAP.md) para localizar cada artefato.
3. Para o guia prático de desenvolvimento e fluxo do time, consulte [MANUAL-DE-DESENVOLVIMENTO.md](docs/development/MANUAL-DE-DESENVOLVIMENTO.md).
4. Para os playbooks específicos da Onda 1, consulte os guias em `docs/features/`:
   - [Guia da Feature 01: Busca de Serviços](docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md)
   - [Guia da Feature 02: Detalhes do Serviço](docs/features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md)
5. Para desenvolvimento, use `docs/development/BASELINE-DE-DESENVOLVIMENTO.md` como referência funcional principal.
6. Para o contexto original do projeto, consulte `fontes-originais/Projeto MVP 4 Periodo/Docs/02-Contexto-e-Pesquisas/CONTEXTO_MASTER_PROJETO_MVP_SILVER_ECONOMY_2026_2.md`.

## Estado atual

- **Atualização de 22/10/2026:** Tarefas 8 (Setup do Repositório/Módulos) e 9 (Manual de Desenvolvimento) concluídas. Repositório oficial estruturado no GitHub (`GabrielVacirca/informaju-mvp`) com Milestones, Labels e Issues #1 a #12 organizadas. Monólito modular backend estruturado (Java 21 / Spring Boot 3.4+ / Maven), Frontend Web (React 19 / Vite / Tailwind) e Mobile (Flutter 3.29+ / Dart 3.7+), além de `docker-compose.yml` (PostgreSQL 18.6 com `pg_trgm` + Adminer). Manual didático da equipe disponível em `docs/development/MANUAL-DE-DESENVOLVIMENTO.md`. Próximo passo: validação do Checkpoint "Pronto para Desenvolver" para início da Onda 1.

## Estrutura do Projeto

- `backend/`: Monólito modular em Java 21 / Spring Boot com Maven e pacotes dos 6 módulos aprovados (ADR-018).
- `frontend-web/`: Aplicação Web em React 19 + TypeScript + Vite + Tailwind CSS com foco em acessibilidade 50+ (ADR-030).
- `mobile/`: Aplicativo Mobile em Flutter 3.29+ / Dart 3.7+ estruturado em camadas (UI, Logic, Data).
- `docker-compose.yml`: Ambiente local com PostgreSQL 18.6 (`pg_trgm`) e Adminer (porta 8081).
- `.github/`: Pipeline de CI (`ci.yml`) e templates padronizados de issues para o time.
- `.agent/skills/`: Catálogo e guia de Agent Skills recomendadas (Superpowers, React best practices, etc.).
- `docs/`: Documentação oficial, ADRs, decisões de arquitetura e manual da equipe.
- `fontes-originais/`: Cópia preservada dos materiais iniciais do projeto.

## Privacidade

O repositório deve permanecer privado. Não inclua segredos, chaves de API, dados pessoais sensíveis ou credenciais em commits futuros.
