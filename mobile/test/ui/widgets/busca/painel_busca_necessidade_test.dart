import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/data/models/necessidade_busca.dart';
import 'package:informaju_mobile/ui/widgets/busca/painel_busca_necessidade.dart';

void main() {
  group('PainelBuscaNecessidade (Onda 4 / MVP-11 / CT-O4-11)', () {
    testWidgets('deve validar relato vazio, só pontuação ou curto (< 3 caracteres alfanuméricos) sem chamar a API', (tester) async {
      bool chamouApi = false;
      final apiClient = CatalogoApiClient(
        client: MockClient((_) async {
          chamouApi = true;
          return http.Response('{}', 200);
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: PainelBuscaNecessidade(
                apiClient: apiClient,
                onSelecionarServico: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buscar orientação'));
      await tester.pump();
      expect(
        find.text('Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.'),
        findsOneWidget,
      );
      expect(chamouApi, isFalse);

      await tester.enterText(find.byType(TextField), '   ...   ');
      await tester.tap(find.text('Buscar orientação'));
      await tester.pump();
      expect(
        find.text('Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.'),
        findsOneWidget,
      );
      expect(chamouApi, isFalse);

      await tester.enterText(find.byType(TextField), 'ab');
      await tester.tap(find.text('Buscar orientação'));
      await tester.pump();
      final erroWidget = tester.widget<Text>(
        find.text('Conte com pelo menos 3 letras o que você precisa para que possamos ajudar.'),
      );
      expect(erroWidget.style?.color, AppTheme.alertForeground);
      final campoComErro = tester.widget<TextField>(find.byType(TextField));
      expect(campoComErro.focusNode?.hasFocus, isTrue);
      expect(chamouApi, isFalse);
    });

    testWidgets('deve bloquear relato acima de 500 caracteres e recolher foco após envio válido', (tester) async {
      bool chamouApi = false;
      final apiClient = CatalogoApiClient(
        client: MockClient((_) async {
          chamouApi = true;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'termoOriginal': 'remédio de pressão',
                'termoInterpretado': 'remédio de pressão',
                'orientacaoGeral': 'Procure a UBS.',
                'servicosRecomendados': [],
                'avisoTransparencia': 'Aviso IA.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: PainelBuscaNecessidade(
                apiClient: apiClient,
                relatoInicial: 'a' * 501,
                onSelecionarServico: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.text('Buscar orientação'));
      await tester.tap(find.text('Buscar orientação'));
      await tester.pump();
      expect(
        find.text('Use um relato mais curto, com até 500 caracteres.'),
        findsOneWidget,
      );
      expect(chamouApi, isFalse);

      // Agora informa relato válido, foca o campo e envia — teclado/foco deve ser recolhido
      await tester.enterText(find.byType(TextField), 'remédio de pressão');
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus, isTrue);

      await tester.ensureVisible(find.text('Buscar orientação'));
      await tester.tap(find.text('Buscar orientação'));
      await tester.pumpAndSettle();

      expect(chamouApi, isTrue);
      expect(tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus, isFalse);
    });

    testWidgets('deve exibir erro amigável em HTTP 429 com Retry-After e permitir tentar novamente', (tester) async {
      int tentativas = 0;
      final apiClient = CatalogoApiClient(
        client: MockClient((_) async {
          tentativas++;
          if (tentativas == 1) {
            return http.Response('{}', 429, headers: {'retry-after': '20'});
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'termoOriginal': 'passe livre idoso',
                'termoInterpretado': 'passe livre idoso',
                'orientacaoGeral': 'Solicite no terminal.',
                'servicosRecomendados': [],
                'avisoTransparencia': 'Aviso.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: PainelBuscaNecessidade(
                apiClient: apiClient,
                onSelecionarServico: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'passe livre idoso');
      await tester.tap(find.text('Buscar orientação'));
      await tester.pumpAndSettle();

      expect(find.textContaining('20 segundos'), findsOneWidget);
      await tester.ensureVisible(find.text('Tentar novamente'));
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(tentativas, 2);
      expect(find.text('Solicite no terminal.'), findsOneWidget);
    });

    testWidgets('deve exibir orientação GEMINI_AI, cards com motivo e badge de frescor, aviso de transparência e acionar onSelecionarServico', (tester) async {
      ServicoRecomendado? selecionado;
      final apiClient = CatalogoApiClient(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'termoOriginal': 'Minha mãe precisa de remédio de pressão',
                'termoInterpretado': 'medicamentos hipertensão',
                'orientacaoGeral': 'Pessoas idosas podem retirar medicamentos gratuitos nas UBS de Aracaju.',
                'servicosRecomendados': [
                  {
                    'id': 'srv-farmacia-01',
                    'nome': 'Retirada de Medicamentos na Farmácia Básica',
                    'explicacaoBreve': 'Dispensação gratuita de remédios essenciais nas UBS.',
                    'orgaoNome': 'Secretaria Municipal da Saúde (SMS)',
                    'orgaoEsfera': 'MUNICIPAL',
                    'motivoRecomendacao': 'Fornece medicamentos de uso contínuo para pressão sem custo.',
                    'dataAtualizacaoFormatada': '20 de outubro de 2026',
                    'rotuloAtualizacao': 'Atualizado recentemente',
                  },
                ],
                'avisoTransparencia': 'Esta orientação foi sugerida com apoio de inteligência artificial.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: PainelBuscaNecessidade(
                apiClient: apiClient,
                onSelecionarServico: (s) => selecionado = s,
              ),
            ),
          ),
        ),
      );

      final botaoBuscar = find.widgetWithText(ElevatedButton, 'Buscar orientação');
      expect(tester.getSize(botaoBuscar).height, greaterThanOrEqualTo(56.0));

      await tester.enterText(
        find.byType(TextField),
        'Minha mãe precisa de remédio de pressão',
      );
      await tester.pump();
      expect(find.text('39 / 500 caracteres'), findsOneWidget);

      await tester.tap(botaoBuscar);
      await tester.pumpAndSettle();

      expect(find.text('Orientação sugerida para sua necessidade'), findsOneWidget);
      expect(
        find.text('Pessoas idosas podem retirar medicamentos gratuitos nas UBS de Aracaju.'),
        findsOneWidget,
      );
      expect(
        find.text('Busca realizada diretamente no catálogo oficial de serviços de Aracaju.'),
        findsNothing,
      );
      expect(find.text('Retirada de Medicamentos na Farmácia Básica'), findsOneWidget);
      expect(
        find.textContaining('Fornece medicamentos de uso contínuo para pressão sem custo.'),
        findsOneWidget,
      );
      expect(
        find.text('Informação verificada em 20 de outubro de 2026'),
        findsOneWidget,
      );
      expect(find.text('Atualizado recentemente'), findsOneWidget);
      expect(
        find.text('Esta orientação foi sugerida com apoio de inteligência artificial.'),
        findsOneWidget,
      );

      final botaoDetalhes = find.widgetWithText(TextButton, 'Ver detalhes do serviço');
      expect(tester.getSize(botaoDetalhes).height, greaterThanOrEqualTo(56.0));
      await tester.ensureVisible(botaoDetalhes);
      await tester.tap(botaoDetalhes);
      expect(selecionado?.id, 'srv-farmacia-01');
    });

    testWidgets('deve exibir banner calmo quando origem for FALLBACK_TEXTUAL e mensagem acolhedora quando lista vazia', (tester) async {
      final apiClient = CatalogoApiClient(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'termoOriginal': 'fralda geriátrica',
                'termoInterpretado': 'fralda geriátrica',
                'orientacaoGeral': 'Encontramos serviços no catálogo oficial de Aracaju.',
                'servicosRecomendados': [],
                'avisoTransparencia': '',
                'origem': 'FALLBACK_TEXTUAL',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: PainelBuscaNecessidade(
                apiClient: apiClient,
                onSelecionarServico: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'fralda geriátrica');
      await tester.tap(find.text('Buscar orientação'));
      await tester.pumpAndSettle();

      expect(
        find.text('Busca realizada diretamente no catálogo oficial de serviços de Aracaju.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Não encontramos um serviço específico para essa descrição.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('O InformAju não substitui o atendimento oficial.'),
        findsOneWidget,
      );
    });

    testWidgets('deve exibir erro acolhedor preservando texto e permitir Tentar novamente com botão >= 56dp', (tester) async {
      int tentativas = 0;
      final apiClient = CatalogoApiClient(
        client: MockClient((_) async {
          tentativas++;
          if (tentativas == 1) {
            return http.Response('Erro interno', 500);
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'termoOriginal': 'vacina gripe',
                'termoInterpretado': 'vacinação idoso',
                'orientacaoGeral': 'Procure a UBS mais próxima.',
                'servicosRecomendados': [],
                'avisoTransparencia': 'Aviso IA.',
                'origem': 'GEMINI_AI',
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: PainelBuscaNecessidade(
                apiClient: apiClient,
                onSelecionarServico: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'vacina gripe');
      await tester.tap(find.text('Buscar orientação'));
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível concluir a busca agora'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller?.text, 'vacina gripe');

      final retryBtn = find.widgetWithText(ElevatedButton, 'Tentar novamente');
      expect(tester.getSize(retryBtn).height, greaterThanOrEqualTo(56.0));

      await tester.ensureVisible(retryBtn);
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();

      expect(tentativas, 2);
      expect(find.text('Procure a UBS mais próxima.'), findsOneWidget);
    });

    testWidgets('deve ser resiliente sem overflow em 320x640 com fonte a 200% e atender androidTapTargetGuideline', (tester) async {
      final handle = tester.ensureSemantics();
      const resultadoInicial = NecessidadeBuscaResponse(
        termoOriginal: 'remédio de pressão',
        termoInterpretado: 'remédio de pressão',
        orientacaoGeral: 'Você pode retirar medicamentos essenciais gratuitamente nas UBS.',
        servicosRecomendados: [
          ServicoRecomendado(
            id: 'srv-farmacia-01',
            nome: 'Retirada de Medicamentos na Farmácia Básica',
            explicacaoBreve: 'Dispensação gratuita de remédios essenciais nas UBS de Aracaju.',
            orgaoNome: 'Secretaria Municipal da Saúde (SMS)',
            orgaoEsfera: 'MUNICIPAL',
            motivoRecomendacao: 'Fornece medicamentos para pressão e diabetes.',
            dataAtualizacaoFormatada: '20 de outubro de 2026',
            rotuloAtualizacao: 'Atualizado recentemente',
          ),
        ],
        avisoTransparencia: 'Busca realizada pelo catálogo oficial de serviços de Aracaju.',
        origem: OrigemBuscaNecessidade.fallbackTextual,
      );

      final apiClient = CatalogoApiClient(
        client: MockClient((_) async => http.Response('{}', 200)),
      );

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
                padding: const EdgeInsets.all(16.0),
                child: PainelBuscaNecessidade(
                  apiClient: apiClient,
                  relatoInicial: 'remédio de pressão',
                  resultadoInicial: resultadoInicial,
                  onSelecionarServico: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });
}
