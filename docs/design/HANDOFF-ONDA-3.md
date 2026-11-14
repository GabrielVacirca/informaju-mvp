# Handoff de Design e Acessibilidade 50+ — Onda 3 (Acessar o Atendimento)

**Versão:** 0.1.0  
**Status:** Aprovado para implementação da Onda 3 (Release 2: `F09` e `F10`)  
**Data:** 13/11/2026  
**Público-alvo primário:** Pessoas com 50 anos ou mais (Dona Irene, 72 anos; Seu Adamastor Pinéu, 65 anos) e familiares cuidadores em Aracaju/SE.  
**Normas e Diretrizes:** WCAG 2.1 nível AA, Acesso v1.1.0, e diretrizes da skill `acessibilidade-50-mais`.

---

## 1. Visão Geral da Interface de Atendimento

Na Onda 3, a seção **"Onde buscar atendimento?"** da tela de Detalhes do Serviço deixa de ser uma simples lista de textos genéricos e passa a ser uma área rica, estruturada e calma, permitindo que a pessoa 50+ entenda imediatamente:
1. **Qual é o canal:** se é um local físico (posto de atendimento/CRAS), canal digital (portal web/app) ou central de voz (telefone).
2. **Como funciona o atendimento:** se é por ordem de chegada ou se precisa agendar antes.
3. **Qual é o horário:** dias da semana e horários exatos de funcionamento.
4. **Como agir:** botão de discagem direta (`tel:`) ou link seguro para o portal oficial (`https:`).

---

## 2. Especificação dos Cards de Canal de Atendimento

Cada item do bloco `ATENDIMENTO` é renderizado como um cartão acolhedor individual com borda suave, fundo neutro e espaçamento generoso.

### 2.1 Canais por Modalidade

#### A. Canal Presencial (`PRESENCIAL`)
- **Ícone:** `StoreMallDirectory` / `MapPin` (24x24, cor `#084F4F`, `aria-hidden="true"`).
- **Badge de Modalidade:** Fundo `#E6F3F1`, texto `#084F4F`, borda `#0B6B6B` — `"Atendimento Presencial"`.
- **Título do Local:** Tipografia `Source Sans 3`, 20px / 1.25rem (Web) ou 20sp (Mobile), negrito `#1F2933`.
- **Endereço / Localização:** Texto legível 18px / 1.125rem (Web) ou 18sp (Mobile), cor `#1F2933`, entrelinha relaxada (1.5).
- **Horário de Funcionamento:** Ícone de relógio `AccessTime` + texto em destaque (ex.: `"Segunda a sexta-feira, das 07h às 16h"`), 16px/16sp `#46534F`.
- **Ação:** Botão opcional de copiar endereço ou orientação calma para consultar mapa/transporte.

#### B. Canal Telefônico (`TELEFONICO`)
- **Ícone:** `Phone` / `Call` (24x24, cor `#084F4F`, `aria-hidden="true"`).
- **Badge de Modalidade:** Fundo `#E6F3F1`, texto `#084F4F`, borda `#0B6B6B` — `"Atendimento por Telefone"`.
- **Número Formatado:** Tipografia destacada 22px / 22sp, peso 700, cor `#084F4F` (ex.: `(79) 3179-1450`).
- **Horário do Atendimento Telefônico:** Exibição clara dos dias e horários de ligação.
- **Botão de Ação Direta:**
  - Web: `<a href="tel:+557931791450">` estilizado como botão com altura mínima `48px`, padding generoso, foco destacado `#084F4F` e `aria-label="Ligar para o atendimento: (79) 3179-1450"`.
  - Mobile: Botão com altura mínima `56dp`, acionando o discador nativo via `url_launcher` (`LaunchMode.externalApplication`).

