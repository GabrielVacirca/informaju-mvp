# Handoff de UI/UX — InformAju, Onda 2 (Preparar e Agir / Release 1)

**Versão:** 0.1.1  
**Data:** 10/11/2026  
**Status:** especificação visual e textual da Onda 2 baseada nos tokens Acesso v1.1.0 e auditoria a11y 50+; aprovada por Gabriel Vacirca em 10/11/2026 para execução das Issues #22 a #25  
**Base:** `InformAju_Roadmap_do_Produto_v1.0.pdf` (Release 1: `F05`, `F06`, `F13`), `docs/design/HANDOFF-ONDA-1.md` (v1.1.0), `.agent/skills/acessibilidade-50-mais/SKILL.md` e `docs/development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md` (v0.1.1).

---

## 1. Diretriz Visual e Reuso da Identidade Acesso v1.1.0

A Onda 2 **não altera** a identidade visual, a paleta de cores nem a hierarquia tipográfica aprovadas na Onda 1 (`tokens-onda-1.json`), acrescentando apenas tokens derivados de alto contraste para texto/ícones de atenção onde o coral decorativo (`#FF7A5C`, contraste ~2.31:1 sobre `#FFF0EB`) não atinge 4.5:1:

| Token / Papel | Valor | Uso na Onda 2 |
|---|---|---|
| Teal principal (`primaryTeal`) | `#0B6B6B` | Ações primárias, marcadores numerados de etapa e borda de destaque do botão de compartilhamento. |
| Teal escuro (`primaryDark`) | `#084F4F` | Foco de teclado (`3px/3dp`), hover, texto/ícone de badge `Recomendação` (8.24:1) e links por item (9.38:1). |
| Teal suave (`primarySoft` / `badgeBackground`) | `#E6F3F1` | Fundo de badge `Recomendação`, botão secundário *"Compartilhar orientação"* e área de fontes oficiais. |
| Superfície neutra (`neutralSurface`) | `#F0F3F2` | Fundo de badge `Observação` e cartão de *"sem dados confirmados"* (ausência conhecida). |
| Fundo alerta (`alertBackground`) | `#FFF0EB` | Fundo de badge `Obrigatório` e cartão de etapa sujeita à confirmação oficial. |
| Coral decorativo (`coral`) | `#FF7A5C` | **Exclusivamente** barra lateral decorativa de 4px/4dp; **proibido** usar `#FF7A5C` como cor de texto, ícone ou borda isolada sem outro contorno de contraste >= 3:1. |
| Atenção alto contraste (`alertForeground` / `alertOutline`) | `#9A2F19` / `#C4492E` | Texto e ícone em badge `Obrigatório` e aviso de confirmação oficial (~6.7:1 sobre `#FFF0EB` e ~7.5:1 sobre `#FFFFFF`); borda de contorno `#C4492E` (~4.9:1 sobre `#FFFFFF`). |
| Texto principal (`textDark`) | `#1F2933` | Textos de itens, badges e cartões (contraste > 10:1 sobre `#FFFFFF`/`#F7FAF9`). |
| Texto secundário (`textSecondary`) | `#46534F` | Linha *"Fonte: ..."* abaixo de cada item e textos de apoio (`line-height` / `height` >= 1.5). |
| Divisória (`divider`) / Borda (`fieldBorder`) | `#D7DEDC` / `#7B8985` | Contorno de cards de ausência e separação entre itens (`#7B8985` para bordas funcionais com >= 3.6:1). |

