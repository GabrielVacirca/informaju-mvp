-- Script de inicialização do PostgreSQL para o InformAju
-- Habilita a extensão oficial pg_trgm aprovada no ADR-031 para busca acelerada por trecho
CREATE EXTENSION IF NOT EXISTS pg_trgm;
