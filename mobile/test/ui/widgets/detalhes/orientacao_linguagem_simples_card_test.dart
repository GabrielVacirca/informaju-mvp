import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:informaju_mobile/core/theme.dart';
import 'package:informaju_mobile/data/datasources/catalogo_api_client.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/orientacao_linguagem_simples_card.dart';

void main() {
  Map<String, dynamic> payloadPadrao({String origem = 'GEMINI_AI'}) => {
    'success': true,
    'data': {
      'servicoId': 'srv-farmacia-basica-01',
      'servicoNome': 'Retirada de Medicamentos na Farmácia Básica',
      'resumoSimples':
          'Você pode pegar remédios de graça para pressão e diabetes na farmácia da UBS.',
      'paraQuemServe':
          'Para moradores de Aracaju que tenham receita médica válida do SUS.',
      'passosPrincipais': [
        'Passe por consulta médica e pegue a receita do SUS.',
        'Vá à farmácia da UBS levando sua receita e documentos.',
      ],
      'documentosPrincipais': [
        'Documento oficial com foto e CPF',
        'Cartão Nacional de Saúde (Cartão do SUS)',
      ],
      'pontosDeAtencao': [
        'A entrega depende da disponibilidade do remédio no estoque da unidade.',
      ],
      'fontesOficiais': [
        {
          'referenciaId': 'ref-sms-farmacia',
          'titulo': 'Prefeitura de Aracaju — Assistência Farmacêutica',
          'orgaoNome': 'Secretaria Municipal da Saúde (SMS)',
          'urlOficial': 'https://www.aracaju.se.gov.br/saude/',
        },
      ],
      'avisoTransparencia':
          'Esta explicação foi simplificada com apoio de inteligência artificial a partir das informações oficiais cadastradas.',
      'origem': origem,
    },
  };

  testWidgets(
    'OrientacaoLinguagemSimplesCard deve acionar endpoint sob demanda, exibir blocos, abrir fonte oficial e permitir ocultar/reabrir sem nova chamada',
    (tester) async {
      var chamadasPost = 0;
      String? urlAberta;
      final completer = Completer<http.Response>();

      final mockClient = MockClient((request) {
        chamadasPost++;
        return completer.future;
      });

      final apiClient = CatalogoApiClient(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OrientacaoLinguagemSimplesCard(
                servicoId: 'srv-farmacia-basica-01',
                servicoNome: 'Retirada de Medicamentos na Farmácia Básica',
                apiClient: apiClient,
                onAbrirLink: (url) => urlAberta = url,
              ),
            ),
          ),
        ),
      );

      final btnAcionar = find.widgetWithText(
        OutlinedButton,
        'Explicar em linguagem mais simples',
      );
      expect(btnAcionar, findsOneWidget);
      expect(tester.getSize(btnAcionar).height, greaterThanOrEqualTo(56.0));

      await tester.tap(btnAcionar);
      await tester.pump();

      expect(
        find.text('Preparando explicação mais simples...'),
        findsOneWidget,
      );

      completer.complete(
        http.Response(
          jsonEncode(payloadPadrao()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      await tester.pumpAndSettle();

      expect(chamadasPost, 1);
      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
      expect(
        find.text(
          'Você pode pegar remédios de graça para pressão e diabetes na farmácia da UBS.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Para moradores de Aracaju que tenham receita médica válida do SUS.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('1. Passe por consulta médica e pegue a receita do SUS.'),
        findsOneWidget,
      );
      expect(find.text('Documento oficial com foto e CPF'), findsOneWidget);
      expect(
        find.text(
          'A entrega depende da disponibilidade do remédio no estoque da unidade.',
        ),
        findsOneWidget,
      );

      final btnFonte = find.widgetWithText(
        OutlinedButton,
        'Consultar Prefeitura de Aracaju — Assistência Farmacêutica',
      );
      expect(btnFonte, findsOneWidget);
      await tester.ensureVisible(btnFonte);
      await tester.pumpAndSettle();
      expect(tester.getSize(btnFonte).height, greaterThanOrEqualTo(56.0));
      await tester.tap(btnFonte);
      await tester.pump();
      expect(urlAberta, 'https://www.aracaju.se.gov.br/saude/');

      // Oculta e reabre sem nova requisição HTTP
      final btnOcultar = find.widgetWithText(
        OutlinedButton,
        'Ocultar explicação simples',
      );
      await tester.ensureVisible(btnOcultar);
      await tester.pumpAndSettle();
      expect(tester.getSize(btnOcultar).height, greaterThanOrEqualTo(56.0));
      await tester.tap(btnOcultar);
      await tester.pumpAndSettle();

      expect(find.text('Orientação em linguagem simples'), findsNothing);
      expect(find.text('Explicar em linguagem mais simples'), findsOneWidget);

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(chamadasPost, 1);
      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
    },
  );

  testWidgets(
    'OrientacaoLinguagemSimplesCard deve exibir nota de FALLBACK_ESTRUTURADO e recuperar de erro com Tentar novamente',
    (tester) async {
      var tentativa = 0;
      final mockClient = MockClient((_) async {
        tentativa++;
        if (tentativa == 1) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 'ERRO_TEMPORARIO',
                'message': 'Não foi possível preparar a explicação agora.',
              },
            }),
            503,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode(payloadPadrao(origem: 'FALLBACK_ESTRUTURADO')),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OrientacaoLinguagemSimplesCard(
                servicoId: 'srv-farmacia-basica-01',
                servicoNome: 'Farmácia Básica',
                apiClient: CatalogoApiClient(client: mockClient),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível preparar a explicação agora.'),
        findsOneWidget,
      );
      final btnRetry = find.widgetWithText(ElevatedButton, 'Tentar novamente');
      expect(tester.getSize(btnRetry).height, greaterThanOrEqualTo(56.0));

      await tester.tap(btnRetry);
      await tester.pumpAndSettle();

      expect(find.text('Orientação em linguagem simples'), findsOneWidget);
      expect(
        find.text('Resumo estruturado a partir dos dados oficiais cadastrados'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'OrientacaoLinguagemSimplesCard não deve causar overflow em 320dp @ 200% e deve passar em meetsGuideline',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode(payloadPadrao()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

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
                child: OrientacaoLinguagemSimplesCard(
                  servicoId: 'srv-farmacia-basica-01',
                  servicoNome: 'Retirada de Medicamentos na Farmácia Básica',
                  apiClient: CatalogoApiClient(client: mockClient),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semanticsHandle.dispose();
    },
  );

  testWidgets(
    'OrientacaoLinguagemSimplesCard deve omitir passos/documentos vazios, rejeitar URLs malformadas/localhost via UrlValidador e anunciar (abre no navegador) para leitores de tela',
    (tester) async {
      final mockClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'servicoId': 'srv-01',
              'servicoNome': 'Serviço 01',
              'resumoSimples': 'Resumo simples direto.',
              'paraQuemServe': 'Para moradores de Aracaju.',
              'passosPrincipais': <String>[],
              'documentosPrincipais': <String>[],
              'pontosDeAtencao': ['Confirme na unidade.'],
              'fontesOficiais': [
                {
                  'referenciaId': 'ref-sem-url',
                  'titulo': 'Portaria Municipal',
                  'orgaoNome': 'Prefeitura de Aracaju',
                  'urlOficial': '',
                },
                {
                  'referenciaId': 'ref-url-malformada',
                  'titulo': 'Fonte Malformada',
                  'orgaoNome': 'Órgão',
                  'urlOficial': 'https://localhost:8080/interno',
                },
                {
                  'referenciaId': 'ref-url-valida',
                  'titulo': 'Portal Oficial de Aracaju',
                  'orgaoNome': 'Prefeitura',
                  'urlOficial': 'https://www.aracaju.se.gov.br/saude',
                },
              ],
              'avisoTransparencia': 'Aviso oficial.',
              'origem': 'FALLBACK_ESTRUTURADO',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: OrientacaoLinguagemSimplesCard(
                servicoId: 'srv-01',
                servicoNome: 'Serviço 01',
                apiClient: CatalogoApiClient(client: mockClient),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Explicar em linguagem mais simples'));
      await tester.pumpAndSettle();

      expect(find.text('O que fazer (passos principais)'), findsNothing);
      expect(find.text('Documentos principais'), findsNothing);
      expect(find.text('Portaria Municipal'), findsOneWidget);
      expect(find.text('Consultar Portaria Municipal'), findsNothing);
      expect(find.text('Fonte Malformada'), findsOneWidget);
      expect(find.text('Consultar Fonte Malformada'), findsNothing);
      expect(find.text('Consultar Portal Oficial de Aracaju'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Consultar Portal Oficial de Aracaju (abre no navegador)',
        ),
        findsOneWidget,
      );
    },
  );
}
