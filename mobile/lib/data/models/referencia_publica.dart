import 'verificacao_fonte.dart';

/// Referência oficial que sustenta as informações publicadas do serviço
class ReferenciaPublica {
  final String referenciaId;
  final String fonteId;
  final String nome;
  final String orgaoNome;
  final String? url;
  final String? trechoOuSecao;
  final String? dataNaFonte;
  final List<String> camposSustentados;
  final VerificacaoFonte verificacao;

  const ReferenciaPublica({
    required this.referenciaId,
    required this.fonteId,
    required this.nome,
    required this.orgaoNome,
    this.url,
    this.trechoOuSecao,
    this.dataNaFonte,
    this.camposSustentados = const [],
    required this.verificacao,
  });

  factory ReferenciaPublica.fromJson(Map<String, dynamic> json) {
    return ReferenciaPublica(
      referenciaId: json['referenciaId'] as String? ?? '',
      fonteId: json['fonteId'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      orgaoNome: json['orgaoNome'] as String? ?? '',
      url: json['url'] as String?,
      trechoOuSecao: json['trechoOuSecao'] as String?,
      dataNaFonte: json['dataNaFonte'] as String?,
      camposSustentados: List<String>.unmodifiable(
        (json['camposSustentados'] as List<dynamic>?)
                ?.map((e) => e.toString()) ??
            const <String>[],
      ),
      verificacao: VerificacaoFonte.fromJson(
        json['verificacao'] as Map<String, dynamic>?,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'referenciaId': referenciaId,
        'fonteId': fonteId,
        'nome': nome,
        'orgaoNome': orgaoNome,
        'url': url,
        'trechoOuSecao': trechoOuSecao,
        'dataNaFonte': dataNaFonte,
        'camposSustentados': camposSustentados,
        'verificacao': verificacao.toJson(),
      };
}
