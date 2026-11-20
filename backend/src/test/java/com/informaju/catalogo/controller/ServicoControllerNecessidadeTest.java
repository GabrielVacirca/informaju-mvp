package com.informaju.catalogo.controller;

import com.informaju.catalogo.TestCatalogoConfig.InMemServicoRepository;
import com.informaju.catalogo.domain.EsferaGoverno;
import com.informaju.catalogo.domain.Servico;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.notNullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ServicoControllerNecessidadeTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private InMemServicoRepository repository;

    @BeforeEach
    void setUp() {
        repository.reset();

        Servico farmacia = new Servico(
            "srv-farmacia-basica-01",
            "ver-pub-2026-001",
            "Retirada de Medicamentos na Farmácia Básica",
            "retirada de medicamentos na farmacia basica",
            "Dispensação gratuita de remédios essenciais para pressão e diabetes nas UBS de Aracaju.",
            "dispensacao gratuita de remedios essenciais para pressao e diabetes nas ubs de aracaju",
            "org-sms-aju",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-20T14:00:00Z"),
            Instant.now()
        );
        repository.adicionar(farmacia);
    }

    @Test
    @DisplayName("CT-O4-01 / CT-O4-03: POST /api/v1/servicos/busca-necessidade sem chave Gemini aciona fallback e retorna 200 OK")
    void postBuscaNecessidade_semChaveGemini_retorna200ComFallbackTextual() throws Exception {
        String payload = """
            {
              "descricaoNecessidade": "Minha mãe tem 68 anos e precisa de remédios para pressão"
            }
            """;

        mockMvc.perform(post("/api/v1/servicos/busca-necessidade")
                .contentType(MediaType.APPLICATION_JSON)
                .content(payload))
            .andExpect(status().isOk())
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.data.origem").value("FALLBACK_TEXTUAL"))
            .andExpect(jsonPath("$.data.orientacaoGeral", notNullValue()))
            .andExpect(jsonPath("$.data.avisoTransparencia", notNullValue()))
            .andExpect(jsonPath("$.data.servicosRecomendados", hasSize(1)))
            .andExpect(jsonPath("$.data.servicosRecomendados[0].id").value("srv-farmacia-basica-01"))
            .andExpect(jsonPath("$.data.servicosRecomendados[0].orgaoEsfera").value("MUNICIPAL"));
    }

    @Test
    @DisplayName("POST /api/v1/servicos/busca-necessidade aceita alias textoNecessidade com sucesso")
    void postBuscaNecessidade_comAliasTextoNecessidade_retorna200() throws Exception {
        String payload = """
            {
              "textoNecessidade": "remédio para diabetes gratuito"
            }
            """;

        mockMvc.perform(post("/api/v1/servicos/busca-necessidade")
                .contentType(MediaType.APPLICATION_JSON)
                .content(payload))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.data.servicosRecomendados", hasSize(1)));
    }

    @Test
    @DisplayName("POST /api/v1/servicos/busca-necessidade com entrada vazia ou menor que 3 caracteres retorna 400 Bad Request")
    void postBuscaNecessidade_comEntradaVaziaOuCurta_retorna400BadRequest() throws Exception {
        mockMvc.perform(post("/api/v1/servicos/busca-necessidade")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"descricaoNecessidade\": \"   \"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("REQUISICAO_INVALIDA"));

        mockMvc.perform(post("/api/v1/servicos/busca-necessidade")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"descricaoNecessidade\": \"oi\"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("REQUISICAO_INVALIDA"));
    }

    @Test
    @DisplayName("POST /api/v1/servicos/busca-necessidade com mais de 500 caracteres retorna 400 Bad Request")
    void postBuscaNecessidade_comEntradaMaiorQue500Chars_retorna400BadRequest() throws Exception {
        String textoLongo = "a".repeat(501);
        mockMvc.perform(post("/api/v1/servicos/busca-necessidade")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"descricaoNecessidade\": \"" + textoLongo + "\"}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("REQUISICAO_INVALIDA"));
    }

    @Test
    @DisplayName("POST /api/v1/servicos/busca-necessidade com Content-Type text/plain retorna 415 em vez de 500")
    void postBuscaNecessidade_comContentTypeInvalido_retorna415EmVezDe500() throws Exception {
        mockMvc.perform(post("/api/v1/servicos/busca-necessidade")
                .contentType(MediaType.TEXT_PLAIN)
                .content("preciso de remedio"))
            .andExpect(status().isUnsupportedMediaType())
            .andExpect(jsonPath("$.error.code").value("MIDIA_NAO_SUPORTADA"));
    }

    @Test
    @DisplayName("CT-O4-04: GET /api/v1/servicos e GET /api/v1/servicos/{id} expõem dataAtualizacaoFormatada e rotuloAtualizacao")
    void getServicosEDetalhes_expoemDataAtualizacaoFormatadaERotulo() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "farmacia")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data[0].dataAtualizacaoFormatada").value("20 de outubro de 2026"))
            .andExpect(jsonPath("$.data[0].diasDesdeAtualizacao", notNullValue()))
            .andExpect(jsonPath("$.data[0].rotuloAtualizacao", notNullValue()));

        mockMvc.perform(get("/api/v1/servicos/srv-farmacia-basica-01")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.dataAtualizacaoFormatada").value("20 de outubro de 2026"))
            .andExpect(jsonPath("$.data.diasDesdeAtualizacao", notNullValue()))
            .andExpect(jsonPath("$.data.rotuloAtualizacao", notNullValue()));
    }
}
