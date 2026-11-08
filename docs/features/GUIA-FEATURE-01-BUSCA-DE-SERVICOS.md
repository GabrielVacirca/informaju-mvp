# Guia de Desenvolvimento: Feature 01 - Busca de Serviços Públicos

**Fatia Vertical:** Onda 1 - Fase A  
**Issues Relacionadas:**  
- ☕ **Backend:** [Issue #7: DDL inicial e endpoint GET /api/v1/servicos](https://github.com/GabrielVacirca/informaju-mvp/issues/7)  
- ⚛️ **Frontend Web:** [Issue #8: Tela de Busca de Serviços (React 19)](https://github.com/GabrielVacirca/informaju-mvp/issues/8)  
- 📱 **Frontend Mobile:** [Issue #9: Tela de Busca de Serviços (Flutter)](https://github.com/GabrielVacirca/informaju-mvp/issues/9)  
**Versão:** 1.0.0  
**Público-alvo:** Desenvolvedores das três trilhas trabalhando de forma sincronizada na primeira fatia vertical do InformAju.

---

## 1. Visão Geral & Experiência do Usuário 50+

### O que esta funcionalidade entrega?
Permite que um cidadão com 50 anos ou mais de Aracaju (ou um familiar que o apoia) busque por um serviço público essencial (ex: *"CRAS"*, *"cesta básica"*, *"idoso"*, *"BPC"*) sem precisar saber de antemão a sigla burocrática ou o nome exato da secretaria municipal.

```mermaid
flowchart LR
    A["Cidadão 50+ digita:<br/>'cras' ou 'idoso'"] --> B["Frontend (Web ou Mobile)<br/>Envia requisição GET"]
    B --> C["Backend Spring Boot<br/>Valida e normaliza termo"]
    C --> D["PostgreSQL 18.6<br/>Busca com pg_trgm"]
    D --> E["Lista de Serviços Acessíveis<br/>(Cards de alto contraste)"]
```

### Regras Humanas Inegociáveis (Acessibilidade 50+):
1. **Sem jargões técnicos na tela:** Nunca exiba *"404"*, *"500"*, *"NullPointerException"* ou *"Erro de DDL"*. Use linguagem acolhedora: *"Não encontramos nenhum serviço com esse nome. Tente buscar por palavras mais simples, como 'saúde' ou 'assistência social'."*
2. **Alvos de toque grandes:** Qualquer botão de busca ou card de serviço deve ter **no mínimo 48x48 pixels** de área clicável.
3. **Alto contraste e legibilidade:** Texto em contraste preto/azul escuro sobre fundo branco, com tamanho de fonte base de pelo menos **18px** no corpo do texto e **24px** em títulos.
4. **Anti-alucinação:** A busca é **estritamente textual no catálogo publicado**. Proibido usar IA generativa para inventar serviços, telefones ou regras de atendimento nesta etapa.

---

## 2. Contrato da API REST

Tanto a aplicação Web quanto o aplicativo Mobile consumirão o **mesmo endpoint** do Backend.

### Endpoint:
`GET /api/v1/servicos`

### Parâmetros de Query:
| Parâmetro | Tipo | Obrigatório? | Padrão | Regras de Validação |
| :--- | :---: | :---: | :---: | :--- |
| `termo` | `string` | **Sim** | - | Mínimo 1 e máximo 200 caracteres (após remoção de espaços nas pontas). Entrada vazia gera `422 Unprocessable Entity`. |
| `pagina` | `int` | Não | `1` | Base 1 (primeira página é 1). Mínimo 1 e máximo 1000. |
| `tamanhoPagina` | `int` | Não | `20` | Mínimo 1 e máximo 50 itens por página. |

---

### Exemplo de Resposta de Sucesso (`HTTP 200 OK`):
```json
{
  "data": [
    {
      "servicoId": "srv-cras-aracaju-01",
      "versaoPublicadaId": "ver-pub-2026-001",
      "nome": "Atendimento Social no CRAS",
      "explicacaoBreve": "Apoio e acolhimento para famílias em situação de vulnerabilidade, inscrição no Cadastro Único e benefícios sociais.",
      "orgao": {
        "orgaoId": "org-semfas-aju",
        "nome": "Secretaria Municipal da Assistência Social (SEMFAS)",
        "esfera": "MUNICIPAL"
      },
      "publicadaEm": "2026-10-14T10:00:00Z"
    }
  ],
  "meta": {
    "requestId": "req-8f7a2b",
    "pagina": 1,
    "tamanhoPagina": 20,
    "totalItens": 1,
    "totalPaginas": 1,
    "maxPagina": 1000,
    "hasLimiteNavegacao": false,
    "hasProxima": false,
    "situacao": "RESULTADOS"
  }
}
```

---

### Exemplo de Resposta sem Resultados (`HTTP 200 OK` com lista vazia):
```json
{
  "data": [],
  "meta": {
    "requestId": "req-9c3d4e",
    "pagina": 1,
    "tamanhoPagina": 20,
    "totalItens": 0,
    "totalPaginas": 0,
    "maxPagina": 1000,
    "hasLimiteNavegacao": false,
    "hasProxima": false,
    "situacao": "SEM_CORRESPONDENCIA"
  }
}
```

---

### Exemplo de Erro de Validação (`HTTP 422 Unprocessable Entity`):
Quando o usuário envia o termo em branco:
```json
{
  "error": {
    "code": "TERMO_OBRIGATORIO",
    "message": "Informe ao menos uma palavra ou nome para realizar a pesquisa.",
    "requestId": "req-1a2b3c",
    "details": [
      {
        "field": "termo",
        "code": "VAZIO"
      }
    ]
  }
}
```

---

## 3. Raia Backend (Java 21 / Spring Boot) — [Issue #7]

O Backend é o alicerce desta fatia. Ele cria a tabela no banco, os índices trigram e expõe a busca.

```mermaid
flowchart TD
    subgraph Camadas["Sequência de Implementação no Backend"]
        E["1. Entidade JPA<br/>Servico.java"] --> R["2. Repository<br/>ServicoRepository.java (pg_trgm)"]
        R --> S["3. Service<br/>ServicoService.java (Regras e Normalização)"]
        S --> C["4. Controller<br/>ServicoController.java (@GetMapping)"]
        C --> T["5. Testes TDD<br/>ServicoControllerTest.java (MockMvc)"]
    end
```

### Passo 1: Script DDL (`scripts/db/01-init-servicos.sql`)
```sql
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS servicos (
    id VARCHAR(128) PRIMARY KEY,
    versao_publicada_id VARCHAR(128) NOT NULL,
    nome VARCHAR(255) NOT NULL,
    nome_normalizado VARCHAR(255) NOT NULL,
    explicacao_breve TEXT NOT NULL,
    explicacao_normalizada TEXT NOT NULL,
    orgao_id VARCHAR(128) NOT NULL,
    orgao_nome VARCHAR(255) NOT NULL,
    orgao_esfera VARCHAR(32) NOT NULL,
    publicada_em TIMESTAMP WITH TIME ZONE NOT NULL,
    criado_em TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Índices Trigram para busca textual ultra-rápida tolerante a acentos e trechos
CREATE INDEX IF NOT EXISTS idx_servicos_nome_trgm ON servicos USING gin (nome_normalizado gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_servicos_explicacao_trgm ON servicos USING gin (explicacao_normalizada gin_trgm_ops);
```

### Passo 2: DTOs em Java 21 (Records Imutáveis)
Crie os records em `backend/src/main/java/com/informaju/catalogo/dto/`:
- `ResumoServicoDto.java`
- `OrgaoDto.java`
- `MetaBuscaDto.java`
- `ApiResponseDto.java`

> ⚠️ **Atenção:** Proibido retornar a `@Entity` do banco diretamente no Controller! O Controller deve retornar apenas o `ApiResponseDto<List<ResumoServicoDto>>`.

### Passo 3: Normalização de Texto
Utilize a classe utilitária de normalização para remover acentos e transformar tudo para minúsculas antes de consultar o banco (ex: *"Assistência"* vira *"assistencia"*).

### Passo 4: Teste Unitário Obrigatório (TDD)
Crie `ServicoControllerTest.java` com `MockMvc`:
1. Teste de busca com termo válido ➔ Deve retornar `200 OK` e lista com itens.
2. Teste de busca com termo vazio ou só espaços ➔ Deve retornar `422 Unprocessable Entity`.
3. Teste de paginação fora do limite (`pagina=0` ou `pagina=1001`) ➔ Deve retornar `422 Unprocessable Entity`.

---

## 4. Raia Frontend Web (React 19 / TypeScript) — [Issue #8]

A tela Web deve ser rápida, fluida e com alto contraste, pensada para quem tem dificuldade de visão ou coordenação motora.

### Estrutura de Componentes sugerida:
```text
frontend-web/src/
├── types/
│   └── service.ts          # Interfaces ResumoServico, MetaBusca, ApiResponse
├── services/
│   └── servicoService.ts   # Função buscarServicos(termo, pagina)
└── components/
    ├── SearchBar.tsx       # Campo de texto grande com botão 'Buscar' de 48px+
    ├── ServiceCard.tsx     # Card acessível com título grande e explicação
    ├── ServiceList.tsx     # Lista dos cards com paginação
    └── SearchFeedback.tsx  # Mensagens de carregando, vazio e erro
```

### Os 4 Estados Visuais Obrigatórios da Tela:
1. **Estado Inicial:** O campo de busca limpo, com um texto de exemplo acolhedor: *"Ex: CRAS, Cartão do Idoso, Aluguel Social..."*.
2. **Estado Carregando:** Mensagem clara *"Buscando serviços, por favor aguarde..."* (evitar spinners minúsculos e imperceptíveis).
3. **Estado Vazio (Sem resultados):** Alerta amarelo/cinza com mensagem humana: *"Nenhum serviço encontrado para '[termo]'. Verifique a digitação ou tente uma palavra mais curta."*
4. **Estado de Erro de Conexão:** Alerta claro com botão grande de **"Tentar Novamente"**.

### Regras de Acessibilidade no HTML:
```tsx
// Exemplo de botão acessível (mínimo 48px de altura):
<button
  type="submit"
  className="h-12 min-w-[120px] px-6 text-lg font-bold bg-blue-700 text-white rounded-lg hover:bg-blue-800 focus:ring-4 focus:ring-blue-300"
  aria-label="Buscar serviços públicos"
>
  Buscar
</button>
```

---

## 5. Raia Frontend Mobile (Flutter / Dart) — [Issue #9]

O aplicativo móvel será o principal canal de acesso direto de muitos idosos em seus smartphones.

### Estrutura de Arquivos sugerida:
```text
mobile/lib/
├── data/
│   ├── models/
│   │   └── resumo_servico_model.dart  # Serialização JSON (fromJson)
│   └── datasources/
│       └── catalogo_api_client.dart   # Chamada HTTP via package http
└── ui/
    ├── screens/
    │   └── busca_servicos_screen.dart # Tela principal de busca
    └── widgets/
        ├── search_input_widget.dart   # Campo de busca com altura mínima de 48dp
        └── servico_card_widget.dart   # Card com GestureDetector acessível
```

### Regras Específicas do Flutter:
1. **Área de Toque:** Envolva os botões e cards com padding adequado para garantir alvos de clique `>= 48x48dp`.
2. **Tamanho das Fontes:** Utilize os estilos pré-definidos do `AppTheme` do InformAju:
   - Título do Serviço: `Theme.of(context).textTheme.headlineMedium` (~20-22sp).
   - Explicação: `Theme.of(context).textTheme.bodyLarge` (~16-18sp).
3. **Sem rolagem infinita confusa:** Use paginação com botões visíveis de *"Próxima Página"* e *"Página Anterior"*, facilitando o controle do usuário idoso.

---

## 6. Checklist de Aceite da Feature (Definição de Pronto)

Antes de abrir o Pull Request da sua trilha, garanta que você testou e atendeu aos seguintes pontos:

- [x] **Contrato Respeitado:** Os nomes dos campos JSON seguem estritamente `servicoId`, `explicacaoBreve`, `orgao`, etc. (Aprovado no Backend, Web e Mobile).
- [x] **Tratamento de Espaços e Acentos:** A busca por *"cras"* e *"CRAS"* ou *"saude"* e *"saúde"* retorna os mesmos resultados (PostgreSQL `pg_trgm` e normalização Unicode).
- [x] **Sem Telas Quebradas:** Se o usuário buscar com campo vazio ou excedendo o limite, a interface avisa educadamente com `role="alert"` sem crash ou jargão técnico.
- [x] **Acessibilidade 50+ Testada:** Todos os botões e áreas de toque têm pelo menos 48x48px (56px nos principais) e cores com contraste superior a 10:1 (Teal/Coral/Neutro Acesso).
- [x] **Testes Automatizados Passando:**
  - Backend: `mvn test` está 100% verde (47 testes MockMvc/unitários).
  - Web: `npm test` está 100% verde (25 testes Vitest/Testing Library).
  - Mobile: `flutter test` está 100% verde (10 arquivos de testes).
- [x] **CI & Bot de IA:** Pull Requests (#14, #15, #16, #17) com 100% dos checks do GitHub Actions aprovados.
- [x] **Revisão Humana:** **Gabriel Vacirca** revisou e mesclou com sucesso as frentes de Backend e Busca (PRs #14, #15, #16 e #17) na branch `main`.

Bom desenvolvimento a todas as pessoas da equipe! 🚀
