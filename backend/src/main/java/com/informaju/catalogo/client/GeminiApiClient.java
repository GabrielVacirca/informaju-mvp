package com.informaju.catalogo.client;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.client.ClientHttpRequestFactory;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

/**
 * Cliente HTTP resiliente para integração com Google Gemini API (padrão gemini-3.5-flash-lite,
 * configurável via GEMINI_API_MODEL; compatível com ADR-029).
 * Garante isolamento de credenciais via header x-goog-api-key, separação de systemInstruction,
 * schema JSON estruturado, timeouts curtos e degradação graciosa em falhas ou cota excedida.
 */
@Component
public class GeminiApiClient {

    private static final Logger log = LoggerFactory.getLogger(GeminiApiClient.class);

    private static final String DEFAULT_BASE_URL =
        "https://generativelanguage.googleapis.com/v1beta/models/";

    private static final String DEFAULT_MODEL = "gemini-3.5-flash-lite";
    private static final String HEADER_GEMINI_KEY = "x-goog-api-key";
    private static final int MAX_OUTPUT_TOKENS = 4096;

    private static final Map<String, Object> RESPONSE_SCHEMA = construirResponseSchema();
    private static final Map<String, Object> RESPONSE_SCHEMA_LINGUAGEM_SIMPLES = construirResponseSchemaLinguagemSimples();

    private final RestClient restClient;
    private final ObjectMapper objectMapper;
    private final String baseUrl;
    private final String apiKey;
    private final String model;

    public GeminiApiClient(
        ObjectProvider<RestClient.Builder> restClientBuilderProvider,
        ObjectMapper objectMapper,
        @Value("${gemini.api.base-url:${GEMINI_API_BASE_URL:https://generativelanguage.googleapis.com/v1beta/models/}}") String baseUrl,
        @Value("${gemini.api.key:${GEMINI_API_KEY:}}") String apiKey,
        @Value("${gemini.api.model:${GEMINI_API_MODEL:gemini-3.5-flash-lite}}") String model
    ) {
        this.restClient = criarRestClient(restClientBuilderProvider);
        this.objectMapper = objectMapper;
        this.baseUrl = normalizarBaseUrl(baseUrl);
        this.apiKey = apiKey != null ? apiKey.trim() : "";
        this.model = normalizarModelo(model);
    }

    protected RestClient criarRestClient(ObjectProvider<RestClient.Builder> restClientBuilderProvider) {
        RestClient.Builder base;
        try {
            base = restClientBuilderProvider != null
                ? restClientBuilderProvider.getIfAvailable(RestClient::builder)
                : RestClient.builder();
        } catch (Exception ex) {
            base = RestClient.builder();
        }
        return base.clone().requestFactory(criarRequestFactoryComTimeouts()).build();
    }

