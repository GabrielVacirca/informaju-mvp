import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/necessidade_busca.dart';

void main() {
  group('Modelos de Busca por Necessidade (Onda 4 / MVP-11)', () {
    test('OrigemBuscaNecessidade.fromString deve mapear GEMINI_AI e degradar desconhecido para fallbackTextual', () {
      expect(OrigemBuscaNecessidade.fromString('GEMINI_AI'), OrigemBuscaNecessidade.geminiAi);
      expect(OrigemBuscaNecessidade.fromString('gemini_ai'), OrigemBuscaNecessidade.geminiAi);
      expect(OrigemBuscaNecessidade.fromString(' GEMINI_AI '), OrigemBuscaNecessidade.geminiAi);
      expect(OrigemBuscaNecessidade.fromString('FALLBACK_TEXTUAL'), OrigemBuscaNecessidade.fallbackTextual);
      expect(OrigemBuscaNecessidade.fromString('OUTRA_COISA'), OrigemBuscaNecessidade.fallbackTextual);
      expect(OrigemBuscaNecessidade.fromString(null), OrigemBuscaNecessidade.fallbackTextual);
      expect(OrigemBuscaNecessidade.geminiAi.toApiString(), 'GEMINI_AI');
      expect(OrigemBuscaNecessidade.fallbackTextual.toApiString(), 'FALLBACK_TEXTUAL');
    });

    test('NecessidadeBuscaResponse.fromJson deve desserializar payload GEMINI_AI e tornar lista imutável', () {
      final resp = NecessidadeBuscaResponse.fromJson({
        'termoOriginal': 'remédio de pressão',
        'termoInterpretado': 'medicamentos hipertensão',
        'orientacaoGeral': 'Procure a UBS do seu bairro.',
        'servicosRecomendados': [
          {
            'id': 'srv-farmacia-01',
            'nome': 'Farmácia Básica',
            'explicacaoBreve': 'Medicamentos gratuitos nas UBS.',
            'orgaoNome': 'Secretaria Municipal da Saúde (SMS)',
            'orgaoEsfera': 'MUNICIPAL',
            'motivoRecomendacao': 'Dispensação gratuita para hipertensão.',
            'publicadaEm': '2026-10-20T14:00:00Z',
            'dataAtualizacaoFormatada': '20 de outubro de 2026',
            'diasDesdeAtualizacao': 28,
            'rotuloAtualizacao': 'Atualizado recentemente',
          },
        ],
        'avisoTransparencia': 'Sugerido com apoio de IA.',
        'origem': 'GEMINI_AI',
      });

      expect(resp.termoOriginal, 'remédio de pressão');
      expect(resp.termoInterpretado, 'medicamentos hipertensão');
      expect(resp.orientacaoGeral, 'Procure a UBS do seu bairro.');
      expect(resp.avisoTransparencia, 'Sugerido com apoio de IA.');
      expect(resp.origem, OrigemBuscaNecessidade.geminiAi);
      expect(resp.isFallbackTextual, isFalse);
      expect(resp.servicosRecomendados.length, 1);

      final item = resp.servicosRecomendados.single;
      expect(item.id, 'srv-farmacia-01');
      expect(item.nome, 'Farmácia Básica');
      expect(item.orgaoNome, 'Secretaria Municipal da Saúde (SMS)');
      expect(item.orgaoEsfera, 'MUNICIPAL');
      expect(item.motivoRecomendacao, 'Dispensação gratuita para hipertensão.');
      expect(item.publicadaEm, '2026-10-20T14:00:00Z');
      expect(item.dataAtualizacaoFormatada, '20 de outubro de 2026');
      expect(item.diasDesdeAtualizacao, 28);
      expect(item.rotuloAtualizacao, 'Atualizado recentemente');

      expect(() => resp.servicosRecomendados.clear(), throwsUnsupportedError);

      final roundTrip = resp.toJson();
      expect(roundTrip['origem'], 'GEMINI_AI');
      expect((roundTrip['servicosRecomendados'] as List).length, 1);
    });

    test('NecessidadeBuscaResponse.fromJson deve tratar FALLBACK_TEXTUAL e campos ausentes defensivamente', () {
      final resp = NecessidadeBuscaResponse.fromJson({
        'termoOriginal': 'fralda',
        'origem': 'FALLBACK_TEXTUAL',
        'servicosRecomendados': [
          {
            'id': 'srv-cras-01',
            'nome': 'CRAS Aracaju',
            'explicacaoBreve': 'Acolhimento social.',
            'orgaoNome': 'SEMFAS',
            'orgaoEsfera': 'MUNICIPAL',
            'motivoRecomendacao': 'Serviço relacionado.',
          },
        ],
      });

      expect(resp.origem, OrigemBuscaNecessidade.fallbackTextual);
      expect(resp.isFallbackTextual, isTrue);
      expect(resp.orientacaoGeral, '');
      expect(resp.avisoTransparencia, '');
      expect(resp.servicosRecomendados.single.dataAtualizacaoFormatada, isNull);
      expect(resp.servicosRecomendados.single.diasDesdeAtualizacao, isNull);
      expect(resp.servicosRecomendados.single.rotuloAtualizacao, isNull);
    });
  });
}
