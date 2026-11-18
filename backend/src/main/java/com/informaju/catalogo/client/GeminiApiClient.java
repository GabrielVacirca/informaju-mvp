package com.informaju.catalogo.client;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;

/**
 * Cliente HTTP resiliente para integração com Google Gemini API (gemini-2.5-flash — ADR-029).
 * Garante isolamento de credenciais via header x-goog-api-key, separação de systemInstruction,
 * timeouts curtos e degradação graciosa em falhas ou cota excedida.
 */
@Component
public class GeminiApiClient {

    private static final Logger log = LoggerFactory.getLogger(GeminiApiClient.class);

    private static final String GEMINI_BASE_URL =
        "https://generativelanguage.googleapis.com/v1beta/models/";

    private static final String HEADER_GEMINI_KEY = "x-goog-api-key";
    private static final int MAX_OUTPUT_TOKENS = 512;

    private final RestClient restClient;
    private final ObjectMapper objectMapper;
    private final String apiKey;
    private final String model;

    @Autowired
    public GeminiApiClient(
        ObjectMapper objectMapper,
        @Value("${gemini.api.key:${GEMINI_API_KEY:}}") String apiKey,
        @Value("${gemini.api.model:${GEMINI_API_MODEL:gemini-3.8-flash}}") String model
    ) {
        this(criarBuilderComTimeouts(), objectMapper, apiKey, model);
    }

    public GeminiApiClient(
        ObjectMapper objectMapper,
        String apiKey
    ) {
        this(criarBuilderComTimeouts(), objectMapper, apiKey, "gemini-3.8-flash");
    }

    public GeminiApiClient(
        RestClient.Builder restClientBuilder,
        ObjectMapper objectMapper,
        String apiKey
    ) {
        this(restClientBuilder, objectMapper, apiKey, "gemini-3.8-flash");
    }

    public GeminiApiClient(
        RestClient.Builder restClientBuilder,
        ObjectMapper objectMapper,
        String apiKey,
        String model
    ) {
        this.restClient = restClientBuilder.build();
        this.objectMapper = objectMapper;
        this.apiKey = apiKey != null ? apiKey.trim() : "";
        this.model = (model != null && !model.isBlank()) ? model.trim() : "gemini-3.8-flash";
    }

    private static RestClient.Builder criarBuilderComTimeouts() {
        SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(Duration.ofSeconds(3));
        factory.setReadTimeout(Duration.ofSeconds(8));
        return RestClient.builder().requestFactory(factory);
    }

    public boolean isConfigurado() {
        return !apiKey.isBlank();
    }

    /**
     * Envia o relato de necessidade e o catálogo fechado de serviços para o modelo Gemini.
     * Retorna Optional.empty() em ausência de chave, timeout, HTTP 429 ou erro de parsing.
     */
    public Optional<GeminiInterpretacao> interpretarNecessidade(
        String descricaoNecessidade,
        List<ServicoCatalogoPrompt> catalogoPublicado
    ) {
        if (!isConfigurado() || descricaoNecessidade == null || descricaoNecessidade.isBlank()) {
            return Optional.empty();
        }
        if (catalogoPublicado == null || catalogoPublicado.isEmpty()) {
            return Optional.empty();
        }

        try {
            String instrucaoSistema = construirInstrucaoSistema(catalogoPublicado);

            Map<String, Object> requestBody = Map.of(
                "systemInstruction", Map.of(
                    "parts", List.of(Map.of("text", instrucaoSistema))
                ),
                "contents", List.of(
                    Map.of(
                        "role", "user",
                        "parts", List.of(Map.of("text", descricaoNecessidade))
                    )
                ),
                "generationConfig", Map.of(
                    "temperature", 0.1,
                    "maxOutputTokens", MAX_OUTPUT_TOKENS,
                    "responseMimeType", "application/json"
                )
            );

            byte[] responseBytes = restClient.post()
                .uri(GEMINI_BASE_URL + model + ":generateContent")
                .header(HEADER_GEMINI_KEY, apiKey)
                .accept(MediaType.APPLICATION_JSON, MediaType.ALL)
                .contentType(MediaType.APPLICATION_JSON)
                .body(requestBody)
                .retrieve()
                .body(byte[].class);

            String rawResponse = responseBytes != null ? new String(responseBytes, java.nio.charset.StandardCharsets.UTF_8) : null;

            return extrairInterpretacao(rawResponse);
        } catch (RestClientResponseException httpEx) {
            log.warn("Gemini API retornou status HTTP {} ({}) no modelo '{}': {} (acionando fallback textual).",
                httpEx.getStatusCode().value(), httpEx.getStatusText(), model, httpEx.getResponseBodyAsString());
            return Optional.empty();
        } catch (Exception ex) {
            log.warn("Indisponibilidade ao consultar Gemini API [{}: {}] (acionando fallback textual).",
                ex.getClass().getSimpleName(), ex.getMessage());
            return Optional.empty();
        }
    }

