import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/services/telefone_validador.dart';

void main() {
  group('TelefoneValidador', () {
    test('deve validar e formatar telefone fixo com DDD (10 dígitos)', () {
      expect(TelefoneValidador.ehValido('(79) 3179-1450'), isTrue);
      expect(TelefoneValidador.formatar('7931791450'), '(79) 3179-1450');
      expect(TelefoneValidador.gerarUriTel('7931791450'), 'tel:+557931791450');
    });

    test('deve validar e formatar telefone móvel com DDD (11 dígitos com 9)', () {
      expect(TelefoneValidador.ehValido('(79) 98888-7777'), isTrue);
      expect(TelefoneValidador.formatar('79988887777'), '(79) 98888-7777');
      expect(TelefoneValidador.gerarUriTel('79988887777'), 'tel:+5579988887777');
    });

    test('deve rejeitar entradas inválidas, nulas ou com DDD inválido', () {
      expect(TelefoneValidador.ehValido(null), isFalse);
      expect(TelefoneValidador.ehValido(''), isFalse);
      expect(TelefoneValidador.ehValido('12345'), isFalse);
      expect(TelefoneValidador.ehValido('00988887777'), isFalse); // DDD 00 inválido
      expect(TelefoneValidador.ehValido('7912345678'), isFalse); // Fixo começando com 1
      expect(TelefoneValidador.gerarUriTel('12345'), isNull);
      expect(TelefoneValidador.gerarUriTel(null), isNull);
      expect(TelefoneValidador.formatarOuMesmo('invalido'), 'invalido');
      expect(TelefoneValidador.formatarOuMesmo(null), isNull);
    });

    test('deve formatarOuMesmo retornar telefone formatado se válido ou original se inválido', () {
      expect(TelefoneValidador.formatarOuMesmo('7931791450'), '(79) 3179-1450');
      expect(TelefoneValidador.formatarOuMesmo('79988887777'), '(79) 98888-7777');
      expect(TelefoneValidador.formatarOuMesmo('não é telefone'), 'não é telefone');
    });
  });
}
