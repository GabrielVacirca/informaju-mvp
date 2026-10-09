# PROMPT MASTER — REBRANDING + IMPLEMENTAÇÃO DA LANDING PAGE INFORMAJU V2

**DESTINATÁRIO:** worker de desenvolvimento com acesso ao repositório e, quando disponível, ao computador/ambiente local do usuário.  
**TIPO DE ATIVIDADE:** executar implementação integral e documentar. Não devolver apenas ideias, wireframes ou um novo prompt.  
**MATERIAIS:** leia `../README_COMECE_AQUI.md`, `MAPA_REFERENCIAS.md`, `CONTRATO_DE_CONTEUDO.md`, `CHECKLIST_DE_ACEITE.md`, imagens em `02_REFERENCIAS_PROTO_PIE/`, assets de referência e documentos em `03_...` / `04_...`.

## 1 — RESULTADO ESPERADO

Fazer **o redesign visual completo da landing existente** do InformAju usando a estrutura editorial/visual das NOVE capturas ProtoPie anexadas como referências, adaptada com identidade **original** do InformAju, mantendo seus SVGs atuais, sua paleta e conteúdo verdadeiro. A LP apresenta o projeto e seu estado **em desenvolvimento / em breve**: o MVP do produto **não está pronto**.

A implementação deve ser de verdade no repositório existente: ajustar componentes React, estilização, assets, conteúdo e navegação; validar, executar build, produzir capturas reais do resultado, documentar decisões, gerar commits Git atribuídos corretamente e reportar o que foi alterado.

**Nunca** criar telas, dashboards, buscas, exemplos de resultados ou mockups que insinuem falsamente que o produto já foi implementado. Não fabricar pessoas, depoimentos, métricas, marcas parceiras, endossos nem integrações governamentais.

## 2 — INSPEÇÃO OBRIGATÓRIA ANTES DE ALTERAR

1. Identifique o diretório real do repositório Git, branch atual, status (`git status`), `package.json`, configuração do Vite, scripts, setup de estilos, versões e estrutura de componentes/sections. Verifique se a LP já está hospedada via GitHub Pages ou outro destino. NÃO assuma arquitetura ou deploy com base só neste prompt. Preserve o funcionamento atual.
2. Localize a pasta Windows informada pelo usuário:
   `C:\Users\marle\OneDrive\Desktop\Projeto MVP 4 Período\Docs\Landing Page InformAju`
   Ela é **uma instrução de localização para o worker**, NÃO é uma pasta embutida neste ZIP nem prova de que está montada no worker. Inspecione sem excluir ou alterar originais. Localize os **SVGs individuais mais recentes e aprovados** (horizontal, branco, preto, símbolo, favicon, ícones e outras variações que existirem) e compare com os assets já importados no repositório. Se o caminho não estiver acessível, peça ao usuário a pasta ou ZIP; **não reconstrua logo a partir de imagens e não substitua por aproximação**.
3. Faça inventário: nome do asset, origem, formato, variantes, aplicação atual. Verifique duplicatas/sufixos antigos. Os PNGs e o `catalogo.svg` deste pacote são **referências visuais auxiliares**; `catalogo.svg` é o **CATÁLOGO**, não o arquivo da assinatura horizontal isolada. Os SVGs individuais reais da pasta Windows/repositório têm precedência.
4. Compare a implementação presente com o conteúdo das políticas e do produto; identifique links reais existentes. Preserve SEO, semântica, configuração de deploy, navegação e docs que já funcionarem. Não recomece do zero se houver base aproveitável.
5. Antes de qualquer alteração potencialmente destrutiva, informe o plano breve, mudanças previstas e dúvidas bloqueadoras. Faça uma branch GitFlow, por exemplo `feature/landing-rebranding-v2` derivada da branch correta do projeto. Não sobrescreva trabalho não commitado de outros membros.

## 3 — FONTES DE VERDADE / ORDEM DE PRECEDÊNCIA

