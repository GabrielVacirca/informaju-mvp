import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/core/theme/escala_texto_notifier.dart';
import 'package:informaju_mobile/ui/widgets/cabecalho_acesso.dart';
import 'package:informaju_mobile/ui/widgets/common/seletor_fonte_widget.dart';

void main() {
  testWidgets('CabecalhoAcesso deve exibir a logo institucional e o contexto Aracaju / SE', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: CabecalhoAcesso()),
      ),
    );

    expect(find.byType(CabecalhoAcesso), findsOneWidget);
    expect(find.text('Aracaju / SE'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(SeletorFonteWidget), findsNothing);
  });

  testWidgets('CabecalhoAcesso deve exibir SeletorFonteWidget quando envolvido por EscalaTextoScope sem overflow em 320dp', (tester) async {
    final notifier = EscalaTextoNotifier();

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
              body: SingleChildScrollView(child: CabecalhoAcesso()),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SeletorFonteWidget), findsOneWidget);
    expect(find.text('A+'), findsOneWidget);
  });
}
