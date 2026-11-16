# Issue #34: Web — Cards de Canais, Horários, Links `tel:` e Ausência Conhecida (`O3-02`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar na aplicação Web (React 19 / TypeScript) os cards estruturados e acessíveis de canais de atendimento (`F09` / `MVP-07`) com horários, badges de agendamento (`F10` / `MVP-08`), links de chamada direta `href="tel:..."`, links para canais digitais seguros e a renderização permanente da seção "Onde buscar atendimento?" com cartão de ausência conhecida (`RN-05`), garantindo conformidade WCAG AA e ergonomia 50+.

**Architecture:** A aplicação Web consome os novos atributos opcionais do bloco `ATENDIMENTO` do contrato da Onda 3 (`CanalTipo`, `horario`, `exigeAgendamento`, `contato`), validando e sanitizando telefones com um utilitário puro defensivo (`telefone.ts`) que gera URIs `tel:+55...` seguras. A renderização é encapsulada no novo componente acessível `CardCanalAtendimento.tsx`, que organiza visual e semanticamente os canais por modalidade (`PRESENCIAL`, `TELEFONICO`, `DIGITAL`) com badges calmas de agendamento (`Ordem de chegada` vs `Exige agendamento prévio`). A seção `<h2>Onde buscar atendimento?</h2>` em `BlocosConteudo.tsx` torna-se permanente no DOM, exibindo o cartão neutro acolhedor de ausência conhecida quando vazia ou sem dados confirmados (`RN-05`).

**Tech Stack:** React 19, TypeScript, Vite, Tailwind CSS v4, Lucide React (`MapPin`, `Phone`, `Globe`, `Clock`, `Calendar`, `Users`, `CheckCircle2`, `Info`, `ExternalLink`), Vitest, React Testing Library, jsdom.

