/// Estado da última verificação automatizada ou humana da fonte oficial
enum EstadoVerificacaoFonte {
  semTentativa,
  ultimaTentativaSucesso,
  ultimaTentativaFalhou;

  static EstadoVerificacaoFonte fromString(String? valor) {
    switch (valor) {
      case 'ULTIMA_TENTATIVA_SUCESSO':
        return EstadoVerificacaoFonte.ultimaTentativaSucesso;
      case 'ULTIMA_TENTATIVA_FALHOU':
        return EstadoVerificacaoFonte.ultimaTentativaFalhou;
      case 'SEM_TENTATIVA':
      default:
        return EstadoVerificacaoFonte.semTentativa;
    }
  }

  String toApiString() {
    switch (this) {
      case EstadoVerificacaoFonte.ultimaTentativaSucesso:
        return 'ULTIMA_TENTATIVA_SUCESSO';
      case EstadoVerificacaoFonte.ultimaTentativaFalhou:
        return 'ULTIMA_TENTATIVA_FALHOU';
      case EstadoVerificacaoFonte.semTentativa:
        return 'SEM_TENTATIVA';
    }
  }
}

/// Aviso associado a uma falha na coleta/verificação da fonte oficial
class AvisoFonte {
  final String codigo;
  final String fonteId;
  final String mensagem;

  const AvisoFonte({
    required this.codigo,
    required this.fonteId,
    required this.mensagem,
  });

  factory AvisoFonte.fromJson(Map<String, dynamic> json) {
    return AvisoFonte(
      codigo: json['codigo'] as String? ?? '',
      fonteId: json['fonteId'] as String? ?? '',
      mensagem: json['mensagem'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'codigo': codigo,
        'fonteId': fonteId,
        'mensagem': mensagem,
      };
}

/// Dados de verificação da integridade da fonte oficial conforme ADR-017
class VerificacaoFonte {
  final EstadoVerificacaoFonte estado;
  final String? tentativaRegistradaEm;
  final String? ultimaVerificacaoBemSucedidaEm;
  final AvisoFonte? aviso;

  const VerificacaoFonte({
    required this.estado,
    this.tentativaRegistradaEm,
    this.ultimaVerificacaoBemSucedidaEm,
    this.aviso,
  });

  bool get temFalha =>
      estado == EstadoVerificacaoFonte.ultimaTentativaFalhou || aviso != null;

  factory VerificacaoFonte.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const VerificacaoFonte(estado: EstadoVerificacaoFonte.semTentativa);
    }
    return VerificacaoFonte(
      estado: EstadoVerificacaoFonte.fromString(json['estado'] as String?),
      tentativaRegistradaEm: json['tentativaRegistradaEm'] as String?,
      ultimaVerificacaoBemSucedidaEm:
          json['ultimaVerificacaoBemSucedidaEm'] as String?,
      aviso: json['aviso'] != null && json['aviso'] is Map<String, dynamic>
          ? AvisoFonte.fromJson(json['aviso'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'estado': estado.toApiString(),
        'tentativaRegistradaEm': tentativaRegistradaEm,
        'ultimaVerificacaoBemSucedidaEm': ultimaVerificacaoBemSucedidaEm,
        'aviso': aviso?.toJson(),
      };
}
