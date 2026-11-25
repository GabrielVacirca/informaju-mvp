import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/models/categoria_resumo.dart';
import 'package:informaju_mobile/ui/widgets/busca/lista_categorias_widget.dart';

void main() {
  const categoriasMock = [
    CategoriaResumo(
      slug: 'assistencia-social',
      nome: 'Assistência Social e Benefícios',
      descricao: 'CRAS, CadÚnico e apoio para famílias e idosos',
      totalServicos: 2,
    ),
    CategoriaResumo(
      slug: 'saude',
      nome: 'Saúde',
      descricao: 'Vacinas, remédios gratuitos e atendimento médico',
      totalServicos: 1,
    ),
  ];

  testWidgets(
    'ListaCategoriasWidget deve renderizar categorias com alvos >= 56dp, Semantics(selected) e acionar seleção e limpeza',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      CategoriaResumo? selecionada;
      var limpou = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: ListaCategoriasWidget(
                categorias: categoriasMock,
                categoriaSelecionadaSlug: 'saude',
                onSelecionarCategoria: (cat) => selecionada = cat,
                onLimparCategoria: () => limpou = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Explorar por assunto'), findsOneWidget);
      expect(
        find.text('Assistência Social e Benefícios (2 serviços)'),
        findsOneWidget,
      );
      expect(find.text('Saúde (1 serviço)'), findsOneWidget);
      expect(find.text('Mostrando serviços de: Saúde'), findsOneWidget);
      expect(
        find.text('Ver todas as categorias / Limpar filtro'),
        findsOneWidget,
      );

      final btnSaude = find.widgetWithText(OutlinedButton, 'Saúde (1 serviço)');
      final btnAssistencia = find.widgetWithText(
        OutlinedButton,
        'Assistência Social e Benefícios (2 serviços)',
      );

      expect(tester.getSize(btnSaude).height, greaterThanOrEqualTo(56.0));
      expect(tester.getSize(btnAssistencia).height, greaterThanOrEqualTo(56.0));
      expect(
        tester.getSemantics(btnSaude).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      expect(
        tester.getSemantics(btnAssistencia).flagsCollection.isSelected,
        Tristate.isFalse,
      );

      await tester.tap(btnAssistencia);
      await tester.pump();
      expect(selecionada?.slug, 'assistencia-social');

      final btnLimpar = find.widgetWithText(
        OutlinedButton,
        'Ver todas as categorias / Limpar filtro',
      );
      expect(tester.getSize(btnLimpar).height, greaterThanOrEqualTo(56.0));
      await tester.tap(btnLimpar);
      await tester.pump();
      expect(limpou, isTrue);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semanticsHandle.dispose();
    },
  );

  testWidgets(
    'ListaCategoriasWidget não deve causar overflow em 320dp com escala de texto a 200%',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: ListaCategoriasWidget(
                  categorias: categoriasMock,
                  categoriaSelecionadaSlug: 'assistencia-social',
                  onSelecionarCategoria: (_) {},
                  onLimparCategoria: () {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    },
  );
}