**Regras inegociáveis de acessibilidade 50+:**
- Nenhuma informação de estado ou natureza (`Obrigatório`, `Recomendação`, `Confirme no canal oficial`) pode depender **apenas de cor**: usar sempre **ícone + rótulo textual explícito** (ícones decorativos dentro de badges/botões com `aria-hidden="true"` / `ExcludeSemantics` para não duplicar leitura).
- **Estrutura semântica de cabeçalhos e foco:** Web usa `<h2>` / `<h3>` reais; Mobile usa `Semantics(header: true)` no título do serviço (`detalhe.nome`), nos títulos de seção e em *"Fontes oficiais consultadas"*.
- **Regra crítica contra `MergeSemantics` excessivo:** nunca envolver texto do item e botão *"Conferir fonte deste item"* no mesmo `MergeSemantics`, para não engolir o nó interativo do botão em TalkBack/VoiceOver.
- Todos os botões e links clicáveis novos (*"Compartilhar orientação"*, *"Conferir fonte deste item"*) devem ter área mínima de **48 × 48 px** na Web e **48 × 48 dp** no Mobile (`ConstrainedBox(minHeight: 48)` e `MaterialTapTargetSize.padded`).
- Nenhuma caixa de texto, card ou badge pode ter altura fixa (`height:` fixo proibido) nem usar `IntrinsicHeight` com conteúdo expansível (preferir `ClipRRect` + `Stack`/`Positioned` para barras laterais no Flutter), garantindo reflow limpo em **320 px/dp com fonte em 200%**.
- Corrigir em `mobile/lib/core/theme.dart` o `ElevatedButtonThemeData.minimumSize` de `Size(double.infinity, 56)` para `Size(48, 56)` (esticando botões via `Column(crossAxisAlignment: CrossAxisAlignment.stretch)` ou `SizedBox(width: double.infinity)`) e configurar borda/tinta de `WidgetState.focused` em `#084F4F`.

---

## 2. Componentes da Onda 2 na Tela de Detalhes

### 2.1 Ação de Compartilhar Orientação (F13 / MVP-06)

- **Posicionamento:** em fluxo linear **abaixo do cabeçalho do serviço (`h1` / órgão / aplicabilidade)** e antes dos blocos de conteúdo (nunca `FloatingActionButton`, nunca na barra superior antes do `h1`, nem na mesma `Row` do botão *"← Voltar aos resultados"*). No Mobile, renderizado em largura total (`SizedBox(width: double.infinity)`) com `FocusNode` próprio no `State` (descartado em `dispose()`) para restaurar foco visível ao fechar o share sheet do sistema.
- **Rótulo visível e acessível:**
  - Texto do botão: **`Compartilhar orientação`** (Web e Mobile), acompanhado de ícone decorativo de compartilhamento (`Share2` no Lucide com `aria-hidden="true"` / `Icons.share_outlined` sem `semanticLabel`).
  - `aria-label` (Web) / `Semantics(hint: 'Envia o resumo deste serviço para outros aplicativos')` (Mobile — mantendo o texto visível **`Compartilhar orientação`** como prefixo/rótulo principal para cumprir WCAG 2.5.3 Label in Name).
  - Estilo: botão secundário destacado com fundo `#E6F3F1`, texto `#084F4F` (8.24:1), borda `#0B6B6B` 1.5px, altura mínima `48px`/`56dp` e largura flexível. Proteger contra duplo clique durante envio (`isSharing` / `_compartilhando`).
