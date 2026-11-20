package com.informaju.catalogo.client;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.client.GeminiApiClient.GeminiInterpretacao;
import com.informaju.catalogo.client.GeminiApiClient.ServicoCatalogoPrompt;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;

import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.content;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withStatus;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

class GeminiApiClientTest {

    private final ObjectMapper objectMapper = new ObjectMapper();

    private GeminiApiClient criarCliente(RestClient.Builder builder, String apiKey, String model) {
        return new GeminiApiClient(null, objectMapper, null, apiKey, model) {
            @Override
            protected RestClient criarRestClient(ObjectProvider<RestClient.Builder> restClientBuilderProvider) {
                return builder != null ? builder.build() : super.criarRestClient(null);
            }
        };
    }

    @Test
    @DisplayName("Quando chave GEMINI_API_KEY não estiver configurada, deve retornar vazio sem lançar exceção")
    void quandoChaveNaoConfigurada_deveRetornarVazioSemLancarExcecao() {
        GeminiApiClient client = criarCliente(null, "", null);

        assertThat(client.isConfigurado()).isFalse();

        Optional<GeminiInterpretacao> result = client.interpretarNecessidade(
            "Minha mãe precisa de remédio de pressão",
            List.of(new ServicoCatalogoPrompt("srv-01", "Farmácia Básica", "Dispensação de medicamentos"))
        );

        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("Quando Gemini responder 200 OK com JSON válido, deve extrair interpretação e recomendações")
    void quandoGeminiResponderSucesso_deveFazerParseDoJson() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        String geminiPayload = """
            {
              "candidates": [
                {
                  "content": {
                    "parts": [
                      {
                        "text": "{\\"termoInterpretado\\": \\"medicamentos gratuitos para hipertensão\\", \\"orientacaoGeral\\": \\"Idosos podem retirar remédios nas UBS.\\", \\"recomendacoes\\": [{\\"servicoId\\": \\"srv-farmacia-basica-01\\", \\"motivo\\": \\"Fornece medicamentos gratuitos pelo SUS.\\"}]}"
                      }
                    ]
                  }
                }
              ]
            }
            """;

        server.expect(method(HttpMethod.POST))
            .andExpect(requestTo("https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent"))
            .andExpect(requestTo(not(containsString("key="))))
            .andExpect(header("x-goog-api-key", "fake-api-key-test"))
            .andExpect(content().string(containsString("systemInstruction")))
            .andExpect(content().string(containsString("\"maxOutputTokens\":4096")))
            .andExpect(content().string(not(containsString("\"temperature\""))))
            .andExpect(content().string(containsString("\"thinkingLevel\":\"LOW\"")))
            .andExpect(content().string(containsString("\"responseSchema\"")))
            .andRespond(withSuccess(geminiPayload, MediaType.APPLICATION_JSON));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", null);

        assertThat(client.isConfigurado()).isTrue();

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "Minha mãe tem 68 anos e precisa de remédios de pressão",
            List.of(new ServicoCatalogoPrompt("srv-farmacia-basica-01", "Farmácia Básica", "Remédios gratuitos"))
        );

        assertThat(resultado).isPresent();
        assertThat(resultado.get().termoInterpretado()).isEqualTo("medicamentos gratuitos para hipertensão");
        assertThat(resultado.get().orientacaoGeral()).isEqualTo("Idosos podem retirar remédios nas UBS.");
        assertThat(resultado.get().recomendacoes()).hasSize(1);
        assertThat(resultado.get().recomendacoes().get(0).servicoId()).isEqualTo("srv-farmacia-basica-01");
        assertThat(resultado.get().recomendacoes().get(0).motivo()).isEqualTo("Fornece medicamentos gratuitos pelo SUS.");

