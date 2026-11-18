# Onda 4 (Release 3): Acessibilidade e Descoberta por Necessidade — Plano Mestre de Implementação

**Data de Início:** 17/11/2026  
**Status:** Planejamento executivo aprovado para o time de desenvolvimento  
**Milestone GitHub:** `Onda 4 - Acessibilidade e Descoberta` (Milestone #5)  
**Issues Planejadas:** `O4-01` (Backend), `O4-02` (Web), `O4-03` (Mobile), `O4-04` (Integração & Qualidade)  

---

## 1. Visão Geral da Onda 4

A Onda 4 integra o terceiro ciclo de entrega do InformAju, evoluindo o catálogo para permitir:
1. **Transparência temporal (`MVP-09`):** Exibir quando cada informação foi verificada pela última vez na fonte oficial.
2. **Acessibilidade ativa (`MVP-10`):** Controle direto do tamanho do texto (zoom tipográfico A- / A+) para pessoas 50+ com presbiopia ou baixa visão.
3. **Descoberta assistida por IA (`MVP-11` / `F01`):** Busca por necessidade em linguagem natural com a Google Gemini API (`gemini-2.5-flash` / Spring AI ou RestClient - ADR-029) e fallback gracioso para busca textual (`pg_trgm`).

> 📖 **Playbook Oficial de Implementação:**  
> Consulte o [GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md](../../features/GUIA-FEATURE-06-ACESSIBILIDADE-E-DESCOBERTA-POR-NECESSIDADE.md) para o passo a passo detalhado por raia e matriz de testes TDD (`CT-O4-01` a `CT-O4-12`).

---

## 2. Divisão em Lotes e Paralelismo

```mermaid
flowchart TD
    subgraph Lote1["Lote 1: Backend & Contratos (Marco Zero)"]
        O401["O4-01: Backend Contrato Onda 4 +<br/>Serviço de Busca por Necessidade (Gemini + Fallback)"]
    end

    subgraph Lote2["Lote 2: Clientes em Paralelo (Web e Mobile)"]
        O402["O4-02: Web Controles de Texto (A-/A+),<br/>Data de Atualização e Busca por Necessidade"]
        O403["O4-03: Mobile Controles de Texto (A-/A+),<br/>Data de Atualização e Descoberta Assistida"]
    end

    subgraph Lote3["Lote 3: Fechamento e Qualidade"]
        O404["O4-04: Validação Ponta a Ponta,<br/>Matriz de Conformidade e 4 Suítes Verdes"]
    end

    O401 -->|Libera endpoint e contratos| O402
    O401 -->|Libera endpoint e contratos| O403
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

---

## 3. Detalhamento dos Lotes

### Lote 1: Backend Contrato Onda 4 e Busca por Necessidade (`O4-01`)
- **Arquivos a modificar/criar:**
  - `backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaRequest.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/dto/NecessidadeBuscaResponse.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/dto/ServicoRecomendadoDto.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/service/DescobertaNecessidadeService.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/client/GeminiApiClient.java` (novo)
  - `backend/src/main/java/com/informaju/catalogo/controller/ServicoController.java` (adicionar endpoint `POST /api/v1/servicos/busca-necessidade`)
  - `backend/src/main/java/com/informaju/catalogo/dto/ServicoResumoDto.java` e `ServicoDetalheDto.java` (adicionar campos de data formatada e frescor)
  - Testes: `DescobertaNecessidadeServiceTest.java`, `GeminiApiClientTest.java`, `ServicoControllerNecessidadeTest.java`

### Lote 2: Frontend Web — Zoom Tipográfico, Data e Busca por Necessidade (`O4-02`)
- **Arquivos a modificar/criar:**
  - `frontend-web/src/context/AcessibilidadeContext.tsx` (novo gerenciador de tamanho de fonte com persistência)
  - `frontend-web/src/components/ControleTamanhoFonte.tsx` (botões A- / A+)
  - `frontend-web/src/components/detalhes/DataAtualizacaoBadge.tsx` (novo)
  - `frontend-web/src/components/BuscaNecessidadeModal.tsx` ou seção inline na Home
  - `frontend-web/src/services/servicoService.ts` (adicionar `buscarPorNecessidade`)
  - Testes Vitest dos componentes e integração.

### Lote 3: Frontend Mobile — Zoom Tipográfico, Data e Descoberta Assistida (`O4-03`)
- **Arquivos a modificar/criar:**
  - `mobile/lib/core/theme/acessibilidade_controller.dart` (gerenciador de escala de fonte em Flutter)
  - `mobile/lib/ui/widgets/controle_tamanho_fonte.dart` (botões acessíveis A- / A+)
  - `mobile/lib/ui/widgets/detalhes/data_atualizacao_badge.dart` (novo)
  - `mobile/lib/ui/screens/busca_necessidade_screen.dart` (nova tela ou aba de busca assistida)
  - `mobile/lib/data/datasources/servico_remote_datasource.dart` (método de chamada)
  - Testes de widgets e modelos em Flutter.

### Lote 4: Integração, Qualidade e Matriz de Conformidade (`O4-04`)
- Execução das 4 suítes automatizadas:
  - Backend Maven (`clean test`)
  - Frontend Web Vitest (`npm test && npm run build`)
  - Frontend Mobile Flutter (`flutter analyze && flutter test`)
  - CI Node (`node --test`)
- Verificação de salvaguarda anti-alucinação: a IA não inventa órgãos, links ou serviços inexistentes no banco.
- Fallback gracioso comprovado quando sem chave de API ou em erro de rede.