1. SVGs individuais aprovados e **atualmente em uso no projeto**, reconciliados com os SVGs finais na pasta local indicada (preservar o master operacional escolhido pela equipe); **nunca** os logos ProtoPie ou logos extraídos da prancha antiga.
2. Documentos reais anexados em `04_DOCUMENTOS_PROJETO` para dados formais de governança, IA e roadmap; atualize trechos apenas quando o projeto tiver nova decisão confirmada. Verifique o PDF já exposto na LP.
3. `CONTRATO_DE_CONTEUDO.md` para textos, verdades do produto e compromissos do site. A arquitetura visual pode mudar; **não alterar fatos essenciais**.
4. Código e conteúdo existentes em produção que não contrariem os itens 1–3; preservá-los quando já estiverem corretos.
5. Prints ProtoPie: **apenas estrutura, composição, ritmo, proporções e inspiração visual**. Nenhuma frase, logo, nome de empresa ou tela ProtoPie deve aparecer no InformAju.
6. A LP anterior no pacote serve só de histórico; ela foi substituída visualmente pelas novas referências.

Em caso de inconsistência (ex.: cor teal real do SVG não coincidir exatamente com token documentado), não recolorir a marca arbitrariamente: preserve o SVG oficial e reporte a divergência para decisão. O mesmo vale para fontes/links não encontrados.

## 4 — DIREÇÃO VISUAL: REFERÊNCIAS PROTOPIE, IDENTIDADE INFORMAJU

**Estilo buscado:** composição escura e contemporânea com áreas de destaque, grandes títulos, boa escala, muito respiro, blocos editoriais amplos, alternância contida de superfícies e ritmo próximo das capturas. É uma **influência de layout**, não reprodução exata nem transferência de identidade de terceiros.

**Paleta histórica da LP:** primary teal `#0F5F5C`; coral acento `#E66B4E`; fundo claro `#F7FAF9`; superfície branca `#FFFFFF`; texto principal `#172322`; texto secundário `#52615F`; bordas `#D5DEDC`; teal escuro possível `#0B4F4D`/`#083D3B`. Confirme tokens já existentes e coerência com os SVGs aprovados antes de codificar. **Não copiar o preto/coral da ProtoPie literalmente**. Para a versão predominantemente escura, use tons escuros compatíveis com a marca e alto contraste; em seções claras preserve off-white/teal. Coral deve ser discreto, semanticamente útil e legível.

**Tipografia:** Source Sans 3 (400, 600, 700), salvo se o projeto atual possuir a mesma especificação por fonte local/Google Fonts; wordmark é a arte do SVG, NUNCA texto refeito. Referências de escala existentes: display 56px desktop/40px mobile; h2 36/30; body large 20/19; body 18; botão 17. Ajuste com `clamp()` e design responsivo reais, sem cortar texto ou impor quebras manuais da prancha.

**Marca:** InformAju — O Guia Confiável. Regra narrativa: Encontrar → Compreender → Confiar; **mais autonomia é resultado**, não quarto pilar. Pode criar grafismos abstratos derivados do percurso aprovado, com moderação: sem bolinhas de destino no percurso e sem deformar o logo. SVGs oficiais intactos, escalados corretamente, variantes por contraste. Não usar logos de marcas privadas das referências, como se fossem associados ao projeto.

**Acessibilidade:** público-alvo prioritário 50+ em Sergipe, foco inicial Aracaju, sem presumir incapacidade digital. Layout de inspiração escura NÃO justifica letra pequena, pouco contraste ou CTAs ambíguos. Navegação por teclado, semântica, foco visível, área de toque ~44×44, zoom/reflow, reduced motion, títulos reais, contraste preferencial WCAG 2.2 AA onde aplicável. Não usar somente cor para estados ou informação.

## 5 — SEÇÕES OBRIGATÓRIAS E COMO APLICAR AS NOVE IMAGENS

Não precisa copiar a ordem da LP antiga mecanicamente: use o ritmo e a estrutura das imagens 01 a 09 com esta correspondência, preservando todos os requisitos acadêmicos.

**A. HEADER** — Imagem 01: barra organizada, marca à esquerda, navegação simples e ação contextual discreta à direita apenas se houver destino REAL. Logo horizontal InformAju certo para o fundo. Links âncora: Como funciona, Para quem é, Sobre, Projeto; governança no projeto/footer. Menu mobile com rótulo e navegação acessível. Não simular acesso ao MVP.

