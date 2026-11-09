import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/aviso_fonte_banner.dart';

void main() {
  testWidgets('AvisoFonteBanner deve renderizar texto contratual do ADR-017 e destacar fonte', (tester) async {
    const ref = ReferenciaPublica(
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

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AvisoFonteBanner(
            referencia: ref,
            dataPublicadaEm: '2026-10-14T10:00:00Z',
          ),
        ),
      ),
    );

    expect(find.textContaining('Aviso sobre a fonte oficial'), findsOneWidget);
    expect(find.textContaining('Não foi possível confirmar atualizações nesta fonte no momento.'), findsOneWidget);
    expect(find.textContaining('Confirme as informações no canal oficial antes de seguir.'), findsOneWidget);
    expect(find.textContaining('Portal SEMFAS'), findsOneWidget);
  });
}