- **Comportamento e Feedback:**
  - **Web:**
    1. Chamar `navigator.share({ title, text, url })` **sem nenhum `await` prévio** (preserva a ativação do gesto do usuário). Quando `url` for passado ao `navigator.share`, omitir a URL duplicada do final de `text`.
       - Se o usuário cancelar no sistema (`AbortError`), encerrar silenciosamente sem erro.
       - Se falhar ou não existir `navigator.share`, acionar fallback para Clipboard em `try/catch` próprio.
    2. Fallback: copiar o texto completo via `navigator.clipboard?.writeText(texto)`.
    3. Anunciar em região `<div role="status" aria-live="polite">` **montada permanentemente no DOM** (atualizar somente o texto interno):  
       `Orientação copiada. Agora você pode colar no WhatsApp ou onde preferir.`
    4. Se até o Clipboard estiver indisponível no navegador: exibir mensagem acolhedora sem jargão:  
       `Não foi possível compartilhar automaticamente neste aparelho. Você pode copiar o endereço desta página na barra do navegador.`
  - **Mobile:**
    1. Acionar o compartilhamento nativo (`SharePlus.instance.share(...)` passando `sharePositionOrigin` calculado pelo `RenderBox` para compatibilidade iPad).
    2. Se o usuário fechar/cancelar o menu nativo (`ShareResultStatus.dismissed`), **não** acionar cópia nem erro.
    3. Somente se o compartilhamento nativo estiver indisponível (`ShareResultStatus.unavailable`) ou falhar, executar fallback automático para `Clipboard.setData` e exibir `SnackBar` acessível (`hideCurrentSnackBar()`, duração `6s`, texto >= `16sp`, botão `Fechar`):  
       `Orientação copiada para você enviar a quem precisar.`

#### Template Canônico do Texto Compartilhado (Web e Mobile)

```text
InformAju — Orientação sobre serviço público

Serviço: Atendimento Social no CRAS
Órgão: Secretaria Municipal da Assistência Social (SEMFAS)

Resumo: O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais do município...

Fonte oficial: Portal da Assistência Social de Aracaju
Link oficial: https://www.aracaju.se.gov.br/assistenciasocial

Ver mais detalhes no InformAju:
https://[dominio-web]/servicos/srv-cras-aracaju-01

Nota: Orientação informativa baseada em fonte oficial. Confirme horários e condições no canal oficial antes de comparecer.
```

> **Regras de conteúdo do texto compartilhado:**
> - **Resumo:** derivado de `detalhe.explicacao` truncado em fronteira de palavra até ~220 caracteres + `…`.
> - **URL oficial:** usar a primeira referência com `url` HTTP/HTTPS válida (sem credenciais); se não houver, omitir `Link oficial:` e incluir `Consulte pelo nome da fonte junto ao órgão responsável.`
> - **Falha ADR-017:** se alguma referência vinculada tiver `ULTIMA_TENTATIVA_FALHOU`, incluir a linha identificando as fontes afetadas: `Atenção: não foi possível confirmar atualizações recentes em [nome(s) da(s) fonte(s)]; orientação publicada em DD/MM/AAAA.`
> - **URL InformAju no Mobile:** usar `--dart-define=INFORMAJU_WEB_ORIGIN=...` (omitir a linha caso não haja origem pública válida configurada, proibindo `localhost` ou `10.0.2.2`).
> - **Nunca** incluir termo digitado na busca, dados pessoais, IDs internos de sessão ou informações não publicadas (RN-10).

---

### 2.2 Bloco "O que levar?" — Documentos e Requisitos (F05 / MVP-04)

#### A. Badge de Natureza do Item

Exibido em coluna vertical **acima** do `item.texto` (nunca espremido na mesma linha horizontal do texto em `320dp` a `200%`), com `Row(mainAxisSize: MainAxisSize.min)` + `Flexible(child: Text(...))` sem `maxLines: 1` nem altura fixa. No Mobile, **remover o marcador genérico `Icons.check_circle_outline`** dos itens de documentos (usando marcador neutro `Icons.description_outlined` ou espaçamento limpo quando `natureza == null`) para não dar falsa aparência de obrigatório a itens opcionais:

| `natureza` | Rótulo visível | Ícone (decorativo) | Visual acessível (Fundo / Borda / Texto+Ícone) |
|---|---|---|---|
| `OBRIGATORIO` | `Obrigatório` | `CheckCircle2` / `Icons.assignment_late_outlined` | Fundo `#FFF0EB`, borda `#C4492E`, texto+ícone `#9A2F19` (~6.7:1) |
| `RECOMENDACAO` | `Recomendação` | `Lightbulb` / `Icons.lightbulb_outline` | Fundo `#E6F3F1`, borda `#0B6B6B`, texto+ícone `#084F4F` (8.24:1) |
| `OBSERVACAO` | `Observação` | `Info` / `Icons.info_outline` | Fundo `#F0F3F2`, borda `#7B8985`, texto+ícone `#1F2933` (12.5:1) |
| `null` | *(sem badge)* | — | Renderiza apenas o texto do item e sua fonte, sem inventar categoria |

