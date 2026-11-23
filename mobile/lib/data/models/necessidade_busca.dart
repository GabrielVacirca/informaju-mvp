/// Origem da resposta de descoberta por necessidade (ADR-029 / Onda 4 MVP-11).
enum OrigemBuscaNecessidade {
  geminiAi,
  fallbackTextual;

  /// Converte string da API para enum. Valores nulos ou desconhecidos
  /// degradam defensivamente para [fallbackTextual] (nunca fingir IA).
  static OrigemBuscaNecessidade fromString(String? valor) {
    final normalizado = valor?.trim().toUpperCase();
    if (normalizado == 'GEMINI_AI') {
      return OrigemBuscaNecessidade.geminiAi;
    }
    return OrigemBuscaNecessidade.fallbackTextual;
  }

  String toApiString() {
    switch (this) {
      case OrigemBuscaNecessidade.geminiAi:
        return 'GEMINI_AI';
      case OrigemBuscaNecessidade.fallbackTextual:
        return 'FALLBACK_TEXTUAL';
    }
  }
}

/// Serviço público recomendado a partir do relato de necessidade do cidadão.
class ServicoRecomendado {
  final String id;
  final String nome;
  final String explicacaoBreve;
  final String orgaoNome;
  final String orgaoEsfera;
  final String motivoRecomendacao;
  final String? publicadaEm;
  final String? dataAtualizacaoFormatada;
  final int? diasDesdeAtualizacao;
  final String? rotuloAtualizacao;

  const ServicoRecomendado({
    required this.id,
    required this.nome,
    required this.explicacaoBreve,
    required this.orgaoNome,
    required this.orgaoEsfera,
    required this.motivoRecomendacao,
    this.publicadaEm,
    this.dataAtualizacaoFormatada,
    this.diasDesdeAtualizacao,
    this.rotuloAtualizacao,
  });

  factory ServicoRecomendado.fromJson(Map<String, dynamic> json) {
    return ServicoRecomendado(
      id: json['id'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      explicacaoBreve: json['explicacaoBreve'] as String? ?? '',
      orgaoNome: json['orgaoNome'] as String? ?? '',
      orgaoEsfera: json['orgaoEsfera'] as String? ?? '',
      motivoRecomendacao: json['motivoRecomendacao'] as String? ?? '',
      publicadaEm: json['publicadaEm'] as String?,
      dataAtualizacaoFormatada: json['dataAtualizacaoFormatada'] as String?,
      diasDesdeAtualizacao: (json['diasDesdeAtualizacao'] as num?)?.toInt(),
      rotuloAtualizacao: json['rotuloAtualizacao'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'explicacaoBreve': explicacaoBreve,
      'orgaoNome': orgaoNome,
      'orgaoEsfera': orgaoEsfera,
      'motivoRecomendacao': motivoRecomendacao,
      if (publicadaEm != null) 'publicadaEm': publicadaEm,
      if (dataAtualizacaoFormatada != null)
        'dataAtualizacaoFormatada': dataAtualizacaoFormatada,
      if (diasDesdeAtualizacao != null)
        'diasDesdeAtualizacao': diasDesdeAtualizacao,
      if (rotuloAtualizacao != null) 'rotuloAtualizacao': rotuloAtualizacao,
    };
  }
}

/// Resposta completa do endpoint `POST /api/v1/servicos/busca-necessidade`.
class NecessidadeBuscaResponse {
  final String termoOriginal;
  final String termoInterpretado;
  final String orientacaoGeral;
  final List<ServicoRecomendado> servicosRecomendados;
  final String avisoTransparencia;
  final OrigemBuscaNecessidade origem;

  const NecessidadeBuscaResponse({
    required this.termoOriginal,
    required this.termoInterpretado,
    required this.orientacaoGeral,
    required this.servicosRecomendados,
    required this.avisoTransparencia,
    required this.origem,
  });

  bool get isFallbackTextual =>
      origem == OrigemBuscaNecessidade.fallbackTextual;

  factory NecessidadeBuscaResponse.fromJson(Map<String, dynamic> json) {
    final rawServicos = json['servicosRecomendados'] as List<dynamic>? ?? [];
    final servicosParsed = rawServicos
        .whereType<Map<String, dynamic>>()
        .map(ServicoRecomendado.fromJson)
        .toList();

    return NecessidadeBuscaResponse(
      termoOriginal: json['termoOriginal'] as String? ?? '',
      termoInterpretado: json['termoInterpretado'] as String? ?? '',
      orientacaoGeral: json['orientacaoGeral'] as String? ?? '',
      servicosRecomendados: List<ServicoRecomendado>.unmodifiable(
        servicosParsed,
      ),
      avisoTransparencia: json['avisoTransparencia'] as String? ?? '',
      origem: OrigemBuscaNecessidade.fromString(json['origem'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'termoOriginal': termoOriginal,
      'termoInterpretado': termoInterpretado,
      'orientacaoGeral': orientacaoGeral,
      'servicosRecomendados': servicosRecomendados
          .map((s) => s.toJson())
          .toList(),
      'avisoTransparencia': avisoTransparencia,
      'origem': origem.toApiString(),
    };
  }
}
