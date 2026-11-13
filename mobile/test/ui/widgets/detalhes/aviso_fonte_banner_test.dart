import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/aviso_fonte_banner.dart';

void main() {
  const refSemfas = ReferenciaPublica(
    referenciaId: 'ref-01',
    fonteId: 'fonte-cras',
    nome: 'Portal SEMFAS',
    orgaoNome: 'Prefeitura de Aracaju',
    verificacao: VerificacaoFonte(
      estado: EstadoVerificacaoFonte.ultimaTentativaFalhou,
      aviso: AvisoFonte(
        codigo: 'FALHA_DE_FONTE',
        fonteId: 'fonte-cras',
        mensagem: 'Portal indisponível',
      ),
    ),
  );

  const refMds = ReferenciaPublica(
    referenciaId: 'ref-02',
    fonteId: 'fonte-mds',
    nome: 'Portal MDS',
    orgaoNome: 'Governo Federal',
    verificacao: VerificacaoFonte(
      estado: EstadoVerificacaoFonte.ultimaTentativaFalhou,
    ),
  );

  testWidgets(
    'AvisoFonteBanner deve renderizar texto contratual do ADR-017 e destacar multiplas fontes',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AvisoFonteBanner(
                referenciasAfetadas: [refSemfas, refMds],
                dataPublicadaEm: '2026-10-14T15:00:00Z',
              ),
            ),
          ),
        ),
      );

      expect(
        find.textContaining('Aviso sobre fontes oficiais'),
        findsOneWidget,
      );
      expect(find.textContaining('Portal SEMFAS'), findsOneWidget);
      expect(find.textContaining('Portal MDS'), findsOneWidget);
      expect(
        find.text(
          'Não foi possível confirmar atualizações nesta fonte no momento. Esta orientação foi publicada em 14/10/2026. Confirme as informações no canal oficial antes de seguir.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'AvisoFonteBanner nao deve causar overflow em tela estreita (320dp) com fonte em 200%',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: AvisoFonteBanner(
                  referenciasAfetadas: [refSemfas],
                  dataPublicadaEm: '2026-10-14T15:00:00Z',
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Portal SEMFAS'), findsOneWidget);
    },
  );

  testWidgets(
    'AvisoFonteBanner deve renderizar icone de alerta com alertForeground e sem IntrinsicHeight',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AvisoFonteBanner(
              referenciasAfetadas: [refSemfas],
              dataPublicadaEm: '2026-10-14T15:00:00Z',
            ),
          ),
        ),
      );

      expect(find.byType(IntrinsicHeight), findsNothing);
      final iconWidget = tester.widget<Icon>(
        find.byIcon(Icons.warning_amber_rounded),
      );
      expect(iconWidget.color, AppTheme.alertForeground);
    },
  );
}
