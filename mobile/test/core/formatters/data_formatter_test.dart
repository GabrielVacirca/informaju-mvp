import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/formatters/data_formatter.dart';

void main() {
  group('DataFormatter', () {
    test('deve formatar timestamp ISO UTC para dd/MM/yyyy sem exigir pre-inicializacao manual', () {
      expect(DataFormatter.formatarDataCurta('2026-10-14T15:00:00Z'), '14/10/2026');
      expect(DataFormatter.formatarDataCurta('2026-10-14T12:00:00-03:00'), '14/10/2026');
    });

    test('deve formatar data ISO simples yyyy-MM-dd preservando o dia civil', () {
      expect(DataFormatter.formatarDataCurta('2026-10-01'), '01/10/2026');
    });

    test('deve inicializar pt_BR explicitamente sem erros e tratar entradas vazias ou invalidas defensivamente', () async {
      await DataFormatter.inicializar();

      expect(DataFormatter.formatarDataCurta(''), '');
      expect(DataFormatter.formatarDataCurta('   '), '');
      expect(DataFormatter.formatarDataCurta('data-indisponivel'), 'data-indisponivel');
      expect(DataFormatter.formatarDataCurta('2026-10-14T10:00:00Z'), '14/10/2026');
    });
  });
}
