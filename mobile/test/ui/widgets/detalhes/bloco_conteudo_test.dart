import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/data/models/bloco_publicado.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';
import 'package:informaju_mobile/ui/widgets/detalhes/bloco_conteudo.dart';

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

  const refGov = ReferenciaPublica(
    referenciaId: 'ref-02',
    fonteId: 'fonte-gov',
    nome: 'Portal Gov.br',
    orgaoNome: 'Governo Federal',
    verificacao: VerificacaoFonte(
      estado: EstadoVerificacaoFonte.ultimaTentativaSucesso,
    ),
  );

  testWidgets(
    'BlocoConteudo deve renderizar documentos com badges acessiveis e sem icone generico de check',
    (tester) async {
      const bloco = BlocoPublicado(
        tipo: TipoBlocoPublicado.documentosRequisitos,
        itens: [
          ItemPublicado(
            itemId: '1',
            ordem: 1,
            texto: 'Documento de identidade com foto (RG ou CNH).',
            natureza: NaturezaItemPublicado.obrigatorio,
            referenciaIds: ['ref-01'],
          ),
          ItemPublicado(
            itemId: '2',
            ordem: 2,
            texto: 'Comprovante de residência atualizado.',
            natureza: NaturezaItemPublicado.recomendacao,
            referenciaIds: ['ref-01'],
          ),
          ItemPublicado(
            itemId: '3',
            ordem: 3,
            texto: 'Certidão de nascimento dos dependentes (se houver).',
            natureza: NaturezaItemPublicado.observacao,
            referenciaIds: ['ref-02'],
          ),
          ItemPublicado(
            itemId: '4',
            ordem: 4,
            texto: 'Outro documento complementar.',
            natureza: null,
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocoConteudo(
                bloco: bloco,
                referencias: [refSemfas, refGov],
              ),
            ),
          ),
        ),
      );

      expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
      expect(
        find.text('Documento de identidade com foto (RG ou CNH).'),
        findsOneWidget,
      );
      expect(find.text('Obrigatório'), findsOneWidget);
      expect(find.text('Recomendação'), findsOneWidget);
      expect(find.text('Observação'), findsOneWidget);
      // Não deve exibir o ícone genérico de check_circle da Onda 1 para não confundir itens opcionais
      expect(find.byIcon(Icons.check_circle_outline), findsNothing);
      // Linhas de fonte com procedência
      expect(find.text('Fonte: Portal SEMFAS'), findsNWidgets(2));
      expect(find.text('Fonte: Portal Gov.br'), findsOneWidget);
      expect(
        find.text('Fonte: consulte as fontes oficiais do serviço abaixo'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'BlocoConteudo deve renderizar etapas com marcadores numerados e caixa calma de confirmacao oficial',
    (tester) async {
      const bloco = BlocoPublicado(
        tipo: TipoBlocoPublicado.etapas,
        itens: [
          ItemPublicado(
            itemId: '1',
            ordem: 1,
            texto: 'Compareça ao CRAS do seu bairro.',
            requerConfirmacaoOficial: false,
            referenciaIds: ['ref-01'],
          ),
          ItemPublicado(
            itemId: '2',
            ordem: 2,
            texto: 'Agende o atendimento para atualização cadastral.',
            requerConfirmacaoOficial: true,
            referenciaIds: ['ref-01'],
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocoConteudo(bloco: bloco, referencias: [refSemfas]),
            ),
          ),
        ),
      );

      expect(
        find.text('Como buscar atendimento (Passo a passo)'),
        findsOneWidget,
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Compareça ao CRAS do seu bairro.'), findsOneWidget);
      expect(
        find.text('Agende o atendimento para atualização cadastral.'),
        findsOneWidget,
      );
      // Caixa calma de confirmação oficial exibida apenas para o item que requer
      expect(
        find.text(
          'Confirme antes de seguir: esta orientação depende de confirmação direta no canal oficial do órgão (ex.: disponibilidade, horário ou agendamento).',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'BlocoConteudo deve renderizar botao de link para urlOficial valida e acionar onAbrirLink',
    (tester) async {
      String? urlAberta;
      const bloco = BlocoPublicado(
        tipo: TipoBlocoPublicado.documentosRequisitos,
        itens: [
          ItemPublicado(
            itemId: '1',
            ordem: 1,
            texto: 'Formulário de inscrição preenchido.',
            urlOficial: 'https://aracaju.se.gov.br/formulario',
            referenciaIds: ['ref-01'],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocoConteudo(
                bloco: bloco,
                referencias: const [refSemfas],
                onAbrirLink: (url) => urlAberta = url,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Consultar fonte deste item'), findsOneWidget);
      await tester.tap(find.text('Consultar fonte deste item'));
      expect(urlAberta, 'https://aracaju.se.gov.br/formulario');
    },
  );

  testWidgets(
    'BlocoConteudo deve renderizar cartao neutro de ausencia conhecida para documentos e etapas (RN-05)',
    (tester) async {
      // 1. Bloco de documentos vazio / sem dados confirmados
      const blocoDocsVazio = BlocoPublicado(
        tipo: TipoBlocoPublicado.documentosRequisitos,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocoConteudo(bloco: blocoDocsVazio),
            ),
          ),
        ),
      );

      expect(find.text('O que levar (Documentos necessários)'), findsOneWidget);
      expect(
        find.text('Documentos e requisitos não confirmados pela fonte'),
        findsOneWidget,
      );
      expect(
        find.text(
          'A fonte oficial não listou documentos ou requisitos específicos para este serviço neste momento. Confirme no canal oficial do órgão antes de se deslocar.',
        ),
        findsOneWidget,
      );

      // 2. Bloco de etapas sem dados confirmados
      const blocoEtapasVazio = BlocoPublicado(
        tipo: TipoBlocoPublicado.etapas,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BlocoConteudo(bloco: blocoEtapasVazio),
            ),
          ),
        ),
      );

      expect(
        find.text('Como buscar atendimento (Passo a passo)'),
        findsOneWidget,
      );
      expect(
        find.text('Passo a passo não detalhado pela fonte'),
        findsOneWidget,
      );
      expect(
        find.text(
          'A fonte oficial não detalhou etapas passo a passo para este serviço. Consulte os canais oficiais abaixo para receber orientação antes de ir.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'BlocoConteudo deve renderizar cartao de ausencia conhecida RN-05 quando atendimento estiver vazio ou semDadosConfirmados',
    (tester) async {
      const blocoAtendimento = BlocoPublicado(
        tipo: TipoBlocoPublicado.atendimento,
        itens: [],
        situacao: SituacaoBlocoPublicado.semDadosConfirmados,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: BlocoConteudo(bloco: blocoAtendimento)),
        ),
      );

      expect(find.text('Onde buscar atendimento'), findsOneWidget);
      expect(find.text('Canais de atendimento não detalhados pela fonte'), findsOneWidget);
      expect(
        find.textContaining(
          'A fonte oficial não listou endereços, telefones ou canais digitais específicos',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'BlocoConteudo deve renderizar CardCanalAtendimento para itens de atendimento',
    (tester) async {
      const blocoAtendimento = BlocoPublicado(
        tipo: TipoBlocoPublicado.atendimento,
        itens: [
          ItemPublicado(
            itemId: 'atend-1',
            ordem: 1,
            texto: 'CRAS Central',
            canalTipo: CanalTipo.presencial,
            horario: '07h às 16h',
            contato: 'Rua Principal, 100',
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: BlocoConteudo(bloco: blocoAtendimento)),
        ),
      );

      expect(find.text('Onde buscar atendimento'), findsOneWidget);
      expect(find.text('Atendimento Presencial'), findsOneWidget);
      expect(find.text('CRAS Central'), findsOneWidget);
      expect(find.text('Rua Principal, 100'), findsOneWidget);
    },
  );

  testWidgets(
    'BlocoConteudo deve suportar 320dp com fonte a 200% sem causar overflow',
    (tester) async {
      const bloco = BlocoPublicado(
        tipo: TipoBlocoPublicado.etapas,
        itens: [
          ItemPublicado(
            itemId: '10',
            ordem: 10,
            texto: 'Aguarde o deferimento do benefício junto à equipe técnica do CRAS mais próximo.',
            natureza: NaturezaItemPublicado.recomendacao,
            requerConfirmacaoOficial: true,
            referenciaIds: ['ref-01'],
            urlOficial: 'https://aracaju.se.gov.br/assistencia',
          ),
        ],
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
                padding: EdgeInsets.all(12),
                child: BlocoConteudo(bloco: bloco, referencias: [refSemfas]),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('Recomendação'), findsOneWidget);
      expect(find.text('Consultar fonte deste item'), findsOneWidget);
    },
  );
}
