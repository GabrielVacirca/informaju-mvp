-- Script de Seed para Homologação e Demonstração da Feature 02 e Onda 2 (Detalhes do Serviço)
-- Serviço oficial: Atendimento Social no CRAS (SEMFAS - Aracaju/SE)

INSERT INTO orgaos (id, nome, esfera) VALUES (
    'org-semfas-aju',
    'Secretaria Municipal da Assistência Social (SEMFAS)',
    'MUNICIPAL'
) ON CONFLICT (id) DO UPDATE SET
    nome = EXCLUDED.nome,
    esfera = EXCLUDED.esfera;

INSERT INTO servicos (
    id,
    versao_publicada_id,
    nome,
    nome_normalizado,
    explicacao_breve,
    explicacao_normalizada,
    orgao_id,
    publicada_em,
    criado_em,
    explicacao,
    aplicabilidade_descricao,
    limites_orientacao,
    conteudo_detalhes_json
) VALUES (
    'srv-cras-aracaju-01',
    'ver-pub-2026-001',
    'Atendimento Social no CRAS',
    'atendimento social no cras',
    'Apoio e acolhimento para famílias em vulnerabilidade social, cadastro em programas sociais e solicitação de auxílios em Aracaju.',
    'apoio e acolhimento para familias em vulnerabilidade social cadastro em programas sociais e solicitacao de auxilios em aracaju',
    'org-semfas-aju',
    '2026-10-14 10:00:00+00',
    CURRENT_TIMESTAMP,
    'O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais do município. Nele, a família pode se inscrever ou atualizar o Cadastro Único (CadÚnico), solicitar auxílios e receber acompanhamento com assistentes sociais.',
    'Disponível para residentes de Aracaju/SE em situação de vulnerabilidade social ou que necessitam de acesso a benefícios públicos.',
    'As informações contidas neste guia são informativas e baseadas em dados oficiais. O atendimento definitivo depende da avaliação técnica presencial no CRAS da sua região.',
    '{
      "referencias": [
        {
          "referenciaId": "ref-semfas-01",
          "fonteId": "fonte-semfas-portal",
          "nome": "Portal da Assistência Social de Aracaju",
          "orgaoNome": "Prefeitura Municipal de Aracaju",
          "url": "https://www.aracaju.se.gov.br/secretarias/assistencia_social",
          "trechoOuSecao": "Serviços CRAS",
          "dataNaFonte": "2026-10-01",
          "camposSustentados": ["nome", "explicacao", "blocos"],
          "verificacao": {
            "estado": "ULTIMA_TENTATIVA_SUCESSO",
            "tentativaRegistradaEm": "2026-10-14T08:00:00Z",
            "ultimaVerificacaoBemSucedidaEm": "2026-10-14T08:00:00Z",
            "aviso": null
          }
        }
      ],
      "blocos": [
        {
          "tipo": "DOCUMENTOS_REQUISITOS",
          "situacao": "COM_ITENS",
          "referenciaIds": ["ref-semfas-01"],
          "itens": [
            {
              "itemId": "item-doc-01",
              "ordem": 1,
              "texto": "Documento de identidade com foto (RG ou CNH) de todos que moram na casa.",
              "natureza": "OBRIGATORIO",
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            },
            {
              "itemId": "item-doc-02",
              "ordem": 2,
              "texto": "Comprovante de residência atualizado no município de Aracaju (conta de água ou luz).",
              "natureza": "RECOMENDACAO",
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            }
          ]
        },
        {
          "tipo": "ETAPAS",
          "situacao": "COM_ITENS",
          "referenciaIds": ["ref-semfas-01"],
          "itens": [
            {
              "itemId": "item-etapa-01",
              "ordem": 1,
              "texto": "Compareça ao CRAS mais próximo do seu bairro levando os documentos originais.",
              "natureza": null,
              "requerConfirmacaoOficial": true,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": "https://www.aracaju.se.gov.br/secretarias/assistencia_social"
            },
            {
              "itemId": "item-etapa-02",
              "ordem": 2,
              "texto": "Realize a entrevista inicial com a equipe de assistência social.",
              "natureza": null,
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null
            }
          ]
        },
        {
          "tipo": "ATENDIMENTO",
          "situacao": "COM_ITENS",
          "referenciaIds": ["ref-semfas-01"],
          "itens": [
            {
              "itemId": "item-atend-01",
              "ordem": 1,
              "texto": "Centro de Referência de Assistência Social - CRAS",
              "natureza": null,
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null,
              "canalTipo": "PRESENCIAL",
              "horario": "Segunda a sexta-feira, das 07h às 16h",
              "exigeAgendamento": false,
              "contato": "Procure a unidade do CRAS mais próxima do seu território em Aracaju/SE."
            },
            {
              "itemId": "item-atend-02",
              "ordem": 2,
              "texto": "Central de Atendimento da Assistência Social",
              "natureza": null,
              "requerConfirmacaoOficial": false,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": null,
              "canalTipo": "TELEFONICO",
              "horario": "Segunda a sexta-feira, das 08h às 17h",
              "exigeAgendamento": false,
              "contato": "(79) 3179-1450"
            },
            {
              "itemId": "item-atend-03",
              "ordem": 3,
              "texto": "Portal Oficial de Serviços SEMFAS",
              "natureza": null,
              "requerConfirmacaoOficial": true,
              "referenciaIds": ["ref-semfas-01"],
              "urlOficial": "https://www.aracaju.se.gov.br/secretarias/assistencia_social",
              "canalTipo": "DIGITAL",
              "horario": "Disponível 24 horas pela internet",
              "exigeAgendamento": true,
              "contato": "Agendamento e orientações online no portal oficial."
            }
          ]
        }
      ]
    }'
)
ON CONFLICT (id) DO UPDATE SET
    versao_publicada_id = EXCLUDED.versao_publicada_id,
    nome = EXCLUDED.nome,
    nome_normalizado = EXCLUDED.nome_normalizado,
    explicacao_breve = EXCLUDED.explicacao_breve,
    explicacao_normalizada = EXCLUDED.explicacao_normalizada,
    orgao_id = EXCLUDED.orgao_id,
    publicada_em = EXCLUDED.publicada_em,
    explicacao = EXCLUDED.explicacao,
    aplicabilidade_descricao = EXCLUDED.aplicabilidade_descricao,
    limites_orientacao = EXCLUDED.limites_orientacao,
    conteudo_detalhes_json = EXCLUDED.conteudo_detalhes_json;
