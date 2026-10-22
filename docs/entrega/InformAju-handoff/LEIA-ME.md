# InformAju — handoff para desenvolvimento

Atualizado em 29/09/2026 após a referência visual enviada diretamente pelo usuário.

**Regra central: a landing page deve seguir a prancha enviada, mudando apenas a logo pelas versões SVG deste pacote.** Não redesenhar, reorganizar ou substituir a composição por outra proposta. A política de governança continua pendente.

## Como usar

1. Envie este ZIP ao chat de desenvolvimento.
2. Cole o conteúdo de `PROMPT-MASTER.md`.
3. O desenvolvedor deve abrir primeiro `referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`.
4. Implementar React + Vite com a escolha explicada entre Tailwind CSS e CSS Modules, componentes em pastas próprias, validação e material de aprendizado.

## Conteúdo

- `identidade/svg/`: 16 SVGs independentes, com símbolo e wordmark em contornos, sem fontes ou imagens externas.
- `identidade/previews/catalogo.png`: conferência conjunta das variantes; demais PNGs para inspeção.
- `identidade/tokens.json` e `tokens.css`: cores e família tipográfica.
- `identidade/geometria.json`: contornos únicos compartilhados pelas variantes.
- `referencias/originais/`: quatro imagens de identidade preservadas sem edição.
- `referencias/landing-page/LP-APROVADA-REFERENCIA-PRINCIPAL.png`: imagem do usuário, preservada sem edição, com desktop, mobile e resumo visual.
- `especificacoes/`: identidade, conteúdo transcrito, layout/aceite e procedência.
- `PENDENCIAS.md`: lacunas reais e governança.
- `VERIFICACAO.md` e `manifesto-sha256.json`: conferência e integridade.

## Estado das referências

A prancha da LP enviada na mensagem mais recente é a fonte visual principal. As referências de layout anteriormente reconstruídas durante esta tarefa foram retiradas da entrega para evitar duas direções concorrentes. A nova orientação de preservar a imagem prevalece sobre correções divergentes encontradas nos chats antigos.

O master SVG original não foi recuperado. Os vetores deste pacote são **reconstruções consistentes dos contornos das imagens de identidade**, não arquivos originais do designer. O detalhe do risco foi observado e todas as variantes usam o mesmo desenho. As limitações estão documentadas em `especificacoes/IDENTIDADE.md`.

A referência da LP termina visualmente na seção de Projeto e governança; CTA final e footer só aparecem descritos no painel lateral. Não há imagem completa dessas duas regiões neste pacote. O desenvolvedor deve preservar a direção descrita e registrar o conteúdo faltante, sem inventar uma aprovação de detalhes não visíveis.

A política fica exatamente: **[Política de governança — conteúdo pendente de definição]**.

Este pacote é um handoff, não uma implementação React. Use `informaju-horizontal-principal.svg` em fundos claros, `informaju-horizontal-branca.svg` em fundos escuros e `informaju-favicon.svg` como favicon.
