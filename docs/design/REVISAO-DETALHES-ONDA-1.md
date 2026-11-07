# Detalhes do serviço — design aprovado

**Versão:** 1.0.0  
**Data:** 06/11/2026  
**Decisor:** Gabriel Vacirca  
**Estado:** design dos detalhes Web/Mobile aprovado por Gabriel em 06/11/2026.

## Registro de aprovação

Gabriel respondeu “está aprovado” à revisão visual dos detalhes Web/Mobile e pediu esclarecimento sobre a cartilha do MDS identificada na amostra. A aprovação fecha a composição e os estados apresentados, mantendo a revisão editorial do conteúdo real, os testes adiados e a autorização de implementação separados.

## Escopo

Tela pública de detalhes Web/Mobile das issues #11 e #12. Preserva a identidade e o retorno à busca/listagem já aprovados em [REVISAO-BUSCA-ONDA-1.md](REVISAO-BUSCA-ONDA-1.md). Os detalhes receberam aprovação própria, conforme o registro acima.

Referência visual aprovada: [prototipos/DETALHES-WEB-MOBILE-v1.0.0.fragment.html](prototipos/DETALHES-WEB-MOBILE-v1.0.0.fragment.html). A amostra v0.1.0 permanece preservada como histórico. Trata-se de material visual interativo, não código React/Flutter de produto.

## Composição aprovada

1. Cabeçalho com logo Equilíbrio e contexto Aracaju/SE.
2. Ação “Voltar aos resultados”, preservando termo, página, posição e foco no card de origem.
3. Nome do serviço, órgão responsável e indicação de aplicabilidade em Aracaju. Não calcular elegibilidade.
4. Aviso por falha registrada da fonte, quando aplicável, antes das orientações; identifica apenas a fonte afetada.
5. Seções abertas: “O que é?” e “Para quem é?”, com linguagem simples e identificação das referências que sustentam as informações.
6. Blocos opcionais: “O que levar?”, “Como buscar atendimento?” e “Onde buscar atendimento?”. Mostrar somente itens já publicados com evidência, respeitando a ordem dos itens.
7. Fontes oficiais: nome da referência, órgão da fonte, conteúdo sustentado e link descritivo quando disponível. Explicitar abertura externa em nova aba.
8. Data da versão publicada no InformAju, identificada como publicação da orientação, e limites da orientação. Não rotular publicação como “verificada oficialmente” nem afirmar atualização do órgão nessa data.

A fonte é identificada junto do conteúdo relevante e detalhada ao final. Órgão responsável pelo serviço e órgão de cada fonte são distintos. Nenhum selo genérico de “100% atualizado” é proposto.

## Estados

| Cenário | Apresentação |
|---|---|
| Detalhes com blocos publicados | Conteúdo e fontes em uma coluna, seções abertas. |
| Somente informações básicas | Omitir documentos, etapas e atendimento sem itens publicados. A omissão não significa inexistência de requisitos ou atendimento. |
| Última coleta de uma fonte falhou | Manter a orientação e exibir o texto do ADR-017, com nome da fonte e data da versão. Não afetar visualmente as outras referências. |
| Fonte sem consulta registrada | Informação neutra de ausência de registro; não inventar falha, sucesso ou aviso por dias transcorridos. |
| Referência sem URL | Nome e órgão permanecem; não renderizar botão com URL vazia nem prometer link funcionando. |
| Carregando | Mensagem textual de espera e retorno à busca disponível. |
| Serviço sem versão pública / inexistente | Mesma mensagem pública de indisponibilidade e retorno aos resultados, sem revelar estados internos. |
| Falha de leitura dos detalhes/metadados | Mensagem temporária com nova tentativa; sem conteúdo parcial e sem fingir falha da fonte externa. |
| Excesso de consultas | Pedir espera e oferecer nova tentativa; não inventar tempo de recuperação. Na implementação, respeitar Retry-After quando informado. |

O aviso de falha usa o texto aprovado: “Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em [data]. Confirme as informações no canal oficial antes de seguir.” A data vem da versão publicada, não da coleta. A amostra usa um espaço reservado, não uma data pública inventada.

## Dados demonstrativos e pendências

A explicação geral do CRAS se apoia na [página oficial do serviço](https://www.gov.br/pt-br/servicos/acessar-o-cras-centro-de-referencia-da-assistencia-social). A explicação de vulnerabilidade social se apoia na [cartilha oficial do MDS](https://www.gov.br/mds/pt-br/canais_atendimento/ouvidoria/cartilhas/OUVIDORIA_DIAGRAMACAO_FOLDER_MIGRANTES_Ajustado.pdf), já consultadas nesta revisão de design. Não representam conteúdo publicado no catálogo.

Esclarecimento conferido em 06/11/2026: a cartilha vinculada é um folheto oficial de duas páginas, datado de janeiro de 2026, sobre programas sociais e o papel da Ouvidoria do Ministério do Desenvolvimento e Assistência Social, Família e Combate à Fome. A segunda página explica vulnerabilidade social. Foi usada como referência dessa explicação complementar; não é um manual específico do CRAS de Aracaju nem substitui a evidência local para documentos e atendimento. O rótulo genérico “Cartilha do MDS” identifica esse material na amostra aprovada.

Documentos, requisitos, etapas, endereços, horários e data de publicação permanecem entre colchetes para avaliação da estrutura visual. A implementação não pode mostrar esses espaços reservados como orientação real. Não foram definidos telefones, mapas, ações de ligação ou rotas sem dados oficiais confirmados e suporte contratual. Fluxos dedicados das ondas seguintes permanecem fora do escopo.

## Verificação e limites

O estudo foi executado no Chrome com Playwright isolado. Foram conferidos blocos ausentes, falha de fonte, ausência de coleta, referência sem URL, leitura indisponível, nova tentativa e abertura/retorno por teclado. Em 36 combinações de nove estados, duas larguras (1120/320 px) e duas escalas de texto (normal/200%), não houve rolagem horizontal nos casos testados; ações mantiveram pelo menos 48×48 px. Não foram observados erros JavaScript.

Ampliação por fonte raiz não equivale a conferir zoom nativo em todos os navegadores. O Mobile é uma representação Web, não execução Flutter. TalkBack, VoiceOver e testes com pessoas 50+ continuam adiados conforme Gabriel. Não se declara conformidade WCAG integral.

Este fechamento visual não altera ADR-017/020/021, não publica informações, não conclui as issues de implementação e não autoriza implementação. Busca/listagem e detalhes Web/Mobile estão aprovados no nível de design e foram consolidados no [handoff da Onda 1](HANDOFF-ONDA-1.md), preparado a pedido de Gabriel.
