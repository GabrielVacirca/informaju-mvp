# Guia de Desenvolvimento: Feature 04 — Compartilhar Orientação e Rota Estável (Onda 2)

**Fatia Vertical:** Onda 2 — Preparar e Agir (Release 1 do Roadmap: `F13` / `MVP-06`, mais fechamento real de `F07`/`MVP-03` no Mobile)  
**Issues Relacionadas (Milestone `Onda 2 - Preparar e Agir`):**  
- ⚛️ **Frontend Web:** [Issue #24 (`O2-05`)](https://github.com/GabrielVacirca/informaju-mvp/issues/24) *(Concluída — PR #29)* — Rota estável `/servicos/{servicoId}` + botão acessível *"Compartilhar orientação"* (Web Share API + Clipboard)  
- 📱 **Frontend Mobile:** [Issue #25 (`O2-06`)](https://github.com/GabrielVacirca/informaju-mvp/issues/25) *(A Fazer — aguarda #23)* — Compartilhar orientação (`share_plus` + fallback Clipboard) + abertura real de links externos (`url_launcher`)  
**Versão:** 0.1.0  
**Público-alvo:** Pessoas desenvolvedoras Web (React 19) e Mobile (Flutter) finalizando a jornada de compartilhamento seguro da Release 1.

---

## 1. Visão Geral & Experiência do Usuário 50+

Muitas pessoas 50+ pesquisam um serviço com ajuda de familiares (ou um cuidador pesquisa para o idoso — persona Márcia em `BASELINE-DE-DESENVOLVIMENTO.md`). Ao clicar em **"Compartilhar orientação"**, o usuário gera um resumo limpo e seguro para enviar no WhatsApp, e-mail ou mensagens, **sempre carregando a identificação do serviço, o órgão e a fonte oficial** e **nunca expondo dados pessoais** (`RN-10`).

Além disso, conforme a dependência registrada em `BACKLOG-E-CRITERIOS-DE-ACEITE.md`:
> *"Compartilhamento → Página ou representação estável da orientação e da fonte."*

Por isso, a Web passa a suportar a URL direta `/servicos/{servicoId}` (além da navegação a partir da busca).

---

## 2. Contrato de Roteamento e Mensagem Compartilhada

Consulte [`PROPOSTA-CONTRATOS-ONDA-2.md`](../development/arquitetura/PROPOSTA-CONTRATOS-ONDA-2.md) (Seção 4.2) e [`HANDOFF-ONDA-2.md`](../design/HANDOFF-ONDA-2.md) (Seção 2.1 e 3).

### Função Pura de Formatação do Texto (Web e Mobile)

Criar um formatador puro e testável unitariamente (`formatarTextoCompartilhamento` em Web e `CompartilhamentoFormatter` em Mobile) que recebe apenas `DetalheServico` e a URL pública Web do serviço (opcional no Mobile se não configurada):

1. Inclui `InformAju — Orientação sobre serviço público`, `Serviço: {nome}`, `Órgão: {orgao.nome}` e resumo de `detalhe.explicacao` truncado em fronteira de palavra (máx. ~220 caracteres + `…`, já que `DetalheServicoDto` não possui `explicacaoBreve`).
2. Se houver referência com `ULTIMA_TENTATIVA_FALHOU`, inclui alerta resumido citando o(s) nome(s) da(s) fonte(s) afetada(s) e a data de publicação formatada em `dd/MM/yyyy` (ADR-017).
3. Seleciona a primeira referência com `url` HTTP/HTTPS válida (sem credenciais) e inclui nome da fonte e `Link oficial: {url}`; se não houver URL válida, inclui instrução textual pelo nome da fonte e órgão (sem inventar URL).
4. Inclui o link estável Web do serviço (`{webOrigin}/servicos/{servicoId}`) quando uma origem pública válida existir (proibido emitir `localhost` ou `10.0.2.2`), além da nota curta de limites da orientação.
5. **Nunca** inclui termo buscado, nome/dados de usuário ou IDs internos de requisição.

---

## 3. Raia Frontend Web (React 19 / TypeScript) — [Issue Planejada O2-05]

### Dependência recomendada antes de iniciar:
- Recomenda-se executar após **O2-03** para evitar conflitos em `DetalheServicoPage.tsx`.

### O que implementar:
1. **Utilitário de compartilhamento (`frontend-web/src/utils/compartilharOrientacao.ts`):**
   - `construirUrlPublicaServico(servicoId: string, origin?: string)`: usa `VITE_PUBLIC_WEB_ORIGIN` ou `window.location.origin`, gerando `{origin}/servicos/{encodeURIComponent(servicoId)}`.
   - `formatarTextoCompartilhamento(detalhe: DetalheServico, urlServico: string, incluirUrlNoTexto?: boolean): string` (quando `navigator.share` receber `{ url }`, omitir o link duplicado ao final de `text`).
   - `compartilharOrientacao(detalhe: DetalheServico, urlServico: string)`: chama `navigator.share({ title, text, url })` **sem nenhum `await` prévio**; trata `AbortError` como cancelamento silencioso (`status: 'CANCELADO'`); em indisponibilidade ou falha de `share`, aciona `navigator.clipboard?.writeText(textoCompleto)` em `try/catch` próprio (`status: 'COPIADO'`); se ambos falharem, retorna `status: 'INDISPONIVEL'`.
2. **Componente acessível (`frontend-web/src/components/detalhes/BotaoCompartilharOrientacao.tsx`):**
   - Posicionado em fluxo **abaixo do cabeçalho do serviço (`h1` / órgão / aplicabilidade)** e antes dos blocos.
   - Botão `<button type="button">` com altura mínima `48px` (`min-h-[48px]`), proteção contra clique duplo (`isSharing`), ícone `Share2` (`aria-hidden="true"`), rótulo `"Compartilhar orientação"` e `aria-label={`Compartilhar orientação sobre ${detalhe.nome}`}`.
   - Região `<div role="status" aria-live="polite">` **montada permanentemente no DOM** exibindo feedback humano quando copiado ou indisponível.
3. **Rota estável `/servicos/:servicoId` em `frontend-web/src/App.tsx`, `Header.tsx` e `servicoService.ts`:**
   - Parsear **somente** `window.location.pathname` (ignorando `?fbclid=`/`?utm_source=` para não enviar query params à API de detalhes), usando `try/catch` em `decodeURIComponent` e validando contra `^[a-zA-Z0-9_-]{1,128}$`. Tolerar barra final `/servicos/{id}/` normalizando via `replaceState`.
   - Mapear **HTTP 400 (`REQUISICAO_INVALIDA`) e HTTP 404 (`SERVICO_NAO_DISPONIVEL`)** para `ServicoNaoDisponivelError` em `servicoService.ts`.
   - Rotas inválidas, `/servicos/`, ou desconhecidas renderizam a tela acolhedora *"Este serviço não está disponível para consulta"* com ação *"Ir para a busca de serviços"* (sem disparar 400 à API).
   - Ao clicar em *"Ver detalhes do serviço"* na busca, atualizar URL via `window.history.pushState({ fromSearch: true }, '', '/servicos/' + encodeURIComponent(servicoId))`.
   - Escutar `window.addEventListener('popstate', ...)` para sincronizar Voltar/Avançar do navegador (resetando estado ao trocar de `servicoId`); limpar `ultimoCardFocadoRef.current = null` imediatamente após restaurar o foco no retorno à busca.
   - Atualizar `document.title` para `${detalhe.nome} — InformAju` nos detalhes e restaurar `InformAju - Guia Acessível de Serviços Públicos de Aracaju` em `/`.
   - Em acesso direto (`!fromSearch`), exibir botão `"← Ir para a busca de serviços"`, navegar para `/` via `pushState` (nunca `history.back()`) e focar `#ir-search-web`. Interceptar `<a href="/">` em `Header.tsx` via SPA (preservando `Ctrl/Cmd+Click`), e manter a região `aria-live="polite"` global montada fora da condicional de rota.
   - Documentar no plano a exigência de SPA fallback para `index.html` em deploy futuro (S3/CloudFront/Nginx).

---

## 4. Raia Frontend Mobile (Flutter / Dart) — [Issue Planejada O2-06]

### Dependência recomendada antes de iniciar:
- Recomenda-se executar após **O2-04** para evitar conflitos em `detalhes_servico_screen.dart` e `theme.dart`.

### O que implementar:
1. **Dependências em `mobile/pubspec.yaml` (Gate de pacote aprovado no planejamento da Onda 2):**
   - `share_plus` (share sheet nativo no Android/iOS/Web)
   - `url_launcher` (abertura real de URLs `http`/`https` no navegador externo — fecha a pendência de `_abrirLink` de `F07`/`MVP-03`)
   - *Nota de infraestrutura futura:* os diretórios `mobile/android/` e `mobile/ios/` ainda não existem no repositório (apenas `mobile/web/`); quando `flutter create --platforms=android,ios` for executado, configurar `<queries>` para `https` e `http` no `AndroidManifest.xml`.
2. **Abstrações testáveis (`mobile/lib/core/services/`):**
   - `UrlValidador`: valida esquema `http`/`https`, host não vazio e `userInfo` vazio (mesma regra ADR-021 da Web e Backend).
   - `AbridorLinkExterno`: interface injetável que valida a URL e chama `launchUrl(uri, mode: LaunchMode.externalApplication)`, tratando retorno `false` e `PlatformException` com retorno `bool`.
   - `CompartilhadorOrientacao`: interface injetável que encapsula `SharePlus.instance.share(...)` (com `sharePositionOrigin` via `RenderBox` para iPad) e fallback para `Clipboard.setData` **somente** quando o status for `ShareResultStatus.unavailable` ou erro (nunca acionar fallback quando o usuário fechar com `ShareResultStatus.dismissed`), garantindo **100% de cobertura em `flutter test` sem `MissingPluginException`**.
   - `CompartilhamentoFormatter`: formatador puro espelhando o template canônico do `HANDOFF-ONDA-2.md`, lendo `String.fromEnvironment('INFORMAJU_WEB_ORIGIN', defaultValue: '')` e omitindo a linha de link Web caso não haja origem pública válida (nunca emitir `localhost` ou `10.0.2.2`).
3. **Integração em `DetalhesServicoScreen` (`mobile/lib/ui/screens/detalhes_servico_screen.dart`):**
   - Mapear HTTP `400` (`REQUISICAO_INVALIDA`) além de `404` (`SERVICO_NAO_DISPONIVEL`) para `_EstadoDetalhes.naoEncontrado`.
   - Injetar `AbridorLinkExterno?` e `CompartilhadorOrientacao?` opcionais no construtor (seguindo o padrão de `CatalogoApiClient? apiClient`).
   - Atualizar `_abrirLink(String url)` para usar `AbridorLinkExterno`; em falha ou URL inválida, exibir `SnackBar` acessível (`hideCurrentSnackBar()`, `Duration(seconds: 6)`, texto >= `16sp`, botão `Fechar`).
   - Adicionar botão in-flow em largura total *"Compartilhar orientação"* (`minHeight: 56dp`, `FocusNode` dedicado descartado no `dispose()`, proteção contra duplo toque `_compartilhando`) **abaixo** do cabeçalho/explicação (nunca `FloatingActionButton` nem ao lado do botão Voltar).
4. **Testes e Acessibilidade:**
   - Testes unitários de `CompartilhamentoFormatter` (com URL oficial, sem URL, com falha ADR-017 e verificação explícita de ausência de dados pessoais).
   - Testes de widget em `detalhes_servico_screen_test.dart` com fakes de `AbridorLinkExterno` e `CompartilhadorOrientacao`, incluindo cenário `320dp` com `TextScaler.linear(2.0)` e `meetsGuideline(...)`.

---

## 5. Checklist de Aceite da Feature

- [x] Rota Web `/servicos/{servicoId}` abre o detalhe diretamente e suporta `popstate` (botão Voltar do navegador) — *Issue #24 / PR #29*.
- [x] Web Share + fallback Clipboard funcionam e anunciam status em `aria-live="polite"`, sem erro em `AbortError` — *Issue #24 / PR #29*.
- [x] Mobile abre links externos via `url_launcher` (abstração testada) e compartilha via `share_plus` + fallback `Clipboard` (*Issue #25 / PR #32*).
- [x] Texto compartilhado na Web e no Mobile não vaza termos de busca nem dados pessoais (`RN-10`) (*Issue #24 / PR #29 e Issue #25 / PR #32*).
- [x] `npm test` (77/77 na Web no PR #29), `npm run build` (limpo na Web), `flutter analyze` (0 issues) e `flutter test` (79/79 no Mobile no PR #32) 100% verdes.
