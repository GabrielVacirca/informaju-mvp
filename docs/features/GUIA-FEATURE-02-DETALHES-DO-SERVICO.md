# Guia de Desenvolvimento: Feature 02 - Detalhes do Serviço Público

**Fatia Vertical:** Onda 1 - Fase B  
**Issues Relacionadas:**  
- ☕ **Backend:** [Issue #10: Endpoint GET /api/v1/servicos/{id}](https://github.com/GabrielVacirca/informaju-mvp/issues/10) (Concluída - PR #15)  
- ⚛️ **Frontend Web:** [Issue #11: Tela de Detalhes do Serviço (React 19)](https://github.com/GabrielVacirca/informaju-mvp/issues/11) (Concluída - PR #18)  
- 📱 **Frontend Mobile:** [Issue #12: Tela de Detalhes do Serviço (Flutter)](https://github.com/GabrielVacirca/informaju-mvp/issues/12) (Concluída - PR #19)  
**Versão:** 1.0.0  
**Público-alvo:** Desenvolvedores das três trilhas trabalhando na etapa de detalhamento e exibição completa do serviço público para o cidadão 50+.

---

## 1. Visão Geral & Experiência do Usuário 50+

### O que esta funcionalidade entrega?
Quando o cidadão ou familiar encontra o serviço na tela de busca (ex: *"Atendimento Social no CRAS"*), ele clica/toca no card para abrir a **página completa de detalhes**. 

Essa tela responde de forma clara e sem juridiquês a três perguntas centrais:
1. **O que é este serviço e para quem ele serve?** (Explicação e aplicabilidade em Aracaju).
2. **O que eu preciso levar?** (Documentos e requisitos necessários).
3. **Onde e como eu sou atendido?** (Endereço, etapas, canais oficiais e link para a fonte oficial do governo).

```mermaid
flowchart LR
    A["Clique no Card da Busca<br/>(Feature 01)"] --> B["Navegação para Detalhes<br/>/servicos/:id"]
    B --> C["Chamada Backend<br/>GET /api/v1/servicos/{id}"]
    C --> D["Exibição em Blocos Estruturados:<br/>Documentos, Etapas e Atendimento"]
    D --> E["Ação Concreta:<br/>Ligar, ver mapa ou abrir fonte oficial"]
```

### Regras Humanas Inegociáveis (Acessibilidade 50+):
1. **Blocos visuais bem separados:** Pessoas idosas se perdem facilmente em paredes de texto corrido. As informações devem ser divididas em seções com ícones e títulos grandes (*"Documentos Necessários"*, *"Etapas do Atendimento"*, *"Onde ir"*).
2. **Voltar sem perder a busca:** Ao clicar no botão *"Voltar para a busca"*, a lista de resultados anterior e o termo digitado **devem ser preservados intactos**.
3. **Links e Ações Seguras:** Se houver link externo para o GOV.BR ou Prefeitura de Aracaju, ele deve ter texto descritivo e claro (ex: *"Consultar site oficial da Prefeitura de Aracaju"*), nunca apenas *"Clique aqui"*.
4. **Transparência de Atualização:** Indicar a data oficial de publicação da informação (ex: *"Informações verificadas oficialmente em 14/10/2026"*).

---

## 2. Contrato da API REST

### Endpoint:
`GET /api/v1/servicos/{servicoId}`

### Parâmetros de Caminho (Path Variables):
| Parâmetro | Tipo | Obrigatório? | Descrição |
| :--- | :---: | :---: | :--- |
| `servicoId` | `string` | **Sim** | Identificador único do serviço (ex: `srv-cras-aracaju-01`). |

---

### Exemplo de Resposta de Sucesso (`HTTP 200 OK`):
```json
{
  "data": {
    "servicoId": "srv-cras-aracaju-01",
    "versaoPublicadaId": "ver-pub-2026-001",
    "nome": "Atendimento Social no CRAS",
    "explicacao": "O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais do município. Nele, a família pode se inscrever ou atualizar o Cadastro Único (CadÚnico), solicitar auxílios e receber acompanhamento com assistentes sociais.",
    "orgao": {
      "orgaoId": "org-semfas-aju",
      "nome": "Secretaria Municipal da Assistência Social (SEMFAS)",
      "esfera": "MUNICIPAL"
    },
    "aplicabilidade": {
      "municipio": "Aracaju",
      "uf": "SE",
      "descricao": "Disponível para residentes de Aracaju/SE em situação de vulnerabilidade social ou que necessitam de acesso a benefícios públicos."
    },
    "publicadaEm": "2026-10-14T10:00:00Z",
    "limitesOrientacao": "As informações contidas neste guia são informativas e baseadas em dados oficiais. O atendimento definitivo depende da avaliação técnica presencial no CRAS da sua região.",
    "referencias": [
      {
        "referenciaId": "ref-semfas-01",
        "fonteId": "fonte-semfas-portal",
        "nome": "Portal da Assistência Social de Aracaju",
        "orgaoNome": "Prefeitura Municipal de Aracaju",
        "url": "https://www.aracaju.se.gov.br/assistenciasocial",
        "trechoOuSecao": "Serviços CRAS",
        "dataNaFonte": "2026-10-01",
        "camposSustentados": ["nome", "explicacao", "blocos"],
        "verificacao": {
          "estado": "ULTIMA_TENTATIVA_SUCESSO",
          "tentativaRegistradaEm": "2026-10-14T08:00:00Z",
          "ultimaVerificacaoBemSucedidaEm": "2026-10-14T08:00:00Z",
          "aviso": null
        }
      }
    ],
    "blocos": [
      {
        "tipo": "DOCUMENTOS_REQUISITOS",
        "itens": [
          {
            "itemId": "item-doc-01",
            "ordem": 1,
            "texto": "Documento de identidade com foto (RG ou CNH) de todos que moram na casa.",
            "referenciaIds": ["ref-semfas-01"],
            "urlOficial": null
          },
          {
            "itemId": "item-doc-02",
            "ordem": 2,
            "texto": "Comprovante de residência atualizado no município de Aracaju (conta de água ou luz).",
            "referenciaIds": ["ref-semfas-01"],
            "urlOficial": null
          }
        ]
      },
      {
        "tipo": "ETAPAS",
        "itens": [
          {
            "itemId": "item-etapa-01",
            "ordem": 1,
            "texto": "Compareça ao CRAS mais próximo do seu bairro levando os documentos originais.",
            "referenciaIds": ["ref-semfas-01"],
            "urlOficial": null
          },
          {
            "itemId": "item-etapa-02",
            "ordem": 2,
            "texto": "Realize a entrevista inicial com a equipe de assistência social.",
            "referenciaIds": ["ref-semfas-01"],
            "urlOficial": null
          }
        ]
      },
      {
        "tipo": "ATENDIMENTO",
        "itens": [
          {
            "itemId": "item-atend-01",
            "ordem": 1,
            "texto": "Atendimento presencial de segunda a sexta-feira, das 07h às 16h.",
            "referenciaIds": ["ref-semfas-01"],
            "urlOficial": null
          }
        ]
      }
    ]
  },
  "meta": {
    "requestId": "req-detalhes-01"
  }
}
```

---

### Exemplo de Erro (`HTTP 404 Not Found`):
Quando o serviço não existe ou ainda não foi publicado:
```json
{
  "error": {
    "code": "SERVICO_NAO_DISPONIVEL",
    "message": "As informações deste serviço não estão disponíveis para consulta no momento.",
    "requestId": "req-404-err",
    "details": []
  }
}
```

---

## 3. Raia Backend (Java 21 / Spring Boot) — [Issue #10]

Aproveitando a entidade de catálogo criada na Issue #7, o Backend agora detalha o serviço com seus blocos e referências.

### O que implementar:
1. **DTOs Records Imutáveis:**
   - `DetalheServicoDto.java`
   - `AplicabilidadeDto.java`
   - `ReferenciaPublicaDto.java`
   - `BlocoPublicadoDto.java`
   - `ItemPublicadoDto.java`
2. **Método no Service:**  
   `ServicoService.buscarPorId(String id)` que busca o serviço publicado vigente ou lança uma exceção de `RecursoNaoEncontradoException`.
3. **Endpoint no Controller:**  
   Adicionar `@GetMapping("/api/v1/servicos/{id}")` no `ServicoController.java`.
4. **Testes Unitários (TDD):**
   - Teste com ID existente ➔ Retorna `200 OK` com todos os blocos estruturados.
   - Teste com ID inexistente ➔ Retorna `404 Not Found` no formato padronizado de erro.

---

## 4. Raia Frontend Web (React 19 / TypeScript) — [Issue #11]

A tela de detalhes na Web deve priorizar a hierarquia da informação e leitura confortável.

### Estrutura de Telas e Componentes:
```text
frontend-web/src/
├── pages/
│   └── ServiceDetailPage.tsx   # Página que captura o :id da rota
└── components/detalhes/
    ├── HeaderDetalhes.tsx       # Título do serviço, órgão e botão Voltar
    ├── SecaoExplicacao.tsx      # Texto introdutório e aplicabilidade local
    ├── BlocoDocumentos.tsx      # Lista com ícones de documentos necessários
    ├── BlocoEtapas.tsx          # Linha do tempo visual passo a passo
    ├── BlocoAtendimento.tsx     # Onde ir, horários e canais de contato
    └── FonteOficialAviso.tsx    # Card com selo da fonte oficial e data
```

### Regras de Acessibilidade 50+:
- **Botão Voltar no topo:** Um botão de fácil alcance com o texto claro: *"← Voltar para os resultados da busca"*.
- **Lista com marcadores nítidos:** Usar ícones com bom contraste para separar os itens da lista de documentos (evitar bolinhas minúsculas).
- **Caixas de aviso destacadas:** Mensagens de atenção ou limites da orientação devem vir em caixas com borda lateral grossa e fundo levemente colorido para não passar despercebidas.

---

## 5. Raia Frontend Mobile (Flutter / Dart) — [Issue #12]

No aplicativo, a tela de detalhes usa navegação padrão com `AppBar`, facilitando o retorno natural com o botão físico ou por gesto do celular.

### Estrutura sugerida:
```text
mobile/lib/
├── data/
│   └── models/
│       └── detalhe_servico_model.dart  # Model complexo com blocos e itens
└── ui/
    ├── screens/
    │   └── detalhes_servico_screen.dart # Tela completa com SingleChildScrollView
    └── widgets/detalhes/
        ├── bloco_secao_widget.dart      # Widget reutilizável para cada bloco
        └── acao_contato_widget.dart     # Botão grande para ação direta
```

### Regras Específicas do Flutter:
1. **Cards Expansíveis opcionais:** Caso o texto seja longo, manter as seções abertas por padrão para que o usuário não tenha que descobrir que precisa clicar para ler.
2. **Botões de Ação Direta:** Se houver telefone ou endereço de atendimento, disponibilizar botão com área de toque mínima de `48x48dp` para discar ou abrir a rota.
3. **Rolagem Suave:** Envolva o conteúdo com `SafeArea` e `SingleChildScrollView` com `physics: const BouncingScrollPhysics()` para garantir uma rolagem agradável.

---

## 6. Checklist de Aceite da Feature (Definição de Pronto)

- [x] **Integração Ponta a Ponta:** O clique no card da tela de busca abre com sucesso a tela de detalhes com o ID correto (Concluído na Web e no Mobile).
- [x] **Todos os Blocos Exibidos:** Se o serviço tiver documentos, etapas e atendimento, todos aparecem claramente separados na tela (Concluído na Web e no Mobile).
- [x] **Preservação de Contexto:** Ao clicar em voltar, o usuário não perde o termo que pesquisou na tela anterior (Concluído na Web e no Mobile).
- [x] **Tratamento de 404 Amigável:** Se um serviço não for encontrado, uma mensagem acolhedora é exibida sem tela branca (Concluído na Web e no Mobile).
- [x] **Testes Automatizados Passando:**
  - [x] Backend: `mvn test` (ou `./mvnw test`) verde (47 testes MockMvc/unitários).
  - [x] Web: `npm test` verde (39 testes Vitest/Testing Library).
  - [x] Mobile: `flutter test` verde (46 testes unitários/widgets e 0 issues no `flutter analyze` na Issue #12 / PR #19).
- [x] **Revisão Humana:** **Gabriel Vacirca** revisou e mesclou os PRs #15 (Backend), #18 (Web) e #19 (Mobile) na branch `main` (Onda 1 100% concluída).

Parabéns pelo avanço! Com essas duas features concluídas, a Onda 1 estará 100% entregue! 🚀
