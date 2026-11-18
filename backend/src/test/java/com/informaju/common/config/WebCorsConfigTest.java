package com.informaju.common.config;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@DisplayName("WebCorsConfig - Testes de CORS para API pública")
class WebCorsConfigTest {

    private final MockMvc mockMvc;

    @Autowired
    WebCorsConfigTest(MockMvc mockMvc) {
        this.mockMvc = mockMvc;
    }

    @Test
    @DisplayName("Deve responder a requisição preflight OPTIONS com headers CORS permitidos")
    void deveResponderPreflightCorsComSucesso() throws Exception {
        mockMvc.perform(options("/api/v1/servicos")
                .header("Origin", "http://localhost:3000")
                .header("Access-Control-Request-Method", "GET"))
            .andExpect(status().isOk())
            .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:3000"))
            .andExpect(header().exists("Access-Control-Allow-Methods"));
    }

    @Test
    @DisplayName("Deve responder a requisição preflight OPTIONS de IP de rede local para testes de usabilidade em dispositivos móveis")
    void deveResponderPreflightCorsRedeLocalComSucesso() throws Exception {
        mockMvc.perform(options("/api/v1/servicos")
                .header("Origin", "http://192.168.1.100:3000")
                .header("Access-Control-Request-Method", "GET"))
            .andExpect(status().isOk())
            .andExpect(header().string("Access-Control-Allow-Origin", "http://192.168.1.100:3000"))
            .andExpect(header().exists("Access-Control-Allow-Methods"));
    }

    @Test
    @DisplayName("Deve permitir método POST no preflight CORS para /api/v1/servicos/busca-necessidade")
    void deveResponderPreflightCorsPostBuscaNecessidadeComSucesso() throws Exception {
        mockMvc.perform(options("/api/v1/servicos/busca-necessidade")
                .header("Origin", "http://localhost:3000")
                .header("Access-Control-Request-Method", "POST"))
            .andExpect(status().isOk())
            .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:3000"));
    }
}