> Badges são metadados somente-leitura: não recebem `role="button"` nem `Semantics(button: true)`.

#### B. Vínculo com a Fonte Oficial por Item

Logo abaixo do texto do item (tanto em Documentos quanto em Etapas), como nó irmão separado fora de qualquer `MergeSemantics`:
- **Texto de procedência (`>= 16px` / `16sp` mínimo — regra `SKILL.md`):** `Fonte: Portal da Assistência Social de Aracaju` (cor `#46534F`, `height >= 1.5`). Desduplicar referências válidas por `referenciaId`; caso `referenciaIds` esteja vazio ou não resolva nenhuma referência, exibir `Fonte: consulte as fontes oficiais do serviço abaixo` (nunca assumir `referencias[0]` por proximidade).
- **Link específico do item (`urlOficial` HTTP/HTTPS válida):** botão/link em linha própria abaixo do texto, com alvo mínimo `48 × 48 px/dp`, espaçamento vertical `>= 8px/8dp` entre links vizinhos e texto em `#084F4F` (9.38:1):
  - Rótulo único e descritivo mantendo o texto visível como prefixo (WCAG 2.4.4 e 2.5.3): `Consultar fonte: ${nomeFonte}` (ou `Conferir fonte deste item`), complementado na Web com contexto do item e aviso *(abre outro site em nova aba)* **dentro** da tag `<a>` via `sr-only`.
  - Na Web: `target="_blank" rel="noopener noreferrer"`.
  - No Mobile: `Semantics(hint: 'Abre no navegador do aparelho')` + abertura externa real (`url_launcher`) com `SnackBar` acolhedor caso falhe.

#### C. Estado Explícito de Ausência Conhecida (RN-05)

Quando `DOCUMENTOS_REQUISITOS` não existir em `blocos` OU tiver `situacao === 'SEM_DADOS_CONFIRMADOS'` (com `itens` vazio):
- Manter o título da seção com semântica de cabeçalho (**`O que levar?`** na Web / **`O que levar (Documentos necessários)`** no Mobile) para que leitores de tela confirmem que a seção foi verificada.
- Exibir cartão neutro (`#F0F3F2`, contorno `#7B8985` >= 3.6:1 com barra lateral `4px/4dp`, ícone `Info` em `#084F4F`, texto `#1F2933` `>= 16px/16sp` com `1.5` entrelinha, `liveRegion: false`):
  > **Documentos e requisitos não confirmados pela fonte**  
  > A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento. Confirme no canal oficial do órgão antes de se deslocar.

---

### 2.3 Bloco "Como buscar atendimento?" — Etapas e Próximos Passos (F06 / MVP-05)

1. **Sequência numerada preservada:** mantém `<ol>` semântico (`list-outside`) na Web e marcadores em pílula (`BorderRadius.circular(999)` no lugar de `BoxShape.circle`, para não inflar verticalmente em números de 2 dígitos a 200%) com `#0B6B6B` e `item.ordem` no Mobile (`ConstrainedBox(minWidth: 32, minHeight: 32)`). Agrupar `'Etapa ${item.ordem}:'` + texto da etapa mantendo o botão de link fora de qualquer `MergeSemantics`.
2. **Sinalização de Confirmação no Canal Oficial (`item.requerConfirmacaoOficial === true` — exibida em etapas e também em documentos caso sinalizado):**
   - Exibir caixa informativa de confirmação **visualmente distinta do alerta ADR-017** (fundo `#E6F3F1`, contorno `#0B6B6B` + barra lateral `#084F4F` via `ClipRRect` + `Stack`/`Positioned` no Mobile, **sem `IntrinsicHeight`** e **sem `liveRegion: true`**, ícone `Info` / `Icons.event_available_outlined` em `#084F4F`, texto `#1F2933` >= `16px/16sp`):
     > **Confirme antes de seguir:** esta orientação depende de confirmação direta no canal oficial do órgão (ex.: disponibilidade, horário ou agendamento).
