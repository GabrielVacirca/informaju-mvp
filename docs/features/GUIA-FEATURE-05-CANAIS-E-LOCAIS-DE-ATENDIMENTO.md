# Guia de Desenvolvimento: Feature 05 — Canais e Locais de Atendimento (Onda 3)

**Fatia Vertical:** Onda 3 — Acessar o Atendimento (Release 2 do Roadmap: `F09` / `MVP-07` e `F10` / `MVP-08`)  
**Issues Relacionadas (Milestone `Onda 3 - Acessar o Atendimento`):**  
- ☕ **Backend:** Issue `O3-01` — Evolução retrocompatível do bloco `ATENDIMENTO` (`CanalTipo`, `horario`, `exigeAgendamento`, `contato`) + `TelefoneValidador` + atualização de seed
- ⚛️ **Frontend Web:** Issue `O3-02` — Interface de canais de atendimento, links `tel:` e digitais, badges de agendamento e cartão de ausência (`BlocosConteudo`)
- 📱 **Frontend Mobile:** Issue `O3-03` — Widgets de canais e atendimento em Flutter, discador nativo e links via `url_launcher`, resiliência `320dp @ 200%` (`BlocoConteudo` / `DetalhesServicoScreen`)
- 🛡️ **Qualidade / Integração:** Issue `O3-04` — Verificação ponta a ponta e matriz de conformidade (`CT-O3-01` a `CT-O3-12`)  
**Versão:** 0.1.0  
**Público-alvo:** Equipe de desenvolvimento implementando os canais de atendimento e horários em Backend, Web e Mobile.

---

## 1. Visão Geral & Experiência do Usuário 50+

Na Onda 1 e 2, o cidadão encontrava o serviço, aprendia sobre ele, conferia os documentos necessários e compartilhava com familiares. Na **Onda 3**, respondemos à pergunta essencial: **"Onde e como eu vou para ser atendido?"**:

1. **Qual é a modalidade do canal?** (`MVP-07`, critérios 1 e 2)
   - Presencial (posto de atendimento/CRAS), telefônico (central de voz) ou digital (portal/app oficial).
2. **Qual é o horário e dia de funcionamento?** (`MVP-08`, critério 1)
   - Indicação em linguagem calma e sem jargões dos dias e horários reais.
3. **Precisa marcar hora antes de ir?** (`MVP-08`, critérios 1 e 3)
   - Sinalização inequívoca: *Exige agendamento prévio* vs *Ordem de chegada (sem agendamento)*.
4. **Como agir com um toque?**
   - Telefone com discagem rápida acessível (`tel:`).
   - Canal digital com link seguro para o portal oficial.
5. **E se a fonte oficial não fornecer contatos ou horários?** (`RN-05` e `RN-06`)
   - Manter a seção visível e exibir cartão neutro de ausência conhecida, orientando a consulta aos canais centrais do órgão.

```mermaid
flowchart TD
    API["GET /api/v1/servicos/{servicoId}"] --> BlocoAtend["Bloco ATENDIMENTO<br/>(situacao: COM_ITENS | SEM_DADOS_CONFIRMADOS)"]
    BlocoAtend -->|COM_ITENS| Itens["Itens com canalTipo, horario, exigeAgendamento, contato"]
    Itens --> Presencial["PRESENCIAL<br/>Endereço + Horário + Badge Agendamento"]
    Itens --> Telefônico["TELEFONICO<br/>Link tel: + Horário de ligação"]
    Itens --> Digital["DIGITAL<br/>Link seguro https: + Horário online"]
    BlocoAtend -->|SEM_DADOS_CONFIRMADOS ou vazio| Ausencia["Cartão Neutro RN-05<br/>Canais não detalhados pela fonte"]
```

---

## 2. Contrato da API REST (Extensão Retrocompatível)