**Spec:**
- `docs/tasks/ISSUES-ONDA-3.md` (Issue #34 - `O3-02`)
- `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-3.md` (§3.2, §4, §6: `CT-O3-05` a `CT-O3-08`, `CT-O3-12`)
- `docs/design/HANDOFF-ONDA-3.md` (§2, §3, §4, §5)
- `docs/features/GUIA-FEATURE-05-CANAIS-E-LOCAIS-DE-ATENDIMENTO.md`
- `.agent/skills/acessibilidade-50-mais/SKILL.md`

---

## Global Constraints

- **Retrocompatibilidade estrita (ADR-021):** Novos campos em `ItemPublicado` (`canalTipo`, `horario`, `exigeAgendamento`, `contato`) são estritamente opcionais (`?` e `null`), preservando o parsing e renderização de serviços legados e testes das Ondas 1 e 2.
- **Rastreabilidade e Anti-Alucinação (RN-06):** Todo canal de atendimento deve resolver e apresentar suas fontes oficiais (`referenciaIds`), sem inventar telefones, endereços ou links.
- **Regra de Ausência Conhecida (RN-05):** A seção `<h2>Onde buscar atendimento?</h2>` passa a ser **sempre renderizada** no DOM; quando vazia ou `situacao === 'SEM_DADOS_CONFIRMADOS'`, exibe o cartão neutro padrão sem quebrar a tela.
- **Validação Defensiva de Telefones (CT-O3-03 / CT-O3-06):** Apenas números válidos de 10 dígitos (fixo) ou 11 dígitos (móvel) com DDD brasileiro geram link de chamada direta `<a href="tel:+55XXXXXXXXXXX">`; números malformados ou entradas com protocolos maliciosos (`javascript:`, `data:`) nunca geram links clicáveis e degradam graciosamente para texto comum.
- **Acessibilidade 50+ e WCAG AA:**
  - Alvos de toque $\ge 48\text{px}$ (`min-h-[48px]`) em botões de discagem e links externos.
  - Contraste de cores $\ge 4.5:1$ sobre fundos claros (texto `#1F2933` e `#084F4F` sobre `#FFFFFF` e `#E6F3F1`; alertas `#9A2F19` sobre `#FFF0EB`).
  - Semântica de cabeçalhos (`h3` para títulos dos canais) e ícones decorativos marcados com `aria-hidden="true"`.
  - Links digitais abrem em nova aba com `target="_blank" rel="noopener noreferrer"` e aviso acessível `sr-only` ("abre outro site em nova aba").
  - Resiliência visual em largura de `320px` e ampliação de fonte de até 200% sem estouro horizontal de tela.

---

## Review Focus

1. **Tentativa de injeção ou caracteres inválidos em canal telefônico (`contato: "javascript:alert(1)"` ou `"000-invalido"`):** O componente não pode gerar tag `<a>` com esquema `tel:` ou protocolo arbitrário; deve renderizar o texto como parágrafo neutro seguro (Task 1, Step 1; Task 2, Step 1).
2. **Item com `canalTipo` ausente ou desconhecido (`null` ou string não catalogada):** Não deve estourar erro de renderização nem quebrar a interface; deve exibir badge neutra e descrição legível (Task 2, Step 1).
3. **Badges de agendamento com valor `null` ou `undefined`:** O componente deve omitir a badge de agendamento silenciosamente, sem exibir `"undefined"` ou inventar que é ordem de chegada (Task 2, Step 1).
4. **Lista vazia ou ausência de bloco `ATENDIMENTO`:** A seção `<h2>Onde buscar atendimento?</h2>` deve permanecer montada exibindo o cartão neutro de ausência conhecida (`RN-05`), sem omitir o título da página nem gerar nós órfãos (Task 3, Step 1).
5. **Comportamento responsivo em viewport estreito (320px):** Os botões de ação e badges não podem ultrapassar as margens do card nem truncar palavras essenciais (Task 2, Step 1; Task 4, Step 1).

---

## File Structure

```text
frontend-web/src/
├── types/
│   ├── service.ts                         # [Modify] Adicionar CanalTipo e campos opcionais em ItemPublicado
│   └── service.test.ts                    # [Modify] Atualizar mocks com tipagem estrita da Onda 3
├── utils/
│   ├── telefone.ts                        # [Create] Validador, formatador e gerador de URI tel:+55
│   └── telefone.test.ts                   # [Create] Testes unitários do utilitário de telefonia
├── components/
│   └── detalhes/
│       ├── CardCanalAtendimento.tsx       # [Create] Card acessível para canais (Presencial, Telefone, Digital)
│       ├── CardCanalAtendimento.test.tsx  # [Create] Testes unitários dos cards e modalidades
│       ├── BlocosConteudo.tsx             # [Modify] Seção de atendimento permanente + CartaoAusencia
│       └── BlocosConteudo.test.tsx        # [Modify] Atualizar testes de ausência permanente e itens
└── pages/
    └── DetalheServicoPage.test.tsx        # [Verify] Garantir integração limpa com a página de detalhes
```

---

## Task Decomposition

### Task 1: [Web] Extensão de Tipos e Validador/Formatador Puro de Telefones (`service.ts`, `telefone.ts`)

**Files:**
- Modify: `frontend-web/src/types/service.ts:60-120`
- Create: `frontend-web/src/utils/telefone.ts`
- Test: `frontend-web/src/utils/telefone.test.ts`
- Test: `frontend-web/src/types/service.test.ts`

**Interfaces:**
- Consumes: nenhum utilitário externo (TypeScript puro e regex defensivo).
- Produces:
  - Em `service.ts`:
    - `export type CanalTipo = 'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO';`
    - Em `ItemPublicado`:
      - `canalTipo?: CanalTipo | null;`
      - `horario?: string | null;`
      - `exigeAgendamento?: boolean | null;`
      - `contato?: string | null;`
  - Em `telefone.ts`:
    - `export function apenasDigitos(telefone?: string | null): string`
    - `export function ehTelefoneValido(telefone?: string | null): boolean`
    - `export function formatarTelefone(telefone?: string | null): string`
    - `export function gerarUriTel(telefone?: string | null): string | null`

- [ ] **Step 1: Escrever testes unitários em `frontend-web/src/utils/telefone.test.ts`**

```typescript
import { describe, it, expect } from 'vitest';
import { apenasDigitos, ehTelefoneValido, formatarTelefone, gerarUriTel } from './telefone';

describe('telefone utils', () => {
  it('deve extrair apenas dígitos numéricos', () => {
    expect(apenasDigitos('(79) 3179-1450')).toBe('7931791450');
    expect(apenasDigitos('(79) 99876-5432')).toBe('79998765432');
    expect(apenasDigitos(null)).toBe('');
    expect(apenasDigitos(undefined)).toBe('');
  });

  it('deve validar telefones fixos (10 dígitos) e móveis (11 dígitos com 9) brasileiros', () => {
    expect(ehTelefoneValido('(79) 3179-1450')).toBe(true);
    expect(ehTelefoneValido('7931791450')).toBe(true);
    expect(ehTelefoneValido('(79) 99876-5432')).toBe(true);
    expect(ehTelefoneValido('79998765432')).toBe(true);

    // DDD inválido ou quantidade incorreta de dígitos
    expect(ehTelefoneValido('0031791450')).toBe(false);
    expect(ehTelefoneValido('793179145')).toBe(false); // 9 dígitos
    expect(ehTelefoneValido('793179145000')).toBe(false); // 12 dígitos
    expect(ehTelefoneValido('javascript:alert(1)')).toBe(false);
    expect(ehTelefoneValido(null)).toBe(false);
    expect(ehTelefoneValido('')).toBe(false);
  });

  it('deve formatar telefone no padrão canônico (XX) XXXX-XXXX ou (XX) 9XXXX-XXXX', () => {
    expect(formatarTelefone('7931791450')).toBe('(79) 3179-1450');
    expect(formatarTelefone('79998765432')).toBe('(79) 99876-5432');
    expect(formatarTelefone('texto qualquer')).toBe('texto qualquer');
    expect(formatarTelefone(null)).toBe('');
  });

  it('deve gerar URI segura tel:+55XXXXXXXXXXX somente para números válidos', () => {
    expect(gerarUriTel('(79) 3179-1450')).toBe('tel:+557931791450');
    expect(gerarUriTel('79998765432')).toBe('tel:+5579998765432');
    expect(gerarUriTel('invalido')).toBeNull();
    expect(gerarUriTel('javascript:void(0)')).toBeNull();
    expect(gerarUriTel(null)).toBeNull();
  });
});
```

- [ ] **Step 2: Executar testes para verificar falha**

Run: `cd frontend-web && npx vitest run src/utils/telefone.test.ts`
Expected: FAIL com módulo `telefone` não encontrado.

- [ ] **Step 3: Implementar `CanalTipo` em `service.ts` e utilitário `telefone.ts`**

1. Em `frontend-web/src/types/service.ts`:
   - Adicionar `export type CanalTipo = 'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO';`
   - Atualizar `interface ItemPublicado` com campos opcionais `canalTipo`, `horario`, `exigeAgendamento`, `contato`.
2. Em `frontend-web/src/utils/telefone.ts`:
   - Implementar expressões regulares compatíveis com `TelefoneValidador.java` do backend:
     - `PADRAO_FIXO = /^[1-9]{2}[2-5][0-9]{7}$/`
     - `PADRAO_MOVEL = /^[1-9]{2}9[0-9]{8}$/`
   - Implementar funções `apenasDigitos`, `ehTelefoneValido`, `formatarTelefone`, `gerarUriTel`.

- [ ] **Step 4: Executar testes para verificar passagem**

Run: `cd frontend-web && npx vitest run src/utils/telefone.test.ts src/types/service.test.ts`
Expected: PASS com 100% de testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/types/service.ts frontend-web/src/utils/telefone.ts frontend-web/src/utils/telefone.test.ts
git commit -m "feat(web): adicionar CanalTipo nos contratos e utilitario defensivo de telefonia"
```

---

### Task 2: [Web] Componente Acessível `CardCanalAtendimento` (`CardCanalAtendimento.tsx`)

**Files:**
- Create: `frontend-web/src/components/detalhes/CardCanalAtendimento.tsx`
- Test: `frontend-web/src/components/detalhes/CardCanalAtendimento.test.tsx`

**Interfaces:**
- Consumes:
  - `ItemPublicado`, `ReferenciaPublica` de `frontend-web/src/types/service.ts`
  - `sanitizarUrlOficial` de `frontend-web/src/utils/urlOficial.ts`
  - `formatarTelefone`, `gerarUriTel`, `ehTelefoneValido` de `frontend-web/src/utils/telefone.ts`
  - Ícones de `lucide-react`: `MapPin`, `Phone`, `Globe`, `Clock`, `Calendar`, `Users`, `CheckCircle2`, `Info`, `ExternalLink`
- Produces:
  - `export interface CardCanalAtendimentoProps { item: ItemPublicado; referencias?: ReferenciaPublica[]; }`
  - `export const CardCanalAtendimento: React.FC<CardCanalAtendimentoProps>`

- [ ] **Step 1: Escrever testes unitários em `CardCanalAtendimento.test.tsx`**

Criar `frontend-web/src/components/detalhes/CardCanalAtendimento.test.tsx`:
- Testar canal presencial (`canalTipo === 'PRESENCIAL'`):
  - Exibe badge `"Atendimento Presencial"`.
  - Exibe título (`item.texto`) em heading `h3`.
  - Exibe endereço/orientação de `item.contato`.
  - Exibe horário com ícone `Clock` quando presente.
  - Exibe badge `"Ordem de chegada (sem agendamento)"` quando `exigeAgendamento === false`.
- Testar canal telefônico (`canalTipo === 'TELEFONICO'`):
  - Exibe badge `"Atendimento por Telefone"`.
  - Exibe número formatado `(79) 3179-1450` com tipografia destacada.
  - Exibe link acessível `href="tel:+557931791450"` com altura mínima $\ge 48\text{px}$ e `aria-label="Ligar para o atendimento: (79) 3179-1450"`.
  - Quando telefone for inválido: não exibe link `<a>` de discagem e renderiza o texto puro.
- Testar canal digital (`canalTipo === 'DIGITAL'`):
  - Exibe badge `"Atendimento pela Internet"`.
  - Exibe link seguro para `item.urlOficial` com `target="_blank" rel="noopener noreferrer"`.
  - Contém texto `sr-only` ("abre outro site em nova aba") e ícone `ExternalLink`.
  - Exibe badge `"Exige agendamento prévio"` quando `exigeAgendamento === true`.
- Testar omissão de badge de agendamento quando `exigeAgendamento === null | undefined`.
- Testar alerta de confirmação quando `requerConfirmacaoOficial === true`.
- Testar resolução e exibição de fontes oficiais via `referenciaIds`.

- [ ] **Step 2: Executar testes para verificar falha**

Run: `cd frontend-web && npx vitest run src/components/detalhes/CardCanalAtendimento.test.tsx`
Expected: FAIL com componente `CardCanalAtendimento` inexistente.

- [ ] **Step 3: Implementar `CardCanalAtendimento.tsx`**

Implementar o componente com:
1. **Container semântico:** `<article className="p-6 bg-white border border-[#D7DEDC] rounded-[8px] space-y-4 shadow-sm">`.
2. **Badge de Modalidade:**
   - `PRESENCIAL`: Ícone `MapPin`, texto `"Atendimento Presencial"`, paleta `#E6F3F1` / `#084F4F` / `#0B6B6B`.
   - `TELEFONICO`: Ícone `Phone`, texto `"Atendimento por Telefone"`, paleta `#E6F3F1` / `#084F4F` / `#0B6B6B`.
   - `DIGITAL`: Ícone `Globe`, texto `"Atendimento pela Internet"`, paleta `#E6F3F1` / `#084F4F` / `#0B6B6B`.
   - Default: badge neutra `"Canal de Atendimento"`.
3. **Título do canal:** `<h3 className="text-xl font-bold text-[#1F2933]">{item.texto}</h3>`.
4. **Detalhe de contato:**
   - `TELEFONICO` com número válido: `<p className="text-2xl font-bold text-[#084F4F] tracking-wide">{formatarTelefone(item.contato)}</p>`.
   - Outros: `<p className="text-lg text-[#1F2933] leading-relaxed">{item.contato}</p>`.
5. **Horário:**
   - `<div className="flex items-center gap-2 text-base text-[#46534F]"><Clock className="w-5 h-5 shrink-0" aria-hidden="true" /><span>Horário: {item.horario}</span></div>`.
6. **Badge de Agendamento:**
   - `exigeAgendamento === false`: badge `"Ordem de chegada (sem agendamento)"` com ícone `CheckCircle2`, fundo `#E6F3F1`, texto `#084F4F`, borda `#0B6B6B`.
   - `exigeAgendamento === true`: badge `"Exige agendamento prévio"` com ícone `Calendar`, fundo `#FFF0EB`, texto `#9A2F19`, borda `#C4492E`.
   - `null` ou `undefined`: não renderiza badge.
7. **Confirmação oficial (`requerConfirmacaoOficial`):**
   - Caixa calma de alerta de confirmação no órgão antes de se deslocar.
8. **Botões de Ação Direta:**
   - `TELEFONICO` e `gerarUriTel(item.contato)` válido:
     `<a href={gerarUriTel(item.contato)!} className="inline-flex items-center justify-center gap-2 font-semibold text-lg min-h-[48px] px-6 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]" aria-label={`Ligar para o atendimento: ${formatarTelefone(item.contato)}`}>...</a>`.
   - `DIGITAL` e `sanitizarUrlOficial(item.urlOficial)` válido:
     `<a href={urlValida} target="_blank" rel="noopener noreferrer" className="inline-flex items-center justify-center gap-2 font-semibold text-lg min-h-[48px] px-6 py-3 rounded-[6px] bg-[#0B6B6B] hover:bg-[#084F4F] text-white transition-colors focus:outline-none focus:ring-3 focus:ring-[#084F4F]">...</a>`.
9. **Fontes resolvidas:**
   - Exibir `Fonte: ...` com lista de nomes de referências.

- [ ] **Step 4: Executar testes para verificar passagem**

Run: `cd frontend-web && npx vitest run src/components/detalhes/CardCanalAtendimento.test.tsx`
Expected: PASS com 100% de testes verdes.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/detalhes/CardCanalAtendimento.tsx frontend-web/src/components/detalhes/CardCanalAtendimento.test.tsx
git commit -m "feat(web): criar componente CardCanalAtendimento com badges, links tel: e acessibilidade 50+"
```

---

### Task 3: [Web] Seção Permanente de Atendimento e Ausência Conhecida em `BlocosConteudo` (`BlocosConteudo.tsx`)

**Files:**
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.tsx:140-200`
- Modify: `frontend-web/src/components/detalhes/BlocosConteudo.test.tsx`

**Interfaces:**
- Consumes:
  - `CardCanalAtendimento` de `./CardCanalAtendimento`
  - `CartaoAusencia` existente
- Produces:
  - Renderização garantida e permanente de `<h2>Onde buscar atendimento?</h2>` com cards ou cartão neutro `RN-05`.

- [ ] **Step 1: Atualizar testes em `BlocosConteudo.test.tsx`**

1. Alterar o teste da linha 187 (`deve exibir cartões neutros de ausência conhecida (RN-05)...`):
   - Remover a asserção antiga de que `Onde buscar atendimento?` era omitido.
   - Assertar que o heading `<h2>Onde buscar atendimento?</h2>` **está presente** no documento.
   - Assertar que o texto do cartão neutro está presente: `"Canais de atendimento não detalhados pela fonte"` e `"A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço."`.
2. Adicionar teste:
   - Bloco `ATENDIMENTO` com múltiplos canais (presencial, telefônico, digital) renderiza a lista de `CardCanalAtendimento` ordenados por `ordem`.
3. Adicionar teste:
   - Bloco `ATENDIMENTO` com `situacao: 'SEM_DADOS_CONFIRMADOS'` e itens vazios renderiza o cartão neutro de ausência.

- [ ] **Step 2: Executar testes para verificar falha**

Run: `cd frontend-web && npx vitest run src/components/detalhes/BlocosConteudo.test.tsx`
Expected: FAIL porque a seção ainda é condicional em `BlocosConteudo.tsx`.

- [ ] **Step 3: Modificar `BlocosConteudo.tsx`**

1. Importar `CardCanalAtendimento`.
2. Definir a condição de itens confirmados de atendimento:
   ```typescript
   const blocoAtendimento = blocos.find((b) => b.tipo === 'ATENDIMENTO');
   const temItensAtendimento =
     blocoAtendimento &&
     blocoAtendimento.situacao !== 'SEM_DADOS_CONFIRMADOS' &&
     blocoAtendimento.itens.length > 0;
   ```
3. Tornar a seção permanente:
   ```tsx
   {/* Seção "Onde buscar atendimento?" - sempre presente (Onda 3 / RN-05) */}
   <section className="py-6 border-t border-[#D7DEDC]">
     <h2 className="text-2xl font-semibold text-[#1F2933] mb-4">Onde buscar atendimento?</h2>
     {temItensAtendimento ? (
       <div className="space-y-6">
         {ordenarItens(blocoAtendimento.itens).map((item) => (
           <CardCanalAtendimento key={item.itemId} item={item} referencias={referencias} />
         ))}
       </div>
     ) : (
       <CartaoAusencia
         titulo="Canais de atendimento não detalhados pela fonte"
         mensagem="A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço. Recomendamos consultar as fontes oficiais abaixo ou os canais centrais do órgão antes de se deslocar."
       />
     )}
   </section>
   ```

- [ ] **Step 4: Executar testes para verificar passagem**

Run: `cd frontend-web && npx vitest run src/components/detalhes/BlocosConteudo.test.tsx`
Expected: PASS com todos os testes passando.

- [ ] **Step 5: Commit**

```bash
git add frontend-web/src/components/detalhes/BlocosConteudo.tsx frontend-web/src/components/detalhes/BlocosConteudo.test.tsx
git commit -m "feat(web): tornar secao de atendimento permanente com cards estruturados e cartao neutro RN-05"
```

---

### Task 4: [Web] Verificação de Integração, Build de Produção e Matriz de Conformidade (`CT-O3-05` a `CT-O3-08`)

**Files:**
- Test: `frontend-web/src/pages/DetalheServicoPage.test.tsx`
- Test: `frontend-web/src/App.test.tsx`
- Verify: Todas as suítes de teste e compilação de produção

**Steps:**
- [ ] **Step 1: Atualizar mocks de teste se necessário em `DetalheServicoPage.test.tsx` e `App.test.tsx`**

Verificar se os mocks de `detalhe` em `DetalheServicoPage.test.tsx` e `App.test.tsx` renderizam com sucesso com os novos tipos da Onda 3 e se a seção "Onde buscar atendimento?" é renderizada sem causar conflito de nós ou quebras.

- [ ] **Step 2: Executar toda a suíte de testes do Frontend Web**

Run: `cd frontend-web && npm test -- --run`
Expected: PASS em 100% dos arquivos de teste (esperado $\ge 20$ test files e $\ge 85$ testes verdes).

- [ ] **Step 3: Executar build de produção TypeScript + Vite**

Run: `cd frontend-web && npm run build`
Expected: `tsc -b && vite build` finalizado com código 0 e sem warnings de tipagem.

- [ ] **Step 4: Commit**

```bash
git add frontend-web/src/
git commit -m "chore(web): verificar integridade ponta a ponta e matriz de conformidade da Onda 3"
```

---

## Self-Review Checklist

1. **Spec Coverage:**
   - `CT-O3-05`: Seção sempre exibida com cartão neutro `RN-05` quando vazia $\rightarrow$ Coberto na **Task 3**.
   - `CT-O3-06`: Canais telefônicos com link acessível `href="tel:..."`, alvo $\ge 48\text{px}$ e leitor de tela anunciando "Ligar para..." $\rightarrow$ Coberto na **Task 1** e **Task 2**.
   - `CT-O3-07`: Canais digitais com link seguro, ícone externo e aviso acessível `sr-only` $\rightarrow$ Coberto na **Task 2**.
   - `CT-O3-08`: Horários e badges de agendamento (`Ordem de chegada` vs `Exige agendamento prévio`) com contraste WCAG AA $\rightarrow$ Coberto na **Task 2**.
   - `CT-O3-12`: Layout do bloco de atendimento em Web sem quebras visuais em telas de 320dp com fonte ampliada a 200% $\rightarrow$ Coberto na **Task 2** e **Task 4**.
2. **Review Focus:**
   - Telefone malformado ou com injeção não gera `tel:` $\rightarrow$ Coberto na Task 1 e Task 2.
   - `canalTipo` nulo degrada com elegância $\rightarrow$ Coberto na Task 2.
   - `exigeAgendamento` nulo omite a badge $\rightarrow$ Coberto na Task 2.
   - Seção permanente em lista vazia com cartão neutro $\rightarrow$ Coberto na Task 3.
   - Layout responsivo $\ge 48\text{px}$ e flex wrap $\rightarrow$ Coberto na Task 2.
3. **Type Consistency:**
   - `CanalTipo`: `'PRESENCIAL' | 'DIGITAL' | 'TELEFONICO'`.
   - `ItemPublicado`: `canalTipo`, `horario`, `exigeAgendamento`, `contato`.
   - `CardCanalAtendimentoProps`: `item: ItemPublicado; referencias?: ReferenciaPublica[];`.
4. **Proportion:**
   - Plano enxuto, direto e acionável com TDD em 4 tarefas incrementais e commits frequentes.
