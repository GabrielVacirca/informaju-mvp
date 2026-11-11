package com.informaju.catalogo.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.domain.TipoBlocoPublicado;
import com.informaju.catalogo.dto.BlocoPublicadoDto;
import com.informaju.catalogo.dto.ItemPublicadoDto;
import com.informaju.catalogo.dto.NaturezaItemPublicado;
import com.informaju.catalogo.dto.SituacaoBlocoPublicado;
import com.informaju.catalogo.service.ConteudoDetalheParser.ConteudoDetalhes;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class ConteudoDetalheParserTest {

    private ConteudoDetalheParser parser;

    @BeforeEach
    void setUp() {
        ObjectMapper objectMapper = new ObjectMapper().findAndRegisterModules();
        parser = new ConteudoDetalheParser(objectMapper);
    }

    @Test
    @DisplayName("Payload nulo ou vazio retorna listas vazias sem exceção")
    void deveRetornarListasVaziasParaPayloadNuloOuEmBranco() {
        ConteudoDetalhes resNull = parser.parse(null);
        assertThat(resNull.referencias()).isEmpty();
        assertThat(resNull.blocos()).isEmpty();

        ConteudoDetalhes resVazio = parser.parse("   ");
        assertThat(resVazio.referencias()).isEmpty();
        assertThat(resVazio.blocos()).isEmpty();
    }

    @Test
    @DisplayName("Payload legado Onda 1 (sem natureza e situacao) desserializa com sucesso e aplica defaults seguros")
    void deveDesserializarPayloadLegadoOnda1() {
        String jsonLegado = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-1",
                  "fonteId": "fonte-1",
                  "nome": "Portal SEMFAS",
                  "url": "https://aracaju.se.gov.br",
                  "camposSustentados": ["nome", "blocos"]
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "doc-1",
                      "ordem": 1,
                      "texto": "RG com foto",
                      "referenciaIds": ["ref-1"]
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(jsonLegado);
        assertThat(res.referencias()).hasSize(1);
        assertThat(res.referencias().get(0).url()).isEqualTo("https://aracaju.se.gov.br");

        assertThat(res.blocos()).hasSize(1);
        BlocoPublicadoDto bloco = res.blocos().get(0);
        assertThat(bloco.tipo()).isEqualTo(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS);
        assertThat(bloco.situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);

        ItemPublicadoDto item = bloco.itens().get(0);
        assertThat(item.itemId()).isEqualTo("doc-1");
        assertThat(item.natureza()).isNull();
        assertThat(item.requerConfirmacaoOficial()).isFalse();
    }

    @Test
    @DisplayName("Valor desconhecido em 'natureza' degrada para null sem zerar referencias e blocos (RN-01)")
    void valorDesconhecidoEmNaturezaNaoZeraPayload() {
        String json = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-1",
                  "nome": "Fonte Oficial",
                  "url": "https://gov.br"
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "doc-1",
                      "ordem": 1,
                      "texto": "Documento",
                      "natureza": "NATUREZA_INVENTADA_PELO_FUTURO",
                      "requerConfirmacaoOficial": true
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.referencias()).hasSize(1);
        assertThat(res.blocos()).hasSize(1);
        ItemPublicadoDto item = res.blocos().get(0).itens().get(0);
        assertThat(item.natureza()).isNull();
        assertThat(item.requerConfirmacaoOficial()).isTrue();
    }

    @Test
    @DisplayName("Valor desconhecido em 'situacao' degrada para inferência baseada em itens sem falha global")
    void valorDesconhecidoEmSituacaoNaoZeraPayload() {
        String json = """
            {
              "referencias": [],
              "blocos": [
                {
                  "tipo": "ETAPAS",
                  "situacao": "SITUACAO_DESCONHECIDA_DO_BANCO",
                  "itens": [
                    {
                      "itemId": "etapa-1",
                      "ordem": 1,
                      "texto": "Compareça ao local"
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);
    }

    @Test
    @DisplayName("Contradição: situacao COM_ITENS mas itens vazio normaliza para SEM_DADOS_CONFIRMADOS")
    void contradicaoComItensVazioNormalizaParaSemDadosConfirmados() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "situacao": "COM_ITENS",
                  "itens": []
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).situacao()).isEqualTo(SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS);
        assertThat(res.blocos().get(0).itens()).isEmpty();
    }

    @Test
    @DisplayName("Contradição: situacao SEM_DADOS_CONFIRMADOS com itens presentes normaliza para COM_ITENS")
    void contradicaoSemDadosComItensPriorizaItensExistentes() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "ETAPAS",
                  "situacao": "SEM_DADOS_CONFIRMADOS",
                  "itens": [
                    {
                      "itemId": "etapa-1",
                      "ordem": 1,
                      "texto": "Etapa existente"
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);
        assertThat(res.blocos().get(0).itens()).hasSize(1);
    }

    @Test
    @DisplayName("Normaliza ordem < 1 ajustando para sequência index + 1")
    void deveNormalizarOrdemMenorQueUm() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    { "itemId": "d1", "ordem": 0, "texto": "Doc 1" },
                    { "itemId": "d2", "ordem": -5, "texto": "Doc 2" }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos().get(0).itens().get(0).ordem()).isEqualTo(1);
        assertThat(res.blocos().get(0).itens().get(1).ordem()).isEqualTo(2);
    }

    @Test
    @DisplayName("Deduplica blocos repetidos do mesmo tipo mantendo o primeiro")
    void deveDeduplicarBlocosRepetidosDoMesmoTipo() {
        String json = """
            {
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [{ "itemId": "d1", "ordem": 1, "texto": "Doc 1" }]
                },
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [{ "itemId": "d2", "ordem": 1, "texto": "Doc 2 Duplicado" }]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.blocos()).hasSize(1);
        assertThat(res.blocos().get(0).itens().get(0).itemId()).isEqualTo("d1");
    }

    @Test
    @DisplayName("Sanitiza URLs inválidas em ItemPublicado e ReferenciaPublica degradando para null")
    void deveSanitizarUrlsInvalidas() {
        String json = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-invalida",
                  "url": "javascript:alert('xss')"
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "doc-1",
                      "ordem": 1,
                      "texto": "Texto",
                      "urlOficial": "https://user:pass@gov.br/inseguro"
                    }
                  ]
                }
              ]
            }
            """;

        ConteudoDetalhes res = parser.parse(json);
        assertThat(res.referencias().get(0).url()).isNull();
        assertThat(res.blocos().get(0).itens().get(0).urlOficial()).isNull();
    }
}
