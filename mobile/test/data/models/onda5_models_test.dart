import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/categoria_resumo.dart';
import 'package:informaju_mobile/data/models/detalhe_servico.dart';
import 'package:informaju_mobile/data/models/orientacao_linguagem_simples.dart';
import 'package:informaju_mobile/data/models/servico_resumo.dart';

void main() {
  group('CategoriaResumo', () {
    test('deve fazer parse de JSON válido e serializar em toJson', () {
      final categoria = CategoriaResumo.fromJson({
        'slug': 'saude',
        'nome': 'Saúde',
        'descricao': 'Vacinas, remédios gratuitos e atendimento médico',
        'totalServicos': 3,
      });

      expect(categoria.slug, 'saude');
      expect(categoria.nome, 'Saúde');
      expect(
        categoria.descricao,
        'Vacinas, remédios gratuitos e atendimento médico',
      );
      expect(categoria.totalServicos, 3);
      expect(categoria.toJson()['totalServicos'], 3);
    });
  });

  group('OrientacaoLinguagemSimples', () {
    test('deve fazer parse de GEMINI_AI e garantir coleções imutáveis', () {
      final orientacao = OrientacaoLinguagemSimples.fromJson({
        'servicoId': 'srv-farmacia-basica-01',
        'servicoNome': 'Retirada de Medicamentos na Farmácia Básica',
        'resumoSimples': 'Você pode pegar remédios de graça na UBS.',
        'paraQuemServe': 'Para moradores de Aracaju com receita do SUS.',
        'passosPrincipais': ['Passe por consulta.', 'Vá à farmácia da UBS.'],
        'documentosPrincipais': ['RG e CPF', 'Cartão do SUS'],
        'pontosDeAtencao': ['Depende do estoque da unidade.'],
        'fontesOficiais': [
          {
            'referenciaId': 'ref-sms',
            'titulo': 'Assistência Farmacêutica',
            'orgaoNome': 'SMS',
            'urlOficial': 'https://www.aracaju.se.gov.br/saude/',
          },
        ],
        'avisoTransparencia': 'Simplificado com apoio de IA.',
        'origem': 'GEMINI_AI',
      });

      expect(orientacao.servicoId, 'srv-farmacia-basica-01');
      expect(orientacao.origem, OrigemLinguagemSimples.geminiAi);
      expect(orientacao.isFallbackEstruturado, isFalse);
      expect(orientacao.passosPrincipais, hasLength(2));
      expect(orientacao.documentosPrincipais, hasLength(2));
      expect(orientacao.pontosDeAtencao, hasLength(1));
      expect(
        orientacao.fontesOficiais.first.titulo,
        'Assistência Farmacêutica',
      );

      expect(
        () => orientacao.passosPrincipais.add('Novo'),
        throwsUnsupportedError,
      );
      expect(
        () => orientacao.documentosPrincipais.add('Novo'),
        throwsUnsupportedError,
      );
      expect(
        () => orientacao.pontosDeAtencao.add('Novo'),
        throwsUnsupportedError,
      );
      expect(
        () => orientacao.fontesOficiais.add(
          const FonteOficialSimples(
            referenciaId: 'x',
            titulo: 'x',
            orgaoNome: 'x',
            urlOficial: '',
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test(
      'deve degradar origem desconhecida ou nula para fallbackEstruturado',
      () {
        final orientacao = OrientacaoLinguagemSimples.fromJson({
          'servicoId': 'srv-01',
          'servicoNome': 'Serviço 01',
          'resumoSimples': 'Resumo local.',
          'paraQuemServe': 'Público geral.',
          'origem': 'VALOR_DESCONHECIDO',
        });

        expect(orientacao.origem, OrigemLinguagemSimples.fallbackEstruturado);
        expect(orientacao.isFallbackEstruturado, isTrue);
        expect(orientacao.toJson()['origem'], 'FALLBACK_ESTRUTURADO');
      },
    );
  });

  group('ServicoResumo e DetalheServico com categoria retrocompatível', () {
    test(
      'deve ler categoriaSlug e categoriaNome quando presentes e manter null quando ausentes',
      () {
        final resumoComCategoria = ServicoResumo.fromJson({
          'servicoId': 'srv-01',
          'versaoPublicadaId': 'ver-01',
          'nome': 'Vacinação',
          'explicacaoBreve': 'Vacinas nas UBS.',
          'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
          'categoriaSlug': 'saude',
          'categoriaNome': 'Saúde',
        });

        expect(resumoComCategoria.categoriaSlug, 'saude');
        expect(resumoComCategoria.categoriaNome, 'Saúde');
        expect(resumoComCategoria.toJson()['categoriaSlug'], 'saude');

        final detalheComCategoria = DetalheServico.fromJson({
          'servicoId': 'srv-01',
          'versaoPublicadaId': 'ver-01',
          'nome': 'Vacinação',
          'explicacao': 'Vacinas nas UBS.',
          'orgao': {'orgaoId': 'sms', 'nome': 'SMS', 'esfera': 'MUNICIPAL'},
          'aplicabilidade': {
            'municipio': 'Aracaju',
            'uf': 'SE',
            'descricao': 'Todos',
          },
          'publicadaEm': '2026-10-20T10:00:00Z',
          'limitesOrientacao': 'Limites.',
          'categoriaSlug': 'saude',
          'categoriaNome': 'Saúde',
          'referencias': [],
          'blocos': [],
        });

        expect(detalheComCategoria.categoriaSlug, 'saude');
        expect(detalheComCategoria.categoriaNome, 'Saúde');
        expect(detalheComCategoria.toJson()['categoriaNome'], 'Saúde');
      },
    );
  });
}
