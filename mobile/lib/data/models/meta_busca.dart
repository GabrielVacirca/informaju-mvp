/// Metadados de paginação e rastreamento da busca de serviços (ADR-021)
class MetaBusca {
  final String requestId;
  final int pagina;
  final int tamanhoPagina;
  final int totalItens;
  final int totalPaginas;
  final int maxPagina;
  final bool hasLimiteNavegacao;
  final bool hasProxima;
  final String situacao;

  const MetaBusca({
    required this.requestId,
    required this.pagina,
    required this.tamanhoPagina,
    required this.totalItens,
    required this.totalPaginas,
    required this.maxPagina,
    required this.hasLimiteNavegacao,
    required this.hasProxima,
    required this.situacao,
  });

  factory MetaBusca.fromJson(Map<String, dynamic> json) {
    return MetaBusca(
      requestId: json['requestId'] as String? ?? '',
      pagina: (json['pagina'] as num?)?.toInt() ?? 1,
      tamanhoPagina: (json['tamanhoPagina'] as num?)?.toInt() ?? 20,
      totalItens: (json['totalItens'] as num?)?.toInt() ?? 0,
      totalPaginas: (json['totalPaginas'] as num?)?.toInt() ?? 0,
      maxPagina: (json['maxPagina'] as num?)?.toInt() ?? 1000,
      hasLimiteNavegacao: json['hasLimiteNavegacao'] as bool? ?? false,
      hasProxima: json['hasProxima'] as bool? ?? false,
      situacao: json['situacao'] as String? ?? 'SEM_CORRESPONDENCIA',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'pagina': pagina,
      'tamanhoPagina': tamanhoPagina,
      'totalItens': totalItens,
      'totalPaginas': totalPaginas,
      'maxPagina': maxPagina,
      'hasLimiteNavegacao': hasLimiteNavegacao,
      'hasProxima': hasProxima,
      'situacao': situacao,
    };
  }
}
