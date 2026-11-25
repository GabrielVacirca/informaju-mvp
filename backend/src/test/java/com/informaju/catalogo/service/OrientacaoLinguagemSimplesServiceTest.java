package com.informaju.catalogo.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.informaju.catalogo.TestCatalogoConfig.InMemServicoRepository;
import com.informaju.catalogo.client.GeminiApiClient;
import com.informaju.catalogo.client.GeminiApiClient.GeminiLinguagemSimples;
import com.informaju.catalogo.client.GeminiApiClient.ServicoDetalhePrompt;
import com.informaju.catalogo.domain.EsferaGoverno;
import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.OrientacaoLinguagemSimplesResponse;
import com.informaju.catalogo.dto.OrigemLinguagemSimples;
import com.informaju.common.exception.ContratoException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrientacaoLinguagemSimplesServiceTest {

    private StubGeminiApiClient geminiApiClient;
    private InMemServicoRepository servicoRepository;
    private ConteudoDetalheParser conteudoDetalheParser;
    private OrientacaoLinguagemSimplesService service;

    private Servico servicoFarmacia;

    @BeforeEach
    void setUp() {
        ObjectMapper objectMapper = new ObjectMapper().registerModule(new JavaTimeModule());
        geminiApiClient = new StubGeminiApiClient(objectMapper);
        servicoRepository = new InMemServicoRepository();
        conteudoDetalheParser = new ConteudoDetalheParser(objectMapper);
        service = new OrientacaoLinguagemSimplesService(geminiApiClient, servicoRepository, conteudoDetalheParser);

        String jsonDetalhes = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-sms-02",
                  "fonteId": "fonte-sms-farmacia",
                  "nome": "Prefeitura de Aracaju — Assistência Farmacêutica",
                  "orgaoNome": "Secretaria Municipal da Saúde (SMS)",
                  "url": "https://saude.aracaju.se.gov.br",
                  "trechoOuSecao": "Farmácia Básica",
                  "dataNaFonte": "2026-10-15",
                  "camposSustentados": ["nome", "explicacao", "blocos"],
                  "verificacao": {
                    "estado": "ULTIMA_TENTATIVA_FALHOU",
                    "tentativaRegistradaEm": "2026-10-20T12:00:00Z",
                    "ultimaVerificacaoBemSucedidaEm": "2026-10-15T12:00:00Z",
                    "aviso": {
                      "codigo": "FONTE_TEMPORARIAMENTE_INDISPONIVEL",
                      "fonteId": "fonte-sms-farmacia",
                      "mensagem": "A última tentativa de conferência da fonte oficial falhou. Confirme nos canais da SMS."
                    }
                  }
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "situacao": "COM_ITENS",
                  "referenciaIds": ["ref-sms-02"],
                  "itens": [
                    {
                      "itemId": "item-farm-doc-01",
                      "ordem": 1,
                      "texto": "Receita médica original legível e dentro do prazo de validade.",
                      "natureza": "OBRIGATORIO",
                      "requerConfirmacaoOficial": false,
                      "referenciaIds": ["ref-sms-02"],
                      "urlOficial": null
                    },
                    {
                      "itemId": "item-farm-doc-02",
                      "ordem": 2,
                      "texto": "Documento de identificação oficial com foto e Cartão do SUS.",
                      "natureza": "OBRIGATORIO",
                      "requerConfirmacaoOficial": false,
                      "referenciaIds": ["ref-sms-02"],
                      "urlOficial": null
                    }
                  ]
                },
                {
                  "tipo": "ETAPAS",
                  "situacao": "COM_ITENS",
                  "referenciaIds": ["ref-sms-02"],
                  "itens": [
                    {
                      "itemId": "item-farm-etapa-01",
                      "ordem": 1,
                      "texto": "Apresente a receita no balcão da farmácia da UBS do seu bairro.",
                      "natureza": null,
                      "requerConfirmacaoOficial": false,
                      "referenciaIds": ["ref-sms-02"],
                      "urlOficial": null
                    },
                    {
                      "itemId": "item-farm-etapa-02",
                      "ordem": 2,
                      "texto": "Confira a quantidade e dosagem entregues pelo profissional de saúde.",
                      "natureza": null,
                      "requerConfirmacaoOficial": false,
                      "referenciaIds": ["ref-sms-02"],
                      "urlOficial": null
                    }
                  ]
                }
              ]
            }
            """;

        servicoFarmacia = new Servico(
            "srv-farmacia-basica-01",
            "ver-pub-2026-005",
            "Retirada de Medicamentos na Farmácia Básica",
            "retirada de medicamentos na farmacia basica",
            "Dispensação gratuita de remédios essenciais para pressão, diabetes, colesterol e dores nas farmácias das UBS de Aracaju.",
            "dispensacao gratuita de remedios essenciais para pressao diabetes colesterol e dores nas farmacias das ubs de aracaju",
            "org-sms-aju",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-20T14:00:00Z"),
            Instant.now(),
            "O Programa de Assistência Farmacêutica disponibiliza medicamentos da REMUME para pacientes atendidos pelo SUS.",
            "Munícipes de Aracaju com receita médica válida prescrita no âmbito do SUS.",
            "A receita para medicamentos de uso contínuo tem validade estendida de até 180 dias (6 meses).",
            jsonDetalhes
        ).comCategoria("saude", "Saúde", "Vacinas e remédios gratuitos");

        servicoRepository.adicionar(servicoFarmacia);
    }

    @Test
    @DisplayName("CT-O5-04: Deve gerar orientação via Gemini e preencher fontesOficiais exclusivamente do banco")
    void deveGerarOrientacaoViaGeminiEPreencherFontesOficiaisExclusivamenteDoBanco() {
        geminiApiClient.configurarResposta(
            true,
            Optional.of(new GeminiLinguagemSimples(
                "Você pode retirar remédios de graça para pressão e diabetes no posto de saúde (UBS) do seu bairro.",
                "Para moradores de Aracaju que tenham receita médica válida do SUS.",
                List.of("Vá até a farmácia da UBS levando sua receita e documentos.", "Retire o medicamento no balcão."),
                List.of("Receita médica válida", "Documento com foto e Cartão do SUS"),
                List.of("A entrega depende da disponibilidade no estoque da unidade.")
            ))
        );

        OrientacaoLinguagemSimplesResponse response = service.gerarOrientacao("srv-farmacia-basica-01");

        assertThat(response.origem()).isEqualTo(OrigemLinguagemSimples.GEMINI_AI);
        assertThat(response.servicoId()).isEqualTo("srv-farmacia-basica-01");
        assertThat(response.servicoNome()).isEqualTo("Retirada de Medicamentos na Farmácia Básica");
        assertThat(response.resumoSimples()).contains("retirar remédios de graça");
        assertThat(response.paraQuemServe()).contains("moradores de Aracaju");
        assertThat(response.passosPrincipais()).hasSize(2);
        assertThat(response.documentosPrincipais()).hasSize(2);
        // Preserva obrigatoriamente limitesOrientacao e o aviso ADR-017 da fonte oficial
        assertThat(response.pontosDeAtencao())
            .anyMatch(p -> p.contains("180 dias"))
            .anyMatch(p -> p.contains("última tentativa de conferência"));
        // Fontes oficiais sempre vêm 100% do banco
        assertThat(response.fontesOficiais()).hasSize(1);
        assertThat(response.fontesOficiais().get(0).referenciaId()).isEqualTo("ref-sms-02");
        assertThat(response.fontesOficiais().get(0).titulo()).isEqualTo("Prefeitura de Aracaju — Assistência Farmacêutica");
        assertThat(response.fontesOficiais().get(0).orgaoNome()).isEqualTo("Secretaria Municipal da Saúde (SMS)");
        assertThat(response.fontesOficiais().get(0).urlOficial()).isEqualTo("https://saude.aracaju.se.gov.br");
        assertThat(response.avisoTransparencia()).contains("inteligência artificial");
    }

    @Test
    @DisplayName("CT-O5-05: Quando Gemini falhar ou estiver sem chave, deve retornar FALLBACK_ESTRUTURADO determinístico")
    void quandoGeminiFalharOuSemChave_deveRetornarFallbackEstruturadoDeterministico() {
        geminiApiClient.configurarResposta(false, Optional.empty());

        OrientacaoLinguagemSimplesResponse response = service.gerarOrientacao("srv-farmacia-basica-01");

        assertThat(response.origem()).isEqualTo(OrigemLinguagemSimples.FALLBACK_ESTRUTURADO);
        assertThat(response.servicoId()).isEqualTo("srv-farmacia-basica-01");
        assertThat(response.servicoNome()).isEqualTo("Retirada de Medicamentos na Farmácia Básica");
        assertThat(response.resumoSimples()).contains("Dispensação gratuita de remédios");
        assertThat(response.paraQuemServe()).contains("Munícipes de Aracaju com receita médica");
        assertThat(response.passosPrincipais()).hasSize(2);
        assertThat(response.passosPrincipais().get(0)).contains("Apresente a receita no balcão");
        assertThat(response.documentosPrincipais()).hasSize(2);
        assertThat(response.documentosPrincipais().get(0)).contains("Receita médica original");
        assertThat(response.pontosDeAtencao())
            .anyMatch(p -> p.contains("180 dias"))
            .anyMatch(p -> p.contains("última tentativa de conferência"));
        assertThat(response.fontesOficiais()).hasSize(1);
        assertThat(response.fontesOficiais().get(0).urlOficial()).isEqualTo("https://saude.aracaju.se.gov.br");
        assertThat(response.avisoTransparencia()).contains("informações oficiais cadastradas no InformAju");
    }

    @Test
    @DisplayName("Deve sanitizar tags HTML e scripts retornados pelo Gemini em todos os campos")
    void deveSanitizarTagsHtmlEScriptsRetornadosPeloGemini() {
        geminiApiClient.configurarResposta(
            true,
            Optional.of(new GeminiLinguagemSimples(
                "<script>alert(1)</script><b>Pegue seus remédios</b> na UBS.",
                "<style>body{display:none}</style>Moradores de <i>Aracaju</i>.",
                List.of("<a href='http://evil'>Passo 1</a>"),
                List.of("<b>Cartão SUS</b>"),
                List.of("<script>evil()</script>Verifique o estoque.")
            ))
        );

        OrientacaoLinguagemSimplesResponse response = service.gerarOrientacao("srv-farmacia-basica-01");

        assertThat(response.resumoSimples()).doesNotContain("<", ">", "alert(1)").isEqualTo("Pegue seus remédios na UBS.");
        assertThat(response.paraQuemServe()).doesNotContain("<", ">", "display:none").isEqualTo("Moradores de Aracaju.");
        assertThat(response.passosPrincipais().get(0)).doesNotContain("<", ">").isEqualTo("Passo 1");
        assertThat(response.documentosPrincipais().get(0)).doesNotContain("<", ">").isEqualTo("Cartão SUS");
        assertThat(response.pontosDeAtencao()).noneMatch(p -> p.contains("<") || p.contains(">") || p.contains("evil()"));
    }

    @Test
    @DisplayName("CT-O5-06: Quando servicoId tiver formato inválido, deve lançar ContratoException 400 ID_INVALIDO")
    void quandoServicoIdForInvalido_deveLancarContratoException400() {
        assertThatThrownBy(() -> service.gerarOrientacao("@invalido!"))
            .isInstanceOf(ContratoException.class)
            .satisfies(ex -> {
                ContratoException ce = (ContratoException) ex;
                assertThat(ce.getStatus()).isEqualTo(HttpStatus.BAD_REQUEST);
                assertThat(ce.getCode()).isEqualTo("REQUISICAO_INVALIDA");
                assertThat(ce.getDetails().get(0).field()).isEqualTo("servicoId");
                assertThat(ce.getDetails().get(0).code()).isEqualTo("ID_INVALIDO");
            });

        assertThatThrownBy(() -> service.gerarOrientacao(null))
            .isInstanceOf(ContratoException.class);
    }

    @Test
    @DisplayName("CT-O5-06: Quando servicoId não existir no banco, deve lançar ContratoException 404 SERVICO_NAO_DISPONIVEL")
    void quandoServicoNaoExistir_deveLancarContratoException404() {
        assertThatThrownBy(() -> service.gerarOrientacao("srv-inexistente-999"))
            .isInstanceOf(ContratoException.class)
            .satisfies(ex -> {
                ContratoException ce = (ContratoException) ex;
                assertThat(ce.getStatus()).isEqualTo(HttpStatus.NOT_FOUND);
                assertThat(ce.getCode()).isEqualTo("SERVICO_NAO_DISPONIVEL");
            });
    }

    @Test
    @DisplayName("Método gerarOrientacao não deve ter @Transactional para não segurar conexão durante chamada HTTP ao Gemini")
    void gerarOrientacaoNaoDeveSerTransactionalParaNaoSegurarConexaoDuranteChamadaHttp() throws NoSuchMethodException {
        var metodo = OrientacaoLinguagemSimplesService.class.getMethod("gerarOrientacao", String.class);
        assertThat(metodo.isAnnotationPresent(org.springframework.transaction.annotation.Transactional.class)).isFalse();
    }

    private static class StubGeminiApiClient extends GeminiApiClient {
        private boolean configurado = false;
        private Optional<GeminiLinguagemSimples> resposta = Optional.empty();

        StubGeminiApiClient(ObjectMapper objectMapper) {
            super(null, objectMapper, null, "", null);
        }

        void configurarResposta(boolean configurado, Optional<GeminiLinguagemSimples> resposta) {
            this.configurado = configurado;
            this.resposta = resposta;
        }

        @Override
        public boolean isConfigurado() {
            return configurado;
        }

        @Override
        public Optional<GeminiLinguagemSimples> gerarLinguagemSimples(ServicoDetalhePrompt servicoPrompt) {
            return resposta;
        }
    }
}