    private String construirInstrucaoSistema(List<ServicoCatalogoPrompt> catalogo) {
        StringBuilder sb = new StringBuilder();
        sb.append("Você é o assistente de orientação pública do InformAju em Aracaju/SE, voltado ao público 50+.\n");
        sb.append("REGRA INEGOCIÁVEL ANTI-ALUCINAÇÃO: Você DEVE mapear a necessidade do cidadão EXCLUSIVAMENTE ");
        sb.append("para os serviços listados no catálogo abaixo. NUNCA invente IDs, nomes de serviços, órgãos ou links.\n\n");
        sb.append("CATÁLOGO OFICIAL PUBLICADO:\n");
        for (ServicoCatalogoPrompt s : catalogo) {
            sb.append("- ID: \"").append(s.id()).append("\" | Nome: \"").append(s.nome())
              .append("\" | Resumo: \"").append(s.explicacaoBreve()).append("\"\n");
        }
        sb.append("\nResponda ESTRITAMENTE com um objeto JSON em texto puro (sem tags HTML) no formato:\n");
        sb.append("{\n");
        sb.append("  \"termoInterpretado\": \"resumo curto da intenção de busca\",\n");
        sb.append("  \"orientacaoGeral\": \"explicação acolhedora e direta em linguagem simples (máximo 2 frases)\",\n");
        sb.append("  \"recomendacoes\": [\n");
        sb.append("    { \"servicoId\": \"ID_EXATO_DO_CATALOGO\", \"motivo\": \"motivo claro pelo qual este serviço atende à necessidade\" }\n");
        sb.append("  ]\n");
        sb.append("}");
        return sb.toString();
    }

    private Optional<GeminiInterpretacao> extrairInterpretacao(String rawResponse) {
        if (rawResponse == null || rawResponse.isBlank()) {
            return Optional.empty();
        }
        try {
            JsonNode root = objectMapper.readTree(rawResponse);
            JsonNode textNode = root.path("candidates").path(0).path("content").path("parts").path(0).path("text");
            if (textNode.isMissingNode() || textNode.isNull() || textNode.asText("").isBlank()) {
                return Optional.empty();
            }

            String jsonText = limparBlocoMarkdown(textNode.asText("").trim());
            if (jsonText.isEmpty()) {
                return Optional.empty();
            }
            JsonNode parsed = objectMapper.readTree(jsonText);

            String termoInterpretado = parsed.path("termoInterpretado").asText("");
            String orientacaoGeral = parsed.path("orientacaoGeral").asText("");

            List<RecomendacaoIa> recomendacoes = new ArrayList<>();
            JsonNode recArray = parsed.path("recomendacoes");
            if (recArray.isArray()) {
                for (JsonNode item : recArray) {
                    String servicoId = item.path("servicoId").asText("").trim();
                    String motivo = item.path("motivo").asText("").trim();
                    if (!servicoId.isEmpty()) {
                        recomendacoes.add(new RecomendacaoIa(servicoId, motivo));
                    }
                }
            }

            return Optional.of(new GeminiInterpretacao(termoInterpretado, orientacaoGeral, recomendacoes));
        } catch (Exception e) {
            log.warn("Erro ao interpretar JSON retornado pelo Gemini [{}].", e.getClass().getSimpleName());
            return Optional.empty();
        }
    }

    private String limparBlocoMarkdown(String texto) {
        String limpo = texto;
        if (limpo.startsWith("```json")) {
            limpo = limpo.substring(7);
        } else if (limpo.startsWith("```")) {
            limpo = limpo.substring(3);
        }
        if (limpo.endsWith("```")) {
            limpo = limpo.substring(0, limpo.length() - 3);
        }
        return limpo.trim();
    }

    public record ServicoCatalogoPrompt(String id, String nome, String explicacaoBreve) {}

    public record RecomendacaoIa(String servicoId, String motivo) {}

    public record GeminiInterpretacao(
        String termoInterpretado,
        String orientacaoGeral,
        List<RecomendacaoIa> recomendacoes
    ) {}
}
