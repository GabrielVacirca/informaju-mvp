import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/services/abridor_link_externo.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  group('AbridorLinkExterno', () {
    test('deve retornar false imediatamente se a URL for invalida ou insegura', () async {
      bool chamado = false;
      final abridor = AbridorLinkExternoLauncher(
        customLauncher: (uri, {mode}) async {
          chamado = true;
          return true;
        },
      );

      expect(await abridor.abrir(''), isFalse);
      expect(await abridor.abrir('javascript:alert(1)'), isFalse);
      expect(await abridor.abrir('https://user:pass@site.com'), isFalse);
      expect(chamado, isFalse);
    });

    test('deve invocar launcher com LaunchMode.externalApplication para URL valida', () async {
      Uri? uriRecebida;
      LaunchMode? modoRecebido;

      final abridor = AbridorLinkExternoLauncher(
        customLauncher: (uri, {mode}) async {
          uriRecebida = uri;
          modoRecebido = mode;
          return true;
        },
      );

      final resultado = await abridor.abrir('https://www.aracaju.se.gov.br/cras');
      expect(resultado, isTrue);
      expect(uriRecebida, Uri.parse('https://www.aracaju.se.gov.br/cras'));
      expect(modoRecebido, LaunchMode.externalApplication);
    });

    test('deve retornar false de forma segura se o launcher falhar ou lancar excecao', () async {
      final abridorComFalha = AbridorLinkExternoLauncher(
        customLauncher: (uri, {mode}) async => false,
      );
      expect(await abridorComFalha.abrir('https://aracaju.se.gov.br'), isFalse);

      final abridorComErro = AbridorLinkExternoLauncher(
        customLauncher: (uri, {mode}) async => throw Exception('Plugin error'),
      );
      expect(await abridorComErro.abrir('https://aracaju.se.gov.br'), isFalse);
    });

    test('deve invocar launcher com LaunchMode.externalApplication para URI tel: valida', () async {
      Uri? uriRecebida;
      LaunchMode? modoRecebido;

      final abridor = AbridorLinkExternoLauncher(
        customLauncher: (uri, {mode}) async {
          uriRecebida = uri;
          modoRecebido = mode;
          return true;
        },
      );

      final resultado = await abridor.abrir('tel:+557931791450');
      expect(resultado, isTrue);
      expect(uriRecebida, Uri.parse('tel:+557931791450'));
      expect(modoRecebido, LaunchMode.externalApplication);
    });

    test('deve rejeitar URI tel: malformada ou vazia', () async {
      bool chamado = false;
      final abridor = AbridorLinkExternoLauncher(
        customLauncher: (uri, {mode}) async {
          chamado = true;
          return true;
        },
      );

      expect(await abridor.abrir('tel:'), isFalse);
      expect(await abridor.abrir('tel:abc'), isFalse);
      expect(chamado, isFalse);
    });
  });
}
