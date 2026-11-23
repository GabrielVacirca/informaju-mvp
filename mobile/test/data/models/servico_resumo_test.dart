import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/resultado_busca.dart';

void main() {
  test('Deve deserializar payload de sucesso com serviços e meta', () {
    final json = {
      "data": [
        {
          "servicoId": "srv-cras-01",
          "versaoPublicadaId": "ver-pub-01",
          "nome": "Atendimento no CRAS",
          "explicacaoBreve": "Apoio para famílias vulneráveis.",
          "orgao": {
            "orgaoId": "org-semfas",
            "nome": "Secretaria de Assistência Social",
            "esfera": "MUNICIPAL"
          },
          "publicadaEm": "2026-10-14T10:00:00Z"
        }
      ],
      "meta": {
        "requestId": "req-123",
        "pagina": 1,
        "tamanhoPagina": 20,
        "totalItens": 1,
        "totalPaginas": 1,
        "maxPagina": 1000,
        "hasLimiteNavegacao": false,
        "hasProxima": false,
        "situacao": "RESULTADOS"
      }
    };

    final resultado = ResultadoBusca.fromJson(json);
    expect(resultado.data.length, 1);
    final servico = resultado.data.first;
    expect(servico.servicoId, "srv-cras-01");
    expect(servico.versaoPublicadaId, "ver-pub-01");
    expect(servico.nome, "Atendimento no CRAS");
    expect(servico.explicacaoBreve, "Apoio para famílias vulneráveis.");
    expect(servico.orgao.orgaoId, "org-semfas");
    expect(servico.orgao.nome, "Secretaria de Assistência Social");
    expect(servico.orgao.esfera, "MUNICIPAL");
    expect(servico.publicadaEm, DateTime.parse("2026-10-14T10:00:00Z"));
    expect(resultado.meta.requestId, "req-123");
    expect(resultado.meta.pagina, 1);
    expect(resultado.meta.tamanhoPagina, 20);
    expect(resultado.meta.totalItens, 1);
    expect(resultado.meta.totalPaginas, 1);
    expect(resultado.meta.situacao, "RESULTADOS");
    expect(resultado.meta.hasProxima, false);
  });

  test('Deve deserializar payload sem correspondência de busca', () {
    final json = {
      "data": [],
      "meta": {
        "requestId": "req-empty",
        "pagina": 1,
        "tamanhoPagina": 20,
        "totalItens": 0,
        "totalPaginas": 0,
        "maxPagina": 1000,
        "hasLimiteNavegacao": false,
        "hasProxima": false,
        "situacao": "SEM_CORRESPONDENCIA"
      }
    };

    final resultado = ResultadoBusca.fromJson(json);
    expect(resultado.data, isEmpty);
    expect(resultado.meta.situacao, "SEM_CORRESPONDENCIA");
    expect(resultado.meta.totalItens, 0);
    expect(resultado.meta.totalPaginas, 0);
  });

  test('Deve desserializar e serializar campos de data de atualização e frescor (Onda 4 / MVP-09)', () {
    final json = {
      "data": [
        {
          "servicoId": "srv-farmacia-01",
          "versaoPublicadaId": "ver-02",
          "nome": "Farmácia Básica",
          "explicacaoBreve": "Dispensação gratuita de medicamentos.",
          "orgao": {
            "orgaoId": "org-sms",
            "nome": "Secretaria Municipal da Saúde",
            "esfera": "MUNICIPAL"
          },
          "publicadaEm": "2026-10-20T14:00:00Z",
          "dataAtualizacaoFormatada": "20 de outubro de 2026",
          "diasDesdeAtualizacao": 28,
          "rotuloAtualizacao": "Atualizado recentemente"
        }
      ],
      "meta": {
        "requestId": "req-o4",
        "pagina": 1,
        "tamanhoPagina": 20,
        "totalItens": 1,
        "totalPaginas": 1,
        "maxPagina": 1000,
        "hasLimiteNavegacao": false,
        "hasProxima": false,
        "situacao": "RESULTADOS"
      }
    };

    final resultado = ResultadoBusca.fromJson(json);
    final servico = resultado.data.single;
    expect(servico.dataAtualizacaoFormatada, "20 de outubro de 2026");
    expect(servico.diasDesdeAtualizacao, 28);
    expect(servico.rotuloAtualizacao, "Atualizado recentemente");

    final serialized = servico.toJson();
    expect(serialized['dataAtualizacaoFormatada'], "20 de outubro de 2026");
    expect(serialized['diasDesdeAtualizacao'], 28);
    expect(serialized['rotuloAtualizacao'], "Atualizado recentemente");
  });
}