        server.verify();
    }

    @Test
    @DisplayName("Quando modelo for gemini-2.5-flash, não deve enviar thinkingLevel nem temperature, mas sim thinkingBudget 0")
    void quandoModeloForGemini25Flash_deveUsarThinkingBudgetZeroSemThinkingLevel() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        String geminiPayload = """
            {
              "candidates": [
                {
                  "finishReason": "STOP",
                  "content": {
                    "parts": [
                      {
                        "text": "{\\"termoInterpretado\\": \\"passe livre\\", \\"orientacaoGeral\\": \\"Solicite na SMTT.\\", \\"recomendacoes\\": [{\\"servicoId\\": \\"srv-01\\", \\"motivo\\": \\"Atende idosos.\\"}]}"
                      }
                    ]
                  }
                }
              ]
            }
            """;

        server.expect(method(HttpMethod.POST))
            .andExpect(requestTo("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"))
            .andExpect(content().string(not(containsString("\"temperature\""))))
            .andExpect(content().string(not(containsString("\"thinkingLevel\""))))
            .andExpect(content().string(containsString("\"thinkingBudget\":0")))
            .andRespond(withSuccess(geminiPayload, MediaType.APPLICATION_JSON));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", "gemini-2.5-flash");

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "passe livre de ônibus",
            List.of(new ServicoCatalogoPrompt("srv-01", "Passe Livre", "Gratuidade no transporte"))
        );

        assertThat(resultado).isPresent();
        assertThat(resultado.get().recomendacoes()).hasSize(1);
        server.verify();
    }

    @Test
    @DisplayName("Quando nome do modelo vier com prefixo models/, deve normalizar URL sem duplicar models/")
    void quandoModeloVierComPrefixoModels_deveNormalizarUrl() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        String geminiPayload = """
            {
              "candidates": [
                {
                  "finishReason": "STOP",
                  "content": {
                    "parts": [
                      {
                        "text": "{\\"termoInterpretado\\": \\"cras\\", \\"orientacaoGeral\\": \\"Procure o CRAS.\\", \\"recomendacoes\\": [{\\"servicoId\\": \\"srv-cras\\", \\"motivo\\": \\"Atendimento social.\\"}]}"
                      }
                    ]
                  }
                }
              ]
            }
            """;

        server.expect(method(HttpMethod.POST))
            .andExpect(requestTo("https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:generateContent"))
            .andRespond(withSuccess(geminiPayload, MediaType.APPLICATION_JSON));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", "models/gemini-3.8-flash");

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "preciso de ajuda no cras",
            List.of(new ServicoCatalogoPrompt("srv-cras", "CRAS", "Assistência social"))
        );

        assertThat(resultado).isPresent();
        server.verify();
    }

    @Test
    @DisplayName("Quando resposta incluir parte thought=true antes do JSON, deve ignorar pensamento e extrair JSON válido")
    void quandoRespostaTiverParteThought_deveIgnorarPensamentoEExtrairJson() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        String geminiPayload = """
            {
              "candidates": [
                {
                  "finishReason": "STOP",
                  "content": {
                    "parts": [
                      {
                        "thought": true,
                        "text": "Analisando o catálogo para encontrar o serviço de farmácia..."
                      },
                      {
                        "text": "{\\"termoInterpretado\\": \\"remédios\\", \\"orientacaoGeral\\": \\"Vá à UBS.\\", \\"recomendacoes\\": [{\\"servicoId\\": \\"srv-01\\", \\"motivo\\": \\"Dispensação gratuita.\\"}]}"
                      }
                    ]
                  }
                }
              ]
            }
            """;

        server.expect(method(HttpMethod.POST))
            .andRespond(withSuccess(geminiPayload, MediaType.APPLICATION_JSON));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", null);

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "remédio de pressão",
            List.of(new ServicoCatalogoPrompt("srv-01", "Farmácia Básica", "Remédios gratuitos"))
        );

        assertThat(resultado).isPresent();
        assertThat(resultado.get().termoInterpretado()).isEqualTo("remédios");
        assertThat(resultado.get().recomendacoes()).hasSize(1);
        server.verify();
    }

    @Test
    @DisplayName("Quando Gemini retornar finishReason MAX_TOKENS sem texto ou JSON truncado, deve retornar vazio sem exceção")
    void quandoGeminiRetornarMaxTokensSemTextoOuTruncado_deveRetornarVazio() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        String payloadSemTexto = """
            {
              "candidates": [
                {
                  "finishReason": "MAX_TOKENS",
                  "content": { "role": "model" }
                }
              ],
              "usageMetadata": {
                "promptTokenCount": 320,
                "thoughtsTokenCount": 512,
                "totalTokenCount": 832
              }
            }
            """;

        server.expect(method(HttpMethod.POST))
            .andRespond(withSuccess(payloadSemTexto, MediaType.APPLICATION_JSON));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", null);

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "remédio de pressão",
            List.of(new ServicoCatalogoPrompt("srv-01", "Farmácia Básica", "Remédios gratuitos"))
        );

        assertThat(resultado).isEmpty();
        server.verify();
    }

    @Test
    @DisplayName("Quando Gemini retornar HTTP 400 ou 404, deve retornar vazio silenciosamente")
    void quandoGeminiRetornar400Ou404_deveRetornarVazioSilenciosamente() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        server.expect(method(HttpMethod.POST))
            .andRespond(withStatus(HttpStatus.BAD_REQUEST)
                .contentType(MediaType.APPLICATION_JSON)
                .body("{\"error\":{\"code\":400,\"message\":\"Invalid argument\"}}"));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", null);

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "remédio de pressão",
            List.of(new ServicoCatalogoPrompt("srv-01", "Farmácia", "Explicação"))
        );

        assertThat(resultado).isEmpty();
        server.verify();
    }

    @Test
    @DisplayName("Quando Gemini retornar HTTP 429 (cota excedida), deve retornar vazio silenciosamente")
    void quandoGeminiRetornar429_deveRetornarVazioSilenciosamente() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        server.expect(method(HttpMethod.POST))
            .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS));

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", null);

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "remédio de pressão",
            List.of(new ServicoCatalogoPrompt("srv-01", "Farmácia", "Explicação"))
        );

        assertThat(resultado).isEmpty();
        server.verify();
    }

    @Test
    @DisplayName("Quando ocorrer timeout ou falha de rede na chamada ao Gemini, deve retornar vazio silenciosamente")
    void quandoOcorrerTimeoutOuErroDeRede_deveRetornarVazioSilenciosamente() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        server.expect(method(HttpMethod.POST))
            .andRespond(request -> {
                throw new ResourceAccessException("Read timed out");
            });

        GeminiApiClient client = criarCliente(builder, "fake-api-key-test", null);

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "passe livre idoso",
            List.of(new ServicoCatalogoPrompt("srv-01", "Passe Livre", "Transporte gratuito"))
        );

        assertThat(resultado).isEmpty();
        server.verify();
    }
}
