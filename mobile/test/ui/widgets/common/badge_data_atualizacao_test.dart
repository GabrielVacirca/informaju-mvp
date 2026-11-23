import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/ui/widgets/common/badge_data_atualizacao.dart';

void main() {
  group('BadgeDataAtualizacao (Onda 4 / MVP-09)', () {
    testWidgets('deve exibir data formatada do backend e pill de frescor neutro', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: BadgeDataAtualizacao(
              dataAtualizacaoFormatada: '20 de outubro de 2026',
              rotuloAtualizacao: 'Atualizado recentemente',
            ),
          ),
        ),
      );

      expect(
        find.text('Informação verificada em 20 de outubro de 2026'),
        findsOneWidget,
      );
      expect(find.text('Atualizado recentemente'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
    });

    testWidgets('deve usar fallback em publicadaEm quando dataAtualizacaoFormatada for nula', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: BadgeDataAtualizacao(
              publicadaEm: '2026-10-20T14:00:00Z',
              rotuloAtualizacao: 'Informação verificada',
            ),
          ),
        ),
      );

      expect(
        find.text('Informação verificada em 20 de outubro de 2026'),
        findsOneWidget,
      );
      expect(find.text('Informação verificada'), findsOneWidget);
    });

    testWidgets('deve aplicar destaque visual de atenção para Recomendamos confirmar com o órgão', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: BadgeDataAtualizacao(
              dataAtualizacaoFormatada: '10 de janeiro de 2025',
              rotuloAtualizacao: 'Recomendamos confirmar com o órgão',
            ),
          ),
        ),
      );

      final textoRotulo = tester.widget<Text>(
        find.text('Recomendamos confirmar com o órgão'),
      );
      expect(textoRotulo.style?.color, AppTheme.alertForeground);
    });

    testWidgets('deve renderizar SizedBox.shrink quando campos estiverem nulos, vazios ou inválidos', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: BadgeDataAtualizacao(
              dataAtualizacaoFormatada: '   ',
              rotuloAtualizacao: '   ',
              publicadaEm: 'data-invalida',
            ),
          ),
        ),
      );

      expect(find.byType(Text), findsNothing);
      expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
    });

    testWidgets('deve ser resiliente sem overflow em 320x640 com fonte a 200%', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16.0),
                child: BadgeDataAtualizacao(
                  dataAtualizacaoFormatada: '20 de outubro de 2026',
                  rotuloAtualizacao: 'Recomendamos confirmar com o órgão',
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.text('Informação verificada em 20 de outubro de 2026'),
        findsOneWidget,
      );
    });
  });
}
