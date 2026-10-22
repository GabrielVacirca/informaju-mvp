# Restrições de Negócio e Técnicas - InformAju

**Versão:** 0.1.0  
**Status:** consolidada a partir das decisões aprovadas e do edital  
**Atualizado em:** 02/10/2026  
**Precedência:** em caso de conflito, vale a ordem definida em `BASELINE-DE-DESENVOLVIMENTO.md`.

## 1. Objetivo

Uma restrição não descreve uma funcionalidade; ela delimita o espaço em que a funcionalidade pode ser construída. Este documento separa limites do produto dos limites impostos pela entrega e pelas tecnologias obrigatórias.

## 2. Restrições de negócio

| Identificador | Restrição | Implicação prática |
|---|---|---|
| RB-01 | O público prioritário é formado por pessoas com 50 anos ou mais em Aracaju e por familiares que as apoiam. | Fluxos, linguagem, navegação e validações devem considerar baixa familiaridade digital e necessidade de confiança. |
| RB-02 | O recorte do catálogo inicial é Aracaju. | Serviços municipais são prioritários; serviços estaduais e federais só entram se sua utilidade local for verificável. |
| RB-03 | O InformAju é informativo e orientativo; não é canal oficial de governo. | O produto direciona a pessoa para o órgão responsável e deixa claros seus limites. |
| RB-04 | O InformAju não executa o serviço público no lugar do órgão e não garante que a pessoa tenha direito a ele. | Não há promessa de aprovação, agendamento ou conclusão de procedimento público pelo aplicativo. |
| RB-05 | A orientação pública precisa ser confiável e rastreável. | O catálogo e a IA usam conteúdo ligado a fontes oficiais e a versões publicadas. |
| RB-06 | A IA apoia descoberta e compreensão, mas não é autoridade sobre serviços públicos. | A IA não cria direitos, prazos, documentos, locais ou procedimentos sem respaldo no catálogo e na fonte. |
| RB-07 | O MVP tem escopo limitado pelo Sequenciador aprovado. | Áudio e checklist de preparação são incrementos posteriores, não compromissos da primeira entrega. |
| RB-08 | A operação desejada não depende de digitação manual contínua pela equipe de desenvolvimento. | A atualização usa conectores automatizados e governança por exceção; novas fontes e alterações ambíguas podem exigir revisão. |

## 3. Restrições técnicas e de entrega

| Identificador | Restrição | Implicação prática |
|---|---|---|
| RT-01 | A aplicação Web deve usar React. | A interface Web e seus testes devem ser compatíveis com esse ecossistema. |
| RT-02 | A aplicação Mobile deve usar React Native ou Flutter. | A equipe deve escolher uma das duas opções e documentar a decisão antes da implementação mobile. |
| RT-03 | O back-end deve usar Java, Spring Boot e Hibernate. | Contratos, persistência e estrutura do servidor devem seguir essa base. |
| RT-04 | O banco de dados deve ser relacional: PostgreSQL, MySQL ou MariaDB. | O modelo físico será normalizado e a equipe deverá escolher uma das opções antes das migrações. |
| RT-05 | O produto deve integrar IA real por API: LLM/IA generativa ou modelo clássico de Machine Learning disponibilizado por API. | A funcionalidade de IA não pode ser apenas simulada; sua integração deve respeitar a política de governança. |
| RT-06 | A implementação deve atender Web e Mobile. | A API e o modelo de dados são compartilháveis entre os dois canais, sem duplicar regras críticas. |
| RT-07 | O código estruturante deve adotar MVC e a base relacional deve permanecer normalizada. | A organização de módulos e o modelo físico precisam permitir avaliação e manutenção consistentes. |
| RT-08 | A entrega deve respeitar o calendário e os critérios de avaliação definidos no edital. | O planejamento de incrementos precisa reservar tempo para integração, testes, documentação e apresentação. |

## 4. O que não é restrição

Estas escolhas são importantes, mas pertencem a outras categorias e podem evoluir com registro:

- **Monólito modular orientado a eventos:** decisão de arquitetura atual, não exigência do edital.
- **Fila, cache, provedor de IA e ferramenta de implantação:** escolhas técnicas ainda a decidir.
- **Campos, tabelas, índices e endpoints:** detalhamento de modelo lógico, modelo físico e contratos de API.
- **Meta de resposta em até 3 segundos:** requisito de qualidade proposto, a ser medido e validado; não é uma imposição do negócio.

## 5. Uso nas próximas decisões

Antes de aprovar qualquer funcionalidade, decisão arquitetural ou uso de IA, a equipe deve verificar:

1. ela atende ao público e ao recorte de Aracaju?
2. mantém o papel orientativo e a rastreabilidade das fontes?
3. cabe no escopo do MVP e no prazo da entrega?
4. respeita as tecnologias e critérios técnicos obrigatórios?

Se a resposta for negativa, a decisão precisa ser ajustada, adiada para incremento posterior ou formalmente reavaliada.
