-- Script DDL incremental da Feature 02 (Detalhes do Serviço) - Issue #10
-- Adiciona colunas para explicação completa, aplicabilidade territorial, limites/avisos e payload de detalhes imutáveis

ALTER TABLE servicos
    ADD COLUMN IF NOT EXISTS explicacao TEXT,
    ADD COLUMN IF NOT EXISTS aplicabilidade_descricao TEXT,
    ADD COLUMN IF NOT EXISTS limites_orientacao TEXT,
    ADD COLUMN IF NOT EXISTS conteudo_detalhes_json TEXT;
