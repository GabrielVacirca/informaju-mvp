# Issues Prontas para os Devs — Onda 3 (Acessar o Atendimento / Release 2)

**Milestone no GitHub:** `Onda 3 - Atendimento` (Milestone #4)  
**Status na `main` (17/11/2026):** Todas as issues da Onda 3 — **#33 (`O3-01` Backend)**, **#34 (`O3-02` Web)** e **#35 (`O3-03` Mobile)** — foram concluídas e integradas na `main` via PRs #36 (`a181c18`), #37 (`591efe3`) e #38 (`fd1944f`), com **100% das 4 suítes de testes verdes** (120 Backend, 88 Web, 97 Mobile, 9 CI) e sem dependência de IA. Release 2 integralmente entregue.  
**Ordem de referência:** Issues **#33 a #35** (Milestone `Onda 3 - Atendimento`).  
**Base documental:**
- [`docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md) (v0.1.0)
- [`docs/design/HANDOFF-ONDA-3.md`](../design/HANDOFF-ONDA-3.md) (v0.1.0)
- [`docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`](../features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md)
- [`docs/superpowers/plans/2026-11-13-onda-3-plano-mestre.md`](../superpowers/plans/2026-11-13-onda-3-plano-mestre.md)

---

## Ordem de Execução e Paralelismo

1. **Lote 1 (Marco Zero da Onda 3 — Backend) — [CONCLUÍDO]:**
   - [**Issue #33 (`O3-01` Backend)**](https://github.com/GabrielVacirca/informaju-mvp/issues/33): Evolução do contrato `ATENDIMENTO` (`CanalTipo`, `horario`, `exigeAgendamento`, `contato`), `TelefoneValidador`, parsing defensivo e atualização do seed. **Concluída e integrada via PR #36 (commit `a181c18`). Suíte Backend em 120/120 testes verdes.** Desbloqueou Web e Mobile.
2. **Lote 2 (Clientes da Onda 3 — Web e Mobile) — [CONCLUÍDO]:**
   - [**Issue #34 (`O3-02` Web)**](https://github.com/GabrielVacirca/informaju-mvp/issues/34): Cards de canais de atendimento, links `tel:` e digitais, badges de agendamento e cartão de ausência (`RN-05`). **Concluída e integrada via PR #37 (commit `591efe3`). Suíte Web com 88/88 testes Vitest verdes.**
   - [**Issue #35 (`O3-03` Mobile)**](https://github.com/GabrielVacirca/informaju-mvp/issues/35): Widgets de canais e atendimento em Flutter, discador nativo via `url_launcher` (`tel:`), links digitais e acessibilidade 50+ (`320dp @ 200%`). **Concluída e integrada via PR #38 (commit `fd1944f`). Suíte Mobile com 97/97 testes Flutter verdes.**
3. **Lote 3 (Fechamento e Integração da Onda 3) — [CONCLUÍDO]:**
   - **`O3-04` (Integração & Qualidade):** Validação ponta a ponta das 4 suítes, conferência dos critérios `CT-O3-01` a `CT-O3-12` e fechamento formal da Onda 3 / Release 2.

---

## 1. [Onda 3 - Backend] Evoluir contrato de atendimento (F09/F10), TelefoneValidador e seed (`O3-01` — Issue #33) — [CONCLUÍDA]

- **Labels sugeridas:** `onda-3`, `backend`, `database`, `mastigada`
- **Milestone:** `Onda 3 - Atendimento`
- **Status:** Concluída e integrada na `main` via PR #36 (`a181c18`) em 15/11/2026. 120/120 testes Maven verdes.

```markdown
### Descrição
Evoluir de forma retrocompatível o bloco `ATENDIMENTO` do endpoint `GET /api/v1/servicos/{servicoId}` (ADR-021) para suportar canais de atendimento (`F09`/`MVP-07`) e informações de horários e agendamento (`F10`/`MVP-08`):
1. Adicionar enum `CanalTipo` (`PRESENCIAL`, `DIGITAL`, `TELEFONICO`) e campos opcionais em `ItemPublicadoDto` (`canalTipo`, `horario`, `exigeAgendamento`, `contato`).
2. Criar `TelefoneValidador` para sanitizar números com DDD brasileiro e gerar URIs seguras `tel:+55...`.
3. Garantir parsing defensivo por campo em `ConteudoDetalheParser`.
4. Atualizar o seed `scripts/db/03-seed-cras-detalhes.sql` com canais reais do CRAS.

### Onde Mexer
- `backend/src/main/java/com/informaju/catalogo/dto/CanalTipo.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/service/TelefoneValidador.java` (novo)
- `backend/src/main/java/com/informaju/catalogo/dto/ItemPublicadoDto.java`
- `backend/src/main/java/com/informaju/catalogo/service/ConteudoDetalheParser.java`
- `scripts/db/03-seed-cras-detalhes.sql`
- Testes: `TelefoneValidadorTest.java`, `ConteudoDetalheParserTest.java`, `ServicoControllerTest.java`

### Critérios de Aceite
- [x] `CanalTipo` suporta `PRESENCIAL`, `DIGITAL`, `TELEFONICO` com parsing resiliente (fallback para `null`).
- [x] `TelefoneValidador` valida telefones brasileiros de 10 ou 11 dígitos, formata `(XX) XXXX-XXXX` e gera URI `tel:+55XXXXXXXXXXX` sem caracteres perigosos.
- [x] `ItemPublicadoDto` mantém construtores anteriores compatíveis.
- [x] `ConteudoDetalheParser` extrai os novos campos e normaliza canais sem quebrar itens legados.
- [x] Seed `03-seed-cras-detalhes.sql` atualizado com canais reais e confirmados do CRAS.
- [x] Todos os 87 testes anteriores continuam verdes somados aos novos testes da Onda 3 (total de 120 testes verdes).

### Como Testar Localmente
- `cd backend && mvn clean test`
```

---

## 2. [Onda 3 - Web] Implementar cards de canais, horários, links tel: e ausência conhecida (`O3-02` — Issue #34) — [CONCLUÍDA]

- **Labels sugeridas:** `onda-3`, `frontend-web`, `accessibility`, `mastigada`
- **Milestone:** `Onda 3 - Atendimento`
- **Status:** Concluída e integrada na `main` via PR #37 (`591efe3`) em 16/11/2026. 88/88 testes Vitest verdes em 21 arquivos e build de produção limpo.

```markdown
### Descrição
Evoluir a seção "Onde buscar atendimento?" na aplicação Web em React 19 para exibir cards estruturados de canais de atendimento (`F09`) com horários e forma de agendamento (`F10`):
1. Renderizar cards individuais com badges de modalidade (`Presencial`, `Telefone`, `Internet`).
2. Adicionar links diretos de chamada `href="tel:..."` com alvo >= 48px e acessibilidade para leitores de tela.
3. Exibir horários legíveis e badges de agendamento (`Ordem de chegada` vs `Exige agendamento prévio`).
4. Tornar a seção `<h2>Onde buscar atendimento?</h2>` permanente no DOM, exibindo cartão neutro `RN-05` quando vazia ou sem dados confirmados.

### Onde Mexer
- `frontend-web/src/types/service.ts`
- `frontend-web/src/utils/telefone.ts` (novo)
- `frontend-web/src/utils/telefone.test.ts` (novo)
- `frontend-web/src/components/detalhes/CardCanalAtendimento.tsx` (novo)
- `frontend-web/src/components/detalhes/CardCanalAtendimento.test.tsx` (novo)
- `frontend-web/src/components/detalhes/BlocosConteudo.tsx`
- `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`

### Critérios de Aceite
- [x] Canais telefônicos renderizam link `tel:` acessível com alvo >= 48px e anúncio amigável em leitores de tela.
- [x] Canais digitais renderizam link seguro com aviso `sr-only` ("abre em nova aba").
- [x] Badges de agendamento e horários atendem contraste WCAG AA.
- [x] Seção `Onde buscar atendimento?` sempre visível; se vazia, exibe cartão neutro `RN-05`.
- [x] Testes Vitest 100% verdes (88/88 testes em 21 arquivos) e build `tsc -b && vite build` limpo.

### Como Testar Localmente
- `cd frontend-web && npm test && npm run build`
```

---

## 3. [Onda 3 - Mobile] Implementar widgets de canais, discador nativo via url_launcher e A11y 50+ (`O3-03` — Issue #35) — [CONCLUÍDA]

- **Labels sugeridas:** `onda-3`, `mobile`, `accessibility`, `mastigada`
- **Milestone:** `Onda 3 - Atendimento`
- **Status:** Concluída e integrada na `main` via PR #38 (`fd1944f`) em 17/11/2026. 97/97 testes Flutter verdes e 0 issues no `flutter analyze`.

```markdown
### Descrição
Evoluir a tela de Detalhes Mobile em Flutter para exibir canais estruturados de atendimento (`F09`), acionamento direto do discador nativo via `url_launcher` com esquema `tel:` e sinalização de horários/agendamento (`F10`):
1. Estender modelos em `bloco_publicado.dart` com `CanalTipo` e campos de atendimento.
2. Atualizar `AbridorLinkExterno` para suportar URLs com esquema `tel:` e fallback com SnackBar acessível.
3. Criar widget `CardCanalAtendimento` com altura mínima de 56dp nos botões de ação e contraste WCAG AA.
4. Tornar a seção de atendimento permanente com `Semantics(header: true)` e cartão neutro `RN-05` quando ausente.

### Onde Mexer
- `mobile/lib/data/models/bloco_publicado.dart`
- `mobile/lib/core/services/abridor_link_externo.dart`
- `mobile/lib/core/services/telefone_validador.dart` (novo)
- `mobile/lib/ui/widgets/detalhes/card_canal_atendimento.dart` (novo)
- `mobile/lib/ui/widgets/detalhes/bloco_conteudo.dart`
- `mobile/lib/ui/screens/detalhes_servico_screen.dart`
- Testes: `card_canal_atendimento_test.dart`, `bloco_conteudo_test.dart`, `detalhes_servico_screen_test.dart`, `telefone_validador_test.dart`

### Critérios de Aceite
- [x] Canais telefônicos acionam o discador nativo via `url_launcher` (`LaunchMode.externalApplication`).
- [x] Canais digitais abrem no navegador do aparelho.
- [x] Botões com área de toque mínima de 56dp e sem `MergeSemantics` em torno de ações interativas.
- [x] Layout resiliente em 320dp com fonte a 200% (`meetsGuideline`).
- [x] `flutter analyze` com 0 issues e `flutter test` 100% verde (97/97 testes).

### Como Testar Localmente
- `cd mobile && flutter analyze && flutter test`
```

---

## 4. [Onda 3 - Qualidade] Validação ponta a ponta e matriz de conformidade (`O3-04`) — [CONCLUÍDA]

- **Labels sugeridas:** `onda-3`, `qa`, `accessibility`
- **Milestone:** `Onda 3 - Acessar o Atendimento`
- **Status:** Concluída e validada em 17/11/2026. Todas as 4 suítes verdes: Backend (120/120), Web (88/88), Mobile (97/97) e CI (9/9). Critérios `CT-O3-01` a `CT-O3-12` integralmente atendidos.

```markdown
### Descrição
Validar a integração ponta a ponta da Onda 3 em Backend, Web e Mobile, comprovando o atendimento dos critérios `CT-O3-01` a `CT-O3-12` sem dependência de IA.
```
