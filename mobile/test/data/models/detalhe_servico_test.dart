import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/aplicabilidade.dart';
import 'package:informaju_mobile/data/models/bloco_publicado.dart';
import 'package:informaju_mobile/data/models/detalhe_servico.dart';
import 'package:informaju_mobile/data/models/orgao_resumo.dart';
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
          'esfera': 'MUNICIPAL',
        },
        'aplicabilidade': {
          'municipio': 'Aracaju',
          'uf': 'SE',
          'descricao': 'Disponível para residentes de Aracaju/SE em situação de vulnerabilidade.',
        },
        'publicadaEm': '2026-10-14T10:00:00Z',
        'limitesOrientacao':
            'As informações contidas neste guia são informativas...',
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
                'mensagem': 'Portal oficial temporariamente inacessível.',
              },
            },
          },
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
                'urlOficial': null,
              },
            ],
          },
          {
            'tipo': 'ETAPAS',
            'itens': [
              {
                'itemId': 'item-etapa-01',
                'ordem': 1,
                'texto': 'Compareça ao CRAS mais próximo.',
                'referenciaIds': ['ref-semfas-01'],
                'urlOficial': null,
              },
            ],
          },
          {
            'tipo': 'ATENDIMENTO',
            'itens': [
              {
                'itemId': 'item-atend-01',
                'ordem': 1,
                'texto': 'Atendimento presencial de segunda a sexta, das 07h às 16h.',
                'referenciaIds': ['ref-semfas-01'],
                'urlOficial': null,
              },
            ],
          },
        ],
      },
      'meta': {'requestId': 'req-detalhes-01'},
    };

    test('Deve deserializar payload completo com sucesso', () {
      final detalhe = DetalheServico.fromJson(
        payloadValido['data'] as Map<String, dynamic>,
      );

      expect(detalhe.servicoId, 'srv-cras-aracaju-01');
      expect(detalhe.nome, 'Atendimento Social no CRAS');
      expect(detalhe.orgao.nome, 'Secretaria Municipal da Assistência Social');
      expect(detalhe.aplicabilidade.municipio, 'Aracaju');
      expect(detalhe.referencias.length, 1);
      expect(
        detalhe.referencias.first.verificacao.estado,
        EstadoVerificacaoFonte.ultimaTentativaFalhou,
      );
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
        'aplicabilidade': {
          'municipio': 'Aracaju',
          'uf': 'SE',
          'descricao': 'Para todos',
        },
        'publicadaEm': '2026-10-14T10:00:00Z',
        'limitesOrientacao': 'Limites padrão',
        'referencias': [],
        'blocos': [],
      };

      final detalhe = DetalheServico.fromJson(payloadMinimo);
      expect(detalhe.referencias, isEmpty);
      expect(detalhe.blocos, isEmpty);
      expect(detalhe.temAvisoFonteDesatualizada, isFalse);
      expect(detalhe.blocoDocumentos, isNull);
      expect(detalhe.blocoEtapas, isNull);
      expect(detalhe.blocoAtendimento, isNull);
    });

    test('Deve ordenar itens fora de ordem, garantir listas imutaveis e retornar todas as referencias com falha', () {
      final payload = {
        'servicoId': 'srv-ordem-01',
        'versaoPublicadaId': 'ver-02',
        'nome': 'Serviço com Múltiplas Fontes',
        'explicacao': 'Explicação.',
        'orgao': {'orgaoId': 'org-01', 'nome': 'SEMFAS', 'esfera': 'MUNICIPAL'},
        'aplicabilidade': {
          'municipio': 'Aracaju',
          'uf': 'SE',
          'descricao': 'Todos.',
        },
        'publicadaEm': '2026-10-14T10:00:00Z',
        'limitesOrientacao': 'Limites.',
        'referencias': [
          {
            'referenciaId': 'ref-ok',
            'fonteId': 'f-ok',
            'nome': 'Portal Saudável',
            'orgaoNome': 'Gov',
            'verificacao': {'estado': 'ULTIMA_TENTATIVA_SUCESSO'},
          },
          {
            'referenciaId': 'ref-falha-1',
            'fonteId': 'f-1',
            'nome': 'Portal A',
            'orgaoNome': 'SEMFAS',
            'camposSustentados': ['nome', 'explicacao'],
            'verificacao': {'estado': 'ULTIMA_TENTATIVA_FALHOU'},
          },
          {
            'referenciaId': 'ref-falha-2',
            'fonteId': 'f-2',
            'nome': 'Cartilha B',
            'orgaoNome': 'MDS',
            'verificacao': {
              'estado': 'SEM_TENTATIVA',
              'aviso': {
                'codigo': 'FALHA',
                'fonteId': 'f-2',
                'mensagem': 'Erro na fonte',
              },
            },
          },
        ],
        'blocos': [
          {
            'tipo': 'ETAPAS',
            'itens': [
              {
                'itemId': 'i-3',
                'ordem': 3,
                'texto': 'Terceira etapa',
                'referenciaIds': ['ref-falha-1'],
              },
              {'itemId': 'i-1', 'ordem': 1, 'texto': 'Primeira etapa'},
              {'itemId': 'i-2', 'ordem': 2, 'texto': 'Segunda etapa'},
            ],
          },
        ],
      };

      final detalhe = DetalheServico.fromJson(payload);

      // Ordenação determinística por `ordem`
      final etapas = detalhe.blocoEtapas!.itens;
      expect(etapas.map((e) => e.ordem).toList(), [1, 2, 3]);
      expect(etapas.first.texto, 'Primeira etapa');

      // Múltiplas referências com falha
      expect(detalhe.temAvisoFonteDesatualizada, isTrue);
      expect(detalhe.referenciasComFalha.map((r) => r.nome).toList(), [
        'Portal A',
        'Cartilha B',
      ]);

      // Imutabilidade real das coleções em runtime
      expect(() => detalhe.referencias.clear(), throwsUnsupportedError);
      expect(() => detalhe.blocos.clear(), throwsUnsupportedError);
      expect(() => detalhe.referenciasComFalha.clear(), throwsUnsupportedError);
      expect(() => etapas.clear(), throwsUnsupportedError);
      expect(() => etapas.last.referenciaIds.add('x'), throwsUnsupportedError);
      expect(
        () => detalhe.referencias[1].camposSustentados.add('y'),
        throwsUnsupportedError,
      );
    });

    test('Deve deserializar novos campos da Onda 2 (natureza, situacao, requerConfirmacaoOficial)', () {
      final jsonItem = {
        'itemId': 'item-01',
        'ordem': 1,
        'texto': 'RG ou documento equivalente.',
        'referenciaIds': ['ref-01'],
        'urlOficial': 'https://aracaju.se.gov.br',
        'natureza': 'OBRIGATORIO',
        'requerConfirmacaoOficial': true,
      };
      final item = ItemPublicado.fromJson(jsonItem);
      expect(item.natureza, NaturezaItemPublicado.obrigatorio);
      expect(item.requerConfirmacaoOficial, isTrue);

      final jsonBloco = {
        'tipo': 'DOCUMENTOS_REQUISITOS',
        'situacao': 'COM_ITENS',
        'referenciaIds': ['ref-01'],
        'itens': [jsonItem],
      };
      final bloco = BlocoPublicado.fromJson(jsonBloco);
      expect(bloco.situacao, SituacaoBlocoPublicado.comItens);
      expect(bloco.referenciaIds, ['ref-01']);
    });

    test('Deve tratar defensivamente valores desconhecidos e normalizar contradicoes situacao x itens', () {
      // Natureza desconhecida degrada para null sem quebrar
      final itemDesconhecido = ItemPublicado.fromJson({
        'itemId': '1',
        'ordem': 1,
        'texto': 'X',
        'natureza': 'INVALIDO',
      });
      expect(itemDesconhecido.natureza, isNull);
      expect(itemDesconhecido.requerConfirmacaoOficial, isFalse);

      // Fallback defensivo para 'tipo' caso 'natureza' nao venha
      final itemLegadoTipo = ItemPublicado.fromJson({
        'itemId': '2',
        'ordem': 2,
        'texto': 'Comprovante',
        'tipo': 'RECOMENDACAO',
      });
      expect(itemLegadoTipo.natureza, NaturezaItemPublicado.recomendacao);

      // COM_ITENS sem itens normaliza para semDadosConfirmados
      final blocoComItensVazio = BlocoPublicado.fromJson({
        'tipo': 'ETAPAS',
        'situacao': 'COM_ITENS',
        'itens': [],
      });
      expect(
        blocoComItensVazio.situacao,
        SituacaoBlocoPublicado.semDadosConfirmados,
      );

      // SEM_DADOS_CONFIRMADOS com itens prioriza comItens
      final blocoSemDadosComItens = BlocoPublicado.fromJson({
        'tipo': 'DOCUMENTOS_REQUISITOS',
        'situacao': 'SEM_DADOS_CONFIRMADOS',
        'itens': [
          {'itemId': '1', 'ordem': 1, 'texto': 'Doc'},
        ],
      });
      expect(blocoSemDadosComItens.situacao, SituacaoBlocoPublicado.comItens);

      // Snapshot legado sem situacao infere comItens se itens nao vazio
      final blocoLegado = BlocoPublicado.fromJson({
        'tipo': 'DOCUMENTOS_REQUISITOS',
        'itens': [
          {'itemId': '1', 'ordem': 1, 'texto': 'Doc'},
        ],
      });
      expect(blocoLegado.situacao, SituacaoBlocoPublicado.comItens);
    });

    test('ItemPublicado deve serializar e desserializar campos de atendimento (F09/F10)', () {
      final json = {
        'itemId': 'item-atend-01',
        'ordem': 1,
        'texto': 'CRAS Centro',
        'canalTipo': 'PRESENCIAL',
        'horario': 'Segunda a sexta, das 07h às 16h',
        'exigeAgendamento': false,
        'contato': 'Rua Acre, s/n',
        'referenciaIds': ['ref-semfas-01'],
        'urlOficial': 'https://aracaju.se.gov.br',
        'requerConfirmacaoOficial': false,
      };

      final item = ItemPublicado.fromJson(json);
      expect(item.canalTipo, CanalTipo.presencial);
      expect(item.horario, 'Segunda a sexta, das 07h às 16h');
      expect(item.exigeAgendamento, isFalse);
      expect(item.contato, 'Rua Acre, s/n');

      final itemSerializado = item.toJson();
      expect(itemSerializado['canalTipo'], 'PRESENCIAL');
      expect(itemSerializado['horario'], 'Segunda a sexta, das 07h às 16h');
      expect(itemSerializado['exigeAgendamento'], isFalse);
      expect(itemSerializado['contato'], 'Rua Acre, s/n');
    });

    test('CanalTipo.fromString deve tratar variacoes de caixa e valores desconhecidos defensivamente', () {
      expect(CanalTipo.fromString('PRESENCIAL'), CanalTipo.presencial);
      expect(CanalTipo.fromString('digital'), CanalTipo.digital);
      expect(CanalTipo.fromString(' Telefonico '), CanalTipo.telefonico);
      expect(CanalTipo.fromString('INVALIDO'), isNull);
      expect(CanalTipo.fromString(null), isNull);
    });

    test('DetalheServico.blocoAtendimentoGarantido deve retornar bloco existente ou sintetico semDadosConfirmados (RN-05)', () {
      const detalheSemBlocos = DetalheServico(
        servicoId: 'srv-01',
        versaoPublicadaId: 'v-01',
        nome: 'Serviço Teste',
        explicacao: 'Explicação',
        orgao: OrgaoResumo(orgaoId: 'org-01', nome: 'Órgão', esfera: 'MUNICIPAL'),
        aplicabilidade: Aplicabilidade(municipio: 'Aracaju', uf: 'SE', descricao: 'Desc'),
        publicadaEm: '2026-10-14T10:00:00Z',
        limitesOrientacao: 'Limites',
        referencias: [],
        blocos: [],
      );

      final blocoGarantido = detalheSemBlocos.blocoAtendimentoGarantido;
      expect(blocoGarantido.tipo, TipoBlocoPublicado.atendimento);
      expect(blocoGarantido.situacao, SituacaoBlocoPublicado.semDadosConfirmados);
      expect(blocoGarantido.itens, isEmpty);
    });

    test('DetalheServico deve desserializar e serializar campos de data de atualização e frescor (Onda 4 / MVP-09)', () {
      final payload = {
        'servicoId': 'srv-o4-01',
        'versaoPublicadaId': 'ver-o4-01',
        'nome': 'Farmácia Básica',
        'explicacao': 'Dispensação gratuita de medicamentos.',
        'orgao': {'orgaoId': 'org-sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
        'aplicabilidade': {'municipio': 'Aracaju', 'uf': 'SE', 'descricao': 'Residentes.'},
        'publicadaEm': '2026-10-20T14:00:00Z',
        'dataAtualizacaoFormatada': '20 de outubro de 2026',
        'diasDesdeAtualizacao': 28,
        'rotuloAtualizacao': 'Atualizado recentemente',
        'limitesOrientacao': 'Limites padrão.',
        'referencias': [],
        'blocos': [],
      };

      final detalhe = DetalheServico.fromJson(payload);
      expect(detalhe.dataAtualizacaoFormatada, '20 de outubro de 2026');
      expect(detalhe.diasDesdeAtualizacao, 28);
      expect(detalhe.rotuloAtualizacao, 'Atualizado recentemente');

      final serialized = detalhe.toJson();
      expect(serialized['dataAtualizacaoFormatada'], '20 de outubro de 2026');
      expect(serialized['diasDesdeAtualizacao'], 28);
      expect(serialized['rotuloAtualizacao'], 'Atualizado recentemente');
    });
  });
}
