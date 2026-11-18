package com.informaju.catalogo.client;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.client.GeminiApiClient.GeminiInterpretacao;
import com.informaju.catalogo.client.GeminiApiClient.ServicoCatalogoPrompt;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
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

    @Test
    @DisplayName("Quando chave GEMINI_API_KEY não estiver configurada, deve retornar vazio sem lançar exceção")
    void quandoChaveNaoConfigurada_deveRetornarVazioSemLancarExcecao() {
        GeminiApiClient client = new GeminiApiClient(objectMapper, "");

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
            .andExpect(requestTo(not(containsString("key="))))
            .andExpect(header("x-goog-api-key", "fake-api-key-test"))
            .andExpect(content().string(containsString("systemInstruction")))
            .andExpect(content().string(containsString("maxOutputTokens")))
            .andRespond(withSuccess(geminiPayload, MediaType.APPLICATION_JSON));

        GeminiApiClient client = new GeminiApiClient(builder, objectMapper, "fake-api-key-test");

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
    @DisplayName("Quando Gemini retornar HTTP 429 (cota excedida), deve retornar vazio silenciosamente")
    void quandoGeminiRetornar429_deveRetornarVazioSilenciosamente() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();

        server.expect(method(HttpMethod.POST))
            .andRespond(withStatus(HttpStatus.TOO_MANY_REQUESTS));

        GeminiApiClient client = new GeminiApiClient(builder, objectMapper, "fake-api-key-test");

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

        GeminiApiClient client = new GeminiApiClient(builder, objectMapper, "fake-api-key-test");

        Optional<GeminiInterpretacao> resultado = client.interpretarNecessidade(
            "passe livre idoso",
            List.of(new ServicoCatalogoPrompt("srv-01", "Passe Livre", "Transporte gratuito"))
        );

        assertThat(resultado).isEmpty();
        server.verify();
    }
}
