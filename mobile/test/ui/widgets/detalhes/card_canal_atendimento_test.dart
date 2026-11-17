import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/bloco_publicado.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/card_canal_atendimento.dart';

void main() {
  const refSemfas = ReferenciaPublica(
    referenciaId: 'ref-01',
    fonteId: 'fonte-cras',
    nome: 'Portal SEMFAS',
    orgaoNome: 'Prefeitura de Aracaju',
    verificacao: VerificacaoFonte(
      estado: EstadoVerificacaoFonte.ultimaTentativaSucesso,
    ),
  );

  testWidgets('CardCanalAtendimento deve renderizar canal presencial com badges e horário', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-01',
      ordem: 1,
      texto: 'CRAS Centro',
      canalTipo: CanalTipo.presencial,
      horario: 'Segunda a sexta, das 07h às 16h',
      exigeAgendamento: false,
      contato: 'Rua Acre, s/n, Bairro América',
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(item: item, referencias: [refSemfas]),
        ),
      ),
    );

    expect(find.text('Atendimento Presencial'), findsOneWidget);
    expect(find.text('Ordem de chegada (sem agendamento)'), findsOneWidget);
    expect(find.text('CRAS Centro'), findsOneWidget);
    expect(find.text('Rua Acre, s/n, Bairro América'), findsOneWidget);
    expect(find.text('Horário: Segunda a sexta, das 07h às 16h'), findsOneWidget);
    expect(find.text('Fonte: Portal SEMFAS'), findsOneWidget);
  });

  testWidgets('CardCanalAtendimento deve renderizar canal telefônico com botão de 56dp e acionar tel:', (tester) async {
    String? urlAberta;
    const item = ItemPublicado(
      itemId: 'c-02',
      ordem: 2,
      texto: 'Central Telefônica SEMFAS',
      canalTipo: CanalTipo.telefonico,
      contato: '(79) 3179-1450',
      exigeAgendamento: true,
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(
            item: item,
            referencias: const [refSemfas],
            onAbrirLink: (url) => urlAberta = url,
          ),
        ),
      ),
    );

    expect(find.text('Atendimento por Telefone'), findsOneWidget);
    expect(find.text('Exige agendamento prévio'), findsOneWidget);
    expect(find.text('(79) 3179-1450'), findsOneWidget);

    final botaoFinder = find.widgetWithText(ElevatedButton, 'Ligar para o atendimento');
    expect(botaoFinder, findsOneWidget);
    final size = tester.getSize(botaoFinder);
    expect(size.height, greaterThanOrEqualTo(56.0));

    await tester.tap(botaoFinder);
    expect(urlAberta, 'tel:+557931791450');
  });

  testWidgets('CardCanalAtendimento deve renderizar canal digital com botão de 56dp', (tester) async {
    String? urlAberta;
    const item = ItemPublicado(
      itemId: 'c-03',
      ordem: 3,
      texto: 'Portal Oficial SEMFAS',
      canalTipo: CanalTipo.digital,
      urlOficial: 'https://aracaju.se.gov.br/assistencia',
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(
            item: item,
            referencias: const [refSemfas],
            onAbrirLink: (url) => urlAberta = url,
          ),
        ),
      ),
    );

    expect(find.text('Atendimento pela Internet'), findsOneWidget);
    final botaoFinder = find.widgetWithText(ElevatedButton, 'Consultar portal oficial');
    expect(botaoFinder, findsOneWidget);
    final size = tester.getSize(botaoFinder);
    expect(size.height, greaterThanOrEqualTo(56.0));

    await tester.tap(botaoFinder);
    expect(urlAberta, 'https://aracaju.se.gov.br/assistencia');
  });

  testWidgets('CardCanalAtendimento com campos nulos deve exibir badge padrão e omitir agendamento', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-null',
      ordem: 5,
      texto: 'Posto de Informações Gerais',
      canalTipo: null,
      exigeAgendamento: null,
      contato: null,
      horario: null,
      referenciaIds: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(item: item),
        ),
      ),
    );

    expect(find.text('Canal de Atendimento'), findsOneWidget);
    expect(find.text('Exige agendamento prévio'), findsNothing);
    expect(find.text('Ordem de chegada (sem agendamento)'), findsNothing);
    expect(find.text('Fonte: consulte as fontes oficiais do serviço abaixo'), findsOneWidget);
  });

  testWidgets('CardCanalAtendimento com telefone inválido não deve exibir botão ligar', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-inv',
      ordem: 6,
      texto: 'Central de Apoio',
      canalTipo: CanalTipo.telefonico,
      contato: '12345',
      referenciaIds: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(item: item),
        ),
      ),
    );

    expect(find.text('Central de Apoio'), findsOneWidget);
    expect(find.text('12345'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Ligar para o atendimento'), findsNothing);
  });

  testWidgets('CardCanalAtendimento com url inválida não deve exibir botão consultar portal', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-bad-url',
      ordem: 7,
      texto: 'Canal Web Inseguro',
      canalTipo: CanalTipo.digital,
      urlOficial: 'javascript:alert(1)',
      referenciaIds: [],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CardCanalAtendimento(item: item),
        ),
      ),
    );

    expect(find.text('Canal Web Inseguro'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Consultar portal oficial'), findsNothing);
  });

  testWidgets('CardCanalAtendimento deve ser resiliente em 320dp com fonte a 200%', (tester) async {
    const item = ItemPublicado(
      itemId: 'c-04',
      ordem: 4,
      texto: 'CRAS Professor Gonçalo Rolemberg Leite com endereço longo',
      canalTipo: CanalTipo.presencial,
      horario: 'Segunda a sexta-feira ininterrupto das 07:00 às 17:00',
      exigeAgendamento: true,
      contato: 'Rua Alagoas, 1234, Bairro América, Aracaju/SE',
      requerConfirmacaoOficial: true,
      referenciaIds: ['ref-01'],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: CardCanalAtendimento(item: item, referencias: [refSemfas]),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Atendimento Presencial'), findsOneWidget);
    expect(find.text('Exige agendamento prévio'), findsOneWidget);
    expect(find.textContaining('Confirme antes de seguir:'), findsOneWidget);
  });
}
