import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/detalhe_servico.dart';
import 'package:informaju_mobile/data/models/bloco_publicado.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';

void main() {
  group('DetalheServico DTOs (ADR-021 / ADR-017)', () {
    final payloadValido = {
      'data': {
        'servicoId': 'srv-cras-aracaju-01',
        'versaoPublicadaId': 'ver-pub-2026-001',
        'nome': 'Atendimento Social no CRAS',
        'explicacao': 'O Centro de Referência de Assistência Social (CRAS) é a porta de entrada...',
        'orgao': {
          'orgaoId': 'org-semfas-aju',
          'nome': 'Secretaria Municipal da Assistência Social',
          'esfera': 'MUNICIPAL'
        },
        'aplicabilidade': {
          'municipio': 'Aracaju',
          'uf': 'SE',
          'descricao': 'Disponível para residentes de Aracaju/SE em situação de vulnerabilidade.'
        },
        'publicadaEm': '2026-10-14T10:00:00Z',
        'limitesOrientacao': 'As informações contidas neste guia são informativas...',
        'referencias': [
          {
            'referenciaId': 'ref-semfas-01',
            'fonteId': 'fonte-semfas-portal',
            'nome': 'Portal da Assistência Social de Aracaju',
            'orgaoNome': 'Prefeitura Municipal de Aracaju',
            'url': 'https://www.aracaju.se.gov.br/assistenciasocial',
            'trechoOuSecao': 'Serviços CRAS',
            'dataNaFonte': '2026-10-01',
            'camposSustentados': ['nome', 'explicacao'],
            'verificacao': {
              'estado': 'ULTIMA_TENTATIVA_FALHOU',
              'tentativaRegistradaEm': '2026-10-14T08:00:00Z',
              'ultimaVerificacaoBemSucedidaEm': null,
              'aviso': {
                'codigo': 'FALHA_DE_FONTE',
                'fonteId': 'fonte-semfas-portal',
                'mensagem': 'Portal oficial temporariamente inacessível.'
              }
            }
          }
        ],
        'blocos': [
          {
            'tipo': 'DOCUMENTOS_REQUISITOS',
            'itens': [
              {
                'itemId': 'item-doc-01',
                'ordem': 1,
                'texto': 'Documento de identidade com foto (RG ou CNH).',
                'referenciaIds': ['ref-semfas-01'],
                'urlOficial': null
              }
            ]
          },
          {
            'tipo': 'ETAPAS',
            'itens': [
              {
                'itemId': 'item-etapa-01',
                'ordem': 1,
                'texto': 'Compareça ao CRAS mais próximo.',
                'referenciaIds': ['ref-semfas-01'],
                'urlOficial': null
              }
            ]
          },
          {
            'tipo': 'ATENDIMENTO',
            'itens': [
              {
                'itemId': 'item-atend-01',
                'ordem': 1,
                'texto': 'Atendimento presencial de segunda a sexta, das 07h às 16h.',
                'referenciaIds': ['ref-semfas-01'],
                'urlOficial': null
              }
            ]
          }
        ]
      },
      'meta': {
        'requestId': 'req-detalhes-01'
      }
    };

    test('Deve deserializar payload completo com sucesso', () {
      final detalhe = DetalheServico.fromJson(payloadValido['data'] as Map<String, dynamic>);

      expect(detalhe.servicoId, 'srv-cras-aracaju-01');
      expect(detalhe.nome, 'Atendimento Social no CRAS');
      expect(detalhe.orgao.nome, 'Secretaria Municipal da Assistência Social');
      expect(detalhe.aplicabilidade.municipio, 'Aracaju');
      expect(detalhe.referencias.length, 1);
      expect(detalhe.referencias.first.verificacao.estado, EstadoVerificacaoFonte.ultimaTentativaFalhou);
      expect(detalhe.referencias.first.verificacao.temFalha, isTrue);
      expect(detalhe.blocos.length, 3);
      expect(detalhe.blocoDocumentos?.itens.length, 1);
      expect(detalhe.blocoEtapas?.itens.length, 1);
      expect(detalhe.blocoAtendimento?.itens.length, 1);
    });

    test('Deve tratar campos nulos e listas vazias defensivamente', () {
      final payloadMinimo = {
        'servicoId': 'srv-minimo-01',
        'versaoPublicadaId': 'ver-01',
        'nome': 'Serviço Simples',
        'explicacao': 'Explicação básica',
        'orgao': {'orgaoId': 'org-01', 'nome': 'Órgão'},
        'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Para todos'},
        'publicadaEm': '2026-10-14T10:00:00Z',
        'limitesOrientacao': 'Limites padrão',
        'referencias': [],
        'blocos': []
      };

      final detalhe = DetalheServico.fromJson(payloadMinimo);
      expect(detalhe.referencias, isEmpty);
      expect(detalhe.blocos, isEmpty);
      expect(detalhe.temAvisoFonteDesatualizada, isFalse);
      expect(detalhe.blocoDocumentos, isNull);
      expect(detalhe.blocoEtapas, isNull);
      expect(detalhe.blocoAtendimento, isNull);
    });
  });
}
