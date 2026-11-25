import 'orgao_resumo.dart';

/// Representação resumida de um serviço público publicado (ADR-021 / Onda 4 MVP-09)
class ServicoResumo {
  final String servicoId;
  final String versaoPublicadaId;
  final String nome;
  final String explicacaoBreve;
  final OrgaoResumo orgao;
  final DateTime? publicadaEm;
  final String? dataAtualizacaoFormatada;
  final int? diasDesdeAtualizacao;
  final String? rotuloAtualizacao;
  final String? categoriaSlug;
  final String? categoriaNome;

  const ServicoResumo({
    required this.servicoId,
    required this.versaoPublicadaId,
    required this.nome,
    required this.explicacaoBreve,
    required this.orgao,
    this.publicadaEm,
    this.dataAtualizacaoFormatada,
    this.diasDesdeAtualizacao,
    this.rotuloAtualizacao,
    this.categoriaSlug,
    this.categoriaNome,
  });

  factory ServicoResumo.fromJson(Map<String, dynamic> json) {
    DateTime? dataPublicacao;
    if (json['publicadaEm'] != null) {
      dataPublicacao = DateTime.tryParse(json['publicadaEm'] as String);
    }

    return ServicoResumo(
      servicoId: json['servicoId'] as String? ?? '',
      versaoPublicadaId: json['versaoPublicadaId'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      explicacaoBreve: json['explicacaoBreve'] as String? ?? '',
      orgao: json['orgao'] is Map<String, dynamic>
          ? OrgaoResumo.fromJson(json['orgao'] as Map<String, dynamic>)
          : const OrgaoResumo(orgaoId: '', nome: '', esfera: ''),
      publicadaEm: dataPublicacao,
      dataAtualizacaoFormatada: json['dataAtualizacaoFormatada'] as String?,
      diasDesdeAtualizacao: (json['diasDesdeAtualizacao'] as num?)?.toInt(),
      rotuloAtualizacao: json['rotuloAtualizacao'] as String?,
      categoriaSlug: json['categoriaSlug'] as String?,
      categoriaNome: json['categoriaNome'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'servicoId': servicoId,
      'versaoPublicadaId': versaoPublicadaId,
      'nome': nome,
      'explicacaoBreve': explicacaoBreve,
      'orgao': orgao.toJson(),
      'publicadaEm': publicadaEm?.toIso8601String(),
      if (dataAtualizacaoFormatada != null)
        'dataAtualizacaoFormatada': dataAtualizacaoFormatada,
      if (diasDesdeAtualizacao != null)
        'diasDesdeAtualizacao': diasDesdeAtualizacao,
      if (rotuloAtualizacao != null) 'rotuloAtualizacao': rotuloAtualizacao,
      if (categoriaSlug != null) 'categoriaSlug': categoriaSlug,
      if (categoriaNome != null) 'categoriaNome': categoriaNome,
    };
  }
}
