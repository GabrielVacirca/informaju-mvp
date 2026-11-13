import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/services/compartilhador_orientacao.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  group('CompartilhadorOrientacao', () {
    test('deve retornar status compartilhado quando o share sheet nativo obtiver sucesso', () async {
      final compartilhador = CompartilhadorOrientacaoNativo(
        customShare: (texto, {subject, sharePositionOrigin}) async {
          return const ShareResult('done', ShareResultStatus.success);
        },
      );

      final resultado = await compartilhador.compartilhar(
        'Texto da orientação',
        assunto: 'Orientação InformAju',
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100),
      );

      expect(resultado.status, StatusCompartilhamento.compartilhado);
      expect(resultado.mensagemFeedback, isNull);
    });

    test('deve retornar status cancelado e NAO copiar para clipboard quando usuario dispensar share sheet', () async {
      bool clipboardChamado = false;
      final compartilhador = CompartilhadorOrientacaoNativo(
        customShare: (texto, {subject, sharePositionOrigin}) async {
          return const ShareResult('', ShareResultStatus.dismissed);
        },
        customClipboard: (texto) async {
          clipboardChamado = true;
        },
      );

      final resultado = await compartilhador.compartilhar('Texto da orientação');

      expect(resultado.status, StatusCompartilhamento.cancelado);
      expect(clipboardChamado, isFalse, reason: 'Nao deve copiar para o clipboard em caso de cancelamento');
    });

    test('deve acionar fallback de clipboard quando share sheet for unavailable', () async {
      String? textoCopiado;
      final compartilhador = CompartilhadorOrientacaoNativo(
        customShare: (texto, {subject, sharePositionOrigin}) async {
          return const ShareResult('', ShareResultStatus.unavailable);
        },
        customClipboard: (texto) async {
          textoCopiado = texto;
        },
      );

      final resultado = await compartilhador.compartilhar('Texto importante');

      expect(resultado.status, StatusCompartilhamento.copiado);
      expect(resultado.mensagemFeedback, 'Orientação copiada para a área de transferência.');
      expect(textoCopiado, 'Texto importante');
    });

    test('deve acionar fallback de clipboard quando share sheet lancar excecao', () async {
      String? textoCopiado;
      final compartilhador = CompartilhadorOrientacaoNativo(
        customShare: (texto, {subject, sharePositionOrigin}) async {
          throw Exception('Plataforma sem suporte');
        },
        customClipboard: (texto) async {
          textoCopiado = texto;
        },
      );

      final resultado = await compartilhador.compartilhar('Texto de teste');

      expect(resultado.status, StatusCompartilhamento.copiado);
      expect(textoCopiado, 'Texto de teste');
    });

    test('deve retornar status indisponivel caso share sheet e clipboard falhem', () async {
      final compartilhador = CompartilhadorOrientacaoNativo(
        customShare: (texto, {subject, sharePositionOrigin}) async {
          return const ShareResult('', ShareResultStatus.unavailable);
        },
        customClipboard: (texto) async {
          throw Exception('Clipboard bloqueado');
        },
      );

      final resultado = await compartilhador.compartilhar('Texto');

      expect(resultado.status, StatusCompartilhamento.indisponivel);
      expect(resultado.mensagemFeedback, 'Não foi possível compartilhar a orientação no momento.');
    });
  });
}
