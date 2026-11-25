/// Representação resumida de uma categoria cidadã de serviços públicos (Onda 5 / MVP-13).
class CategoriaResumo {
  final String slug;
  final String nome;
  final String descricao;
  final int totalServicos;

  const CategoriaResumo({
    required this.slug,
    required this.nome,
    required this.descricao,
    required this.totalServicos,
  });

  factory CategoriaResumo.fromJson(Map<String, dynamic> json) {
    return CategoriaResumo(
      slug: json['slug'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      descricao: json['descricao'] as String? ?? '',
      totalServicos: (json['totalServicos'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'nome': nome,
      'descricao': descricao,
      'totalServicos': totalServicos,
    };
  }
}
