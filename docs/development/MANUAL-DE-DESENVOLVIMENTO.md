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

---

### Passo 2: Rodar o Backend
Abra um terminal na pasta `backend/`:
```bash
# No Windows PowerShell:
.\mvnw.cmd spring-boot:run

# Se tiver o maven instalado no PATH:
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
gitGraph
   commit id: "Setup Inicial"
   branch feature/issue-7-backend-busca
   checkout feature/issue-7-backend-busca
   commit id: "TDD: teste de busca"
   commit id: "Implementa busca pg_trgm"
   checkout main
   merge feature/issue-7-backend-busca id: "PR #13 Aprovado"
```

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
1. DTO (Objeto de Transferência) ──> 2. Repository (Banco de Dados)
                                            │
                                            ▼
4. Controller (HTTP REST) <── 3. Service (Regra de Negócio)
```

### Exemplo Mastigado: Busca de Serviços
1. **DTO:** Crie o `ServicoResumoDto.java` com os campos que o frontend precisa ver.
2. **Repository:** Crie o `ServicoRepository.java` estendendo `JpaRepository<Servico, UUID>`.
3. **Service:** Crie o `ServicoService.java` com a lógica de negócio e validação de parâmetros (ex: termo de busca não vazio, tamanho da página).
4. **Controller:** Crie o `ServicoController.java` mapeando `@GetMapping("/api/v1/servicos")`.
5. **Teste:** Crie o `ServicoControllerTest.java` com `MockMvc` garantindo resposta 200 e campos JSON corretos.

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

## 10. Como Usar IA com Responsabilidade (Agent Skills e Superpowers)

Nós encorajamos o uso de ferramentas de IA (como Antigravity, Copilot, ChatGPT, Claude Code) para acelerar seu aprendizado e tirar dúvidas. No entanto, siga o protocolo de segurança:

### O Pacote "Superpowers" de Boas Práticas:
1. **Peça um Plano Primeiro (`writing-plans`):**  
   *Exemplo de prompt:* `"Antes de escrever qualquer código, leia a issue #7 e me mostre um plano passo a passo das classes que precisamos criar."*
2. **Exija TDD (`test-driven-development`):**  
   *Exemplo de prompt:* `"Agora escreva o teste unitário para o método buscarPorNome no ServicoService antes de implementar o método."*
3. **Debug Sistemático (`systematic-debugging`):**  
   *Exemplo de prompt:* `"O teste falhou com o erro X. Explique a causa raiz antes de sugerir uma alteração."*
4. **Auto-avaliação de Código (`requesting-code-review`):**  
   *Exemplo de prompt:* `"Revise este diff contra as regras de acessibilidade WCAG e me aponte qualquer melhoria antes de eu commitar."*

> ⚠️ **Atenção:** Nunca peça para a IA inventar telefones, horários de funcionamento ou regras de atendimento do CRAS. Use os dados estritos do catálogo oficial!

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
- [ ] Acessibilidade verificada (fontes legíveis, contraste nítido, navegação por teclado).
- [ ] O Pull Request foi aberto apontando para a branch `main`.
- [ ] A Issue correspondente foi vinculada na descrição (ex: `Closes #7`).
- [ ] **Gabriel Vacirca** foi marcado como revisor (Reviewer).

Bom trabalho a toda a equipe! Juntos vamos entregar uma plataforma exemplar para a população de Aracaju. 🚀
