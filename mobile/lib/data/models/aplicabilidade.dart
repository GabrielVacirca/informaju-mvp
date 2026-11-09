/// Modelo que representa a aplicabilidade territorial e público-alvo do serviço
class Aplicabilidade {
  final String municipio;
  final String uf;
  final String descricao;

  const Aplicabilidade({
    required this.municipio,
    required this.uf,
    required this.descricao,
  });

  factory Aplicabilidade.fromJson(Map<String, dynamic> json) {
    return Aplicabilidade(
      municipio: json['municipio'] as String? ?? 'Aracaju',
      uf: json['uf'] as String? ?? 'SE',
      descricao: json['descricao'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'municipio': municipio,
        'uf': uf,
        'descricao': descricao,
      };
}
