/// Origem da resposta de orientação em linguagem simples (ADR-029 / Onda 5 MVP-12).
enum OrigemLinguagemSimples {
  geminiAi,
  fallbackEstruturado;

  /// Converte string da API para enum. Valores nulos ou desconhecidos
  /// degradam defensivamente para [fallbackEstruturado] (nunca fingir IA).
  static OrigemLinguagemSimples fromString(String? valor) {
    final normalizado = valor?.trim().toUpperCase();
    if (normalizado == 'GEMINI_AI') {
      return OrigemLinguagemSimples.geminiAi;
    }
    return OrigemLinguagemSimples.fallbackEstruturado;
  }

  String toApiString() {
    switch (this) {
      case OrigemLinguagemSimples.geminiAi:
        return 'GEMINI_AI';
      case OrigemLinguagemSimples.fallbackEstruturado:
        return 'FALLBACK_ESTRUTURADO';
    }
  }
}

/// Fonte oficial vinculada à orientação em linguagem simples (Onda 5 / MVP-12).
class FonteOficialSimples {
  final String referenciaId;
  final String titulo;
  final String orgaoNome;
  final String urlOficial;

  const FonteOficialSimples({
    required this.referenciaId,
    required this.titulo,
    required this.orgaoNome,
    required this.urlOficial,
  });

  factory FonteOficialSimples.fromJson(Map<String, dynamic> json) {
    return FonteOficialSimples(
      referenciaId: json['referenciaId'] as String? ?? '',
      titulo: json['titulo'] as String? ?? '',
      orgaoNome: json['orgaoNome'] as String? ?? '',
      urlOficial: json['urlOficial'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'referenciaId': referenciaId,
      'titulo': titulo,
      'orgaoNome': orgaoNome,
      'urlOficial': urlOficial,
    };
  }
}

/// Resposta completa do endpoint `POST /api/v1/servicos/{servicoId}/linguagem-simples` (Onda 5 / MVP-12).
class OrientacaoLinguagemSimples {
  final String servicoId;
  final String servicoNome;
  final String resumoSimples;
  final String paraQuemServe;
  final List<String> passosPrincipais;
  final List<String> documentosPrincipais;
  final List<String> pontosDeAtencao;
  final List<FonteOficialSimples> fontesOficiais;
  final String avisoTransparencia;
  final OrigemLinguagemSimples origem;

  const OrientacaoLinguagemSimples({
    required this.servicoId,
    required this.servicoNome,
    required this.resumoSimples,
    required this.paraQuemServe,
    required this.passosPrincipais,
    required this.documentosPrincipais,
    required this.pontosDeAtencao,
    required this.fontesOficiais,
    required this.avisoTransparencia,
    required this.origem,
  });

  bool get isFallbackEstruturado =>
      origem == OrigemLinguagemSimples.fallbackEstruturado;

  factory OrientacaoLinguagemSimples.fromJson(Map<String, dynamic> json) {
    List<String> extrairListaTexto(dynamic raw) {
      if (raw is! List) return const <String>[];
      return List<String>.unmodifiable(
        raw
            .whereType<String>()
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty),
      );
    }

    final rawFontes = json['fontesOficiais'] as List<dynamic>? ?? [];
    final fontesParsed = rawFontes
        .whereType<Map<String, dynamic>>()
        .map(FonteOficialSimples.fromJson)
        .toList();

    return OrientacaoLinguagemSimples(
      servicoId: json['servicoId'] as String? ?? '',
      servicoNome: json['servicoNome'] as String? ?? '',
      resumoSimples: json['resumoSimples'] as String? ?? '',
      paraQuemServe: json['paraQuemServe'] as String? ?? '',
      passosPrincipais: extrairListaTexto(json['passosPrincipais']),
      documentosPrincipais: extrairListaTexto(json['documentosPrincipais']),
      pontosDeAtencao: extrairListaTexto(json['pontosDeAtencao']),
      fontesOficiais: List<FonteOficialSimples>.unmodifiable(fontesParsed),
      avisoTransparencia: json['avisoTransparencia'] as String? ?? '',
      origem: OrigemLinguagemSimples.fromString(json['origem'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'servicoId': servicoId,
      'servicoNome': servicoNome,
      'resumoSimples': resumoSimples,
      'paraQuemServe': paraQuemServe,
      'passosPrincipais': passosPrincipais,
      'documentosPrincipais': documentosPrincipais,
      'pontosDeAtencao': pontosDeAtencao,
      'fontesOficiais': fontesOficiais.map((f) => f.toJson()).toList(),
      'avisoTransparencia': avisoTransparencia,
      'origem': origem.toApiString(),
    };
  }
}
