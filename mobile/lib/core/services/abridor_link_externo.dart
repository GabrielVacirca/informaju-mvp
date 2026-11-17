import 'package:url_launcher/url_launcher.dart';
import 'url_validador.dart';

typedef LauncherCallback = Future<bool> Function(Uri uri, {LaunchMode? mode});

/// Interface injetável para abertura de links externos no navegador do aparelho (F07 / CT-O2-11)
abstract class AbridorLinkExterno {
  Future<bool> abrir(String url);
}

/// Implementação padrão que utiliza o plugin `url_launcher` com `LaunchMode.externalApplication`
class AbridorLinkExternoLauncher implements AbridorLinkExterno {
  final LauncherCallback _launcher;

  const AbridorLinkExternoLauncher({LauncherCallback? customLauncher})
      : _launcher = customLauncher ?? _defaultLaunchUrl;

  static Future<bool> _defaultLaunchUrl(Uri uri, {LaunchMode? mode}) {
    return launchUrl(uri, mode: mode ?? LaunchMode.externalApplication);
  }

  @override
  Future<bool> abrir(String url) async {
    final trimmed = url.trim();
    final lower = trimmed.toLowerCase();
    final Uri? uri;

    if (lower.startsWith('tel:')) {
      final parsed = Uri.tryParse(trimmed);
      final path = parsed?.path ?? '';
      if (parsed != null &&
          parsed.scheme == 'tel' &&
          path.isNotEmpty &&
          RegExp(r'^\+?[0-9]+$').hasMatch(path)) {
        uri = parsed;
      } else {
        return false;
      }
    } else {
      uri = UrlValidador.validarHttpHttps(trimmed);
    }

    if (uri == null) {
      return false;
    }

    try {
      return await _launcher(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