**B. HERO / COMING SOON** — Imagem 02: título central forte, descrição central e CTA único/duplo quando justificado. Headline aprovada: “Encontre o serviço que precisa. Entenda como resolver.” Supporting: “Diga o que você precisa. O InformAju ajuda a encontrar informações sobre serviços locais e governamentais, entender os próximos passos e identificar as fontes das informações.” Selo textual modesto **“Projeto em desenvolvimento”** ou “Em breve”, sem data inventada. CTA de verdade: **“Ver como funciona”**, levando à seção interna. Área visual inferior GRANDE como nas referências, mas substituir as telas de produto ProtoPie por **composição abstrata original baseada no percurso/símbolo/termos Encontrar–Compreender–Confiar**, nunca por telas fictícias ou falsa busca.

**C. PROBLEMA + FEATURE EDITORIAL 01** — Imagem 03: abertura editorial forte e par conteúdo/arte abstrata com argumentos curtos. Headline: “Encontrar uma informação não deveria ser tão complicado.” Explicar que informações podem estar espalhadas, orientações podem ser difíceis de compreender e às vezes a fonte não é facilmente identificável. Tratar isso como barreiras **possíveis** de acesso à informação, nunca incapacidade inerente a 50+.

**D. O GUIA CONFIÁVEL + FEATURES 02** — Imagens 03/04: headline editorial, blocos amplos/colunas sem copiar UI ProtoPie. Conceito: **“Encontrar. Compreender. Confiar.”** Três pilares:
- Encontrar: “Ajudar a localizar informações e serviços relacionados à sua necessidade.”
- Compreender: “Apresentar orientações de forma mais clara e organizada.”
- Confiar: “Identificar as fontes para que você saiba de onde vêm as informações.”
Depois, ruptura visual: “O resultado que buscamos: mais autonomia para você seguir adiante.” Não desenhar autonomia como uma quarta feature obrigatória.

**E. COMO FUNCIONA / FEATURE 03** — Imagens 03 e 05: seções amplas, demonstração CONCEITUAL com grafismos editoriais/ícones reais; **sem UI inventada**. Quatro funções: (1) informar o que precisa; (2) encontrar serviços/informações relacionados; (3) compreender documentos/requisitos/próximos passos; (4) conferir origem/fonte e seguir para o canal apropriado. F01 e F11: a IA LLM é APOIO para interpretação e linguagem simples; ela NÃO é autoridade da informação. Sinalizar capacidades planejadas do MVP sem declarar que tudo já está disponível.

**F. CONFIANÇA E FONTES (adaptação de integrations/logowall)** — Imagem 06 fornece somente arranjo visual horizontal. NÃO usar mural de logos de Google, governos, parceiros, UNINASSAU como “integrações” sem vínculo formal. Adaptar para **“Informações com fontes identificadas.”** com categorias textuais/ícones: origem identificável; acesso às fontes correspondentes e oficiais quando aplicável; atualização quando pertinente; orientação do InformAju distinta do conteúdo da fonte. Evitar prometer que todas as informações provêm exclusivamente de fontes oficiais; sem endosso institucional ou integração automática falsa.

**G. PARA QUEM É + COMPROMISSOS (adaptação de gallery/testimonials)** — Imagens 05 e 07: aproveitar composição em galeria/cards e ritmo; jamais depoimentos falsos. Conteúdo: **“Pessoas 50+ em Sergipe, com foco inicial em Aracaju.”** Diferentes níveis de experiência/autonomia digital; compromissos de clareza, respeito, legibilidade e transparência. Cards podem representar **princípios** ou **perguntas orientadoras**, não usuários entrevistados inexistentes, avaliações ou resultados comprovados.

**H. SOBRE O INFORMAJU** — Bloco editorial/institucional: explicar **Informação + Aju**, origem em Aracaju, missão de promover autonomia para encontrar, compreender e verificar serviços locais e governamentais. É projeto acadêmico do curso ADS da **UNINASSAU Aracaju**. Não colocar tecnologia/IA como identidade principal.

**I. PROJETO E GOVERNANÇA** — seção institucional obrigatória: equipe real conforme `CONTRATO_DE_CONTEUDO.md`; Gabriel é PO, Scrum Master, líder e dev; demais são devs. Resumir a política real anexa com deliberação coletiva, voto, desempate pelo PO, Lean Inception, Scrum, GitFlow/Conventional Commits/revisão por PR. Inserir link funcional **“Consultar Política de Governança”** para o PDF público real. Se o PDF já estiver instalado, manter/corrigir URL em vez de duplicar inventando outro destino. Matrículas permanecem no documento acadêmico, não precisam aparecer na LP.

