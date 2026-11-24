# Manual de Desenvolvimento do InformAju

**Versão:** 1.0.0  
**Data:** 22/10/2026  
**Público-alvo:** Equipe de desenvolvimento do InformAju (iniciantes se desafiando, foco em clareza máxima, passos mastigados e sem jargões confusos).

---

## Sumário
1. [Boas-Vindas e Filosofia do Projeto](#1-boas-vindas-e-filosofia-do-projeto)
2. [Estrutura do Repositório](#2-estrutura-do-repositório)
3. [Instalação e Setup do Ambiente Local](#3-instalação-e-setup-do-ambiente-local)
4. [Fluxo Diário de Trabalho com Git e GitHub](#4-fluxo-diário-de-trabalho-com-git-e-github)
5. [Como Evitar e Resolver Conflitos de Merge](#5-como-evitar-e-resolver-conflitos-de-merge)
6. [Passo a Passo: Como Implementar uma Fatia Vertical](#6-passo-a-passo-como-implementar-uma-fatia-vertical)
7. [Receita de Bolo: Novo Endpoint no Backend (Spring Boot)](#7-receita-de-bolo-novo-endpoint-no-backend-spring-boot)
8. [Receita de Bolo: Nova Tela no Frontend Web (React 19)](#8-receita-de-bolo-nova-tela-no-frontend-web-react-19)
9. [Receita de Bolo: Nova Tela no Mobile (Flutter)](#9-receita-de-bolo-nova-tela-no-mobile-flutter)
10. [Como Usar IA com Responsabilidade (Agent Skills e Superpowers)](#10-como-usar-ia-com-responsabilidade-agent-skills-e-superpowers)
11. [Checklist Obrigatório para Abrir Pull Request](#11-checklist-obrigatório-para-abrir-pull-request)

---

## 1. Boas-Vindas e Filosofia do Projeto

Parabéns por fazer parte da equipe do **InformAju**! Nosso objetivo é construir uma plataforma acessível que conecta pessoas com 50 anos ou mais aos serviços públicos essenciais de Aracaju (com foco inicial em assistência social - CRAS).

### Os 4 Mandamentos da Nossa Equipe:
1. **Ninguém decora tudo:** Se tiver dúvida, consulte este manual, leia a issue no GitHub e pergunte a Gabriel. Não há pergunta boba.
2. **Passos mastigados e seguros:** Nunca tente fazer uma tela inteira e o banco de uma vez só. Faça pequenos commits que funcionem.
3. **Não inventamos dados:** Informação de serviço público é coisa séria. Se o dado não veio da fonte oficial (GOV.BR / Semfas), não inventamos no código.
4. **Tudo passa por revisão:** Gabriel é o revisor inicial do projeto. Nenhum código entra na `main` sem um Pull Request aprovado e com testes passando.

---

## 2. Estrutura do Repositório

O projeto é organizado como um **Monólito Modular** para simplificar o desenvolvimento sem a complexidade de dezenas de microsserviços:

```text
informaju-mvp/
├── .agent/skills/         # Catálogo de Agent Skills recomendadas (Superpowers, etc.)
├── .github/
│   ├── workflows/ci.yml  # Pipeline de integração contínua (GitHub Actions)
│   └── ISSUE_TEMPLATE/   # Modelos para tarefas e bugs
├── backend/               # Monólito Modular Java 21 / Spring Boot 3.4+ / Maven
│   ├── src/main/java/com/informaju/
│   │   ├── catalogo/     # Busca e detalhes de serviços públicos
│   │   ├── fontes/       # Conectores e fontes oficiais (ex: CRAS)
│   │   ├── atualizacao/  # Fila interna durável no PostgreSQL
│   │   ├── governanca/   # Fila de revisão e publicação humana
│   │   ├── acessos/      # Login e autenticação da área administrativa
│   │   ├── orientacaoia/ # IA com Gemini (Ondas 4 e 5)
│   │   └── common/       # Respostas padronizadas e erros
│   └── pom.xml
├── frontend-web/          # Aplicação Web (React 19 / TypeScript / Vite / Tailwind)
│   ├── src/components/   # Componentes acessíveis (alto contraste)
│   ├── src/services/     # Comunicação com a API do Backend
│   └── package.json
├── mobile/                # Aplicativo Mobile (Flutter 3.29+ / Dart 3.7+)
│   ├── lib/core/         # Tema WCAG 50+ (fontes grandes, alto contraste)
│   ├── lib/data/         # Modelos e chamadas HTTP
│   ├── lib/ui/           # Telas e widgets
│   └── pubspec.yaml
├── scripts/db/            # Scripts SQL (habilitação de pg_trgm e schemas)
├── docs/                  # Documentação oficial, ADRs e decisões
├── docker-compose.yml     # Banco de dados local (PostgreSQL 18.6 + Adminer)
└── README.md
```

---

## 3. Instalação e Setup do Ambiente Local

### Pré-requisitos na sua máquina:
1. **Docker Desktop:** Para rodar o banco de dados sem precisar instalar o PostgreSQL na sua máquina.
2. **Java 21 LTS:** Recomendado Eclipse Temurin 21.
3. **Node.js (v22+) e npm:** Para rodar o Frontend Web.
4. **Flutter SDK (3.29+):** Para o aplicativo Mobile.
5. **VS Code:** Com as extensões recomendadas (*Extension Pack for Java*, *Flutter*, *Tailwind CSS IntelliSense*, *GitLens*).

---

### Passo 1: Subir o Banco de Dados Local
No terminal, na raiz do repositório (`informaju-mvp`):
```bash
docker compose up -d
```
> **Como saber que deu certo:** Abra no navegador `http://localhost:8081` (Adminer). O banco `informaju_db` já terá a extensão `pg_trgm` ativada!
>
> **Sincronização automática de DDL e Seeds (`db-sync`):** O `docker-compose.yml` inclui o serviço idempotente `informaju-db-sync`, que aguarda o PostgreSQL ficar saudável e aplica todos os arquivos em `scripts/db/*.sql` (incluindo o seed `03-seed-cras-detalhes.sql` da Onda 2) tanto em volumes novos quanto em volumes já existentes de ondas anteriores. Em caso de dúvida ou erro após atualizar a branch, basta rodar novamente `docker compose up -d` (ou `docker compose down -v && docker compose up -d` se quiser zerar o volume local).
> 
> **Modo Testes de Usabilidade Humana (Stack Completo sem instalar Java/Node):**
> Se você ou um avaliador humano (ex: voluntário 50+, orientador ou colega) quiser testar a aplicação Web completa de ponta a ponta sem instalar Java ou Node.js na máquina, basta rodar:
> ```bash
> docker compose --profile usabilidade up -d --build
> ```
> Esse comando compila e sobe o PostgreSQL 18.6 com o seed expandido (`04-seed-usabilidade-humana.sql`, contendo 11 serviços reais de Aracaju), o Backend Spring Boot na porta `8080` e o Frontend Web em React 19/Nginx na porta `3000`. Basta abrir `http://localhost:3000` no navegador (ou pelo IP da máquina na rede Wi-Fi, ex: `http://192.168.1.X:3000` no celular/tablet) para navegar, testar busca, paginação e canais de atendimento!
>
> **Dados de login no Adminer:**
> - **Sistema:** `PostgreSQL`
> - **Servidor:** `postgres`
> - **Usuário:** `informaju_user`
> - **Senha:** `informaju_password`
> - **Base de dados:** `informaju_db`

---

### Passo 2: Rodar o Backend
Abra um terminal na pasta `backend/`:
```bash
# No Windows PowerShell:
.\mvnw.cmd spring-boot:run

# No Linux, macOS ou Git Bash:
./mvnw spring-boot:run

# Se tiver o maven instalado globalmente no PATH:
mvn spring-boot:run
```
> **Como saber que deu certo:** Abra no navegador `http://localhost:8080/api/v1/health`. Você deve ver:
> `{"success": true, "data": {"status": "UP", "service": "informaju-backend"}}`

---

### Passo 3: Rodar o Frontend Web
Abra outro terminal na pasta `frontend-web/`:
```bash
npm install
npm run dev
```
> **Como saber que deu certo:** Abra `http://localhost:3000`. O cabeçalho azul do InformAju aparecerá com a luz verde indicando "Conectado ao backend".

---

### Passo 4: Rodar o Aplicativo Mobile
Abra um terminal na pasta `mobile/`:
```bash
flutter pub get
flutter run
```
> Pode rodar no emulador Android, iOS ou no próprio Chrome/Desktop para testar a interface rapidamente!

---

## 4. Fluxo Diário de Trabalho com Git e GitHub

Trabalhamos com o fluxo de **Feature Branches**. Você nunca faz commit diretamente na branch `main`.

```mermaid
flowchart LR
    A["Branch main (Estável)"] -->|git checkout -b| B["Branch feature/issue-7-busca"]
    B -->|TDD: commit teste| C["Branch com Teste (Red)"]
    C -->|Implementa: commit código| D["Branch com Código (Green)"]
    D -->|Pull Request no GitHub| E["CI Automático & Bot de IA<br/>(Testes + Parecer Pedagógico)"]
    E -->|Revisão Humana| F["Aprovação de Gabriel"]
    F -->|Merge| G["Branch main atualizada"]

    classDef mainBranch fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px;
    classDef featureBranch fill:#fef3c7,stroke:#d97706,stroke-width:2px;
    classDef ciBot fill:#f3e8ff,stroke:#a855f7,stroke-width:2px;
    classDef review fill:#dcfce7,stroke:#16a34a,stroke-width:2px;
    class A,G mainBranch;
    class B,C,D featureBranch;
    class E ciBot;
    class F review;
```

### O Ciclo de Vida no Quadro Kanban (GitHub Projects)

O quadro do projeto em [**GitHub Projects - InformAju**](https://github.com/users/GabrielVacirca/projects/2) reflete fielmente o fluxo de governança e desenvolvimento da nossa equipe:

```mermaid
flowchart LR
    C1["1. Backlog<br/>(Cinza)"] --> C2["2. A Fazer - Todo<br/>(Azul)"]
    C2 --> C3["3. Em Andamento<br/>(Amarelo)"]
    C3 --> C4["4. Em Revisão - In Review<br/>(Roxo)"]
    C4 --> C5["5. Concluído - Done<br/>(Verde)"]

    classDef col1 fill:#f3f4f6,stroke:#9ca3af,stroke-width:2px;
    classDef col2 fill:#dbeafe,stroke:#3b82f6,stroke-width:2px;
    classDef col3 fill:#fef9c3,stroke:#eab308,stroke-width:2px;
    classDef col4 fill:#f3e8ff,stroke:#a855f7,stroke-width:2px;
    classDef col5 fill:#dcfce7,stroke:#22c55e,stroke-width:2px;
    class C1 col1;
    class C2 col2;
    class C3 col3;
    class C4 col4;
    class C5 col5;
```

| Coluna | O que representa? | Ação do Desenvolvedor |
| :--- | :--- | :--- |
| **1. Backlog** | Demandas mapeadas das próximas ondas (Ondas 2 a 5). | Apenas consulta e planejamento. Ninguém puxa itens daqui sem autorização. |
| **2. A Fazer (Todo)** | Tarefas priorizadas e prontas para desenvolvimento (ex: fatias da Onda 1). | Escolha a tarefa prioritária da sua trilha e atribua a você no GitHub. |
| **3. Em Andamento** | Você está codificando ativamente na branch `feature/issue-<num>-<nome>`. | Mova o card para cá assim que criar sua branch local. |
| **4. Em Revisão (In Review)** | O código está pronto, os testes locais passaram e o **Pull Request foi aberto**. | Mova o card para cá. O CI roda os testes e o Bot de IA posta um parecer pedagógico em ~30s. Marque **Gabriel Vacirca** para a revisão humana final. **Ninguém mergeia sem essa revisão!** |
| **5. Concluído (Done)** | O Pull Request foi revisado, aprovado e mesclado na branch `main`. | O card é movido para cá automaticamente após o merge. |

### O Ritual da Manhã (Começar o dia de trabalho):
Antes de escrever qualquer linha de código:
```bash
# 1. Garanta que está na main
git checkout main

# 2. Puxe as atualizações mais recentes aprovadas por Gabriel
git pull origin main

# 3. Crie sua branch a partir da issue atribuída a você no GitHub:
# Padrão: feature/issue-<numero>-<resumo-curto>
git checkout -b feature/issue-7-backend-busca
```

### Como Fazer Commits Semânticos:
Faça commits pequenos e objetivos, usando prefixos padronizados:
- `feat:` Nova funcionalidade (`feat: cria endpoint de busca de servicos`)
- `test:` Criação ou ajuste de testes (`test: adiciona teste unitario para busca por nome`)
- `fix:` Correção de um bug (`fix: corrige espacamento no botao de filtro`)
- `docs:` Alteração apenas em documentação (`docs: atualiza manual de desenvolvimento`)

```bash
git add .
git commit -m "feat: cria endpoint de busca de servicos com paginacao"
```

---

## 5. Como Evitar e Resolver Conflitos de Merge

### Como Evitar Conflitos (Prevenção de Branch Drift):
Se outra pessoa do time teve um Pull Request aprovado na `main` enquanto você estava trabalhando, a sua branch ficou para trás. **Atualize sua branch todos os dias!**

```bash
# Na sua branch de trabalho:
git fetch origin
git rebase origin/main
```
Isso "rebobina" suas alterações, puxa o que há de novo na `main` e reaplica o seu código no topo.

---

### E se der Conflito de Merge? Não entre em pânico!
Quando o Git disser `CONFLICT (content): Merge conflict in...`:
1. Abra o **VS Code**.
2. Abra o arquivo marcado em vermelho na barra lateral.
3. Você verá blocos assim:
   ```text
   <<<<<<< HEAD (Current Change)
   código que estava na main
   =======
   código que você escreveu na sua branch
   >>>>>>> feature/sua-branch (Incoming Change)
   ```
4. O VS Code coloca botões em cima:
   - `Accept Current Change` (mantém o da main)
   - `Accept Incoming Change` (mantém o seu)
   - `Accept Both Changes` (mantém ambos)
5. Clique na opção desejada ou edite manualmente o texto para deixar o código correto.
6. Apague as marcações `<<<<<<<`, `=======` e `>>>>>>>`.
7. Salve o arquivo e finalize o rebase:
   ```bash
   git add nome-do-arquivo.ext
   git rebase --continue
   ```
8. Envie para o GitHub:
   ```bash
   git push origin feature/sua-branch --force-with-lease
   ```

---

## 6. Passo a Passo: Como Implementar uma Fatia Vertical

Uma **fatia vertical** significa entregar uma funcionalidade ponta a ponta, em vez de passar semanas fazendo só o banco ou só telas sem conexão.

### Mapa de Dependências e Ordem de Prioridade (Onda 1)

Para evitar que desenvolvedores fiquem bloqueados esperando uns aos outros, as 6 issues da **Onda 1 - Primeiro Corte Vertical** devem ser executadas nesta ordem exata:

> 📖 **Manuais Práticos por Feature (Playbooks Detalhados da Onda 1):**  
> Para não precisar consultar múltiplos documentos técnicos enquanto coda, use o manual específico da sua fatia:  
> - 🔍 **Fase A (Busca de Serviços — Issues #7, #8 e #9):** [GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md](../features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md)  
> - 📄 **Fase B (Detalhes do Serviço — Issues #10, #11 e #12):** [GUIA-FEATURE-02-DETALHES-DO-SERVICO.md](../features/GUIA-FEATURE-02-DETALHES-DO-SERVICO.md)

```mermaid
flowchart TD
    subgraph Bloco1["Fase A: Busca de Serviços (Começar por aqui)"]
        I7["Issue #7: Backend DDL & Busca<br/>GET /api/v1/servicos"]
        I8["Issue #8: Web Busca<br/>(React 19)"]
        I9["Issue #9: Mobile Busca<br/>(Flutter)"]
    end

    subgraph Bloco2["Fase B: Detalhes de Serviços (Segunda Etapa)"]
        I10["Issue #10: Backend Detalhes<br/>GET /api/v1/servicos/{id}"]
        I11["Issue #11: Web Detalhes<br/>(React 19)"]
        I12["Issue #12: Mobile Detalhes<br/>(Flutter)"]
    end

    I7 -->|Libera endpoint de busca| I8
    I7 -->|Libera endpoint de busca| I9
    I7 -->|Aproveita tabela e entidade| I10
    I10 -->|Libera endpoint de detalhes| I11
    I10 -->|Libera endpoint de detalhes| I12
    I8 -.->|Conecta navegação| I11
    I9 -.->|Conecta navegação| I12

    classDef backend fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px;
    classDef web fill:#fef3c7,stroke:#d97706,stroke-width:2px;
    classDef mobile fill:#e0e7ff,stroke:#4338ca,stroke-width:2px;
    class I7,I10 backend;
    class I8,I11 web;
    class I9,I12 mobile;
```

#### Guia de Priorização para o Time:

| Prioridade | Issue | Camada | Depende de quem? | Pode rodar em paralelo com? | Por que essa ordem? |
| :---: | :--- | :---: | :--- | :--- | :--- |
| **1ª (Obrigatória)** | **#7** Backend Busca | Backend / DB | Ninguém | Ninguém | **Marco Zero:** Cria a tabela `servicos`, o índice `pg_trgm` e o endpoint `GET /api/v1/servicos`. Sem ela, o frontend não tem dados reais para consumir. |
| **2ª (Paralela)** | **#8** Web Busca | Web | **Issue #7** | Issue #9 e #10 | Desenvolve a tela de busca no React consumindo o endpoint pronto da #7. |
| **2ª (Paralela)** | **#9** Mobile Busca | Mobile | **Issue #7** | Issue #8 e #10 | Desenvolve a tela de busca no Flutter consumindo o endpoint pronto da #7. |
| **2ª (Paralela)** | **#10** Backend Detalhes | Backend | **Issue #7** | Issue #8 e #9 | Cria o endpoint `GET /api/v1/servicos/{id}`. Como a entidade já existe na #7, pode ser feita logo em seguida. |
| **3ª (Finalização)** | **#11** Web Detalhes | Web | **Issue #10** e **#8** | Issue #12 | Cria a tela de detalhes no React e conecta o clique do card de busca (#8) para abrir o serviço. |
| **3ª (Finalização)** | **#12** Mobile Detalhes | Mobile | **Issue #10** e **#9** | Issue #11 | Cria a tela de detalhes no Flutter e conecta o toque do card de busca (#9) para abrir o serviço. |

---

### Mapa de Dependências e Ordem de Prioridade (Onda 2 — Preparar e Agir / Release 1)

Com a **Onda 1 100% mesclada na `main`** (PRs #14 a #19), a **Onda 2** fecha a **Release 1** do Roadmap (`F05`/`MVP-04`, `F06`/`MVP-05`, `F13`/`MVP-06` + fechamento real de links `F07` no Mobile).

> 📖 **Playbooks e Especificação da Onda 2:**
> - 📋 **Issues Prontas (Templates completos):** [ISSUES-ONDA-2.md](../tasks/ISSUES-ONDA-2.md)
> - 📄 **Contrato Retrocompatível ADR-021:** [PROPOSTA-CONTRATOS-ONDA-2.md](arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md)
> - 🎨 **Handoff Visual & Acessibilidade 50+:** [HANDOFF-ONDA-2.md](../design/HANDOFF-ONDA-2.md)
> - 📑 **Feature 03 (Documentos, Requisitos e Etapas):** [GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md](../features/GUIA-FEATURE-03-DOCUMENTOS-E-ETAPAS-ONDA-2.md)
> - 🔗 **Feature 04 (Compartilhar Orientação e Rota Estável):** [GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md](../features/GUIA-FEATURE-04-COMPARTILHAR-ORIENTACAO.md)

```mermaid
flowchart TD
    subgraph Lote1["Fase A: Marco Zero & CI (Começar por aqui em paralelo)"]
        O201["O2-01: Backend Contrato Onda 2<br/>+ RequestTraceFilter/MDC"]
        O202["O2-02: Bot Code Review CI<br/>Priorizar codigo antes de docs/"]
    end

    subgraph Lote2["Fase B: Documentos, Requisitos e Etapas (F05 / F06)"]
        O203["O2-03: Web Documentos & Etapas<br/>(React 19)"]
        O204["O2-04: Mobile Documentos & Etapas<br/>(Flutter)"]
    end

    subgraph Lote3["Fase C: Compartilhar & Links Reais (F13 / F07)"]
        O205["O2-05: Web Rota /servicos/:id<br/>+ Compartilhar (React 19)"]
        O206["O2-06: Mobile Compartilhar<br/>+ url_launcher real (Flutter)"]
    end

    O201 -->|Libera natureza, situacao e confirmacao| O203
    O201 -->|Libera natureza, situacao e confirmacao| O204
    O203 -->|Evita conflito em DetalheServicoPage| O205
    O204 -->|Evita conflito em DetalhesServicoScreen| O206

    classDef backend fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px;
    classDef ci fill:#f3e8ff,stroke:#7e22ce,stroke-width:2px;
    classDef web fill:#fef3c7,stroke:#d97706,stroke-width:2px;
    classDef mobile fill:#e0e7ff,stroke:#4338ca,stroke-width:2px;
    class O201 backend;
    class O202 ci;
    class O203,O205 web;
    class O204,O206 mobile;
```

#### Guia de Priorização para o Time (Onda 2 — 100% Concluída):

| Prioridade | Tarefa / Status na `main` | Camada | Depende de quem? | Pode rodar em paralelo com? | Por que essa ordem? |
| :---: | :--- | :---: | :--- | :--- | :--- |
| **1ª (Marco Zero)** | **#20 (`O2-01`)** Backend Contrato Onda 2 & MDC *(✅ Concluída — PR #27)* | Backend / SQL | Ninguém (`main` atual) | **Issue #21 (`O2-02`)** | Adiciona `natureza`, `requerConfirmacaoOficial`, `situacao` e desserialização segura por campo na API de detalhes. |
| **1ª (Paralela)** | **#21 (`O2-02`)** Recorte inteligente no Bot CI *(✅ Concluída — PR #26)* | CI / GitHub | Ninguém (`main` atual) | **Issue #20 (`O2-01`)** | Garante que o bot de review priorize arquivos de código antes de `docs/` em todos os PRs da Onda 2. |
| **2ª (Paralela)** | **#22 (`O2-03`)** Web Documentos & Etapas *(✅ Concluída — PR #28)* | Web | **Issue #20 (`O2-01`)** | **Issue #23 (`O2-04`)** | Consome os novos campos opcionais para badges, fonte por item, confirmação oficial e cartão de ausência (`RN-05`). |
| **2ª (Paralela)** | **#23 (`O2-04`)** Mobile Documentos & Etapas *(✅ Concluída — PR #31)* | Mobile | **Issue #20 (`O2-01`)** | **Issue #22 (`O2-03`)** | Implementa o equivalente em Flutter com correções de contraste `#9A2F19`, `Semantics(header: true)` e testes `320dp @ 200%`. |
| **3ª (Paralela)** | **#24 (`O2-05`)** Web Rota Estável & Compartilhar *(✅ Concluída — PR #29)* | Web | **Issue #22 (`O2-03`)** | **Issue #25 (`O2-06`)** | Adiciona `/servicos/{servicoId}` (`History API` + `popstate`) e compartilhamento acessível após estabilizar `DetalheServicoPage`. |
| **3ª (Paralela)** | **#25 (`O2-06`)** Mobile Compartilhar & Links Reais *(✅ Concluída — PR #32)* | Mobile | **Issue #23 (`O2-04`)** | **Issue #24 (`O2-05`)** | Adiciona `share_plus` + `url_launcher` com abstrações testáveis e botão in-flow após estabilizar `DetalhesServicoScreen`. |

---

### Mapa de Dependências e Ordem de Prioridade (Onda 3 — Acessar o Atendimento / Release 2)

Com a **Release 1 100% concluída**, a **Onda 3** inaugura a **Release 2 ("Orientação e Acesso")** cobrindo canais de atendimento presenciais, digitais e telefônicos (`F09`/`MVP-07`) e horários com indicação de agendamento (`F10`/`MVP-08`).

> 📖 **Playbooks e Especificação da Onda 3:**
> - 📋 **Issues Prontas (Templates completos):** [ISSUES-ONDA-3.md](../tasks/ISSUES-ONDA-3.md)
> - 📄 **Contrato Retrocompatível ADR-021:** [PROPOSTA-CONTRATOS-ONDA-3.md](arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md)
> - 🎨 **Handoff Visual & Acessibilidade 50+:** [HANDOFF-ONDA-3.md](../design/HANDOFF-ONDA-3.md)
> - 📑 **Feature 05 (Canais e Locais de Atendimento):** [GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md](../features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md)
> - 🎯 **Plano Mestre de Implementação TDD:** [2026-11-13-onda-3-plano-mestre.md](../superpowers/plans/2026-11-13-onda-3-plano-mestre.md)

```mermaid
flowchart TD
    subgraph Lote1["Fase A: Marco Zero (Começar por aqui)"]
        O301["O3-01: Backend Contrato Atendimento<br/>+ TelefoneValidador + Seed CRAS"]
    end

    subgraph Lote2["Fase B: Clientes Web & Mobile (Paralelo após O3-01)"]
        O302["O3-02: Web Canais & Horarios<br/>(React 19 / Vitest)"]
        O303["O3-03: Mobile Canais & url_launcher tel:<br/>(Flutter / Dart)"]
    end

    subgraph Lote3["Fase C: Fechamento & Qualidade"]
        O304["O3-04: Validacao Ponta a Ponta<br/>Matriz CT-O3-01 a CT-O3-12"]
    end

    O301 -->|Libera canalTipo, horario, agendamento e contato| O302
    O301 -->|Libera canalTipo, horario, agendamento e contato| O303
    O302 --> O304
    O303 --> O304

    classDef backend fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px;
    classDef web fill:#fef3c7,stroke:#d97706,stroke-width:2px;
    classDef mobile fill:#e0e7ff,stroke:#4338ca,stroke-width:2px;
    classDef qa fill:#dcfce7,stroke:#15803d,stroke-width:2px;
    class O301 backend;
    class O302 web;
    class O303 mobile;
    class O304 qa;
```

#### Guia de Priorização para o Time (Onda 3):

| Prioridade | Tarefa / Issue | Camada | Depende de quem? | Pode rodar em paralelo com? | O que entrega? | Status |
| :---: | :--- | :---: | :--- | :--- | :--- | :---: |
| **1ª (Marco Zero)** | **`O3-01`** Backend Contrato Atendimento & `TelefoneValidador` (Issue #33) | Backend / SQL | Ninguém (`main` atual) | Ninguém | Adiciona `CanalTipo`, campos de canal/horário/agendamento em `ItemPublicadoDto`, parsing defensivo, `TelefoneValidador` e atualiza seed `03-seed-cras-detalhes.sql`. | ✅ **Concluída** (PR #36, 120/120 testes) |
| **2ª (Paralela)** | **`O3-02`** Web Canais de Atendimento & Horários (Issue #34) | Web | **`O3-01`** | **`O3-03`** | Renderiza `CardCanalAtendimento`, links `tel:` e digitais, badges de agendamento e torna a seção de atendimento permanente com `CartaoAusencia` (`RN-05`). | ✅ **Concluída** (PR #37, 88/88 testes) |
| **2ª (Paralela)** | **`O3-03`** Mobile Canais & `url_launcher` `tel:` (Issue #35) | Mobile | **`O3-01`** | **`O3-02`** | Cria `CardCanalAtendimento` em Flutter, suporta discador nativo via `url_launcher` (`tel:`), alvos $\ge 56\text{dp}$, `320dp @ 200%` e cartão neutro `RN-05`. | ✅ **Concluída** (PR #38, 97/97 testes) |
| **3ª (Final)** | **`O3-04`** Validação Ponta a Ponta Onda 3 | QA / Integração | **`O3-02`** e **`O3-03`** | Ninguém | Executa todas as 4 suítes verdes e valida os critérios `CT-O3-01` a `CT-O3-12`. | ✅ **Concluída** (Release 2 Entregue) |

---

### Mapa de Dependências e Ordem de Prioridade (Onda 4 — Acessibilidade e Descoberta por Necessidade / Release 3)

Com as **Releases 1 e 2 100% integradas na `main`**, a **Onda 4** implementa a **Release 3** cobrindo controles universais de escala tipográfica (`MVP-10`), visibilidade de data da última confirmação oficial (`MVP-09`) e descoberta assistida por necessidade em linguagem cidadã (`MVP-11` com Google Gemini e fallback resiliente `pg_trgm`).

> 📖 **Playbooks e Especificação da Onda 4:**
> - 📑 **Guia Prático da Feature 06 (Acessibilidade & IA):** [GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md](../features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md)
> - 📋 **Issues Prontas (Templates completos):** [ISSUES-ONDA-4.md](../tasks/ISSUES-ONDA-4.md)
> - 📄 **Contrato Retrocompatível ADR-021 / ADR-029:** [PROPOSTA-CONTRATOS-ONDA-4.md](arquitetura/PROPOSTA-CONTRATOS-ONDA-4.md)
> - 🎨 **Handoff Visual & Acessibilidade 50+:** [HANDOFF-ONDA-4.md](../design/HANDOFF-ONDA-4.md)
> - 🎯 **Plano Mestre de Implementação TDD:** [2026-11-17-onda-4-plano-mestre.md](../superpowers/plans/2026-11-17-onda-4-plano-mestre.md)

```mermaid
flowchart TD
    subgraph Lote1["Lote 1: Marco Zero Backend (Começar por aqui)"]
        O401["O4-01: Endpoint Busca por Necessidade<br/>POST /api/v1/servicos/busca-necessidade<br/>Gemini + Fallback pg_trgm + dataAtualizacao"]
    end

    subgraph Lote2["Lote 2: Clientes Web e Mobile (Paralelo após O4-01)"]
        O402["O4-02: Web Controles A-/A+<br/>Destaque Data + Busca Necessidade<br/>(React 19 / Vitest)"]
        O403["O4-03: Mobile Escala de Fonte<br/>Destaque Data + Busca Necessidade<br/>(Flutter 3.29+ / Dart)"]
    end

    subgraph Lote3["Lote 3: Fechamento & Qualidade"]
        O404["O4-04: Validacao Ponta a Ponta<br/>Matriz CT-O4-01 a CT-O4-12<br/>Simulacao Falha Gemini / Fallback"]
    end

    O401 -->|Libera endpoint e contrato de necessidade| O402
    O401 -->|Libera endpoint e contrato de necessidade| O403
    O402 --> O404
    O403 --> O404

    classDef backend fill:#dbeafe,stroke:#1d4ed8,stroke-width:2px;
    classDef web fill:#fef3c7,stroke:#d97706,stroke-width:2px;
    classDef mobile fill:#e0e7ff,stroke:#4338ca,stroke-width:2px;
    classDef qa fill:#dcfce7,stroke:#15803d,stroke-width:2px;
    class O401 backend;
    class O402 web;
    class O403 mobile;
    class O404 qa;
```

#### Guia de Priorização para o Time (Onda 4):

| Prioridade | Tarefa / Issue | Camada | Depende de quem? | Pode rodar em paralelo com? | O que entrega? | Status |
| :---: | :--- | :---: | :--- | :--- | :--- | :---: |
| **1ª (Marco Zero)** | **`O4-01`** Backend Busca por Necessidade, Gemini e Fallback (Issue #39) | Backend / IA | Ninguém (`main` atual) | Ninguém | Cria `POST /api/v1/servicos/busca-necessidade`, integração com `gemini-3.5-flash-lite`, fallback imediato para `pg_trgm`, salvaguarda de IDs no banco, e expõe `dataAtualizacaoFormatada` e frescor em DTOs. | ✅ **Concluída** (PR #42, 152/152 testes) |
| **2ª (Paralela)** | **`O4-02`** Web Controles A-/A+, Destaque Data e Busca Necessidade (Issue #40) | Web | **`O4-01`** | **`O4-03`** | Adiciona controles `A-` / `A` / `A+` persistentes (`FonteContext` / `ControleFonte`), `BadgeDataAtualizacao`, e `BuscaNecessidadePanel` com suporte a IA e `FALLBACK_TEXTUAL`. | ✅ **Concluída** (PR #43, 120/120 testes) |
| **2ª (Paralela)** | **`O4-03`** Mobile Escala de Fonte, Destaque Data e Busca Assistida (Issue #41) | Mobile | **`O4-01`** | **`O4-02`** | Cria `EscalaTextoNotifier` + `shared_preferences`, `SeletorFonteWidget` ($\ge 56\text{dp}$), `BadgeDataAtualizacao` e `PainelBuscaNecessidade` com `ModoBusca` e resiliência `320x640 @ 2.6x`. | ✅ **Concluída** (PR #44, 133/133 testes) |
| **3ª (Final)** | **`O4-04`** Validação Ponta a Ponta e Resiliência Onda 4 | QA / Integração | **`O4-02`** e **`O4-03`** | Ninguém | Executa todas as 4 suítes verdes, valida fallback e critérios `CT-O4-01` a `CT-O4-12`. | ✅ **Concluída** (Release 3 Entregue) |

---

### Mapa de Dependências e Ordem de Prioridade (Onda 5 — Compreender e Explorar / Release 4 — Fechamento do MVP)

Com as **Releases 1, 2 e 3 (Ondas 1 a 4) 100% integradas na `main`**, a **Onda 5** encerra o escopo funcional aprovado do MVP com **Explorar Serviços por Categoria (`MVP-13`)** e **Receber Orientação em Linguagem Simples (`MVP-12`)**.

> 📖 **Playbooks e Especificação da Onda 5:**
> - 📑 **Guia Prático da Feature 07 (Linguagem Simples & Categorias):** [GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md](../features/GUIA-FEATURE-07-LINGUAGEM-SIMPLES-E-CATEGORIAS.md)
> - 📋 **Issues Prontas:** [ISSUES-ONDA-5.md](../tasks/ISSUES-ONDA-5.md)
> - 📄 **Contrato Retrocompatível:** [PROPOSTA-CONTRATOS-ONDA-5.md](arquitetura/PROPOSTA-CONTRATOS-ONDA-5.md)
> - 🎨 **Handoff Visual & Acessibilidade 50+:** [HANDOFF-ONDA-5.md](../design/HANDOFF-ONDA-5.md)
> - 🎯 **Plano Mestre de Implementação TDD:** [2026-11-24-onda-5-plano-mestre.md](../superpowers/plans/2026-11-24-onda-5-plano-mestre.md)

#### Guia de Priorização para o Time (Onda 5):

| Prioridade | Tarefa / Issue | Camada | Depende de quem? | Pode rodar em paralelo com? | O que entrega? | Status |
| :---: | :--- | :---: | :--- | :--- | :--- | :---: |
| **1ª (Marco Zero)** | **`O5-01`** Backend Categorias + Linguagem Simples (Issue #45) | Backend / IA | Ninguém (`main` atual) | Ninguém | Script `05-add-categorias-servicos.sql`, `GET /api/v1/categorias`, filtro `?categoria=` em `GET /api/v1/servicos` e `POST /api/v1/servicos/{servicoId}/linguagem-simples` com Gemini e `FALLBACK_ESTRUTURADO`. | 🚀 **Liberada (Issue #45)** |
| **2ª (Paralela)** | **`O5-02`** Web Categorias e Linguagem Simples (Issue #46) | Web | **`O5-01`** (#45) | **`O5-03`** (#47) | `ListaCategorias` ($\ge 48\text{px}$, `aria-pressed`) na busca e `OrientacaoLinguagemSimples` na tela de detalhes. | ⏳ **Aguardando #45** |
| **2ª (Paralela)** | **`O5-03`** Mobile Categorias e Linguagem Simples (Issue #47) | Mobile | **`O5-01`** (#45) | **`O5-02`** (#46) | `ListaCategoriasWidget` ($\ge 56\text{dp}$, `Semantics(selected)`) e `OrientacaoLinguagemSimplesCard` em Flutter. | ⏳ **Aguardando #45** |
| **3ª (Final)** | **`O5-04`** Validação Ponta a Ponta e Fechamento do MVP | QA / Integração | **`O5-02`** e **`O5-03`** | Ninguém | Conferência `CT-O5-01` a `CT-O5-12` e encerramento das 5 ondas do MVP. | ⏳ **Aguardando O5-02/O5-03** |

---

### O Ciclo de 5 Passos de Cada Tarefa:
1. **Entenda o Contrato:** Leia a issue correspondente no GitHub Projects e veja a especificação dos campos em `docs/development/arquitetura/PROPOSTA-CONTRATOS-PRIMEIRO-CORTE.md`.
2. **Escreva o Teste Primeiro (TDD):** Comece criando o teste com o resultado esperado. O teste vai falhar (Vermelho).
3. **Faça o Código Mínimo Funcionar:** Escreva a implementação mais simples possível até o teste passar (Verde).
4. **Refatore e Limpe:** Melhore nomes de variáveis, remova duplicações e garanta tipagem estrita (Azul).
5. **Verifique a Acessibilidade (Frontend/Mobile):** Garanta que botões têm pelo menos 48x48px, alto contraste e leitor de tela amigável.

---

## 7. Receita de Bolo: Novo Endpoint no Backend (Spring Boot)

Ao criar um novo endpoint, siga esta sequência exata de camadas:

```text
1. Entity (Modelo JPA) ──> 2. DTO (Transferência) ──> 3. Repository (Banco de Dados)
                                                              │
                                                              ▼
5. Controller (HTTP REST) <── 4. Service (Regra de Negócio)
```

### Exemplo Mastigado: Busca de Serviços
1. **Entidade (Modelo JPA):** Crie a entidade `Servico.java` em `domain/` ou `model/` com as anotações `@Entity` e `@Table(name = "servicos")`.
2. **DTO:** Crie o `ServicoResumoDto.java` com os campos que o frontend precisa ver (nunca exponha a entidade de banco diretamente).
3. **Repository:** Crie o `ServicoRepository.java` estendendo `JpaRepository<Servico, UUID>`.
4. **Service:** Crie o `ServicoService.java` com a lógica de negócio e validação de parâmetros (ex: termo de busca não vazio, tamanho da página).
5. **Controller:** Crie o `ServicoController.java` mapeando `@GetMapping("/api/v1/servicos")`.
6. **Teste:** Crie o `ServicoControllerTest.java` com `MockMvc` garantindo resposta 200 e campos JSON corretos.

---

## 8. Receita de Bolo: Nova Tela no Frontend Web (React 19)

1. **Tipos:** Crie ou atualize os tipos em `src/types/service.ts`.
2. **Serviço de API:** Adicione a função de chamada assíncrona em `src/services/api.ts` (ex: `buscarServicos(termo, pagina)`).
3. **Componente de Apresentação:** Crie o componente em `src/components/` com HTML semântico (`<main>`, `<article>`, `<button>`).
4. **Acessibilidade:**
   - Adicione `aria-label` descritivo em campos de busca.
   - Use cores com contraste aprovado (fundo branco, texto cinza escuro ou azul escuro).
   - Não use fontes menores que 16px para texto de leitura.
5. **Teste:** Crie um teste com Vitest em `src/components/Componente.test.tsx` verificando renderização.

---

## 9. Receita de Bolo: Nova Tela no Mobile (Flutter)

1. **Model:** Crie a classe do dado em `lib/data/models/` com métodos `fromJson` e `toJson`.
2. **Data Source:** Adicione a chamada HTTP em `lib/data/datasources/api_client.dart`.
3. **Widget de Tela:** Crie a tela em `lib/ui/screens/` usando `Scaffold`, `SafeArea` e `SingleChildScrollView`.
4. **Regras de Acessibilidade 50+:**
   - Use sempre os estilos do `AppTheme.lightTheme` (`headlineLarge`, `bodyLarge`).
   - Todos os botões e ícones clicáveis devem ter pelo menos `48x48` de área de toque.
   - Exiba mensagens de erro claras com ícone e texto (nunca apenas cor).
5. **Teste:** Crie o teste em `test/widget_test.dart` verificando a presença dos elementos na tela.

---

## 10. Como Usar as Agent Skills Oficiais no Dia a Dia

O repositório do InformAju conta com a suíte oficial de **Agent Skills** (instalada na pasta `.agent/skills/`), reunindo os protocolos de engenharia de ponta de repositórios oficiais mundiais: [**obra/superpowers**](https://github.com/obra/superpowers), [**vercel-labs/agent-skills**](https://github.com/vercel-labs/agent-skills) e [**agent-skills**](https://github.com/agent-skills).

Ao rodar `git pull origin main`, essas skills já ficam disponíveis localmente no computador de cada desenvolvedor e são carregadas automaticamente por agentes como Antigravity, GitHub Copilot, Cursor ou Claude Code.

---

### Catálogo de Skills Oficiais Disponíveis no Projeto

| Categoria | Skill Oficial no Projeto | Origem Oficial | Quando o Desenvolvedor deve Usar? |
| :--- | :--- | :--- | :--- |
| **Planejamento** | [`writing-plans`](../../.agent/skills/writing-plans/SKILL.md) | `obra/superpowers` | **Sempre no início de uma Issue.** Obriga a IA a listar arquivos, assinaturas e passos antes de codar. |
| **Execução de Tarefas** | [`executing-plans`](../../.agent/skills/executing-plans/SKILL.md) | `obra/superpowers` | Para executar planos grandes tarefa por tarefa com controle de progresso. |
| **TDD Estrito** | [`test-driven-development`](../../.agent/skills/test-driven-development/SKILL.md) | `obra/superpowers` | **Obrigatório para todo código novo.** Aplica a *Lei de Ferro*: nenhum código de produção sem teste antes. |
| **Depuração / Debug** | [`systematic-debugging`](../../.agent/skills/systematic-debugging/SKILL.md) | `obra/superpowers` | Quando um teste falhar ou um erro ocorrer. Investiga causa-raiz por logs em vez de chutar soluções. |
| **Revisão de Código** | [`requesting-code-review`](../../.agent/skills/requesting-code-review/SKILL.md) | `obra/superpowers` | **Antes de abrir o Pull Request.** Roda o checklist de auto-avaliação do diff. |
| **Padrões Web (React)** | [`react-best-practices`](../../.agent/skills/react-best-practices/SKILL.md) | `vercel-labs` | **Para a Trilha Web.** Guia oficial da Vercel com 70 regras (eliminação de waterfalls, renderização, etc.). |
| **Engenharia de UI** | [`frontend-ui-engineering`](../../.agent/skills/frontend-ui-engineering/SKILL.md) | `agent-skills` | Padrões de interfaces acessíveis, semânticas e componentes resilientes. |
| **Acessibilidade 50+** | [`acessibilidade-50-mais`](../../.agent/skills/acessibilidade-50-mais/SKILL.md) | `InformAju (Domínio)` | Regras inegociáveis para o idoso de Aracaju (toques de 48px, alto contraste, sem jargões). |
| **PostgreSQL & Busca** | [`postgresql-review`](../../.agent/skills/postgresql-review/SKILL.md) | `InformAju (Domínio)` | Otimização de queries com extensão `pg_trgm`, índices GIN e paginação obrigatória. |
| **Segurança & Hardening**| [`security-and-hardening`](../../.agent/skills/security-and-hardening/SKILL.md) | `agent-skills` | Proteção contra injeção de SQL, validação `@Valid` e proteção de credenciais. |
| **Design de APIs** | [`api-and-interface-design`](../../.agent/skills/api-and-interface-design/SKILL.md) | `agent-skills` | Estabilidade de contratos, imutabilidade com DTO records e desacoplamento. |
| **Validação de Entrega** | [`verification-before-completion`](../../.agent/skills/verification-before-completion/SKILL.md) | `obra/superpowers` | Exige evidências reais no terminal antes de declarar que uma tarefa está pronta. |

---

### Como Usar as Skills na Prática (Receitas de Prompts Prontos)

O desenvolvedor pode ativar qualquer uma dessas skills conversando diretamente com a IA no chat. Abaixo estão os prompts recomendados para copiar e colar em cada etapa:

#### 1. Para iniciar uma tarefa com planejamento:
> *"Use a skill `writing-plans` para criar o plano de implementação passo a passo da Issue #7 antes de escrever qualquer código. Leia o contrato em docs/features/GUIA-FEATURE-01-BUSCA-DE-SERVICOS.md."*

#### 2. Para implementar uma funcionalidade com TDD:
> *"Siga a skill `test-driven-development`. Escreva primeiro o teste unitário que falha (RED) para o endpoint de busca. Não gere o código de implementação ainda."*

#### 3. Para desenvolver componentes React na Web:
> *"Siga as diretrizes da skill `react-best-practices` da Vercel e as regras da skill `acessibilidade-50-mais` para construir o componente de busca com botões de no mínimo 48x48px."*

#### 4. Para resolver um bug ou teste que quebrou:
> *"Ocorreu este erro no terminal: [colar erro]. Siga o protocolo da skill `systematic-debugging` para investigar a causa-raiz a partir dos logs antes de propor qualquer alteração."*

#### 5. Antes de abrir o Pull Request:
> *"Analise o meu git diff usando a skill `requesting-code-review` e verifique se há violações de arquitetura, testes ausentes ou tipos 'any' antes de eu enviar o PR para Gabriel Vacirca."*

---

### ⚠️ Regras Inegociáveis de Governança com IA:
1. **Anti-alucinação:** Nenhuma IA tem autorização para inventar endereços, telefones, requisitos ou horários do CRAS. Use estritamente as fontes oficiais cadastradas.
2. **Autoridade Humana:** Nenhuma IA publica conteúdo no catálogo público ou aprova código na branch `main`. Todo Pull Request exige a aprovação manual de **Gabriel Vacirca**.

---

## 11. Checklist Obrigatório para Abrir Pull Request

Antes de abrir seu Pull Request no GitHub, marque mentalmente todos estes itens:

- [ ] Minha branch está atualizada com a `main` (`git fetch && git rebase origin/main`).
- [ ] O banco de dados local está funcionando via `docker compose up -d`.
- [ ] Os testes locais estão passando:
  - Backend: `mvn test` (ou `./mvnw test`) sem erros.
  - Frontend: `npm test` sem erros.
  - Mobile: `flutter test` sem erros.
- [ ] O código não tem comentários com dados fictícios ou "TODO" esquecidos.
- [ ] Acessibilidade verificada (fontes legíveis, contraste nítido, botões com pelo menos 48x48px).
- [ ] O Pull Request foi aberto apontando para a branch `main`.
- [ ] A Issue correspondente foi vinculada na descrição (ex: `Closes #7`).
- [ ] O card no GitHub Projects foi movido para a coluna **Em Revisão (In Review)**.
- [ ] O Bot de IA comentou no PR e os 4 checks do CI (Backend, Web, Mobile, Code Review) ficaram verdes.
- [ ] **Gabriel Vacirca** foi marcado como revisor (Reviewer) para a avaliação humana final.

Bom trabalho a toda a equipe! Juntos vamos entregar uma plataforma exemplar para a população de Aracaju. 🚀
