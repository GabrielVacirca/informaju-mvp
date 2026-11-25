import 'aplicabilidade.dart';
import 'bloco_publicado.dart';
import 'orgao_resumo.dart';
import 'referencia_publica.dart';

/// Modelo completo de Detalhes de um Serviço Público publicado (ADR-021 / Onda 4 MVP-09)
class DetalheServico {
  final String servicoId;
  final String versaoPublicadaId;
  final String nome;
  final String explicacao;
  final OrgaoResumo orgao;
  final Aplicabilidade aplicabilidade;
  final String publicadaEm;
  final String? dataAtualizacaoFormatada;
  final int? diasDesdeAtualizacao;
  final String? rotuloAtualizacao;
  final String limitesOrientacao;
  final String? categoriaSlug;
  final String? categoriaNome;
  final List<ReferenciaPublica> referencias;
  final List<BlocoPublicado> blocos;

  const DetalheServico({
    required this.servicoId,
    required this.versaoPublicadaId,
    required this.nome,
    required this.explicacao,
    required this.orgao,
    required this.aplicabilidade,
    required this.publicadaEm,
    this.dataAtualizacaoFormatada,
    this.diasDesdeAtualizacao,
    this.rotuloAtualizacao,
    required this.limitesOrientacao,
    this.categoriaSlug,
    this.categoriaNome,
    required this.referencias,
    required this.blocos,
  });

  /// Indica se alguma fonte oficial vinculada falhou na verificação (ADR-017)
  bool get temAvisoFonteDesatualizada =>
      referencias.any((ref) => ref.verificacao.temFalha);

  /// Retorna todas as referências com falha na verificação para exibição do banner
  List<ReferenciaPublica> get referenciasComFalha =>
      List<ReferenciaPublica>.unmodifiable(
        referencias.where((ref) => ref.verificacao.temFalha),
      );

  /// Retorna a primeira referência com falha para compatibilidade
  ReferenciaPublica? get referenciaComFalha {
    final falhas = referenciasComFalha;
    return falhas.isNotEmpty ? falhas.first : null;
  }

  /// Bloco de Documentos e Requisitos necessários
  BlocoPublicado? get blocoDocumentos {
    for (final b in blocos) {
      if (b.tipo == TipoBlocoPublicado.documentosRequisitos) return b;
    }
    return null;
  }

  /// Retorna o bloco de documentos ou um bloco sintético sem dados confirmados (RN-05)
  BlocoPublicado get blocoDocumentosGarantido =>
      blocoDocumentos ??
      const BlocoPublicado(
        tipo: TipoBlocoPublicado.documentosRequisitos,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      );

  /// Bloco de Etapas e Passo a Passo
  BlocoPublicado? get blocoEtapas {
    for (final b in blocos) {
      if (b.tipo == TipoBlocoPublicado.etapas) return b;
    }
    return null;
  }

  /// Retorna o bloco de etapas ou um bloco sintético sem dados confirmados (RN-05)
  BlocoPublicado get blocoEtapasGarantido =>
      blocoEtapas ??
      const BlocoPublicado(
        tipo: TipoBlocoPublicado.etapas,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      );

  /// Bloco de Atendimento, Canais e Locais
  BlocoPublicado? get blocoAtendimento {
    for (final b in blocos) {
      if (b.tipo == TipoBlocoPublicado.atendimento) return b;
    }
    return null;
  }

  /// Retorna o bloco de atendimento ou um bloco sintético sem dados confirmados (RN-05)
  BlocoPublicado get blocoAtendimentoGarantido =>
      blocoAtendimento ??
      const BlocoPublicado(
        tipo: TipoBlocoPublicado.atendimento,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      );

  factory DetalheServico.fromJson(Map<String, dynamic> json) {
    final rawBlocos = json['blocos'] as List<dynamic>? ?? [];
    final blocosParsed = <BlocoPublicado>[];
    for (final b in rawBlocos) {
      if (b is Map<String, dynamic>) {
        try {
          blocosParsed.add(BlocoPublicado.fromJson(b));
        } catch (_) {}
      }
    }

    final rawRefs = json['referencias'] as List<dynamic>? ?? [];
    final refsParsed = rawRefs
        .whereType<Map<String, dynamic>>()
        .map((r) => ReferenciaPublica.fromJson(r))
        .toList();

    return DetalheServico(
      servicoId: json['servicoId'] as String? ?? '',
      versaoPublicadaId: json['versaoPublicadaId'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      explicacao: json['explicacao'] as String? ?? '',
      orgao: OrgaoResumo.fromJson(json['orgao'] as Map<String, dynamic>? ?? {}),
      aplicabilidade: Aplicabilidade.fromJson(
        json['aplicabilidade'] as Map<String, dynamic>? ?? {},
      ),
      publicadaEm: json['publicadaEm'] as String? ?? '',
      dataAtualizacaoFormatada: json['dataAtualizacaoFormatada'] as String?,
      diasDesdeAtualizacao: (json['diasDesdeAtualizacao'] as num?)?.toInt(),
      rotuloAtualizacao: json['rotuloAtualizacao'] as String?,
      limitesOrientacao: json['limitesOrientacao'] as String? ?? '',
      categoriaSlug: json['categoriaSlug'] as String?,
      categoriaNome: json['categoriaNome'] as String?,
      referencias: List<ReferenciaPublica>.unmodifiable(refsParsed),
      blocos: List<BlocoPublicado>.unmodifiable(blocosParsed),
    );
  }

  Map<String, dynamic> toJson() => {
    'servicoId': servicoId,
    'versaoPublicadaId': versaoPublicadaId,
    'nome': nome,
    'explicacao': explicacao,
    'orgao': orgao.toJson(),
    'aplicabilidade': aplicabilidade.toJson(),
    'publicadaEm': publicadaEm,
    if (dataAtualizacaoFormatada != null)
      'dataAtualizacaoFormatada': dataAtualizacaoFormatada,
    if (diasDesdeAtualizacao != null)
      'diasDesdeAtualizacao': diasDesdeAtualizacao,
    if (rotuloAtualizacao != null) 'rotuloAtualizacao': rotuloAtualizacao,
    'limitesOrientacao': limitesOrientacao,
    if (categoriaSlug != null) 'categoriaSlug': categoriaSlug,
    if (categoriaNome != null) 'categoriaNome': categoriaNome,
    'referencias': referencias.map((r) => r.toJson()).toList(),
    'blocos': blocos.map((b) => b.toJson()).toList(),
  };
}
