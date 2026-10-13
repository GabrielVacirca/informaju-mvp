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

O modelo lógico de publicação, agora na versão 1.1.0, está em `consolidacao-codex/development/arquitetura/MODELO-LOGICO-DE-PUBLICACAO.md`. Seu núcleo e a extensão de autorização/auditoria foram aprovados por Gabriel em 13/10/2026. Os ADR-005 a ADR-015 registram a revisão humana, Gabriel como administrador e único revisor inicial, os papéis independentes, o login próprio, a correção de candidata com fonte oficial, a área interna somente Web e os convites. O ADR-016 aprova a especificação técnica de credenciais, sessão, autorização, histórico e concorrência em `consolidacao-codex/development/arquitetura/PROPOSTA-AUTORIZACAO-AUDITORIA.md` v1.0.0. A Tarefa 2 está concluída no nível de arquitetura. A Tarefa 3 tem uma proposta única de aviso público em `consolidacao-codex/development/arquitetura/PROPOSTA-AVISO-DESATUALIZACAO.md` v0.1.0, ainda pendente de validação; o texto original do aviso já consta da política aprovada. Triagem e fila detalhadas seguem em proposta em `consolidacao-codex/development/arquitetura/PROPOSTA-TRIAGEM-REVISAO.md`. Não iniciar implementação antes do checkpoint de arquitetura de referência.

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
