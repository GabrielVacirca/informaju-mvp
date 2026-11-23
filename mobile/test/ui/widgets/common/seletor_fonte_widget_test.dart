import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/core/theme/escala_texto_notifier.dart';
import 'package:informaju_mobile/ui/widgets/common/seletor_fonte_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SeletorFonteWidget (Onda 4 / CT-O4-09 / CT-O4-10)', () {
    testWidgets('deve exibir A-, A e A+ com alvos >= 56dp, limites corretos e alterar escala', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final notifier = EscalaTextoNotifier();
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        EscalaTextoScope(
          notifier: notifier,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(16.0),
                child: SeletorFonteWidget(),
              ),
            ),
          ),
        ),
      );

      expect(find.textContaining('Tamanho do texto:'), findsOneWidget);
      expect(find.textContaining('Padrão (100%)'), findsOneWidget);

      for (final label in ['A-', 'A', 'A+']) {
        final botaoFinder = find.widgetWithText(OutlinedButton, label);
        expect(botaoFinder, findsOneWidget);
        final size = tester.getSize(botaoFinder);
        expect(size.width, greaterThanOrEqualTo(56.0));
        expect(size.height, greaterThanOrEqualTo(56.0));
      }

      // No mínimo (padrao), A- deve estar desabilitado, A+ habilitado e botão A selecionado semanticamente
      expect(
        tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'A-')).onPressed,
        isNull,
      );
      expect(
        tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'A+')).onPressed,
        isNotNull,
      );
      final botaoASemanticsInicial = tester.getSemantics(
        find.widgetWithText(OutlinedButton, 'A'),
      );
      expect(botaoASemanticsInicial.flagsCollection.isSelected, Tristate.isTrue);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      await tester.tap(find.text('A+'));
      await tester.pumpAndSettle();
      expect(notifier.nivel, NivelEscalaTexto.media);
      expect(find.textContaining('Médio (115%)'), findsOneWidget);
      final botaoASemanticsMedia = tester.getSemantics(
        find.widgetWithText(OutlinedButton, 'A'),
      );
      expect(botaoASemanticsMedia.flagsCollection.isSelected, Tristate.isFalse);

      await tester.tap(find.text('A+'));
      await tester.pumpAndSettle();
      expect(notifier.nivel, NivelEscalaTexto.grande);
      expect(find.textContaining('Grande (130%)'), findsOneWidget);

      // No máximo (grande), A+ deve estar desabilitado
      expect(
        tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'A+')).onPressed,
        isNull,
      );

      await tester.tap(find.text('A-'));
      await tester.pumpAndSettle();
      expect(notifier.nivel, NivelEscalaTexto.media);

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      expect(notifier.nivel, NivelEscalaTexto.padrao);

      handle.dispose();
    });

    testWidgets('deve ser resiliente sem overflow em 320x640 com fonte a 200%', (tester) async {
      final notifier = EscalaTextoNotifier(nivelInicial: NivelEscalaTexto.grande);
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        EscalaTextoScope(
          notifier: notifier,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(2.0),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(12.0),
                  child: SeletorFonteWidget(),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('A-'), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('A+'), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });
}