3. **Vínculo com o serviço e a fonte por etapa:** exibir a linha `Fonte: [nome(s) da referência]` (`>= 16px/16sp`) e o link acessível único quando `urlOficial` for válida.
4. **Estado Explícito de Ausência Conhecida:** quando `ETAPAS` estiver ausente ou com `situacao === 'SEM_DADOS_CONFIRMADOS'`, manter o título da seção (`Semantics(header: true)`) e exibir cartão neutro (`liveRegion: false`):
   > **Passo a passo não detalhado pela fonte**  
   > A fonte oficial não detalhou etapas passo a passo para este serviço. Consulte os canais oficiais abaixo para receber orientação antes de ir.

---

## 3. Fluxo de Navegação Web por Rota Estável (F13 / MVP-06)

| Origem do acesso | URL | Comportamento e retorno |
|---|---|---|
| Veio da tela de busca na mesma sessão | `/servicos/{servicoId}` (via `pushState`) | Botão *"← Voltar aos resultados"* restaura `/` com termo, página, lista de resultados e foco no card de origem (limpando `ultimoCardFocadoRef` após focar). |
| Abriu link compartilhado diretamente (ou F5) | `/servicos/{servicoId}` (ignora `?utm_...`/`?fbclid=`) | Botão exibe *"← Ir para a busca de serviços"* e navega via `pushState` para `/` com foco conduzido ao campo de busca (`#ir-search-web`). |
| ID inválido, `/servicos/` vazio ou rota desconhecida | `/servicos/invalido`, `/outro` | Exibe tela acolhedora *"Este serviço não está disponível para consulta"* (sem vazar estados internos e sem disparar 400 na API) com botão *"Ir para a busca de serviços"*. |

---

## 4. Checklist de Acessibilidade e Validação da Onda 2

- [ ] Contraste WCAG AA (>= 4.5:1 em texto e >= 3:1 em bordas/ícones) validado nos badges (`#FFF0EB` + `#9A2F19`, `#E6F3F1` + `#084F4F`, `#F0F3F2` + `#1F2933`) e na caixa de confirmação oficial (`#E6F3F1` + `#084F4F` / `#1F2933`, distinta do alerta ADR-017).
- [ ] Fonte mínima >= `16px/16sp` em textos informativos (incluindo linha `Fonte: ...` e `SnackBar`), e alvos táteis >= `48 × 48 px/dp` com espaçamento >= `8px/8dp` entre links vizinhos.
- [ ] Nenhum bloqueio por altura fixa nem uso de `IntrinsicHeight` em larguras de `320 px/dp` com fonte em `200%`.
- [ ] Leitores de tela e suíte automatizada:
  - Web: foco no `h1` ao abrir `/servicos/{servicoId}` direto e no input de busca ao retornar de acesso direto; `<div role="status" aria-live="polite">` persistente no DOM; `(abre outro site em nova aba)` dentro de `<a>`.
  - Mobile: `Semantics(header: true)` nos cabeçalhos; links de item fora de `MergeSemantics`; `liveRegion: false` em cards estáticos de etapa/ausência; validação com `meetsGuideline(androidTapTargetGuideline)`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` e `textContrastGuideline`.
- [ ] Validação visual com Gabriel Vacirca antes ou no fluxo de revisão dos PRs de Web e Mobile (e teste futuro com pessoas 50+ / TalkBack / VoiceOver quando agendado pela equipe).
