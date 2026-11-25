-- =============================================================================
-- Script de Seed Expandido para Testes de Usabilidade Humana (Pessoas 50+)
-- Adiciona serviços reais e confirmados de Aracaju para permitir validação
-- de busca textual, paginação (> 10 itens), filtros, canais (Onda 3) e detalhes.
-- =============================================================================

-- 1. Cartão de Estacionamento para Idoso (SMTT Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-estacionamento-idoso-01', 'ver-pub-2026-002',
    'Cartão de Estacionamento para Idoso', 'cartao de estacionamento para idoso',
    'Emissão de credencial oficial que garante o direito de estacionar em vagas reservadas para pessoas a partir de 60 anos em Aracaju.',
    'emissao de credencial oficial que garante o direito de estacionar em vagas reservadas para pessoas a partir de 60 anos em aracaju',
    'org-smtt-aju', 'Superintendência Municipal de Transportes e Trânsito (SMTT)', 'MUNICIPAL',
    '2026-10-15 09:00:00+00', CURRENT_TIMESTAMP,
    'A credencial de estacionamento para pessoa idosa é um documento padronizado nacionalmente, de uso pessoal e intransferível, que deve ser colocado no painel do veículo para uso de vagas demarcadas.',
    'Pessoas com 60 anos completos ou mais residentes em Aracaju/SE.',
    'A credencial tem validade de 5 anos e deve ser renovada antes do vencimento. O veículo não precisa ser de propriedade do idoso, mas este deve estar no veículo no momento do uso da vaga.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-smtt-01",
          "fonteId": "fonte-smtt-portal",
          "nome": "Portal da SMTT Aracaju",
          "orgaoNome": "Prefeitura Municipal de Aracaju",
          "url": "https://www.aracaju.se.gov.br/autarquias/smtt",
          "trechoOuSecao": "Credencial do Idoso",
          "dataNaFonte": "2026-10-05",
          "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": {
            "estado": "ULTIMA_TENTATIVA_SUCESSO",
            "tentativaRegistradaEm": "2026-10-15T08:00:00Z",
            "ultimaVerificacaoBemSucedidaEm": "2026-10-15T08:00:00Z",
            "aviso": null
          }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS",
          "situacao": "COM_ITENS",
          "referenciaIds": ["ref-smtt-01"],
          "itens": [
            {
              "itemId": "item-estac-doc-01", "ordem": 1,
              "texto": "Documento oficial de identidade com foto (RG, CNH ou Carteira Profissional) comprovando idade mínima de 60 anos.",
              "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-smtt-01"], "urlOficial": null
            },
            {
              "itemId": "item-estac-doc-02", "ordem": 2,
              "texto": "Comprovante de residência recente em Aracaju em nome da pessoa idosa ou declaração de residência.",
              "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-smtt-01"], "urlOficial": null
            }
          ]
        },
        {
          "tipo": "ETAPAS",
          "situacao": "COM_ITENS",
          "referenciaIds": ["ref-smtt-01"],
          "itens": [
            {
              "itemId": "item-estac-etapa-01", "ordem": 1,
              "texto": "Acesse o portal da SMTT ou compareça à sede do órgão portando os documentos.",
              "natureza": null, "requerConfirmacaoOficial": true, "referenciaIds": ["ref-smtt-01"], "urlOficial": "https://www.aracaju.se.gov.br/autarquias/smtt"
            },
            {
              "itemId": "item-estac-etapa-02", "ordem": 2,
              "texto": "Aguarde a análise e retire a credencial impressa ou baixe em formato digital.",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-smtt-01"], "urlOficial": null
            }
          ]
        },
        {
          "tipo": "ATENDIMENTO",
          "situacao": "COM_ITENS",
          "referenciaIds": ["ref-smtt-01"],
          "itens": [
            {
              "itemId": "item-estac-atend-01", "ordem": 1,
              "texto": "Sede da SMTT Aracaju",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-smtt-01"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 07h30 às 13h30", "exigeAgendamento": false,
              "contato": "Rua G, 100 - Bairro Inácio Barbosa, Aracaju/SE."
            },
            {
              "itemId": "item-estac-atend-02", "ordem": 2,
              "texto": "Central de Atendimento ao Cidadão SMTT",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-smtt-01"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 07h às 17h", "exigeAgendamento": false,
              "contato": "(79) 3179-1410"
            },
            {
              "itemId": "item-estac-atend-03", "ordem": 3,
              "texto": "Portal Eletrônico da SMTT",
              "natureza": null, "requerConfirmacaoOficial": true, "referenciaIds": ["ref-smtt-01"], "urlOficial": "https://www.aracaju.se.gov.br/autarquias/smtt",
              "canalTipo": "DIGITAL", "horario": "Disponível 24 horas pela internet", "exigeAgendamento": false,
              "contato": "Emissão direta no site da SMTT."
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 2. Carteira da Pessoa Idosa / Passe Livre no Transporte Público (SEMFAS/SMTT)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-passe-livre-idoso-01', 'ver-pub-2026-003',
    'Passe Livre e Carteira da Pessoa Idosa', 'passe livre e carteira da pessoa idosa',
    'Gratuidade no transporte público coletivo urbano para idosos a partir de 65 anos e interestadual para renda até 2 salários mínimos.',
    'gratuidade no transporte publico coletivo urbano para idosos a partir de 65 anos e interestadual para renda ate 2 salarios minimos',
    'org-semfas-aju', 'Secretaria Municipal da Assistência Social (SEMFAS)', 'MUNICIPAL',
    '2026-10-16 11:00:00+00', CURRENT_TIMESTAMP,
    'O benefício garante acesso gratuito aos ônibus municipais de Aracaju para pessoas a partir de 65 anos mediante apresentação de documento oficial, além da Carteira da Pessoa Idosa (federal) para viagens interestaduais gratuitas ou com 50% de desconto.',
    'Pessoas com 60 anos ou mais inscritas no Cadastro Único e idosos a partir de 65 anos.',
    'No transporte urbano municipal, a apresentação do documento de identidade com foto já é suficiente para embarque pela porta dianteira ou traseira, conforme legislação municipal.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-semfas-02", "fonteId": "fonte-semfas-carteira",
          "nome": "Guia de Benefícios SEMFAS", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/assistencia_social", "trechoOuSecao": "Passe Livre da Pessoa Idosa",
          "dataNaFonte": "2026-10-10", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-16T10:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-16T10:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-02"],
          "itens": [
            { "itemId": "item-pl-doc-01", "ordem": 1, "texto": "Documento de identidade oficial com foto e CPF.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-02"], "urlOficial": null },
            { "itemId": "item-pl-doc-02", "ordem": 2, "texto": "Número de Inscrição Social (NIS) atualizado no CadÚnico para viagens interestaduais.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-02"], "urlOficial": null },
            { "itemId": "item-pl-doc-03", "ordem": 3, "texto": "Comprovante de residência em Aracaju.", "natureza": "RECOMENDACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-02"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-02"],
          "itens": [
            { "itemId": "item-pl-etapa-01", "ordem": 1, "texto": "Compareça ao CRAS do seu bairro para consultar o NIS ou emitir a folha resumo.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-02"], "urlOficial": null },
            { "itemId": "item-pl-etapa-02", "ordem": 2, "texto": "Emita a Carteira da Pessoa Idosa digitalmente ou solicite o cartão de bilhetagem eletrônica no Setransp.", "natureza": null, "requerConfirmacaoOficial": true, "referenciaIds": ["ref-semfas-02"], "urlOficial": "https://www.aracaju.se.gov.br/secretarias/assistencia_social" }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-02"],
          "itens": [
            {
              "itemId": "item-pl-atend-01", "ordem": 1, "texto": "Unidades do CRAS (Assistência Social)",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-02"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 07h às 16h", "exigeAgendamento": false,
              "contato": "Procure a unidade do CRAS mais próxima do seu bairro."
            },
            {
              "itemId": "item-pl-atend-02", "ordem": 2, "texto": "Central de Atendimento SEMFAS",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-02"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 17h", "exigeAgendamento": false,
              "contato": "(79) 3179-1450"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 3. Vacinação para a Pessoa Idosa (SMS Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-vacinacao-idoso-01', 'ver-pub-2026-004',
    'Vacinação da Pessoa Idosa nas UBS', 'vacinacao da pessoa idosa nas ubs',
    'Aplicação gratuita de vacinas contra Gripe (Influenza), Covid-19, Pneumocócica e Tétano para idosos nas Unidades Básicas de Saúde.',
    'aplicacao gratuita de vacinas contra gripe influenza covid-19 pneumococica e tetano para idosos nas unidades basicas de saude',
    'org-sms-aju', 'Secretaria Municipal da Saúde (SMS)', 'MUNICIPAL',
    '2026-10-18 08:30:00+00', CURRENT_TIMESTAMP,
    'O calendário nacional de vacinação do idoso protege contra doenças respiratórias e infecções graves. Todas as 45 Unidades Básicas de Saúde de Aracaju oferecem as doses sem necessidade de agendamento.',
    'Pessoas com 60 anos ou mais residentes em Aracaju.',
    'Pessoas acamadas ou com dificuldade severa de locomoção podem solicitar vacinação domiciliar através da equipe de Saúde da Família da UBS de referência.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-sms-01", "fonteId": "fonte-sms-portal",
          "nome": "Portal da Saúde de Aracaju", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/saude", "trechoOuSecao": "Calendário de Vacinas",
          "dataNaFonte": "2026-10-12", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-18T08:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-18T08:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-01"],
          "itens": [
            { "itemId": "item-vac-doc-01", "ordem": 1, "texto": "Documento de identidade com foto e CPF.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null },
            { "itemId": "item-vac-doc-02", "ordem": 2, "texto": "Cartão Nacional de Saúde (Cartão SUS).", "natureza": "RECOMENDACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null },
            { "itemId": "item-vac-doc-03", "ordem": 3, "texto": "Caderneta ou comprovante de vacinação anterior (se possuir).", "natureza": "OBSERVACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-01"],
          "itens": [
            { "itemId": "item-vac-etapa-01", "ordem": 1, "texto": "Dirija-se à Unidade Básica de Saúde (UBS) mais próxima com a documentação.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null },
            { "itemId": "item-vac-etapa-02", "ordem": 2, "texto": "Apresente o documento na sala de vacina e receba a dose indicada com anotação na caderneta.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-01"],
          "itens": [
            {
              "itemId": "item-vac-atend-01", "ordem": 1, "texto": "Salas de Vacinação das UBS de Aracaju",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 07h30 às 16h30", "exigeAgendamento": false,
              "contato": "Atendimento por ordem de chegada nas 45 UBS da capital."
            },
            {
              "itemId": "item-vac-atend-02", "ordem": 2, "texto": "Ouvidoria da Saúde de Aracaju",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-01"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 16h", "exigeAgendamento": false,
              "contato": "(79) 3711-5000"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 4. Farmácia Básica Municipal / Medicamentos Contínuos (SMS Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-farmacia-basica-01', 'ver-pub-2026-005',
    'Retirada de Medicamentos na Farmácia Básica', 'retirada de medicamentos na farmacia basica',
    'Dispensação gratuita de remédios essenciais para pressão, diabetes, colesterol e dores nas farmácias das UBS de Aracaju.',
    'dispensacao gratuita de remedios essenciais para pressao diabetes colesterol e dores nas farmacias das ubs de aracaju',
    'org-sms-aju', 'Secretaria Municipal da Saúde (SMS)', 'MUNICIPAL',
    '2026-10-20 14:00:00+00', CURRENT_TIMESTAMP,
    'O Programa de Assistência Farmacêutica disponibiliza medicamentos da Relação Municipal de Medicamentos Essenciais (REMUME) para pacientes atendidos pelo Sistema Único de Saúde (SUS).',
    'Munícipes de Aracaju com receita médica válida prescrita no âmbito do SUS.',
    'A receita para medicamentos de uso contínuo tem validade estendida de até 180 dias (6 meses). Medicamentos de controle especial exigem receita específica em duas vias.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-sms-02", "fonteId": "fonte-sms-farmacia",
          "nome": "Guia Farmacêutico SMS", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/saude", "trechoOuSecao": "Farmácia Básica",
          "dataNaFonte": "2026-10-15", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-20T12:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-20T12:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-02"],
          "itens": [
            { "itemId": "item-farm-doc-01", "ordem": 1, "texto": "Receita médica original legível e dentro do prazo de validade.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null },
            { "itemId": "item-farm-doc-02", "ordem": 2, "texto": "Documento de identificação oficial com foto do paciente e Cartão do SUS.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null },
            { "itemId": "item-farm-doc-03", "ordem": 3, "texto": "Se retirado por terceiro (filho, vizinho ou cuidador), documento de identidade do responsável pela retirada.", "natureza": "RECOMENDACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-02"],
          "itens": [
            { "itemId": "item-farm-etapa-01", "ordem": 1, "texto": "Apresente a receita no balcão da farmácia da UBS do seu bairro.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null },
            { "itemId": "item-farm-etapa-02", "ordem": 2, "texto": "Confira a quantidade e dosagem entregues pelo profissional de saúde.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-02"],
          "itens": [
            {
              "itemId": "item-farm-atend-01", "ordem": 1, "texto": "Farmácias das Unidades Básicas de Saúde (UBS)",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 08h às 16h", "exigeAgendamento": false,
              "contato": "Balcão da farmácia na sua UBS de referência em Aracaju."
            },
            {
              "itemId": "item-farm-atend-02", "ordem": 2, "texto": "Central de Assistência Farmacêutica",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-02"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 15h", "exigeAgendamento": false,
              "contato": "(79) 3711-5020"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 5. Isenção de IPTU para Idosos e Aposentados (SEMFAZ Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-isencao-iptu-01', 'ver-pub-2026-006',
    'Isenção de IPTU para Aposentados e Idosos', 'isencao de iptu para aposentados e idosos',
    'Solicitação de benefício fiscal que isenta do pagamento de IPTU imóveis residenciais de pessoas idosas ou aposentadas com renda limitada.',
    'solicitacao de beneficio fiscal que isenta do pagamento de iptu imoveis residenciais de pessoas idosas ou aposentadas com renda limitada',
    'org-semfaz-aju', 'Secretaria Municipal da Fazenda (SEMFAZ)', 'MUNICIPAL',
    '2026-10-22 10:00:00+00', CURRENT_TIMESTAMP,
    'A legislação tributária municipal prevê isenção do Imposto Predial e Territorial Urbano para proprietários de imóvel único, utilizado exclusivamente como residência familiar, cuja renda não ultrapasse o teto estabelecido em lei municipal.',
    'Aposentados, pensionistas e idosos com mais de 65 anos residentes em Aracaju.',
    'O pedido de isenção deve ser renovado anualmente conforme calendário divulgado pela Fazenda Municipal.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-semfaz-01", "fonteId": "fonte-semfaz-portal",
          "nome": "Portal do Contribuinte SEMFAZ", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://fazenda.aracaju.se.gov.br/app-semfaz/", "trechoOuSecao": "Isenções e Benefícios Fiscais",
          "dataNaFonte": "2026-10-18", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-22T09:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-22T09:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfaz-01"],
          "itens": [
            { "itemId": "item-iptu-doc-01", "ordem": 1, "texto": "Escritura, certidão de ônus ou comprovante de propriedade do imóvel em Aracaju.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfaz-01"], "urlOficial": null },
            { "itemId": "item-iptu-doc-02", "ordem": 2, "texto": "Extrato de benefício previdenciário do INSS comprovando renda mensal.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfaz-01"], "urlOficial": null },
            { "itemId": "item-iptu-doc-03", "ordem": 3, "texto": "Declaração de que não possui outro imóvel no município de Aracaju.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfaz-01"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfaz-01"],
          "itens": [
            { "itemId": "item-iptu-etapa-01", "ordem": 1, "texto": "Reúna os comprovantes de renda e escritura do imóvel residencial.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfaz-01"], "urlOficial": null },
            { "itemId": "item-iptu-etapa-02", "ordem": 2, "texto": "Abra o processo administrativo presencialmente no Ceac ou via Portal do Contribuinte.", "natureza": null, "requerConfirmacaoOficial": true, "referenciaIds": ["ref-semfaz-01"], "urlOficial": "https://fazenda.aracaju.se.gov.br/app-semfaz/" }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfaz-01"],
          "itens": [
            {
              "itemId": "item-iptu-atend-01", "ordem": 1, "texto": "Central de Atendimento SEMFAZ (Praça General Valadão)",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfaz-01"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 08h às 14h", "exigeAgendamento": true,
              "contato": "Praça General Valadão, 341 - Centro, Aracaju/SE."
            },
            {
              "itemId": "item-iptu-atend-02", "ordem": 2, "texto": "Telefone do Contribuinte SEMFAZ",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfaz-01"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 14h", "exigeAgendamento": false,
              "contato": "(79) 3179-1100"
            },
            {
              "itemId": "item-iptu-atend-03", "ordem": 3, "texto": "Portal Fazenda Aracaju",
              "natureza": null, "requerConfirmacaoOficial": true, "referenciaIds": ["ref-semfaz-01"], "urlOficial": "https://fazenda.aracaju.se.gov.br/app-semfaz/",
              "canalTipo": "DIGITAL", "horario": "Disponível 24 horas", "exigeAgendamento": false,
              "contato": "Abertura de requerimento tributário online."
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 6. Centro de Convivência da Pessoa Idosa (SEMFAS Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-centro-convivencia-idoso-01', 'ver-pub-2026-007',
    'Centro de Convivência e Atividades para Idosos', 'centro de convivencia e atividades para idosos',
    'Espaço público com oficinas culturais, dança, artesanato, palestras e atividades físicas para socialização de pessoas idosas.',
    'espaco publico com oficinas culturais danca artesanato palestras e atividades fisicas para socializacao de pessoas idosas',
    'org-semfas-aju', 'Secretaria Municipal da Assistência Social (SEMFAS)', 'MUNICIPAL',
    '2026-10-23 15:30:00+00', CURRENT_TIMESTAMP,
    'Os Centros de Convivência fortalecem os vínculos comunitários e familiares, estimulando a autonomia e o envelhecimento ativo por meio de atividades lúdicas e recreativas.',
    'Pessoas a partir de 60 anos residentes em Aracaju.',
    'Inscrições sujeitas à disponibilidade de vagas nas turmas de oficinas.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-semfas-03", "fonteId": "fonte-semfas-convivencia",
          "nome": "Assistência Social Aracaju", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/assistencia_social", "trechoOuSecao": "Serviço de Convivência",
          "dataNaFonte": "2026-10-20", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-23T14:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-23T14:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-03"],
          "itens": [
            { "itemId": "item-conv-doc-01", "ordem": 1, "texto": "Documento de identidade oficial com foto.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null },
            { "itemId": "item-conv-doc-02", "ordem": 2, "texto": "Comprovante de residência no município de Aracaju.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null },
            { "itemId": "item-conv-doc-03", "ordem": 3, "texto": "Atestado médico para prática de atividades físicas leves.", "natureza": "RECOMENDACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-03"],
          "itens": [
            { "itemId": "item-conv-etapa-01", "ordem": 1, "texto": "Visite a unidade do Centro de Convivência mais próxima com os documentos.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null },
            { "itemId": "item-conv-etapa-02", "ordem": 2, "texto": "Escolha as modalidades e horários disponíveis e inicie a participação.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-03"],
          "itens": [
            {
              "itemId": "item-conv-atend-01", "ordem": 1, "texto": "Centro de Referência e Convivência do Idoso",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 08h às 17h", "exigeAgendamento": false,
              "contato": "Av. Hermes Fontes, Aracaju/SE."
            },
            {
              "itemId": "item-conv-atend-02", "ordem": 2, "texto": "Telefone de Convivência e Cidadania",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-03"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 16h", "exigeAgendamento": false,
              "contato": "(79) 3179-1460"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 7. Atendimento Domiciliar de Saúde / Programa Melhor em Casa (SMS Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-atendimento-domiciliar-01', 'ver-pub-2026-008',
    'Atendimento Domiciliar de Saúde para Idosos Acamados', 'atendimento domiciliar de saude para idosos acamados',
    'Visitas médicas, de enfermagem e fisioterapia em casa para idosos com limitação severa de locomoção em Aracaju.',
    'visitas medicas de enfermagem e fisioterapia em casa para idosos com limitacao severa de locomocao em aracaju',
    'org-sms-aju', 'Secretaria Municipal da Saúde (SMS)', 'MUNICIPAL',
    '2026-10-24 16:00:00+00', CURRENT_TIMESTAMP,
    'O serviço de Atenção Domiciliar garante assistência médica e multidisciplinar contínua para pessoas idosas que não têm condições físicas de comparecer à Unidade Básica de Saúde.',
    'Idosos acamados ou com mobilidade restrita cadastrados na rede municipal de saúde de Aracaju.',
    'A inclusão no programa requer avaliação prévia da equipe de Saúde da Família responsável pela área.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-sms-03", "fonteId": "fonte-sms-domiciliar",
          "nome": "Atenção Primária SMS Aracaju", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/saude", "trechoOuSecao": "Melhor em Casa",
          "dataNaFonte": "2026-10-20", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-24T15:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-24T15:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-03"],
          "itens": [
            { "itemId": "item-dom-doc-01", "ordem": 1, "texto": "Relatório ou laudo médico apontando a condição clínica e a impossibilidade de locomoção.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-03"], "urlOficial": null },
            { "itemId": "item-dom-doc-02", "ordem": 2, "texto": "Documento de identidade e Cartão SUS do paciente idoso.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-03"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-03"],
          "itens": [
            { "itemId": "item-dom-etapa-01", "ordem": 1, "texto": "Um familiar ou cuidador deve procurar a UBS do bairro com os documentos.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-03"], "urlOficial": null },
            { "itemId": "item-dom-etapa-02", "ordem": 2, "texto": "A equipe de Saúde da Família agenda visita domiciliar de acolhimento e triagem.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-03"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-sms-03"],
          "itens": [
            {
              "itemId": "item-dom-atend-01", "ordem": 1, "texto": "Unidade Básica de Saúde da sua região",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-03"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 07h às 17h", "exigeAgendamento": false,
              "contato": "O familiar pode solicitar presencialmente na recepção da UBS."
            },
            {
              "itemId": "item-dom-atend-02", "ordem": 2, "texto": "Coordenação do Melhor em Casa",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-sms-03"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 16h", "exigeAgendamento": false,
              "contato": "(79) 3711-5030"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 8. Cadastro Único (CadÚnico) - Inscrição e Atualização (SEMFAS Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-cadunico-aracaju-01', 'ver-pub-2026-009',
    'Cadastro Único (CadÚnico) - Atualização e Inscrição', 'cadastro unico cadunico atualizacao e inscricao',
    'Inscrição e atualização obrigatória para famílias de baixa renda acessarem Bolsa Família, BPC/LOAS e Tarifa Social de Energia.',
    'inscricao e atualizacao obrigatoria para familias de baixa renda acessarem bolsa familia bpc loas e tarifa social de energia',
    'org-semfas-aju', 'Secretaria Municipal da Assistência Social (SEMFAS)', 'MUNICIPAL',
    '2026-10-25 10:00:00+00', CURRENT_TIMESTAMP,
    'O Cadastro Único reúne informações sobre as famílias brasileiras em situação de vulnerabilidade, sendo a principal porta de entrada para mais de 30 programas sociais federais, estaduais e municipais.',
    'Famílias com renda mensal de até meio salário mínimo por pessoa que residem em Aracaju.',
    'A atualização cadastral deve ser feita a cada dois anos ou sempre que houver mudança de endereço, renda, telefone ou membros da família.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-semfas-04", "fonteId": "fonte-semfas-cadunico",
          "nome": "Portal SEMFAS CadÚnico", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/assistencia_social", "trechoOuSecao": "CadÚnico Aracaju",
          "dataNaFonte": "2026-10-22", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-25T09:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-25T09:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-04"],
          "itens": [
            { "itemId": "item-cad-doc-01", "ordem": 1, "texto": "CPF ou Título de Eleitor do Responsável Familiar.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null },
            { "itemId": "item-cad-doc-02", "ordem": 2, "texto": "Certidão de nascimento ou documento de identidade de todos que moram na casa.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null },
            { "itemId": "item-cad-doc-03", "ordem": 3, "texto": "Comprovante de residência atualizado com CEP do município de Aracaju.", "natureza": "RECOMENDACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-04"],
          "itens": [
            { "itemId": "item-cad-etapa-01", "ordem": 1, "texto": "Agende o atendimento no CRAS ou compareça à unidade que atende seu território.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null },
            { "itemId": "item-cad-etapa-02", "ordem": 2, "texto": "Responda à entrevista com o entrevistador social e assine o comprovante de cadastramento.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-04"],
          "itens": [
            {
              "itemId": "item-cad-atend-01", "ordem": 1, "texto": "Central do CadÚnico Aracaju / CRAS",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 07h às 16h", "exigeAgendamento": true,
              "contato": "Agendamento pelo portal ou presencialmente no CRAS do bairro."
            },
            {
              "itemId": "item-cad-atend-02", "ordem": 2, "texto": "Telefone de Informações do CadÚnico",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-04"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Dias úteis, das 08h às 17h", "exigeAgendamento": false,
              "contato": "(79) 3179-1470"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 9. Iluminação Pública e Reparo de Lâmpadas (EMURB Aracaju)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-iluminacao-publica-01', 'ver-pub-2026-010',
    'Solicitação de Reparo de Iluminação Pública', 'solicitacao de reparo de iluminacao publica',
    'Pedido de conserto e substituição de lâmpadas apagadas ou com defeito em postes das ruas de Aracaju.',
    'pedido de conserto e substituicao de lampadas apagadas ou com defeito em postes das ruas de aracaju',
    'org-emurb-aju', 'Empresa Municipal de Obras e Urbanização (EMURB)', 'MUNICIPAL',
    '2026-10-26 12:00:00+00', CURRENT_TIMESTAMP,
    'Serviço destinado à manutenção da rede de iluminação das vias públicas e praças de Aracaju, promovendo segurança e visibilidade para a comunidade.',
    'Moradores de qualquer bairro ou povoado do município de Aracaju.',
    'Vandalismo ou roubo de cabos podem demandar prazo maior para reativação do trecho.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-emurb-01", "fonteId": "fonte-emurb-iluminacao",
          "nome": "Disque Iluminação Aracaju", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/empresas/emurb", "trechoOuSecao": "Iluminação Pública",
          "dataNaFonte": "2026-10-20", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-26T11:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-26T11:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-emurb-01"],
          "itens": [
            { "itemId": "item-ilu-doc-01", "ordem": 1, "texto": "Endereço completo da rua e número do imóvel em frente ao poste apagado.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-emurb-01"], "urlOficial": null },
            { "itemId": "item-ilu-doc-02", "ordem": 2, "texto": "Ponto de referência para facilitar a localização da equipe técnica.", "natureza": "RECOMENDACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-emurb-01"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-emurb-01"],
          "itens": [
            { "itemId": "item-ilu-etapa-01", "ordem": 1, "texto": "Ligue para o Disque Iluminação ou informe presencialmente na sede da EMURB.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-emurb-01"], "urlOficial": null },
            { "itemId": "item-ilu-etapa-02", "ordem": 2, "texto": "Guarde o número de protocolo para acompanhar a visita da equipe em até 72 horas.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-emurb-01"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-emurb-01"],
          "itens": [
            {
              "itemId": "item-ilu-atend-01", "ordem": 1, "texto": "Disque Iluminação Aracaju (Gratuito)",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-emurb-01"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Segunda a sábado, das 07h às 22h", "exigeAgendamento": false,
              "contato": "(79) 3179-1600"
            },
            {
              "itemId": "item-ilu-atend-02", "ordem": 2, "texto": "Sede da EMURB",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-emurb-01"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Dias úteis, das 08h às 14h", "exigeAgendamento": false,
              "contato": "Av. Augusto Franco, 3340 - Bairro Ponto Novo, Aracaju/SE."
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 10. Balcão de Orientação Jurídica e Direitos da Pessoa Idosa (SEMFAS)
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-orientacao-juridica-idoso-01', 'ver-pub-2026-011',
    'Orientação Jurídica e Proteção à Pessoa Idosa', 'orientacao juridica e protecao a pessoa idosa',
    'Apoio jurídico, mediação de conflitos familiares e denúncias de violência contra idosos através do CREAS em Aracaju.',
    'apoio juridico mediacao de conflitos familiares e denuncias de violencia contra idosos atraves do creas em aracaju',
    'org-semfas-aju', 'Secretaria Municipal da Assistência Social (SEMFAS)', 'MUNICIPAL',
    '2026-10-27 14:00:00+00', CURRENT_TIMESTAMP,
    'O Centro de Referência Especializado de Assistência Social (CREAS) oferece acolhimento psicológico e orientação jurídica para idosos vítimas de negligência, violência financeira ou maus-tratos.',
    'Pessoas idosas em situação de violação de direitos ou familiares em busca de mediação.',
    'Em casos de emergência policial com risco imediato de violência, acione a Polícia Militar pelo 190 ou Disque 100.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-semfas-05", "fonteId": "fonte-semfas-creas",
          "nome": "Proteção Social Especial SEMFAS", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/assistencia_social", "trechoOuSecao": "CREAS Idoso",
          "dataNaFonte": "2026-10-20", "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-27T13:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-27T13:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-05"],
          "itens": [
            { "itemId": "item-jur-doc-01", "ordem": 1, "texto": "Documento de identificação com foto do solicitante ou da pessoa idosa.", "natureza": "OBRIGATORIO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-05"], "urlOficial": null },
            { "itemId": "item-jur-doc-02", "ordem": 2, "texto": "Relato ou documentos relacionados ao conflito (se houver).", "natureza": "OBSERVACAO", "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-05"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ETAPAS", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-05"],
          "itens": [
            { "itemId": "item-jur-etapa-01", "ordem": 1, "texto": "Procure a unidade do CREAS do seu distrito em Aracaju.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-05"], "urlOficial": null },
            { "itemId": "item-jur-etapa-02", "ordem": 2, "texto": "Passe pela escuta qualificada com assistente social e advogado.", "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-05"], "urlOficial": null }
          ]
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "COM_ITENS", "referenciaIds": ["ref-semfas-05"],
          "itens": [
            {
              "itemId": "item-jur-atend-01", "ordem": 1, "texto": "CREAS - Centro Especializado de Assistência Social",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-05"], "urlOficial": null,
              "canalTipo": "PRESENCIAL", "horario": "Segunda a sexta-feira, das 08h às 17h", "exigeAgendamento": false,
              "contato": "Unidades nos bairros Siqueira Campos, São Conrado e Centro."
            },
            {
              "itemId": "item-jur-atend-02", "ordem": 2, "texto": "Disque Denúncia e Proteção Social",
              "natureza": null, "requerConfirmacaoOficial": false, "referenciaIds": ["ref-semfas-05"], "urlOficial": null,
              "canalTipo": "TELEFONICO", "horario": "Atendimento 24 horas", "exigeAgendamento": false,
              "contato": "(79) 3179-1480"
            }
          ]
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;

-- 11. Serviço de Demonstração de Ausência Conhecida (RN-05) - Sem Dados Confirmados
INSERT INTO servicos (
    id, versao_publicada_id, nome, nome_normalizado, explicacao_breve, explicacao_normalizada,
    orgao_id, orgao_nome, orgao_esfera, publicada_em, criado_em, explicacao, aplicabilidade_descricao, limites_orientacao, conteudo_detalhes_json
) VALUES (
    'srv-demonstracao-ausencia-01', 'ver-pub-2026-012',
    'Oficinas de Inclusão Digital da Terceira Idade', 'oficinas de inclusao digital da terceira idade',
    'Cursos práticos de uso de celular, WhatsApp e internet para idosos em telecentros comunitários.',
    'cursos praticos de uso de celular whatsapp e internet para idosos em telecentros comunitarios',
    'org-secesp-aju', 'Secretaria Municipal de Juventude e Esporte (SECESP)', 'MUNICIPAL',
    '2026-10-28 09:00:00+00', CURRENT_TIMESTAMP,
    'Serviço pedagógico gratuito voltado à alfabetização digital de pessoas 50+, ensinando o uso seguro de smartphones, aplicativos de mensagens e portais de serviços públicos.',
    'Pessoas com 50 anos ou mais domiciliadas em Aracaju.',
    'Novas turmas abertas semestralmente conforme calendário do telecentro.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-secesp-01", "fonteId": "fonte-secesp-portal",
          "nome": "Portal da Juventude e Esporte", "orgaoNome": "Prefeitura de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/sejesp", "trechoOuSecao": "Inclusão Digital",
          "dataNaFonte": "2026-10-25", "camposSustentados": ["nome", "explicacao"],
          "verificacao": { "estado": "ULTIMA_TENTATIVA_SUCESSO", "tentativaRegistradaEm": "2026-10-28T08:00:00Z", "ultimaVerificacaoBemSucedidaEm": "2026-10-28T08:00:00Z", "aviso": null }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS", "situacao": "SEM_DADOS_CONFIRMADOS", "referenciaIds": ["ref-secesp-01"],
          "itens": []
        },
        {
          "tipo": "ETAPAS", "situacao": "SEM_DADOS_CONFIRMADOS", "referenciaIds": ["ref-secesp-01"],
          "itens": []
        },
        {
          "tipo": "ATENDIMENTO", "situacao": "SEM_DADOS_CONFIRMADOS", "referenciaIds": ["ref-secesp-01"],
          "itens": []
        }
      ]
    }'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome, nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve, explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;
