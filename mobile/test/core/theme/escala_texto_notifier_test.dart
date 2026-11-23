import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme/escala_texto_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ArmazenamentoComErroFake implements ArmazenamentoEscala {
  @override
  Future<String?> ler(String chave) async {
    throw Exception('Falha simulada na leitura');
  }

  @override
  Future<void> salvar(String chave, String valor) async {
    throw Exception('Falha simulada na gravação');
  }
}

void main() {
  group('EscalaTextoNotifier e EscalaTextoScope (Onda 4 / MVP-10)', () {
    test('deve iniciar em padrao (1.0x), avançar até grande (1.30x), recuar e redefinir respeitando limites', () async {
      SharedPreferences.setMockInitialValues({});
      final notifier = EscalaTextoNotifier();
      await notifier.carregar();

      expect(notifier.nivel, NivelEscalaTexto.padrao);
      expect(notifier.fatorEscala, 1.0);
      expect(notifier.rotuloAtual, 'Padrão (100%)');
      expect(notifier.podeDiminuir, isFalse);
      expect(notifier.podeAumentar, isTrue);

      await notifier.diminuir(); // não cai abaixo do mínimo
      expect(notifier.nivel, NivelEscalaTexto.padrao);

      await notifier.aumentar();
      expect(notifier.nivel, NivelEscalaTexto.media);
      expect(notifier.fatorEscala, 1.15);
      expect(notifier.rotuloAtual, 'Médio (115%)');
      expect(notifier.podeDiminuir, isTrue);
      expect(notifier.podeAumentar, isTrue);

      await notifier.aumentar();
      expect(notifier.nivel, NivelEscalaTexto.grande);
      expect(notifier.fatorEscala, 1.30);
      expect(notifier.rotuloAtual, 'Grande (130%)');
      expect(notifier.podeDiminuir, isTrue);
      expect(notifier.podeAumentar, isFalse);

      await notifier.aumentar(); // não ultrapassa grande
      expect(notifier.nivel, NivelEscalaTexto.grande);

      await notifier.diminuir();
      expect(notifier.nivel, NivelEscalaTexto.media);

      await notifier.redefinir();
      expect(notifier.nivel, NivelEscalaTexto.padrao);
      expect(notifier.fatorEscala, 1.0);
    });

    test('deve persistir preferência em SharedPreferences e restaurar em nova instância', () async {
      SharedPreferences.setMockInitialValues({});
      final primeiro = EscalaTextoNotifier();
      await primeiro.aumentar(); // media
      await primeiro.aumentar(); // grande

      final segundo = EscalaTextoNotifier();
      await segundo.carregar();
      expect(segundo.nivel, NivelEscalaTexto.grande);
      expect(segundo.fatorEscala, 1.30);
    });

    test('deve degradar defensivamente para padrao quando valor persistido estiver corrompido ou armazenamento lançar erro', () async {
      SharedPreferences.setMockInitialValues({
        chaveEscalaFonteStorage: 'gigante',
      });
      final corrompido = EscalaTextoNotifier();
      await corrompido.carregar();
      expect(corrompido.nivel, NivelEscalaTexto.padrao);

      final comFalha = EscalaTextoNotifier(
        armazenamento: _ArmazenamentoComErroFake(),
      );
      await comFalha.carregar();
      expect(comFalha.nivel, NivelEscalaTexto.padrao);

      await comFalha.aumentar();
      expect(comFalha.nivel, NivelEscalaTexto.media);
    });

    testWidgets('EscalaTextoScope deve propagar EscalaTextoNotifier na árvore e retornar null em maybeOf sem ancestral', (tester) async {
      EscalaTextoNotifier? semScope;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              semScope = EscalaTextoScope.maybeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(semScope, isNull);

      SharedPreferences.setMockInitialValues({});
      final notifier = EscalaTextoNotifier();
      double? fatorLido;

      await tester.pumpWidget(
        EscalaTextoScope(
          notifier: notifier,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                fatorLido = EscalaTextoScope.of(context).fatorEscala;
                return Text('Fator: $fatorLido');
              },
            ),
          ),
        ),
      );

      expect(fatorLido, 1.0);
      await notifier.aumentar();
      await tester.pump();
      expect(fatorLido, 1.15);
    });
  });
}
