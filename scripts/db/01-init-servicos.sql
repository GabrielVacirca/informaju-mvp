-- Script DDL inicial da Feature 01 (Busca de Serviços) e Feature 02 (Detalhes do Serviço)
-- Criação da tabela servicos e índices trigram para busca rápida por trecho e relevância

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS servicos (
    id VARCHAR(128) PRIMARY KEY,
    versao_publicada_id VARCHAR(128) NOT NULL,
    nome VARCHAR(255) NOT NULL,
    nome_normalizado VARCHAR(255) NOT NULL,
    explicacao_breve TEXT NOT NULL,
    explicacao_normalizada TEXT NOT NULL,
    orgao_id VARCHAR(128) NOT NULL,
    orgao_nome VARCHAR(255) NOT NULL,
    orgao_esfera VARCHAR(32) NOT NULL,
    publicada_em TIMESTAMP WITH TIME ZONE NOT NULL,
    criado_em TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    explicacao TEXT,
    aplicabilidade_descricao TEXT,
    limites_orientacao TEXT,
    conteudo_detalhes_json TEXT,
    categoria_slug VARCHAR(64),
    categoria_nome VARCHAR(128),
    categoria_descricao TEXT
);

-- Índices Trigram para busca textual tolerante a trechos
CREATE INDEX IF NOT EXISTS idx_servicos_nome_trgm ON servicos USING gin (nome_normalizado gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_servicos_explicacao_trgm ON servicos USING gin (explicacao_normalizada gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_servicos_categoria_slug ON servicos (categoria_slug);
