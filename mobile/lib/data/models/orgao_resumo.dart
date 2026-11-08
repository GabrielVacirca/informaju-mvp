/// Representação resumida do órgão público responsável pelo serviço
class OrgaoResumo {
  final String orgaoId;
  final String nome;
  final String esfera;

  const OrgaoResumo({
    required this.orgaoId,
    required this.nome,
    required this.esfera,
  });

  factory OrgaoResumo.fromJson(Map<String, dynamic> json) {
    return OrgaoResumo(
      orgaoId: json['orgaoId'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      esfera: json['esfera'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orgaoId': orgaoId,
      'nome': nome,
      'esfera': esfera,
    };
  }
}
