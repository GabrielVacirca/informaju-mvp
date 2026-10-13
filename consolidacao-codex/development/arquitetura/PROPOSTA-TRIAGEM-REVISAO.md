# Proposta: Triagem e Capacidade de Revisão de Conteúdo

**Versão:** 0.1.0
**Status:** proposta, não aprovada
**Atualizado em:** 13/10/2026
**Base:** modelo lógico de publicação 1.0.0 e ADR-004.

## Problema operacional

Uma fonte pode mudar por atualização de layout, rodapé, notícias ou vários documentos ao mesmo tempo. Encaminhar cada diferença bruta a uma pessoa criaria uma fila grande e exigiria conhecimento específico para avaliar assuntos diferentes. A política aprovada continua exigindo decisão humana antes de qualquer alteração visível no catálogo.

## Fluxo proposto

1. A coleta registra a versão da fonte e detecta mudanças.
2. A automação registra duplicatas e diferenças técnicas sem conteúdo de serviço, mas não gera candidata pública para elas. Essa classificação fica auditável e sujeita a conferência por amostragem; casos incertos seguem para revisão.
3. Mudanças com possível impacto em serviço são agrupadas por serviço e comparadas com a versão publicada. A fila mostra o trecho anterior, o novo trecho, a fonte, a data e os campos afetados.
4. A fila prioriza possíveis mudanças em elegibilidade, documentos, prazos, custos e canais de atendimento. Mudanças de apresentação ou links sem impacto no conteúdo podem ser tratadas com prioridade menor, mas publicação continua exigindo aprovação humana.
5. Um revisor autorizado decide publicar ou rejeitar. Se não conseguir confirmar a interpretação na fonte oficial, mantém a versão publicada e encaminha o caso para pessoa com conhecimento do tema ou para o canal oficial do órgão.

## Três situações

| Situação | Trabalho humano esperado |
|---|---|
| Página mudou apenas no menu ou rodapé | Nenhuma candidata pública; a automação registra que não encontrou mudança no conteúdo do serviço. Casos incertos entram na fila. |
| Horário de atendimento mudou em fonte oficial | Uma candidata com comparação do horário antigo e novo; um revisor autorizado confere fonte e aprova ou rejeita. |
| Vários documentos de benefícios mudaram | A automação agrupa impactos por serviço, sinaliza prioridade alta e mantém a versão atual até a revisão. Caso o revisor não tenha segurança, encaminha para conhecimento especializado. |

## Limites e medição no MVP

- A equipe não precisa manter os dados editando o banco manualmente: a automação prepara as candidatas e evidências.
- Revisão humana permanece uma etapa necessária para cada nova versão pública; portanto, o custo de trabalho não desaparece.
- A quantidade real de revisão deve ser medida em um piloto com poucas fontes: coletas, diferenças detectadas, candidatas criadas, falsos alarmes, tempo por revisão e tamanho da fila.
- Se a fila superar a capacidade da equipe, reduzir o número de fontes monitoradas ou priorizar serviços de maior utilidade; não liberar publicação automática por pressão de volume.

## Decisão pendente

Definir se um revisor autorizado pode validar sozinho mudanças rotineiras com evidência oficial clara, encaminhando obrigatoriamente mudanças sensíveis ou ambíguas a uma pessoa com conhecimento do tema. Esta proposta não cria um novo papel nem obriga especialista para toda alteração.
