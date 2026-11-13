import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/services/url_validador.dart';

void main() {
  group('UrlValidador', () {
    test('deve aceitar URLs validas http e https', () {
      final uriHttps = UrlValidador.validarHttpHttps('https://www.aracaju.se.gov.br/assistenciasocial');
      expect(uriHttps, isNotNull);
      expect(uriHttps?.scheme, 'https');
      expect(uriHttps?.host, 'www.aracaju.se.gov.br');

      final uriHttp = UrlValidador.validarHttpHttps('http://portaldocidadao.aracaju.se.gov.br/servicos?id=1');
      expect(uriHttp, isNotNull);
      expect(uriHttp?.scheme, 'http');
    });

    test('deve rejeitar entradas nulas, vazias ou em branco', () {
      expect(UrlValidador.validarHttpHttps(null), isNull);
      expect(UrlValidador.validarHttpHttps(''), isNull);
      expect(UrlValidador.validarHttpHttps('   '), isNull);
    });

    test('deve rejeitar esquemas nao-web e inseguros', () {
      expect(UrlValidador.validarHttpHttps('javascript:alert(1)'), isNull);
      expect(UrlValidador.validarHttpHttps('ftp://arquivos.gov.br/manual.pdf'), isNull);
      expect(UrlValidador.validarHttpHttps('file:///data/user/0/app'), isNull);
      expect(UrlValidador.validarHttpHttps('mailto:contato@aracaju.se.gov.br'), isNull);
      expect(UrlValidador.validarHttpHttps('tel:156'), isNull);
    });

    test('deve rejeitar URLs com userInfo / credenciais embutidas', () {
      expect(UrlValidador.validarHttpHttps('https://admin:senha123@aracaju.se.gov.br'), isNull);
      expect(UrlValidador.validarHttpHttps('http://usuario@aracaju.se.gov.br'), isNull);
    });

    test('deve rejeitar hosts invalidos ou sem ponto', () {
      expect(UrlValidador.validarHttpHttps('https:///pagina'), isNull);
      expect(UrlValidador.validarHttpHttps('https://localhost/api'), isNull);
      expect(UrlValidador.validarHttpHttps('http://servidorinterno'), isNull);
    });
  });
}
