import 'package:flutter_test/flutter_test.dart';
import 'package:informaju_mobile/core/services/compartilhamento_formatter.dart';
import 'package:informaju_mobile/data/models/aplicabilidade.dart';
import 'package:informaju_mobile/data/models/detalhe_servico.dart';
import 'package:informaju_mobile/data/models/orgao_resumo.dart';
import 'package:informaju_mobile/data/models/referencia_publica.dart';
import 'package:informaju_mobile/data/models/verificacao_fonte.dart';

void main() {
  group('CompartilhamentoFormatter', () {
    final detalheBase = DetalheServico(
      servicoId: 'srv-cras-01',
      versaoPublicadaId: 'ver-01',
      nome: 'Atendimento Social no CRAS',
      explicacao:
          'O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços de proteção e assistência básica no município de Aracaju, oferecendo acolhimento, orientação e inclusão em programas sociais para famílias e pessoas em vulnerabilidade.',
      orgao: const OrgaoResumo(
        orgaoId: 'org-semfas',
        nome: 'Secretaria Municipal da Assistência Social',
        esfera: 'MUNICIPAL',
      ),
      aplicabilidade: const Aplicabilidade(
        municipio: 'Aracaju',
        uf: 'SE',
        descricao: 'Famílias residentes em Aracaju.',
      ),
      publicadaEm: '2026-10-14T10:00:00Z',
      limitesOrientacao: 'Informações informativas.',
      referencias: [
        ReferenciaPublica(
          referenciaId: 'ref-01',
          fonteId: 'f-01',
          nome: 'Portal SEMFAS Aracaju',
          orgaoNome: 'Prefeitura de Aracaju',
          url: 'https://www.aracaju.se.gov.br/assistenciasocial',
          trechoOuSecao: 'Atendimento',
          dataNaFonte: '2026-10-01',
          camposSustentados: const ['nome', 'explicacao'],
          verificacao: const VerificacaoFonte(
            estado: EstadoVerificacaoFonte.ultimaTentativaSucesso,
          ),
        ),
      ],
      blocos: const [],
    );

    test('deve formatar texto canonico completo com link publico InformAju', () {
      final texto = CompartilhamentoFormatter.formatar(
        detalheBase,
        webOrigin: 'https://informaju.aracaju.se.gov.br',
      );

      expect(texto, contains('InformAju — Orientação sobre serviço público'));
      expect(texto, contains('Serviço: Atendimento Social no CRAS'));
      expect(texto, contains('Órgão: Secretaria Municipal da Assistência Social'));
      expect(texto, contains('Resumo: O Centro de Referência de Assistência Social'));
      expect(texto, contains('Fonte oficial: Portal SEMFAS Aracaju\nLink oficial: https://www.aracaju.se.gov.br/assistenciasocial'));
      expect(texto, contains('Ver mais detalhes no InformAju:\nhttps://informaju.aracaju.se.gov.br/servicos/srv-cras-01'));
      expect(texto, contains('Nota: Orientação informativa baseada em fonte oficial. Confirme horários e condições no canal oficial antes de comparecer.'));
    });

    test('deve truncar explicacao longa em fronteira de palavra (~220 caracteres)', () {
      final texto = CompartilhamentoFormatter.formatar(detalheBase);
      expect(texto, contains('…'));
      final linhaResumo = texto.split('\n\n').firstWhere((l) => l.startsWith('Resumo: '));
      expect(linhaResumo.length, lessThanOrEqualTo(240));
    });

    test('deve exibir aviso de busca junto ao orgao quando a fonte nao tiver URL valida', () {
      final detalheSemUrl = DetalheServico(
        servicoId: 'srv-02',
        versaoPublicadaId: 'ver-01',
        nome: 'Serviço Sem Link',
        explicacao: 'Explicação curta.',
        orgao: const OrgaoResumo(orgaoId: '1', nome: 'SMTT', esfera: 'MUNICIPAL'),
        aplicabilidade: const Aplicabilidade(municipio: 'Aracaju', uf: 'SE', descricao: 'Todos'),
        publicadaEm: '2026-10-14T10:00:00Z',
        limitesOrientacao: 'Limites.',
        referencias: const [
          ReferenciaPublica(
            referenciaId: 'ref-sem-link',
            fonteId: 'f-1',
            nome: 'Cartilha Presencial',
            orgaoNome: 'SMTT',
            url: null,
            camposSustentados: ['nome'],
            verificacao: VerificacaoFonte(estado: EstadoVerificacaoFonte.semTentativa),
          ),
        ],
        blocos: const [],
      );

      final texto = CompartilhamentoFormatter.formatar(detalheSemUrl);
      expect(texto, contains('Fonte oficial: Cartilha Presencial\nConsulte pelo nome da fonte junto ao órgão responsável.'));
      expect(texto, isNot(contains('Link oficial:')));
    });

    test('deve incluir alerta ADR-017 quando houver referencia com falha', () {
      final detalheComFalha = DetalheServico(
        servicoId: 'srv-03',
        versaoPublicadaId: 'ver-01',
        nome: 'Serviço com Falha de Fonte',
        explicacao: 'Explicação.',
        orgao: const OrgaoResumo(orgaoId: '1', nome: 'SMS', esfera: 'MUNICIPAL'),
        aplicabilidade: const Aplicabilidade(municipio: 'Aracaju', uf: 'SE', descricao: 'Todos'),
        publicadaEm: '2026-10-14T10:00:00Z',
        limitesOrientacao: 'Limites.',
        referencias: const [
          ReferenciaPublica(
            referenciaId: 'ref-falha',
            fonteId: 'f-1',
            nome: 'Portal da Saúde de Aracaju',
            orgaoNome: 'SMS',
            url: 'https://saude.aracaju.se.gov.br',
            camposSustentados: ['nome'],
            verificacao: VerificacaoFonte(
              estado: EstadoVerificacaoFonte.ultimaTentativaFalhou,
              aviso: AvisoFonte(codigo: 'FALHA_DE_FONTE', fonteId: 'f-1', mensagem: 'Inacessível'),
            ),
          ),
        ],
        blocos: const [],
      );

      final texto = CompartilhamentoFormatter.formatar(detalheComFalha);
      expect(texto, contains('Atenção: não foi possível confirmar atualizações recentes em Portal da Saúde de Aracaju; orientação publicada em 14/10/2026.'));
    });

    test('deve omitir link web quando webOrigin for localhost, 10.0.2.2 ou invalida', () {
      expect(
        CompartilhamentoFormatter.formatar(detalheBase, webOrigin: 'http://localhost:3000'),
        isNot(contains('Ver mais detalhes no InformAju:')),
      );
      expect(
        CompartilhamentoFormatter.formatar(detalheBase, webOrigin: 'http://10.0.2.2:8080'),
        isNot(contains('Ver mais detalhes no InformAju:')),
      );
      expect(
        CompartilhamentoFormatter.formatar(detalheBase, webOrigin: ''),
        isNot(contains('Ver mais detalhes no InformAju:')),
      );
    });

    test('deve omitir link web quando incluirUrlNoTexto for falso', () {
      final texto = CompartilhamentoFormatter.formatar(
        detalheBase,
        webOrigin: 'https://informaju.aracaju.se.gov.br',
        incluirUrlNoTexto: false,
      );
      expect(texto, isNot(contains('Ver mais detalhes no InformAju:')));
      expect(texto, contains('Serviço: Atendimento Social no CRAS'));
    });
  });
}