#### C. Canal Digital (`DIGITAL`)
- **Ícone:** `Language` / `Globe` (24x24, cor `#084F4F`, `aria-hidden="true"`).
- **Badge de Modalidade:** Fundo `#E6F3F1`, texto `#084F4F`, borda `#0B6B6B` — `"Atendimento pela Internet"`.
- **Descrição do Canal:** Nome e propósito do serviço digital (ex.: `"Portal Oficial de Serviços SEMFAS"`).
- **Disponibilidade:** Exibição amigável (ex.: `"Disponível 24 horas pela internet"`).
- **Botão de Ação Direta:**
  - Link externo com altura mínima `48px`/`56dp`, ícone `ExternalLink` e texto acessível: `Consultar portal oficial (abre em nova aba)`.

---

## 3. Badges de Agendamento e Forma de Atendimento (F10 / MVP-08)

Para evitar que a pessoa idosa se desloque sem necessidade ou perca a viagem, a forma de agendamento é explicitada por badges calmas que não dependem exclusivamente da cor:

| Situação | Badge Visual | Cores (Fundo / Texto / Borda) | Ícone |
|---|---|---|:---:|
| **Ordem de chegada** (`exigeAgendamento: false`) | `Ordem de chegada (sem agendamento)` | `#E6F3F1` / `#084F4F` / `#0B6B6B` | `PeopleAltOutlined` / `CheckCircleOutline` |
| **Exige agendamento prévio** (`exigeAgendamento: true`) | `Exige agendamento prévio` | `#FFF0EB` / `#9A2F19` / `#C4492E` | `CalendarTodayOutlined` / `InfoOutlined` |
| **Não informado na fonte** (`exigeAgendamento: null`) | *Omitir badge; exibir orientação de confirmação* | — | — |

---

## 4. Regra de Ausência Conhecida (RN-05)

Quando o serviço não possuir canais publicados ou quando `situacao === 'SEM_DADOS_CONFIRMADOS'`:
- O título `<h2>Onde buscar atendimento?</h2>` permanece visível no DOM e na árvore de acessibilidade (`Semantics(header: true)`).
- É renderizado o **Cartão Neutro de Ausência Conhecida**:
  - **Fundo:** `#F0F3F2` (superfície neutra).
  - **Borda lateral:** 4px sólida em `#7B8985` (sem `IntrinsicHeight`).
  - **Título:** `"Canais de atendimento não detalhados pela fonte"` (peso 600, `#1F2933`).
  - **Mensagem:** *"A fonte oficial não listou endereços, telefones ou canais digitais específicos para este serviço. Recomendamos consultar as fontes oficiais abaixo ou os canais centrais do órgão antes de se deslocar."*

---

## 5. Diretrizes de Ergonomia e Acessibilidade 50+

1. **Alvos de Toque:**
   - Botões de discagem (`tel:`) e links externos com altura mínima de **48px na Web** e **56dp no Mobile**.
   - Espaçamento vertical mínimo de **12px / 12dp** entre botões consecutivos.
2. **Contraste de Cores:**
   - Todos os textos sobre fundo claro garantem taxa de contraste $\ge 4.5:1$ (ex.: `#084F4F` e `#1F2933` sobre `#FFFFFF` e `#E6F3F1`).
   - Alertas e bordas de agendamento utilizam `#9A2F19` e `#C4492E` sobre `#FFF0EB`, alcançando contraste $> 7:1$.
3. **Resiliência a Zoom e Telas Pequenas:**
   - Testado em viewport de **320dp de largura**.
   - Textos suportam ampliação de até **200% (`TextScaler.linear(2.0)`)** sem truncamento, elipses silenciosas ou sobreposição de botões.
4. **Semântica e Leitores de Tela (TalkBack / VoiceOver / NVDA):**
   - Cabeçalhos de canal marcados semanticamente como `h3` na Web e `Semantics(header: true)` no Mobile.
   - Links telefônicos com anúncio explicativo: `"Ligar para o atendimento: (79) 3179-1450"`.
   - Links externos com aviso: `"Abre o portal oficial em outra página"`.
   - **Proibição estrita:** nunca encapsular cards contendo botões interativos em `MergeSemantics`.
