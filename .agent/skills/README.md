# Catálogo de Agent Skills - InformAju

Este diretório centraliza o catálogo e as recomendações de **Agent Skills** para guiar o time de desenvolvimento (e seus assistentes de IA / agentes de código) durante a implementação do MVP do InformAju.

> **Objetivo:** Garantir que todo código gerado — seja por pessoas desenvolvedoras ou agentes de IA — siga o mesmo padrão rigoroso de arquitetura, acessibilidade (WCAG 50+), testes orientados a comportamento (TDD) e segurança, sem alucinações de dados ou desrespeito aos ADRs.

---

## 1. Pacotes e Repositórios Selecionados

| Responsabilidade | Skill / Módulo Recomendado | Origem / Repositório | Objetivo no InformAju |
| :--- | :--- | :--- | :--- |
| **Processo & TDD** | `writing-plans`, `test-driven-development` | [obra/superpowers](https://github.com/obra/superpowers) | Fatiamento de tarefas mastigadas, ciclo Red-Green-Refactor estrito e planos executáveis antes de codificar. |
| **Debug Sistemático** | `systematic-debugging` | [obra/superpowers](https://github.com/obra/superpowers) | Investigar a causa-raiz de falhas e bugs em vez de "adivinhar" e alterar código às cegas. |
| **Code Review de PR** | `requesting-code-review`, `code-review-and-quality` | [obra/superpowers](https://github.com/obra/superpowers) / `agent-skills` | Checklist automatizado de revisão antes de Gabriel avaliar e aprovar o PR. |
| **Padrões Web (React)** | `vercel-react-best-practices` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | React 19 + TypeScript + Vite, otimização de renderização, bundle enxuto e sem efeitos colaterais. |
| **Acessibilidade 50+** | `a11y-debugging`, `frontend-ui-engineering` | `agent-skills` / `chrome-devtools-plugin` | Alto contraste, foco navegável por teclado, fontes legíveis e conformidade com WCAG AA para idosos. |
| **PostgreSQL & Queries** | `postgresql-code-review` | [github/awesome-copilot](https://github.com/github/awesome-copilot) | Validação de índices GIN com `pg_trgm`, consultas paginadas curtas e concorrência com `SKIP LOCKED`. |
| **Segurança & Dependências** | `differential-review`, `supply-chain-risk-auditor` | [trailofbits/skills](https://github.com/trailofbits/skills) | Prevenção de injeção de SQL, vazamento de credenciais e auditoria de vulnerabilidades em bibliotecas. |

---

## 2. Como Utilizar no Dia a Dia

### A. Para Agentes de IA / Assistentes
Ao abrir uma nova sessão ou solicitar que uma IA implemente uma tarefa da issue:
1. Instrua o agente a consultar os documentos de arquitetura (`AI-START-HERE.md`, `docs/development/DECISOES-DE-ARQUITETURA.md`, `docs/development/arquitetura/ESCOLHAS-TECNICAS-MVP.md`).
2. Utilize o fluxo do **Superpowers**:
   - **Planejamento:** Faça a IA escrever o plano detalhado de passos antes de criar qualquer arquivo.
   - **TDD:** Exija que a IA crie o teste unitário/integrado primeiro (Red), depois a implementação mínima (Green) e então a limpeza (Refactor).
   - **Revisão:** Solicite uma auto-avaliação do diff antes de sugerir o commit.

### B. Instalação e Descoberta via CLI (Opcional)
Para projetos que utilizam a ferramenta oficial de distribuição de skills:
```bash
# Inspecionar catálogo
npx skills add vercel-labs/agent-skills --list

# Instalar skill validada localmente no projeto
npx skills add vercel-labs/agent-skills --skill vercel-react-best-practices
```

---

## 3. Regras de Governança para Skills
1. **Sem alucinação de dados públicos:** Nenhuma skill ou agente tem autorização para inventar endereços, telefones, requisitos ou benefícios do CRAS ou da Prefeitura de Aracaju.
2. **Sem publicação direta:** Nenhuma skill ou IA publica dados no catálogo público; Gabriel é o único publicador e revisor inicial.
3. **Imutabilidade dos ADRs:** Qualquer sugestão gerada por uma skill externa que conflite com os ADRs aprovados (ex: sugerir migrar de Postgres para MongoDB ou adicionar Redis) deve ser rejeitada sumariamente.
