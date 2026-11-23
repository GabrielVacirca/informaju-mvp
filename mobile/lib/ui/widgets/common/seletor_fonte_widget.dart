import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../core/theme/escala_texto_notifier.dart';

/// Controles acessíveis de ajuste de tamanho do texto (`A-`, `A`, `A+`) para pessoas 50+ (MVP-10).
/// Alvos de toque >= 56dp e layout responsivo em `Wrap` resiliente a 320dp @ 200%.
class SeletorFonteWidget extends StatelessWidget {
  final EscalaTextoNotifier? notifier;

  const SeletorFonteWidget({super.key, this.notifier});

  @override
  Widget build(BuildContext context) {
    final ativo = notifier ?? EscalaTextoScope.maybeOf(context);
    if (ativo == null) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: ativo,
      builder: (context, _) {
        final ehPadrao = ativo.nivel == NivelEscalaTexto.padrao;

        return Semantics(
          container: true,
          label: 'Ajuste do tamanho do texto',
          child: Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  'Tamanho do texto: ${ativo.rotuloAtual}',
                  style: const TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: ativo.podeDiminuir ? ativo.diminuir : null,
                    style: _estiloBotao(selecionado: false),
                    child: const Text(
                      'A-',
                      semanticsLabel: 'Diminuir tamanho do texto',
                    ),
                  ),
                  Semantics(
                    selected: ehPadrao,
                    child: OutlinedButton(
                      onPressed: ativo.redefinir,
                      style: _estiloBotao(selecionado: ehPadrao),
                      child: const Text(
                        'A',
                        semanticsLabel: 'Restaurar tamanho padrão do texto',
                      ),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: ativo.podeAumentar ? ativo.aumentar : null,
                    style: _estiloBotao(selecionado: false),
                    child: const Text(
                      'A+',
                      semanticsLabel: 'Aumentar tamanho do texto',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  ButtonStyle _estiloBotao({required bool selecionado}) {
    return OutlinedButton.styleFrom(
      minimumSize: const Size(56.0, 56.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
      backgroundColor:
          selecionado ? AppTheme.primaryDark : AppTheme.controlSurface,
      foregroundColor: selecionado ? AppTheme.paper : AppTheme.primaryDark,
      disabledBackgroundColor: AppTheme.controlSurface.withValues(alpha: 0.6),
      disabledForegroundColor: AppTheme.textSecondary.withValues(alpha: 0.6),
      side: BorderSide(
        color: selecionado ? AppTheme.primaryDark : AppTheme.controlBorder,
        width: 1.5,
      ),
      textStyle: const TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6.0),
      ),
    );
  }
}
