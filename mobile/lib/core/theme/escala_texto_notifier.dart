import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Chave de persistência da escala de fonte (paridade com Web PR #43 / MVP-10).
const String chaveEscalaFonteStorage = 'informaju_escala_fonte';

/// Níveis de escala tipográfica disponíveis no InformAju (GUIA-FEATURE-06 v1.0.0).
enum NivelEscalaTexto {
  padrao(1.0, 100, 'Padrão (100%)', 'padrao'),
  media(1.15, 115, 'Médio (115%)', 'media'),
  grande(1.30, 130, 'Grande (130%)', 'grande');

  final double fator;
  final int percentual;
  final String rotulo;
  final String chaveStorage;

  const NivelEscalaTexto(
    this.fator,
    this.percentual,
    this.rotulo,
    this.chaveStorage,
  );

  /// Converte valor persistido para enum; valores nulos ou corrompidos
  /// degradam silenciosamente para [NivelEscalaTexto.padrao].
  static NivelEscalaTexto fromStorage(String? valor) {
    final limpo = valor?.trim().toLowerCase();
    for (final nivel in NivelEscalaTexto.values) {
      if (nivel.chaveStorage == limpo) {
        return nivel;
      }
    }
    return NivelEscalaTexto.padrao;
  }
}

/// Abstração leve para persistência de preferência de escala, permitindo testes de falha de I/O.
abstract class ArmazenamentoEscala {
  Future<String?> ler(String chave);
  Future<void> salvar(String chave, String valor);
}

/// Implementação padrão utilizando `shared_preferences`.
class ArmazenamentoEscalaPrefs implements ArmazenamentoEscala {
  const ArmazenamentoEscalaPrefs();

  @override
  Future<String?> ler(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(chave);
  }

  @override
  Future<void> salvar(String chave, String valor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(chave, valor);
  }
}

/// Gerenciador de estado reativo da escala tipográfica do aplicativo (MVP-10).
class EscalaTextoNotifier extends ChangeNotifier {
  final ArmazenamentoEscala _armazenamento;
  NivelEscalaTexto _nivel;

  EscalaTextoNotifier({
    ArmazenamentoEscala? armazenamento,
    NivelEscalaTexto nivelInicial = NivelEscalaTexto.padrao,
  })  : _armazenamento = armazenamento ?? const ArmazenamentoEscalaPrefs(),
        _nivel = nivelInicial;

  NivelEscalaTexto get nivel => _nivel;
  double get fatorEscala => _nivel.fator;
  String get rotuloAtual => _nivel.rotulo;

  bool get podeDiminuir => _nivel.index > 0;
  bool get podeAumentar => _nivel.index < NivelEscalaTexto.values.length - 1;

  /// Restaura preferência persistida de forma defensiva (nunca lança exceção).
  Future<void> carregar() async {
    try {
      final salvo = await _armazenamento.ler(chaveEscalaFonteStorage);
      final restaurado = NivelEscalaTexto.fromStorage(salvo);
      if (restaurado != _nivel) {
        _nivel = restaurado;
        notifyListeners();
      }
    } catch (_) {
      // Falha no armazenamento local: mantém operação em memória no nível atual.
    }
  }

  Future<void> aumentar() async {
    if (!podeAumentar) return;
    await definirNivel(NivelEscalaTexto.values[_nivel.index + 1]);
  }

  Future<void> diminuir() async {
    if (!podeDiminuir) return;
    await definirNivel(NivelEscalaTexto.values[_nivel.index - 1]);
  }

  Future<void> redefinir() async {
    await definirNivel(NivelEscalaTexto.padrao);
  }

  Future<void> definirNivel(NivelEscalaTexto novoNivel) async {
    if (_nivel == novoNivel) return;
    _nivel = novoNivel;
    notifyListeners();
    try {
      await _armazenamento.salvar(chaveEscalaFonteStorage, novoNivel.chaveStorage);
    } catch (_) {
      // Falha ao persistir preferência: mantém alteração ativa em memória.
    }
  }
}

/// Propaga [EscalaTextoNotifier] na árvore de widgets sem dependências externas.
class EscalaTextoScope extends InheritedNotifier<EscalaTextoNotifier> {
  const EscalaTextoScope({
    super.key,
    required EscalaTextoNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  static EscalaTextoNotifier? maybeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EscalaTextoScope>();
    return scope?.notifier;
  }

  static EscalaTextoNotifier of(BuildContext context) {
    final notifier = maybeOf(context);
    assert(
      notifier != null,
      'EscalaTextoScope não encontrado na árvore de widgets.',
    );
    return notifier!;
  }
}
