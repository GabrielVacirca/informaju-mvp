-- =============================================================================
-- Script de Evolução e Seed da Onda 5 (Release 4 / MVP-13: Explorar por Categoria)
-- Adiciona colunas de categoria na tabela servicos de forma idempotente,
-- cria índice B-tree e categoriza os 12 serviços publicados de Aracaju/SE.
-- =============================================================================

ALTER TABLE servicos
    ADD COLUMN IF NOT EXISTS categoria_slug VARCHAR(64),
    ADD COLUMN IF NOT EXISTS categoria_nome VARCHAR(128),
    ADD COLUMN IF NOT EXISTS categoria_descricao TEXT;

CREATE INDEX IF NOT EXISTS idx_servicos_categoria_slug ON servicos (categoria_slug);

-- 1. Saúde (3 serviços)
UPDATE servicos
SET categoria_slug = 'saude',
    categoria_nome = 'Saúde',
    categoria_descricao = 'Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde'
WHERE id IN (
    'srv-vacinacao-idoso-01',
    'srv-farmacia-basica-01',
    'srv-atendimento-domiciliar-01'
);

-- 2. Assistência Social e Benefícios (2 serviços)
UPDATE servicos
SET categoria_slug = 'assistencia-social',
    categoria_nome = 'Assistência Social e Benefícios',
    categoria_descricao = 'CRAS, CadÚnico e apoio para famílias e idosos'
WHERE id IN (
    'srv-cras-aracaju-01',
    'srv-cadunico-aracaju-01'
);

-- 3. Transporte e Mobilidade (2 serviços)
UPDATE servicos
SET categoria_slug = 'transporte-mobilidade',
    categoria_nome = 'Transporte e Mobilidade',
    categoria_descricao = 'Passe livre, cartão de estacionamento e gratuidade no transporte'
WHERE id IN (
    'srv-estacionamento-idoso-01',
    'srv-passe-livre-idoso-01'
);

-- 4. Impostos e Isenções (1 serviço)
UPDATE servicos
SET categoria_slug = 'impostos-financas',
    categoria_nome = 'Impostos e Isenções',
    categoria_descricao = 'Isenção de IPTU e benefícios fiscais para aposentados e idosos'
WHERE id IN (
    'srv-isencao-iptu-01'
);

-- 5. Direitos e Proteção (1 serviço)
UPDATE servicos
SET categoria_slug = 'direitos-protecao',
    categoria_nome = 'Direitos e Proteção',
    categoria_descricao = 'Orientação jurídica, CREAS e defesa dos direitos da pessoa idosa'
WHERE id IN (
    'srv-orientacao-juridica-idoso-01'
);

-- 6. Convivência e Cidade (3 serviços)
UPDATE servicos
SET categoria_slug = 'convivencia-cidade',
    categoria_nome = 'Convivência e Cidade',
    categoria_descricao = 'Atividades culturais, inclusão digital e zeladoria urbana'
WHERE id IN (
    'srv-centro-convivencia-idoso-01',
    'srv-iluminacao-publica-01',
    'srv-demonstracao-ausencia-01'
);
