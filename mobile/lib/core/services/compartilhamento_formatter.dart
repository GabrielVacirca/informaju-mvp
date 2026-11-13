import '../../data/models/detalhe_servico.dart';
import '../../data/models/referencia_publica.dart';
import 'url_validador.dart';

/// Formatador de texto canônico para compartilhamento de orientações (F13 / MVP-06 / RN-10)
class CompartilhamentoFormatter {
  CompartilhamentoFormatter._();

  /// Trunca um texto em fronteira de palavra até um limite aproximado de caracteres.
  static String _truncarTextoEmFronteira(String texto, {int limite = 220}) {
    final normalizado = texto.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalizado.length <= limite) {
      return normalizado;
    }

    final sub = normalizado.substring(0, limite);
    final ultimoEspaco = sub.lastIndexOf(' ');
    final corte = ultimoEspaco > 0 ? sub.substring(0, ultimoEspaco) : sub;

    return '$corte …';
  }

  /// Converte timestamp ISO para dd/MM/yyyy em UTC para evitar discrepâncias de fuso horário.
  static String _formatarDataPublicacaoUtc(String dataIso) {
    try {
      final data = DateTime.parse(dataIso).toUtc();
      final dia = data.day.toString().padLeft(2, '0');
      final mes = data.month.toString().padLeft(2, '0');
      final ano = data.year.toString();
      return '$dia/$mes/$ano';
    } catch (_) {
      return dataIso.length >= 10 ? dataIso.substring(0, 10) : dataIso;
    }
  }

  /// Formata a mensagem de orientação a ser compartilhada pelo usuário.
  ///
  /// Garante conformidade estrita com a RN-10: zero termos de busca, zero dados pessoais,
  /// e omissão de links para `localhost` ou `10.0.2.2`.
  static String formatar(
    DetalheServico detalhe, {
    String? webOrigin,
    bool incluirUrlNoTexto = true,
  }) {
    final blocos = <String>[];

    // 1. Cabeçalho e identificação
    blocos.add('InformAju — Orientação sobre serviço público');
    blocos.add('Serviço: ${detalhe.nome}\nÓrgão: ${detalhe.orgao.nome}');

    // 2. Resumo da explicação truncado em fronteira de palavra (~220 caracteres)
    final resumo = _truncarTextoEmFronteira(detalhe.explicacao, limite: 220);
    blocos.add('Resumo: $resumo');

    // 3. Referência oficial principal
    if (detalhe.referencias.isNotEmpty) {
      ReferenciaPublica? primeiraComUrlValida;
      for (final ref in detalhe.referencias) {
        if (UrlValidador.validarHttpHttps(ref.url) != null) {
          primeiraComUrlValida = ref;
          break;
        }
      }

      if (primeiraComUrlValida != null) {
        final urlSanitizada = primeiraComUrlValida.url!.trim();
        blocos.add('Fonte oficial: ${primeiraComUrlValida.nome}\nLink oficial: $urlSanitizada');
      } else {
        final primeiraRef = detalhe.referencias.first;
        blocos.add('Fonte oficial: ${primeiraRef.nome}\nConsulte pelo nome da fonte junto ao órgão responsável.');
      }
    } else {
      blocos.add('Consulte pelo nome do serviço junto ao órgão responsável.');
    }

    // 4. Alerta ADR-017 caso haja falha registrada em alguma fonte
    final comFalha = detalhe.referenciasComFalha;
    if (comFalha.isNotEmpty) {
      final nomesFontes = comFalha.map((r) => r.nome).join(', ');
      final dataPub = _formatarDataPublicacaoUtc(detalhe.publicadaEm);
      blocos.add(
        'Atenção: não foi possível confirmar atualizações recentes em $nomesFontes; orientação publicada em $dataPub.',
      );
    }

    // 5. Link estável do InformAju
    if (incluirUrlNoTexto) {
      final originBruta = webOrigin ??
          const String.fromEnvironment('INFORMAJU_WEB_ORIGIN', defaultValue: '');
      final uriOrigin = UrlValidador.validarHttpHttps(originBruta);

      if (uriOrigin != null &&
          !originBruta.contains('localhost') &&
          !originBruta.contains('10.0.2.2')) {
        final originLimpa = originBruta.replaceAll(RegExp(r'/+$'), '');
        final servicoIdCodificado = Uri.encodeComponent(detalhe.servicoId);
        blocos.add('Ver mais detalhes no InformAju:\n$originLimpa/servicos/$servicoIdCodificado');
      }
    }

    // 6. Nota de limites de orientação
    blocos.add(
      'Nota: Orientação informativa baseada em fonte oficial. Confirme horários e condições no canal oficial antes de comparecer.',
    );

    return blocos.join('\n\n');
  }
}
