-- =============================================================================
-- Script de Evolução e Seed da Onda 5 (Release 4 / MVP-13: Explorar por Categoria)
-- Popula a tabela normalizada categorias e associa os 12 serviços de Aracaju/SE
-- via chave estrangeira categoria_slug.
-- =============================================================================

INSERT INTO categorias (slug, nome, descricao) VALUES
    ('saude', 'Saúde', 'Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde'),
    ('assistencia-social', 'Assistência Social e Benefícios', 'CRAS, CadÚnico e apoio para famílias e idosos'),
    ('transporte-mobilidade', 'Transporte e Mobilidade', 'Passe livre, cartão de estacionamento e gratuidade no transporte'),
    ('impostos-financas', 'Impostos e Isenções', 'Isenção de IPTU e benefícios fiscais para aposentados e idosos'),
    ('direitos-protecao', 'Direitos e Proteção', 'Orientação jurídica, CREAS e defesa dos direitos da pessoa idosa'),
    ('convivencia-cidade', 'Convivência e Cidade', 'Atividades culturais, inclusão digital e zeladoria urbana')
ON CONFLICT (slug) DO UPDATE SET
    nome = EXCLUDED.nome,
    descricao = EXCLUDED.descricao;

-- 1. Saúde (3 serviços)
UPDATE servicos
SET categoria_slug = 'saude'
WHERE id IN (
    'srv-vacinacao-idoso-01',
    'srv-farmacia-basica-01',
    'srv-atendimento-domiciliar-01'
);

-- 2. Assistência Social e Benefícios (2 serviços)
UPDATE servicos
SET categoria_slug = 'assistencia-social'
WHERE id IN (
    'srv-cras-aracaju-01',
    'srv-cadunico-aracaju-01'
);

-- 3. Transporte e Mobilidade (2 serviços)
UPDATE servicos
SET categoria_slug = 'transporte-mobilidade'
WHERE id IN (
    'srv-estacionamento-idoso-01',
    'srv-passe-livre-idoso-01'
);

-- 4. Impostos e Isenções (1 serviço)
UPDATE servicos
SET categoria_slug = 'impostos-financas'
WHERE id IN (
    'srv-isencao-iptu-01'
);

-- 5. Direitos e Proteção (1 serviço)
UPDATE servicos
SET categoria_slug = 'direitos-protecao'
WHERE id IN (
    'srv-orientacao-juridica-idoso-01'
);

-- 6. Convivência e Cidade (3 serviços)
UPDATE servicos
SET categoria_slug = 'convivencia-cidade'
WHERE id IN (
    'srv-centro-convivencia-idoso-01',
    'srv-iluminacao-publica-01',
    'srv-demonstracao-ausencia-01'
);
