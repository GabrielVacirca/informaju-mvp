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

/// Natureza de obrigatoriedade de um item publicado (F05 / MVP-04)
enum NaturezaItemPublicado {
  obrigatorio,
  recomendacao,
  observacao;

  static NaturezaItemPublicado? fromString(String? valor) {
    switch (valor) {
      case 'OBRIGATORIO':
        return NaturezaItemPublicado.obrigatorio;
      case 'RECOMENDACAO':
        return NaturezaItemPublicado.recomendacao;
      case 'OBSERVACAO':
        return NaturezaItemPublicado.observacao;
      default:
        return null;
    }
  }

  String toApiString() {
    switch (this) {
      case NaturezaItemPublicado.obrigatorio:
        return 'OBRIGATORIO';
      case NaturezaItemPublicado.recomendacao:
        return 'RECOMENDACAO';
      case NaturezaItemPublicado.observacao:
        return 'OBSERVACAO';
    }
  }
}

/// Situação do bloco temático publicado (F05/F06 - RN-05)
enum SituacaoBlocoPublicado {
  comItens,
  semDadosConfirmados;

  static SituacaoBlocoPublicado? fromString(String? valor) {
    switch (valor) {
      case 'COM_ITENS':
        return SituacaoBlocoPublicado.comItens;
      case 'SEM_DADOS_CONFIRMADOS':
        return SituacaoBlocoPublicado.semDadosConfirmados;
      default:
        return null;
    }
  }

  String toApiString() {
    switch (this) {
      case SituacaoBlocoPublicado.comItens:
        return 'COM_ITENS';
      case SituacaoBlocoPublicado.semDadosConfirmados:
        return 'SEM_DADOS_CONFIRMADOS';
    }
  }
}

/// Modalidade do canal de atendimento (F09 / MVP-07)
enum CanalTipo {
  presencial,
  digital,
  telefonico;

  static CanalTipo? fromString(String? valor) {
    if (valor == null) return null;
    switch (valor.toUpperCase().trim()) {
      case 'PRESENCIAL':
        return CanalTipo.presencial;
      case 'DIGITAL':
        return CanalTipo.digital;
      case 'TELEFONICO':
        return CanalTipo.telefonico;
      default:
        return null;
    }
  }

  String toApiString() {
    switch (this) {
      case CanalTipo.presencial:
        return 'PRESENCIAL';
      case CanalTipo.digital:
        return 'DIGITAL';
      case CanalTipo.telefonico:
        return 'TELEFONICO';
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
  final NaturezaItemPublicado? natureza;
  final bool requerConfirmacaoOficial;
  final CanalTipo? canalTipo;
  final String? horario;
  final bool? exigeAgendamento;
  final String? contato;

  const ItemPublicado({
    required this.itemId,
    required this.ordem,
    required this.texto,
    this.referenciaIds = const [],
    this.urlOficial,
    this.natureza,
    this.requerConfirmacaoOficial = false,
    this.canalTipo,
    this.horario,
    this.exigeAgendamento,
    this.contato,
  });

  factory ItemPublicado.fromJson(Map<String, dynamic> json) {
    return ItemPublicado(
      itemId: json['itemId'] as String? ?? '',
      ordem: (json['ordem'] as num?)?.toInt() ?? 1,
      texto: json['texto'] as String? ?? '',
      referenciaIds: List<String>.unmodifiable(
        (json['referenciaIds'] as List<dynamic>?)?.map((e) => e.toString()) ??
            const <String>[],
      ),
      urlOficial: json['urlOficial'] as String?,
      natureza: NaturezaItemPublicado.fromString(
        (json['natureza'] ?? json['tipo']) as String?,
      ),
      requerConfirmacaoOficial:
          json['requerConfirmacaoOficial'] as bool? ?? false,
      canalTipo: CanalTipo.fromString(json['canalTipo'] as String?),
      horario: json['horario'] as String?,
      exigeAgendamento: json['exigeAgendamento'] as bool?,
      contato: json['contato'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'ordem': ordem,
    'texto': texto,
    'referenciaIds': referenciaIds,
    'urlOficial': urlOficial,
    if (natureza != null) 'natureza': natureza!.toApiString(),
    'requerConfirmacaoOficial': requerConfirmacaoOficial,
    if (canalTipo != null) 'canalTipo': canalTipo!.toApiString(),
    if (horario != null) 'horario': horario,
    if (exigeAgendamento != null) 'exigeAgendamento': exigeAgendamento,
    if (contato != null) 'contato': contato,
  };
}

/// Bloco temático estruturado de informações publicadas
class BlocoPublicado {
  final TipoBlocoPublicado tipo;
  final List<ItemPublicado> itens;
  final SituacaoBlocoPublicado situacao;
  final List<String> referenciaIds;

  const BlocoPublicado({
    required this.tipo,
    required this.itens,
    this.situacao = SituacaoBlocoPublicado.comItens,
    this.referenciaIds = const [],
  });

  factory BlocoPublicado.fromJson(Map<String, dynamic> json) {
    final tipoEnum = TipoBlocoPublicado.fromString(json['tipo'] as String?);
    if (tipoEnum == null) {
      throw ArgumentError('Tipo de bloco inválido: ${json['tipo']}');
    }
    final rawItens = json['itens'] as List<dynamic>? ?? [];
    final itensList =
        rawItens
            .whereType<Map<String, dynamic>>()
            .map((item) => ItemPublicado.fromJson(item))
            .toList()
          ..sort((a, b) => a.ordem.compareTo(b.ordem));

    final rawSituacao = SituacaoBlocoPublicado.fromString(
      json['situacao'] as String?,
    );
    final SituacaoBlocoPublicado situacaoFinal;
    if (rawSituacao == null) {
      situacaoFinal = itensList.isNotEmpty
          ? SituacaoBlocoPublicado.comItens
          : SituacaoBlocoPublicado.semDadosConfirmados;
    } else if (rawSituacao == SituacaoBlocoPublicado.comItens &&
        itensList.isEmpty) {
      situacaoFinal = SituacaoBlocoPublicado.semDadosConfirmados;
    } else if (rawSituacao == SituacaoBlocoPublicado.semDadosConfirmados &&
        itensList.isNotEmpty) {
      situacaoFinal = SituacaoBlocoPublicado.comItens;
    } else {
      situacaoFinal = rawSituacao;
    }

    final rawRefIds = json['referenciaIds'] as List<dynamic>? ?? const [];
    final refIdsParsed = rawRefIds.map((e) => e.toString()).toList();

    return BlocoPublicado(
      tipo: tipoEnum,
      itens: List<ItemPublicado>.unmodifiable(itensList),
      situacao: situacaoFinal,
      referenciaIds: List<String>.unmodifiable(refIdsParsed),
    );
  }

  Map<String, dynamic> toJson() => {
    'tipo': tipo.toApiString(),
    'situacao': situacao.toApiString(),
    'referenciaIds': referenciaIds,
    'itens': itens.map((i) => i.toJson()).toList(),
  };
}
