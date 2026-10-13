# Contexto operacional para qualquer IA ou integrante da equipe

## Objetivo

O InformAju é uma solução digital para ajudar pessoas com 50 anos ou mais, inicialmente em Aracaju, a encontrar, compreender e verificar informações sobre serviços públicos e governamentais.

O produto organiza o caminho até a fonte oficial. Ele não substitui órgãos públicos, não garante direitos e não trata IA como autoridade final.

## Leitura obrigatória antes de agir

1. `README.md`
2. `consolidacao-codex/development/BASELINE-DE-DESENVOLVIMENTO.md`
3. `consolidacao-codex/development/CONTEXTO-PARA-IAS-E-ACORDO-DE-TRABALHO.md`
4. `consolidacao-codex/development/RESTRICOES-DE-NEGOCIO-E-TECNICAS.md`
5. `consolidacao-codex/development/arquitetura/README.md`
6. `consolidacao-codex/tasks/todo.md`

Consulte o edital original em `fontes-originais/Projeto MVP 4 Periodo/Docs/01-Edital/EDITAL Nº 02 - MVP SILVER ECONOMY 2026.2.pdf` sempre que houver dúvida sobre uma obrigação acadêmica ou tecnológica.

## Onde o projeto parou

O trabalho está na consolidação da arquitetura, antes do desenvolvimento do produto.

O modelo lógico de publicação foi aprovado por Gabriel em 13/10/2026 e está em `consolidacao-codex/development/arquitetura/MODELO-LOGICO-DE-PUBLICACAO.md`. O ADR-005 permite ao revisor autorizado decidir mudanças rotineiras com evidência clara e exige confirmação adicional para casos sensíveis ou ambíguos. O ADR-006 atribui a Gabriel, como PO, a gestão do papel de revisor. O ADR-007 define Gabriel como único revisor humano inicial de código e conteúdo; a IA auxilia o code review, mas não publica conteúdo. O ADR-008 define login próprio e área interna do InformAju para revisão de conteúdo. O ADR-009 permite corrigir a candidata por integrante da equipe com conta interna e acesso restrito; Gabriel faz a decisão final. O ADR-010 define Gabriel como único administrador inicial de conteúdo, que concede e revoga os papéis independentes de editor de candidata e revisor. Pelo ADR-011, qualquer editor autorizado pode corrigir qualquer candidata da fila, sem atribuição por caso. Pelo ADR-012, toda correção salva exige fonte oficial comprobatória; pelo ADR-013, comentário textual do editor é opcional. Pelo ADR-014, a operação interna de conteúdo fica somente na Web no MVP; pelo ADR-015, contas internas entram só por convite de Gabriel. A próxima ação é consolidar tecnicamente a Tarefa 2 (papéis, credenciais, sessão e auditoria) para validação; triagem e fila também seguem em proposta. Consulte `consolidacao-codex/development/arquitetura/PROPOSTA-TRIAGEM-REVISAO.md` e `consolidacao-codex/development/arquitetura/PROPOSTA-AUTORIZACAO-AUDITORIA.md`.

## Decisões aprovadas

- Público prioritário: pessoas 50+ em Aracaju e familiares que as apoiam.
- Catálogo inicial: serviços úteis no contexto de Aracaju, com fontes oficiais verificáveis.
- Escopo MVP: busca, detalhes, fonte oficial, documentos, etapas, canais, atualização, acessibilidade de texto, busca por necessidade, linguagem simples e categorias; consulte a Baseline para a ordem por ondas.
- IA: apoio para descoberta e compreensão; não inventa direitos, documentos, prazos, locais ou procedimentos.
- Atualização: detecção automatizada de mudanças em fontes oficiais; toda alteração pública exige revisão humana por pessoa autorizada.
- Fonte indisponível: exibir a última informação publicada com aviso de possível desatualização e acesso ao canal oficial.
- Arquitetura: monólito modular orientado a eventos, não microserviços no MVP.
- Tecnologias do edital: React Web; React Native ou Flutter Mobile; Java, Spring Boot e Hibernate; banco relacional; IA real por API.

## Regras para uma IA colaborar

- Não inventar requisitos, decisões, dados públicos ou conteúdo do edital.
- Diferenciar decisão aprovada, proposta pendente e hipótese.
- Ler somente os documentos necessários à tarefa, mas sempre começar pela Baseline e pelas restrições quando houver mudança de produto ou arquitetura.
- Registrar decisões relevantes em documentação versionada antes de código.
- Para alterações de código, trabalhar em tarefas pequenas, testar, documentar e submeter a revisão humana.
- Não publicar conteúdo do catálogo, alterar fontes ou expor dados sem a governança definida pela equipe.

## Entregas já preservadas

- Documentação de produto, arquitetura, backlog e regras: `consolidacao-codex/development/`.
- Apresentação MVP Canvas e roteiros: `consolidacao-codex/apresentacao/`.
- Handoff visual e identidade: `consolidacao-codex/entrega/`.
- Edital, vídeos e registros originais da Lean Inception: `fontes-originais/`.
- Landing page e seus materiais: `fontes-originais/Projeto MVP 4 Periodo/Docs/Landing Page InformAju/`.