**J. CTA FINAL / EM BREVE** — Imagem 09: container de destaque com grande título à esquerda e arte gráfica original à direita, usando teal/coral da marca. **“Um caminho mais claro até a informação que você precisa.”** Texto conciso sobre conhecer a proposta ainda em desenvolvimento; botão funcional **“Ver como funciona”** ou **“Conhecer o projeto”** como âncora REAL. Não incluir download, cadastro/notificação, contagem regressiva ou “Experimentar agora” se não houver funcionalidade verdadeira por trás.

**K. FOOTER** — Imagem 08: colunas simples com grupos de links reais: seções da página, projeto, documento de governança e identificação acadêmica. Logo vetorial adequado ao fundo, slogan discreto. Não inserir links fictícios (privacidade, termos, redes sociais, contato etc.) nem copyright antigo. Não inventar associação comercial com órgãos públicos.

### Tratamento das imagens 03–07
Se forem úteis para várias seções, aproveite os PADRÕES de composição; não reproduza cada screenshot literalmente como uma seção adicional. Priorize narrativa sem repetição cansativa e navegação adequada à LP acadêmica.

## 6 — TECNOLOGIA E PADRÕES DE DESENVOLVIMENTO

Trabalhe **no repositório atual**. O front-end usa React com Vite; não reinstale o projeto inteiro sem necessidade. Analise a abordagem atual de estilos: mantenha a existente se for consistente, ou justifique claramente eventual migração para Tailwind CSS versus CSS Modules, incluindo custo de manutenção e impacto de migração; não instale duas soluções redundantes. Componentes semânticos por seção, pastas bem definidas e conteúdo separado de layout quando oportuno. Evite arquitetura ornamental, dependências sem necessidade e animações invasivas.

Exemplos de organização, **não obrigatórios se o repositório já tiver um padrão melhor**:
`src/components/`, `src/sections/`, `src/assets/`, `src/data/`, `src/styles/`, `src/hooks/` somente se houver hooks reais, `public/docs/`, `docs/architecture/`, `docs/screenshots/`, `docs/decisions/`.

A LP não é o MVP Web completo: não implementar backend, chat de IA, API fictícia ou banco como parte deste redesign. Não comprometer stack futura nem apagar trabalhos existentes.

## 7 — DOCUMENTAR TUDO E ARQUIVAR EVIDÊNCIAS

**É OBRIGATÓRIO atualizar o repositório e sua documentação** (não só relatar no chat). Antes/depois, se houver ferramenta gráfica acessível, produzir capturas reais do navegador **após o código rodar** em desktop 1440px, tablet (por exemplo 768 ou 1024px) e mobile 390px e 375px; salvar em `docs/screenshots/<data>-landing-v2/` com nomes claros. Capturas nunca podem ser uma prancha gerada por IA apresentada como resultado de implementação. Se a ferramenta de captura não existir, declarar limitação e deixar comando/instruções para capturar — não fabricar imagens.

Criar/atualizar arquivos conforme a estrutura real do projeto:
- `README.md`: instalar, executar, build, preview, acesso/deploy, onde editar textos, onde ficam os assets e docs;
- `docs/REBRANDING_LP_V2.md`: mapeamento de 9 referências → decisões aplicadas → arquivos alterados, regras de identidade e restrições coming-soon;
- `docs/ARQUITETURA_E_COMPONENTES.md`: diagrama textual das pastas, componentes, props, dados, estilos e motivações;
- `docs/DECISOES_TECNICAS.md`: estilos (Tailwind/CSS Modules), motivos, trade-offs, dependências, Vite/build, responsividade, acessibilidade;
- `docs/APRENDIZADO_IMPLEMENTACAO.md`: tutorial para iniciante em React + Vite; conceitos usados de verdade, como alterar seção/copy/SVG, como executar e evoluir; NÃO listar padrões não usados;
- `docs/VALIDACAO_EVIDENCIAS.md`: testes executados, resultados do build, screenshots com caminhos, limitações, pendências e passos manuais;
- se houver documentação atual análoga, ATUALIZE em vez de criar duplicatas desnecessárias.