Consulte [`PROPOSTA-CONTRATOS-ONDA-3.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md) para a especificação completa.

### Campos estendidos em `ItemPublicado`:
- `canalTipo`: `"PRESENCIAL" | "DIGITAL" | "TELEFONICO" | null`
- `horario`: `string | null` (ex.: `"Segunda a sexta-feira, das 07h às 16h"`)
- `exigeAgendamento`: `boolean | null` (`true`, `false` ou `null`)
- `contato`: `string | null` (telefone formatado, link ou endereço)

---

## 3. Guia de Implementação por Raia

### 3.1 Raia Backend (Java 21 / Spring Boot)
1. **Enum `CanalTipo` (`com.informaju.catalogo.dto`):**
   - Valores: `PRESENCIAL`, `DIGITAL`, `TELEFONICO`.
   - Método estático utilitário `deString(String valor)` tolerante a caixa/espaços e fallback para `null`.
2. **Atualização de `ItemPublicadoDto`:**
   - Adicionar `CanalTipo canalTipo`, `String horario`, `Boolean exigeAgendamento` e `String contato`.
   - Preservar construtores delegantes antigos (5 e 7 parâmetros) para garantir retrocompatibilidade com testes existentes.
3. **`TelefoneValidador` (`com.informaju.catalogo.service`):**
   - Validar DDD brasileiro e dígitos válidos (10 ou 11 dígitos).
   - Formatar para apresentação: `(XX) XXXX-XXXX` ou `(XX) 9XXXX-XXXX`.
   - Gerar URI de chamada: `tel:+55XXXXXXXXXXX`.
4. **Evolução de `ConteudoDetalheParser`:**
   - Extrair os novos campos do JSON em cada item, com fallback seguro para `null` caso tipos inesperados sejam encontrados.
5. **Seed oficial `scripts/db/03-seed-cras-detalhes.sql`:**
   - Atualizar os itens do bloco `ATENDIMENTO` do CRAS (`srv-cras-aracaju-01`) com dados reais e comprovados pela fonte oficial cadastrada (`ref-semfas-01`).

### 3.2 Raia Frontend Web (React 19 / TypeScript / Vite / Tailwind)
1. **Tipos (`frontend-web/src/types/service.ts`):**
   - Adicionar tipo `CanalTipo = 'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO'`.
   - Estender `ItemPublicado` com `canalTipo?`, `horario?`, `exigeAgendamento?` e `contato?`.
2. **Componente de Canal (`frontend-web/src/components/detalhes/CardCanalAtendimento.tsx`):**
   - Exibir badge da modalidade (Presencial / Telefone / Internet).
   - Exibir badge de agendamento (Ordem de chegada vs Exige agendamento prévio).
   - Renderizar link `tel:` com altura $\ge 48\text{px}$ e leitor de tela amigável.
   - Renderizar link digital com ícone de abertura externa.
3. **Evolução de `BlocosConteudo.tsx`:**
   - Tornar a seção `<h2>Onde buscar atendimento?</h2>` **sempre visível**.
   - Se houver canais, mapear cada item com `CardCanalAtendimento`.
   - Se não houver canais ou `situacao === 'SEM_DADOS_CONFIRMADOS'`, renderizar `CartaoAusencia` específico para atendimento.

### 3.3 Raia Frontend Mobile (Flutter 3.29+ / Dart 3.7+)
1. **Modelos (`mobile/lib/data/models/`):**
   - Adicionar enum `CanalTipo` (`presencial`, `digital`, `telefonico`) com `CanalTipo.fromString(String?)`.
   - Estender `ItemPublicado` mantendo `const` e imutabilidade.
2. **Discagem e Abertura via `url_launcher`:**
   - Estender `AbridorLinkExterno` para suportar URLs com esquema `tel:` (ex.: `tel:+557931791450`), abrindo o discador nativo sem erro de plataforma.
3. **Widget `CardCanalAtendimento` (`mobile/lib/ui/widgets/detalhes/`):**
   - Renderizar cards verticais estruturados com badges, texto de horário, endereço e botões com área de toque mínima de **56dp**.
   - Adicionar `Semantics(header: true)` e evitar `MergeSemantics` em volta de botões interativos.
4. **Atualização de `BlocoConteudo` e `DetalhesServicoScreen`:**
   - Garantir renderização permanente da seção de atendimento com fallback de ausência conhecida (`RN-05`).

---

## 4. Checklist de Verificação da Feature

- [ ] `mvn clean test` verde com 100% dos testes Backend (MockMvc + validação de telefone + retrocompatibilidade).
- [ ] `npm test` verde com testes unitários e de integração de `CardCanalAtendimento` e `BlocosConteudo`.
- [ ] `flutter analyze` reportando 0 issues e `flutter test` verde no Mobile com validação em `320dp @ 200%` e `meetsGuideline`.
- [ ] Regra `RN-06` rigorosamente respeitada: nenhum telefone, link ou endereço sem referência a fonte oficial confirmada.
