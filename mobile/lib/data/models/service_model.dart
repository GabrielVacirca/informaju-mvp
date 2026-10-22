class ServicoItem {
  final String id;
  final String nome;
  final String orgaoResponsavel;
  final String explicacaoBreve;
  final String categoria;

  const ServicoItem({
    required this.id,
    required this.nome,
    required this.orgaoResponsavel,
    required this.explicacaoBreve,
    required this.categoria,
  });

  factory ServicoItem.fromJson(Map<String, dynamic> json) {
    return ServicoItem(
      id: json['id'] as String? ?? '',
      nome: json['nome'] as String? ?? '',
      orgaoResponsavel: json['orgaoResponsavel'] as String? ?? '',
      explicacaoBreve: json['explicacaoBreve'] as String? ?? '',
      categoria: json['categoria'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'orgaoResponsavel': orgaoResponsavel,
      'explicacaoBreve': explicacaoBreve,
      'categoria': categoria,
    };
  }
}