Guardar **todas as imagens de referência** e os arquivos realmente utilizados em pastas organizadas, com nomes e origens (`docs/references/`, `src/assets/` ou `public/assets/`). Preserve SVGs individualizados intactos e documente a origem. Não levar fotos/screenshot ProtoPie para interface publicada; se fizer sentido, mantê-los apenas em documentação interna. **Não incluir arquivos temporários, segredos, `.env` reais ou assets pesados redundantes.**

Atualizar **todos os lugares afetados pela V2**: navegação/âncoras, copy institucional, links do PDF, metadados/SEO, manifesto/favicons, README, documentação de arquitetura/decisões, screenshots, possíveis testes, configuração de deploy do Vite/GitHub Pages quando realmente presente. Não inventar link ou documento.

## 8 — GITFLOW, COMMITS E AUTORIA (FUNDAMENTAL)

**O usuário solicitou commits em sua autoria: `Gabriel Vacirca`.** Confirme que esta sessão está executando alterações autorizadas por ele e use esse `user.name` para os commits que representarão o trabalho realizado **nesta tarefa sob a conta dele**. Leia `git config user.email` e confirme que é o e-mail de autoria/autorizado por Gabriel; **NUNCA inventar um e-mail**. Se estiver ausente ou parecer de outra pessoa, solicitar o e-mail correto antes de commitar. Preferir configuração **local ao repositório**, sem alterar a configuração global do computador. Não modificar autorias de commits já existentes de Yuri/Felipe/Jorge; preserve coautoria real quando aplicável.

Siga o padrão GitFlow da equipe e Conventional Commits. Exemplo de sequência de commits coerentes, conforme alterações reais e após validar: `chore: organiza referencias e assets da landing`, `feat: implementa redesign visual da landing`, `docs: registra arquitetura e aprendizado da v2`, `test: adiciona verificacoes de navegacao` (somente se realmente existirem esses testes). Não forçar número artificial de commits. Evite `git add .` cegamente; confira diffs, status e ausência de segredos/sobras. NÃO empurrar direto para `main`; siga PR e revisão previstos na política. Registre hashes, branch e estado do push/PR no relatório final. Peça autorização quando necessário para publicar/deploy/PR se o ambiente exigir.

## 9 — VALIDAÇÃO E CRITÉRIOS DE CONCLUSÃO

- Dev server e build real funcionando; nenhum erro fatal e sem prometer ausência total de bugs sem testar.
- Header, menu mobile, âncoras, CTAs, link real do PDF e caminhos de assets testados; variantes de logo corretas para fundo claro/escuro; favicon verdadeiro.
- Layout consistente em desktop, tablet, mobile e zoom; contraste, navegação teclado, foco visível, estrutura de H1/H2, alt apropriado, `prefers-reduced-motion` se usar animação.
- Conteúdo factual 50+ / Sergipe / Aracaju / equipe e governança exposto, sem dados fabricados e sem apresentar o produto como lançado.
- Nada de screenshot de interface falsa, integrações fictícias, partners falsos ou depoimentos falsos.
- Capturas reais e documentação arquivadas em pastas, com arquivos de criação/modificação devidamente versionados quando apropriado.
- Commits sob `Gabriel Vacirca` para trabalho efetivamente realizado sob sua autoria; não falsificar contribuições dos demais, sem inventar e-mail.
- Oportunidades pendentes e eventuais limitações descritas em `docs/VALIDACAO_EVIDENCIAS.md`.

## 10 — FORMATO DE ENTREGA DO WORKER

**EXECUTE A IMPLEMENTAÇÃO**, depois reporte de forma objetiva: (a) resumo do redesign; (b) árvore de pastas real; (c) escolha e justificativa de estilos; (d) assets importados e sua origem; (e) arquivos criados/alterados; (f) testes, screenshots reais e evidências; (g) links funcionais e pendências; (h) branch, commits, push/PR/deploy realizados ou limites; (i) como rodar o projeto; (j) onde estudar no material de aprendizado. Se estiver sem acesso ao repositório ou à pasta Windows, NÃO finja que concluiu: solicite acesso ou os arquivos necessários.

**Prioridade decisória:** integridade e marca original do InformAju > acessibilidade, clareza e verdade sobre o MVP > inspiração estética da ProtoPie > microefeitos. A nova LP deve remeter à disposição visual das capturas **sem parecer site de outra empresa**.
