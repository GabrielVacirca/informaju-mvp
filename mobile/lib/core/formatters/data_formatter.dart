import 'dart:async';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Utilitário centralizado para formatação de datas no padrão brasileiro (`dd/MM/yyyy`).
class DataFormatter {
  DataFormatter._();

  static bool _inicializado = false;

  /// Inicializa os símbolos de data e localização `pt_BR` do pacote `intl`.
  static Future<void> inicializar() async {
    if (!_inicializado) {
      await initializeDateFormatting('pt_BR');
      _inicializado = true;
    }
  }

  static void _garantirInicializacaoSincrona() {
    if (!_inicializado) {
      // date_symbol_data_local popula os mapas em memória de forma síncrona antes de retornar Future.value().
      unawaited(initializeDateFormatting('pt_BR'));
      _inicializado = true;
    }
  }

  /// Formata uma data ISO-8601 (timestamp ou `yyyy-MM-dd`) para `dd/MM/yyyy`.
  /// Retorna string vazia para entradas nulas/vazias ou preserva a entrada aparada se inválida.
  static String formatarDataCurta(String? iso) {
    if (iso == null) return '';
    final texto = iso.trim();
    if (texto.isEmpty) return '';

    final parsed = DateTime.tryParse(texto);
    if (parsed == null) return texto;

    _garantirInicializacaoSincrona();
    final dataAjustada = parsed.isUtc ? parsed.toLocal() : parsed;
    return DateFormat('dd/MM/yyyy', 'pt_BR').format(dataAjustada);
  }

  /// Formata uma data ISO-8601 válida por extenso em português claro
  /// (ex.: "20 de outubro de 2026"). Retorna string vazia para entradas nulas, vazias ou inválidas.
  static String formatarDataPorExtenso(String? iso) {
    if (iso == null) return '';
    final texto = iso.trim();
    if (texto.isEmpty) return '';

    final parsed = DateTime.tryParse(texto);
    if (parsed == null) return '';

    _garantirInicializacaoSincrona();
    final dataAjustada = parsed.isUtc ? parsed.toLocal() : parsed;
    return DateFormat("d 'de' MMMM 'de' yyyy", 'pt_BR').format(dataAjustada);
  }
}
