/// Tipos de blocos estruturados de conteúdo de um serviço
enum TipoBlocoPublicado {
  documentosRequisitos,
  etapas,
  atendimento;

  static TipoBlocoPublicado? fromString(String? valor) {
    switch (valor) {
      case 'DOCUMENTOS_REQUISITOS':
        return TipoBlocoPublicado.documentosRequisitos;
      case 'ETAPAS':
        return TipoBlocoPublicado.etapas;
      case 'ATENDIMENTO':
        return TipoBlocoPublicado.atendimento;
      default:
        return null;
    }
  }

  String toApiString() {
    switch (this) {
      case TipoBlocoPublicado.documentosRequisitos:
        return 'DOCUMENTOS_REQUISITOS';
      case TipoBlocoPublicado.etapas:
        return 'ETAPAS';
      case TipoBlocoPublicado.atendimento:
        return 'ATENDIMENTO';
    }
  }
}

/// Item individual de conteúdo dentro de um bloco publicado
class ItemPublicado {
  final String itemId;
  final int ordem;
  final String texto;
  final List<String> referenciaIds;
  final String? urlOficial;

  const ItemPublicado({
    required this.itemId,
    required this.ordem,
    required this.texto,
    this.referenciaIds = const [],
    this.urlOficial,
  });

  factory ItemPublicado.fromJson(Map<String, dynamic> json) {
    return ItemPublicado(
      itemId: json['itemId'] as String? ?? '',
      ordem: (json['ordem'] as num?)?.toInt() ?? 1,
      texto: json['texto'] as String? ?? '',
      referenciaIds: List<String>.unmodifiable(
        (json['referenciaIds'] as List<dynamic>?)
                ?.map((e) => e.toString()) ??
            const <String>[],
      ),
      urlOficial: json['urlOficial'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'ordem': ordem,
        'texto': texto,
        'referenciaIds': referenciaIds,
        'urlOficial': urlOficial,
      };
}

/// Bloco temático estruturado de informações publicadas
class BlocoPublicado {
  final TipoBlocoPublicado tipo;
  final List<ItemPublicado> itens;

  const BlocoPublicado({
    required this.tipo,
    required this.itens,
  });

  factory BlocoPublicado.fromJson(Map<String, dynamic> json) {
    final tipoEnum = TipoBlocoPublicado.fromString(json['tipo'] as String?);
    if (tipoEnum == null) {
      throw ArgumentError('Tipo de bloco inválido: ${json['tipo']}');
    }
    final rawItens = json['itens'] as List<dynamic>? ?? [];
    final itensList = rawItens
        .whereType<Map<String, dynamic>>()
        .map((item) => ItemPublicado.fromJson(item))
        .toList()
      ..sort((a, b) => a.ordem.compareTo(b.ordem));

    return BlocoPublicado(
      tipo: tipoEnum,
      itens: List<ItemPublicado>.unmodifiable(itensList),
    );
  }

  Map<String, dynamic> toJson() => {
        'tipo': tipo.toApiString(),
        'itens': itens.map((i) => i.toJson()).toList(),
      };
}
