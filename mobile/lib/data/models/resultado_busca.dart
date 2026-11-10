import 'meta_busca.dart';
import 'servico_resumo.dart';

/// Envelope padronizado de resposta da consulta pública de serviços (ADR-021)
class ResultadoBusca {
  final List<ServicoResumo> data;
  final MetaBusca meta;

  const ResultadoBusca({
    required this.data,
    required this.meta,
  });

  factory ResultadoBusca.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final List<ServicoResumo> servicos = [];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          servicos.add(ServicoResumo.fromJson(item));
        }
      }
    }

    final rawMeta = json['meta'];
    final metaObj = rawMeta is Map<String, dynamic>
        ? MetaBusca.fromJson(rawMeta)
        : const MetaBusca(
            requestId: '',
            pagina: 1,
            tamanhoPagina: 20,
            totalItens: 0,
            totalPaginas: 0,
            maxPagina: 1000,
            hasLimiteNavegacao: false,
            hasProxima: false,
            situacao: 'SEM_CORRESPONDENCIA',
          );

    return ResultadoBusca(
      data: List<ServicoResumo>.unmodifiable(servicos),
      meta: metaObj,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((item) => item.toJson()).toList(),
      'meta': meta.toJson(),
    };
  }
}
