import 'dart:js_interop';

@JS('document')
external _JSDocument? get _document;

extension type _JSDocument._(JSObject _) implements JSObject {
  external _JSElement? get body;
  external _JSElement createElement(String tagName);
  external bool execCommand(String commandId);
}

extension type _JSElement._(JSObject _) implements JSObject {
  external set value(String val);
  external void setAttribute(String name, String value);
  external _JSStyle get style;
  external void appendChild(_JSElement child);
  external void removeChild(_JSElement child);
  external void focus();
  external void select();
  external void setSelectionRange(int start, int end);
}

extension type _JSStyle._(JSObject _) implements JSObject {
  external set position(String val);
  external set top(String val);
  external set left(String val);
  external set opacity(String val);
}

/// Fallback síncrono de área de transferência via DOM (`document.execCommand('copy')`)
/// para navegadores mobile acessados em rede local via HTTP (`http://192.168.x.x`),
/// onde `navigator.share` e `navigator.clipboard.writeText` são bloqueados por contexto não-HTTPS.
Future<bool> copiarTextoFallbackPlataforma(String texto) async {
  try {
    final doc = _document;
    final body = doc?.body;
    if (doc == null || body == null) {
      return false;
    }

    final textarea = doc.createElement('textarea');
    textarea.value = texto;
    textarea.setAttribute('readonly', '');
    textarea.style.position = 'fixed';
    textarea.style.top = '0';
    textarea.style.left = '-9999px';
    textarea.style.opacity = '0';

    body.appendChild(textarea);
    textarea.focus();
    textarea.select();
    textarea.setSelectionRange(0, texto.length);

    final copiado = doc.execCommand('copy');
    body.removeChild(textarea);
    return copiado;
  } catch (_) {
    return false;
  }
}