    private static ClientHttpRequestFactory criarRequestFactoryComTimeouts() {
        try {
            HttpClient httpClient = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(3))
                .build();
            JdkClientHttpRequestFactory factory = new JdkClientHttpRequestFactory(httpClient);
            factory.setReadTimeout(Duration.ofSeconds(8));
            return factory;
        } catch (Exception ex) {
            SimpleClientHttpRequestFactory fallback = new SimpleClientHttpRequestFactory();
            fallback.setConnectTimeout(Duration.ofSeconds(3));
            fallback.setReadTimeout(Duration.ofSeconds(8));
            return fallback;
        }
    }

    private static String normalizarBaseUrl(String baseUrl) {
        if (baseUrl == null || baseUrl.isBlank()) {
            return DEFAULT_BASE_URL;
        }
        String limpo = baseUrl.trim();
        return limpo.endsWith("/") ? limpo : limpo + "/";
    }

    private static String normalizarModelo(String model) {
        if (model == null || model.isBlank()) {
            return DEFAULT_MODEL;
        }
        String limpo = model.trim();
        if (limpo.startsWith("models/")) {
            limpo = limpo.substring("models/".length()).trim();
        }
        return limpo.isBlank() ? DEFAULT_MODEL : limpo;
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

            GeminiGenerateRequest requestBody = new GeminiGenerateRequest(
                new GeminiSystemInstruction(List.of(new GeminiPart(instrucaoSistema))),
                List.of(new GeminiContent("user", List.of(new GeminiPart(descricaoNecessidade)))),
                construirGenerationConfig(RESPONSE_SCHEMA)
            );

            byte[] responseBytes = restClient.post()
                .uri(baseUrl + model + ":generateContent")
                .header(HEADER_GEMINI_KEY, apiKey)
                .accept(MediaType.APPLICATION_JSON, MediaType.ALL)
                .contentType(MediaType.APPLICATION_JSON)
                .body(requestBody)
                .retrieve()
                .body(byte[].class);

            String rawResponse = responseBytes != null ? new String(responseBytes, StandardCharsets.UTF_8) : null;

            return extrairInterpretacao(rawResponse);
        } catch (RestClientResponseException httpEx) {
            log.warn("Gemini API retornou status HTTP {} ({}) no modelo '{}': {} (acionando fallback textual).",
                httpEx.getStatusCode().value(), httpEx.getStatusText(), model, httpEx.getResponseBodyAsString());
            return Optional.empty();
        } catch (Exception ex) {
            log.warn("Indisponibilidade ao consultar Gemini API no modelo '{}' [{}: {}] (acionando fallback textual).",
                model, ex.getClass().getSimpleName(), ex.getMessage());
            return Optional.empty();
        }
    }

    /**
     * Envia os dados oficiais publicados de um serviço específico para simplificação em linguagem cidadã (Onda 5 MVP-12).
     * Retorna Optional.empty() em ausência de chave, timeout, HTTP 429 ou erro de parsing.
     */
    public Optional<GeminiLinguagemSimples> gerarLinguagemSimples(ServicoDetalhePrompt servicoPrompt) {
        if (!isConfigurado() || servicoPrompt == null || servicoPrompt.servicoId() == null || servicoPrompt.servicoId().isBlank()) {
            return Optional.empty();
        }

        try {
            String instrucaoSistema = construirInstrucaoSistemaLinguagemSimples();
            String conteudoUsuario = construirConteudoUsuarioLinguagemSimples(servicoPrompt);

            GeminiGenerateRequest requestBody = new GeminiGenerateRequest(
                new GeminiSystemInstruction(List.of(new GeminiPart(instrucaoSistema))),
                List.of(new GeminiContent("user", List.of(new GeminiPart(conteudoUsuario)))),
                construirGenerationConfig(RESPONSE_SCHEMA_LINGUAGEM_SIMPLES)
            );

            byte[] responseBytes = restClient.post()
                .uri(baseUrl + model + ":generateContent")
                .header(HEADER_GEMINI_KEY, apiKey)
                .accept(MediaType.APPLICATION_JSON, MediaType.ALL)
                .contentType(MediaType.APPLICATION_JSON)
                .body(requestBody)
                .retrieve()
                .body(byte[].class);

            String rawResponse = responseBytes != null ? new String(responseBytes, StandardCharsets.UTF_8) : null;

            return extrairLinguagemSimples(rawResponse);
        } catch (RestClientResponseException httpEx) {
            log.warn("Gemini API retornou status HTTP {} ({}) em linguagem-simples no modelo '{}': {} (acionando fallback estruturado).",
                httpEx.getStatusCode().value(), httpEx.getStatusText(), model, httpEx.getResponseBodyAsString());
            return Optional.empty();
        } catch (Exception ex) {
            log.warn("Indisponibilidade ao consultar Gemini API em linguagem-simples no modelo '{}' [{}: {}] (acionando fallback estruturado).",
                model, ex.getClass().getSimpleName(), ex.getMessage());
            return Optional.empty();
        }
    }

    private GeminiGenerationConfig construirGenerationConfig(Map<String, Object> schema) {
        String modeloLower = model.toLowerCase(Locale.ROOT);
        GeminiThinkingConfig thinkingConfig = null;
        if (modeloLower.startsWith("gemini-3") || modeloLower.startsWith("gemini-4")) {
            thinkingConfig = new GeminiThinkingConfig("LOW", null);
        } else if (modeloLower.startsWith("gemini-2.5-flash")) {
            thinkingConfig = new GeminiThinkingConfig(null, 0);
        }
        return new GeminiGenerationConfig(
            MAX_OUTPUT_TOKENS,
            "application/json",
            schema,
            thinkingConfig
        );
    }

    private static Map<String, Object> construirResponseSchema() {
        return Map.of(
            "type", "OBJECT",
            "properties", Map.of(
                "termoInterpretado", Map.of("type", "STRING"),
                "orientacaoGeral", Map.of("type", "STRING"),
                "recomendacoes", Map.of(
                    "type", "ARRAY",
                    "items", Map.of(
                        "type", "OBJECT",
                        "properties", Map.of(
                            "servicoId", Map.of("type", "STRING"),
                            "motivo", Map.of("type", "STRING")
                        ),
                        "required", List.of("servicoId", "motivo")
                    )
                )
            ),
            "required", List.of("termoInterpretado", "orientacaoGeral", "recomendacoes")
        );
    }

    private static Map<String, Object> construirResponseSchemaLinguagemSimples() {
        return Map.of(
            "type", "OBJECT",
            "properties", Map.of(
                "resumoSimples", Map.of("type", "STRING"),
                "paraQuemServe", Map.of("type", "STRING"),
                "passosPrincipais", Map.of(
                    "type", "ARRAY",
                    "items", Map.of("type", "STRING")
                ),
                "documentosPrincipais", Map.of(
                    "type", "ARRAY",
                    "items", Map.of("type", "STRING")
                ),
                "pontosDeAtencao", Map.of(
                    "type", "ARRAY",
                    "items", Map.of("type", "STRING")
                )
            ),
            "required", List.of("resumoSimples", "paraQuemServe", "passosPrincipais", "documentosPrincipais", "pontosDeAtencao")
        );
    }

    private String construirInstrucaoSistemaLinguagemSimples() {
        return """
            Você é o assistente de linguagem simples do InformAju em Aracaju/SE, voltado a pessoas com 50 anos ou mais.
            REGRA INEGOCIÁVEL ANTI-ALUCINAÇÃO: Simplifique a orientação EXCLUSIVAMENTE com base nas informações oficiais do serviço fornecidas pelo usuário.
            NUNCA invente documentos, prazos, valores, taxas, endereços, telefones ou garantias de direito que não estejam no registro enviado.
            Use frases curtas, diretas, respeitosas e sem jargões burocráticos ou tags HTML.
            Preserve obrigatoriamente todas as condições, limites e exceções relevantes em 'pontosDeAtencao'.
            Responda ESTRITAMENTE em JSON puro contendo: resumoSimples, paraQuemServe, passosPrincipais, documentosPrincipais e pontosDeAtencao.
            """;
    }

    private String construirConteudoUsuarioLinguagemSimples(ServicoDetalhePrompt s) {
        StringBuilder sb = new StringBuilder();
        sb.append("SERVIÇO OFICIAL PUBLICADO PARA SIMPLIFICAR:\n");
        sb.append("- ID: ").append(limparCampoPrompt(s.servicoId())).append("\n");
        sb.append("- Nome: ").append(limparCampoPrompt(s.nome())).append("\n");
        sb.append("- Órgão: ").append(limparCampoPrompt(s.orgaoNome())).append("\n");
        sb.append("- Resumo: ").append(limparCampoPrompt(s.explicacaoBreve())).append("\n");
        sb.append("- Explicação completa: ").append(limparCampoPrompt(s.explicacao())).append("\n");
        sb.append("- Aplicabilidade / Público-alvo: ").append(limparCampoPrompt(s.aplicabilidade())).append("\n");
        sb.append("- Limites e condições: ").append(limparCampoPrompt(s.limitesOrientacao())).append("\n");
        if (s.documentos() != null && !s.documentos().isEmpty()) {
            sb.append("- Documentos e requisitos oficiais:\n");
            for (String doc : s.documentos()) {
                sb.append("  * ").append(limparCampoPrompt(doc)).append("\n");
            }
        }
        if (s.etapas() != null && !s.etapas().isEmpty()) {
            sb.append("- Etapas e próximos passos oficiais:\n");
            for (String etapa : s.etapas()) {
                sb.append("  * ").append(limparCampoPrompt(etapa)).append("\n");
            }
        }
        if (s.canaisAtendimento() != null && !s.canaisAtendimento().isEmpty()) {
            sb.append("- Canais de atendimento oficiais:\n");
            for (String canal : s.canaisAtendimento()) {
                sb.append("  * ").append(limparCampoPrompt(canal)).append("\n");
            }
        }
        if (s.avisosFontes() != null && !s.avisosFontes().isEmpty()) {
            sb.append("- Avisos de verificação de fonte:\n");
            for (String aviso : s.avisosFontes()) {
                sb.append("  * ").append(limparCampoPrompt(aviso)).append("\n");
            }
        }
        return sb.toString();
    }

    private String construirInstrucaoSistema(List<ServicoCatalogoPrompt> catalogo) {
        StringBuilder sb = new StringBuilder();
        sb.append("Você é o assistente de orientação pública do InformAju em Aracaju/SE, voltado ao público 50+.\n");
        sb.append("REGRA INEGOCIÁVEL ANTI-ALUCINAÇÃO: Você DEVE mapear a necessidade do cidadão EXCLUSIVAMENTE ");
        sb.append("para os serviços listados no catálogo abaixo. NUNCA invente IDs, nomes de serviços, órgãos ou links.\n\n");
        sb.append("CATÁLOGO OFICIAL PUBLICADO:\n");
        for (ServicoCatalogoPrompt s : catalogo) {
            sb.append("- ID: \"").append(limparCampoPrompt(s.id()))
              .append("\" | Nome: \"").append(limparCampoPrompt(s.nome()))
              .append("\" | Resumo: \"").append(limparCampoPrompt(s.explicacaoBreve())).append("\"\n");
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

    private static String limparCampoPrompt(String valor) {
        if (valor == null) {
            return "";
        }
        return valor.replace("\"", "'").replaceAll("\\s+", " ").trim();
    }

    private Optional<GeminiInterpretacao> extrairInterpretacao(String rawResponse) {
        if (rawResponse == null || rawResponse.isBlank()) {
            log.warn("Gemini API retornou corpo vazio no modelo '{}' (acionando fallback textual).", model);
            return Optional.empty();
        }
        String finishReason = "DESCONHECIDO";
        try {
            JsonNode root = objectMapper.readTree(rawResponse);

            String blockReason = root.path("promptFeedback").path("blockReason").asText("");
            if (!blockReason.isBlank()) {
                log.warn("Gemini API bloqueou a requisição no modelo '{}' [blockReason={}] (acionando fallback textual).",
                    model, blockReason);
                return Optional.empty();
            }

            JsonNode candidate = root.path("candidates").path(0);
            finishReason = candidate.path("finishReason").asText("DESCONHECIDO");
            JsonNode usage = root.path("usageMetadata");

            String textoExtraido = extrairTextoUtilDasPartes(candidate.path("content").path("parts"));
            if (textoExtraido.isBlank()) {
                log.warn(
                    "Gemini API não retornou texto útil no modelo '{}' [finishReason={}, promptTokens={}, thoughtsTokens={}, outputTokens={}] (acionando fallback textual).",
                    model,
                    finishReason,
                    usage.path("promptTokenCount").asInt(-1),
                    usage.path("thoughtsTokenCount").asInt(-1),
                    usage.path("candidatesTokenCount").asInt(-1)
                );
                return Optional.empty();
            }

            if (!"STOP".equalsIgnoreCase(finishReason) && !"DESCONHECIDO".equals(finishReason)) {
                log.warn("Gemini API finalizou resposta com finishReason='{}' no modelo '{}'.", finishReason, model);
            }

            String jsonText = limparBlocoMarkdown(textoExtraido.trim());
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
            log.warn("Erro ao interpretar JSON retornado pelo Gemini no modelo '{}' [finishReason={}, {}: {}] (acionando fallback textual).",
                model, finishReason, e.getClass().getSimpleName(), e.getMessage());
            return Optional.empty();
        }
    }

    private Optional<GeminiLinguagemSimples> extrairLinguagemSimples(String rawResponse) {
        if (rawResponse == null || rawResponse.isBlank()) {
            log.warn("Gemini API retornou corpo vazio em linguagem-simples no modelo '{}' (acionando fallback estruturado).", model);
            return Optional.empty();
        }
        String finishReason = "DESCONHECIDO";
        try {
            JsonNode root = objectMapper.readTree(rawResponse);

            String blockReason = root.path("promptFeedback").path("blockReason").asText("");
            if (!blockReason.isBlank()) {
                log.warn("Gemini API bloqueou a requisição de linguagem-simples no modelo '{}' [blockReason={}] (acionando fallback estruturado).",
                    model, blockReason);
                return Optional.empty();
            }

            JsonNode candidate = root.path("candidates").path(0);
            finishReason = candidate.path("finishReason").asText("DESCONHECIDO");

            String textoExtraido = extrairTextoUtilDasPartes(candidate.path("content").path("parts"));
            if (textoExtraido.isBlank()) {
                log.warn("Gemini API não retornou texto útil em linguagem-simples no modelo '{}' [finishReason={}] (acionando fallback estruturado).",
                    model, finishReason);
                return Optional.empty();
            }

            String jsonText = limparBlocoMarkdown(textoExtraido.trim());
            if (jsonText.isEmpty()) {
                return Optional.empty();
            }
            JsonNode parsed = objectMapper.readTree(jsonText);

            String resumoSimples = parsed.path("resumoSimples").asText("").trim();
            String paraQuemServe = parsed.path("paraQuemServe").asText("").trim();
            if (resumoSimples.isEmpty() || paraQuemServe.isEmpty()) {
                return Optional.empty();
            }

            List<String> passosPrincipais = extrairListaStrings(parsed.path("passosPrincipais"));
            List<String> documentosPrincipais = extrairListaStrings(parsed.path("documentosPrincipais"));
            List<String> pontosDeAtencao = extrairListaStrings(parsed.path("pontosDeAtencao"));

            return Optional.of(new GeminiLinguagemSimples(
                resumoSimples,
                paraQuemServe,
                passosPrincipais,
                documentosPrincipais,
                pontosDeAtencao
            ));
        } catch (Exception e) {
            log.warn("Erro ao interpretar JSON de linguagem-simples do Gemini no modelo '{}' [finishReason={}, {}: {}] (acionando fallback estruturado).",
                model, finishReason, e.getClass().getSimpleName(), e.getMessage());
            return Optional.empty();
        }
    }

    private List<String> extrairListaStrings(JsonNode arrayNode) {
        if (arrayNode == null || !arrayNode.isArray()) {
            return List.of();
        }
        List<String> lista = new ArrayList<>();
        for (JsonNode item : arrayNode) {
            if (item != null && !item.isNull()) {
                String texto = item.asText("").trim();
                if (!texto.isEmpty()) {
                    lista.add(texto);
                }
            }
        }
        return List.copyOf(lista);
    }

    private String extrairTextoUtilDasPartes(JsonNode partsNode) {
        if (!partsNode.isArray()) {
            return "";
        }
        StringBuilder texto = new StringBuilder();
        for (JsonNode part : partsNode) {
            if (part.path("thought").asBoolean(false)) {
                continue;
            }
            JsonNode textNode = part.path("text");
            if (!textNode.isMissingNode() && !textNode.isNull()) {
                String trecho = textNode.asText("");
                if (!trecho.isEmpty()) {
                    texto.append(trecho);
                }
            }
        }
        return texto.toString();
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

    public record ServicoDetalhePrompt(
        String servicoId,
        String nome,
        String orgaoNome,
        String explicacaoBreve,
        String explicacao,
        String aplicabilidade,
        String limitesOrientacao,
        List<String> documentos,
        List<String> etapas,
        List<String> canaisAtendimento,
        List<String> avisosFontes
    ) {}

    public record GeminiLinguagemSimples(
        String resumoSimples,
        String paraQuemServe,
        List<String> passosPrincipais,
        List<String> documentosPrincipais,
        List<String> pontosDeAtencao
    ) {}

    private record GeminiGenerateRequest(
        GeminiSystemInstruction systemInstruction,
        List<GeminiContent> contents,
        GeminiGenerationConfig generationConfig
    ) {}

    private record GeminiSystemInstruction(List<GeminiPart> parts) {}

    private record GeminiContent(String role, List<GeminiPart> parts) {}

    private record GeminiPart(String text) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    private record GeminiGenerationConfig(
        int maxOutputTokens,
        String responseMimeType,
        Map<String, Object> responseSchema,
        GeminiThinkingConfig thinkingConfig
    ) {}

    @JsonInclude(JsonInclude.Include.NON_NULL)
    private record GeminiThinkingConfig(
        String thinkingLevel,
        Integer thinkingBudget
    ) {}
}
