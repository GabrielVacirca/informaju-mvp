---
name: postgresql-review
description: Boas práticas de queries, modelagem e uso da extensão pg_trgm no PostgreSQL 18.6 do InformAju.
---

# Boas Práticas PostgreSQL 18.6 & pg_trgm (InformAju)

Diretrizes para consultas de banco de dados, migrações e índices de busca no monólito modular.

## 1. Busca Acelerada por Trecho (`pg_trgm`)
- Para buscas textuais sem correspondência exata, use a extensão `pg_trgm` com índices GIN:
  ```sql
  CREATE INDEX IF NOT EXISTS idx_servicos_nome_trgm ON servicos USING gin (nome_normalizado gin_trgm_ops);
  ```
- No repositório JPA, consulte pelo campo normalizado em minúsculas e sem acentos para garantir que o índice GIN seja utilizado e evite varredura sequencial na tabela inteira (`Seq Scan`).

## 2. Paginação Obrigatória
- Nunca realize `findAll()` sem limite de resultados.
- Toda consulta de catálogo deve receber `Pageable` do Spring Data JPA com limite máximo de 50 itens por página (padrão 20).

## 3. Prevenção de Concorrência e N+1
- Ao consultar relacionamentos, use projeções DTO ou `JOIN FETCH` para evitar o clássico problema de N+1 queries.
- Não altere tabelas de histórico ou governança sem transação gerenciada (`@Transactional`).
