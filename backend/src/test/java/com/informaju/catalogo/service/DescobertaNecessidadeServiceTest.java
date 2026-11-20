package com.informaju.catalogo.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.TestCatalogoConfig.InMemServicoRepository;
import com.informaju.catalogo.client.GeminiApiClient;
import com.informaju.catalogo.client.GeminiApiClient.GeminiInterpretacao;
import com.informaju.catalogo.client.GeminiApiClient.RecomendacaoIa;
import com.informaju.catalogo.client.GeminiApiClient.ServicoCatalogoPrompt;
import com.informaju.catalogo.domain.EsferaGoverno;
import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.NecessidadeBuscaRequest;
import com.informaju.catalogo.dto.NecessidadeBuscaResponse;
import com.informaju.catalogo.dto.OrigemBuscaNecessidade;
import com.informaju.common.exception.ContratoException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DescobertaNecessidadeServiceTest {

    private StubGeminiApiClient geminiApiClient;
    private InMemServicoRepository servicoRepository;
    private DescobertaNecessidadeService service;

    private Servico servicoFarmacia;
    private Servico servicoCras;

    @BeforeEach
    void setUp() {
        geminiApiClient = new StubGeminiApiClient();
        servicoRepository = new InMemServicoRepository();
        service = new DescobertaNecessidadeService(geminiApiClient, servicoRepository);

        servicoFarmacia = new Servico(
            "srv-farmacia-basica-01",
            "ver-01",
            "Retirada de Medicamentos na Farmácia Básica",
            "retirada de medicamentos na farmacia basica",
            "Dispensação gratuita de remédios essenciais para pressão e diabetes nas UBS.",
            "dispensacao gratuita de remedios essenciais para pressao e diabetes nas ubs",
            "org-sms",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-20T14:00:00Z"),
            Instant.now()
        );

        servicoCras = new Servico(
            "srv-cras-aracaju-01",
            "ver-01",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Acolhimento e benefícios socioassistenciais para famílias e idosos.",
            "acolhimento e beneficios socioassistenciais para familias e idosos",
            "org-semfas",
            "Secretaria Municipal da Assistência Social (SEMFAS)",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-15T10:00:00Z"),
            Instant.now()
        );

        servicoRepository.adicionar(servicoFarmacia);
        servicoRepository.adicionar(servicoCras);
    }

    @Test
    @DisplayName("CT-O4-01: Deve recomendar serviços via Gemini com sucesso quando IDs existem no banco")
    void deveRecomendarServicosViaGeminiComSucesso() {
        geminiApiClient.configurarResposta(
            true,
            Optional.of(new GeminiInterpretacao(
                "medicamentos gratuitos para hipertensão",
                "Pessoas com 60 anos ou mais podem retirar medicamentos nas farmácias das UBS.",
                List.of(new RecomendacaoIa("srv-farmacia-basica-01", "Fornece remédios gratuitos pelo SUS."))
            ))
        );

        NecessidadeBuscaResponse response = service.descobrir(
            new NecessidadeBuscaRequest("Minha mãe tem 68 anos e precisa de remédio de pressão")
        );

        assertThat(response.origem()).isEqualTo(OrigemBuscaNecessidade.GEMINI_AI);
        assertThat(response.termoInterpretado()).isEqualTo("medicamentos gratuitos para hipertensão");
        assertThat(response.orientacaoGeral()).contains("UBS");
        assertThat(response.servicosRecomendados()).hasSize(1);
        assertThat(response.servicosRecomendados().get(0).id()).isEqualTo("srv-farmacia-basica-01");
        assertThat(response.servicosRecomendados().get(0).motivoRecomendacao()).isEqualTo("Fornece remédios gratuitos pelo SUS.");
        assertThat(response.avisoTransparencia()).contains("inteligência artificial");
    }

    @Test
    @DisplayName("CT-O4-02: Salvaguarda anti-alucinação deve descartar IDs inventados pela IA e preservar apenas reais")
    void deveDescartarIdsAlucinadosEPreservarApenasExistentes() {
        geminiApiClient.configurarResposta(
            true,
            Optional.of(new GeminiInterpretacao(
                "apoio social e medicamentos",
                "Você pode buscar atendimento na saúde e assistência social.",
                List.of(
                    new RecomendacaoIa("srv-alucinado-inexistente-999", "Serviço inventado pela IA."),
                    new RecomendacaoIa("srv-cras-aracaju-01", "Apoio real no CRAS.")
                )
            ))
        );

        NecessidadeBuscaResponse response = service.descobrir(
            new NecessidadeBuscaRequest("Preciso de ajuda social para minha avó")
        );

        assertThat(response.origem()).isEqualTo(OrigemBuscaNecessidade.GEMINI_AI);
        assertThat(response.servicosRecomendados()).hasSize(1);
        assertThat(response.servicosRecomendados().get(0).id()).isEqualTo("srv-cras-aracaju-01");
    }

    @Test
    @DisplayName("CT-O4-02: Quando todos os IDs da IA forem alucinados, deve acionar o fallback textual")
    void quandoTodosIdsForemAlucinados_deveAcionarFallbackTextual() {
        geminiApiClient.configurarResposta(
            true,
            Optional.of(new GeminiInterpretacao(
                "remédio",
                "Orientação gerada",
                List.of(new RecomendacaoIa("srv-fantasma-000", "Inexistente"))
            ))
        );

        NecessidadeBuscaResponse response = service.descobrir(
            new NecessidadeBuscaRequest("remédio para pressão")
        );

        assertThat(response.origem()).isEqualTo(OrigemBuscaNecessidade.FALLBACK_TEXTUAL);
        assertThat(response.servicosRecomendados()).hasSize(1);
        assertThat(response.servicosRecomendados().get(0).id()).isEqualTo("srv-farmacia-basica-01");
    }

    @Test
    @DisplayName("CT-O4-03: Quando Gemini falhar ou estiver sem chave, deve acionar fallback textual silenciosamente")
    void quandoGeminiFalharOuSemChave_deveAcionarFallbackSilencioso() {
        geminiApiClient.configurarResposta(false, Optional.empty());

        NecessidadeBuscaResponse response = service.descobrir(
            new NecessidadeBuscaRequest("remédio de pressão gratuito")
        );

        assertThat(response.origem()).isEqualTo(OrigemBuscaNecessidade.FALLBACK_TEXTUAL);
        assertThat(response.orientacaoGeral()).isEqualTo("Encontramos serviços relacionados à sua busca no catálogo municipal de Aracaju.");
        assertThat(response.avisoTransparencia()).isEqualTo("A busca foi realizada pelo catálogo oficial de serviços de Aracaju.");
        assertThat(response.servicosRecomendados()).hasSize(1);
        assertThat(response.servicosRecomendados().get(0).id()).isEqualTo("srv-farmacia-basica-01");
    }

    @Test
    @DisplayName("Deve rejeitar descrição nula, vazia ou menor que 3 caracteres com ContratoException 400")
    void quandoDescricaoForInvalida_deveLancarContratoException() {
        assertThatThrownBy(() -> service.descobrir(new NecessidadeBuscaRequest("  ")))
            .isInstanceOf(ContratoException.class);

        assertThatThrownBy(() -> service.descobrir(new NecessidadeBuscaRequest("oi")))
            .isInstanceOf(ContratoException.class);

        assertThatThrownBy(() -> service.descobrir(new NecessidadeBuscaRequest("\u200B\u200B\u200B\u200B")))
            .isInstanceOf(ContratoException.class);
    }

    @Test
    @DisplayName("Fallback deve encontrar serviço com pontuação ('CRAS?'), siglas de 3 letras ('UBS') e relatos > 180 chars")
    void quandoRelatoTiverPontuacaoOuSiglas3LetrasOuMaisDe180Chars_fallbackDeveEncontrarServico() {
        geminiApiClient.configurarResposta(false, Optional.empty());

        NecessidadeBuscaResponse respPontuacao = service.descobrir(
            new NecessidadeBuscaRequest("Onde fica o CRAS?")
        );
        assertThat(respPontuacao.servicosRecomendados()).hasSize(1);
        assertThat(respPontuacao.servicosRecomendados().get(0).id()).isEqualTo("srv-cras-aracaju-01");

        NecessidadeBuscaResponse respSigla = service.descobrir(
            new NecessidadeBuscaRequest("Onde tem UBS perto?")
        );
        assertThat(respSigla.servicosRecomendados()).hasSize(1);
        assertThat(respSigla.servicosRecomendados().get(0).id()).isEqualTo("srv-farmacia-basica-01");

        String prefixoLongo = "Boa tarde, meu nome é José da Silva, tenho setenta e dois anos, moro no bairro Siqueira Campos há muito tempo e gostaria muito de saber uma informação importante hoje: ";
        NecessidadeBuscaResponse respLongo = service.descobrir(
            new NecessidadeBuscaRequest(prefixoLongo + "preciso de diabetes.")
        );
        assertThat(respLongo.servicosRecomendados()).hasSize(1);
        assertThat(respLongo.servicosRecomendados().get(0).id()).isEqualTo("srv-farmacia-basica-01");
    }

    @Test
    @DisplayName("Quando fallback não encontrar nenhum serviço, deve retornar orientação de próximo passo sem falsa certeza")
    void quandoFallbackNaoEncontrarNenhumServico_deveRetornarOrientacaoDeProximoPassoSemFalsaCerteza() {
        geminiApiClient.configurarResposta(false, Optional.empty());

        NecessidadeBuscaResponse response = service.descobrir(
            new NecessidadeBuscaRequest("alvará espacial de foguete intergaláctico")
        );

        assertThat(response.servicosRecomendados()).isEmpty();
        assertThat(response.orientacaoGeral()).doesNotContain("Encontramos serviços relacionados");
        assertThat(response.orientacaoGeral()).contains("Não encontramos");
    }

    @Test
    @DisplayName("Deve remover tags HTML dos campos de texto retornados pela IA")
    void deveSanitizarHtmlNosTextosRetornadosPelaIa() {
        geminiApiClient.configurarResposta(
            true,
            Optional.of(new GeminiInterpretacao(
                "<b>medicamentos</b>",
                "<script>alert(1)</script>Procure a UBS mais próxima.",
                List.of(new RecomendacaoIa("srv-farmacia-basica-01", "<a href='http://evil'>Clique</a> Remédio gratuito."))
            ))
        );

        NecessidadeBuscaResponse response = service.descobrir(
            new NecessidadeBuscaRequest("preciso de remédio de pressão")
        );

        assertThat(response.termoInterpretado()).doesNotContain("<", ">");
        assertThat(response.orientacaoGeral())
            .doesNotContain("<script>", "alert(1)")
            .isEqualTo("Procure a UBS mais próxima.");
        assertThat(response.servicosRecomendados().get(0).motivoRecomendacao()).doesNotContain("<a");
    }

    @Test
    @DisplayName("Método descobrir não deve manter transação de banco aberta durante chamada HTTP ao Gemini")
    void descobrirNaoDeveSerTransactionalParaNaoEsgotarPoolDeConexoes() throws NoSuchMethodException {
        var metodo = DescobertaNecessidadeService.class.getMethod("descobrir", NecessidadeBuscaRequest.class);
        assertThat(metodo.isAnnotationPresent(org.springframework.transaction.annotation.Transactional.class)).isFalse();
    }

    private static class StubGeminiApiClient extends GeminiApiClient {
        private boolean configurado = false;
        private Optional<GeminiInterpretacao> resposta = Optional.empty();

        StubGeminiApiClient() {
            super(null, new ObjectMapper(), null, "", null);
        }

        void configurarResposta(boolean configurado, Optional<GeminiInterpretacao> resposta) {
            this.configurado = configurado;
            this.resposta = resposta;
        }

        @Override
        public boolean isConfigurado() {
            return configurado;
        }

        @Override
        public Optional<GeminiInterpretacao> interpretarNecessidade(
            String descricaoNecessidade,
            List<ServicoCatalogoPrompt> catalogoPublicado
        ) {
            return resposta;
        }
    }
}
