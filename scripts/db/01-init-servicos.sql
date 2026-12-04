-- =============================================================================
-- Script DDL Inicial Normalizado (3FN) do Catálogo InformAju
-- Tabelas: orgaos, categorias e servicos + extensão e índices GIN pg_trgm
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS orgaos (
    id VARCHAR(128) PRIMARY KEY,
    nome VARCHAR(255) NOT NULL,
    esfera VARCHAR(32) NOT NULL,
    criado_em TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS categorias (
    slug VARCHAR(64) PRIMARY KEY,
    nome VARCHAR(128) NOT NULL,
    descricao TEXT NOT NULL,
    criado_em TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS servicos (
    id VARCHAR(128) PRIMARY KEY,
    versao_publicada_id VARCHAR(128) NOT NULL,
    nome VARCHAR(255) NOT NULL,
    nome_normalizado VARCHAR(255) NOT NULL,
    explicacao_breve TEXT NOT NULL,
    explicacao_normalizada TEXT NOT NULL,
    orgao_id VARCHAR(128) NOT NULL,
    categoria_slug VARCHAR(64),
    publicada_em TIMESTAMP WITH TIME ZONE NOT NULL,
    criado_em TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    explicacao TEXT,
    aplicabilidade_descricao TEXT,
    limites_orientacao TEXT,
    conteudo_detalhes_json TEXT,
    CONSTRAINT fk_servicos_orgao FOREIGN KEY (orgao_id) REFERENCES orgaos (id),
    CONSTRAINT fk_servicos_categoria FOREIGN KEY (categoria_slug) REFERENCES categorias (slug)
);

-- Migração idempotente caso o volume local já existisse antes da normalização 3FN
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'servicos' AND column_name = 'orgao_nome'
    ) THEN
        EXECUTE '
            INSERT INTO orgaos (id, nome, esfera)
            SELECT DISTINCT orgao_id, orgao_nome, orgao_esfera
            FROM servicos
            WHERE orgao_id IS NOT NULL
            ON CONFLICT (id) DO UPDATE SET
                nome = EXCLUDED.nome,
                esfera = EXCLUDED.esfera
        ';
        ALTER TABLE servicos DROP COLUMN IF EXISTS orgao_nome;
        ALTER TABLE servicos DROP COLUMN IF EXISTS orgao_esfera;
    END IF;

    ALTER TABLE servicos ADD COLUMN IF NOT EXISTS categoria_slug VARCHAR(64);

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'servicos' AND column_name = 'categoria_nome'
    ) THEN
        EXECUTE '
            INSERT INTO categorias (slug, nome, descricao)
            SELECT DISTINCT categoria_slug, categoria_nome, COALESCE(categoria_descricao, '''')
            FROM servicos
            WHERE categoria_slug IS NOT NULL AND categoria_slug <> '''' AND categoria_nome IS NOT NULL
            ON CONFLICT (slug) DO UPDATE SET
                nome = EXCLUDED.nome,
                descricao = EXCLUDED.descricao
        ';
        ALTER TABLE servicos DROP COLUMN IF EXISTS categoria_nome;
        ALTER TABLE servicos DROP COLUMN IF EXISTS categoria_descricao;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_servicos_orgao'
    ) THEN
        ALTER TABLE servicos
            ADD CONSTRAINT fk_servicos_orgao FOREIGN KEY (orgao_id) REFERENCES orgaos (id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_servicos_categoria'
    ) THEN
        ALTER TABLE servicos
            ADD CONSTRAINT fk_servicos_categoria FOREIGN KEY (categoria_slug) REFERENCES categorias (slug);
    END IF;
END $$;

-- Índices GIN Trigram para busca textual tolerante a trechos e índices B-tree de chave estrangeira
CREATE INDEX IF NOT EXISTS idx_servicos_nome_trgm ON servicos USING gin (nome_normalizado gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_servicos_explicacao_trgm ON servicos USING gin (explicacao_normalizada gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_servicos_orgao_id ON servicos (orgao_id);
CREATE INDEX IF NOT EXISTS idx_servicos_categoria_slug ON servicos (categoria_slug);
