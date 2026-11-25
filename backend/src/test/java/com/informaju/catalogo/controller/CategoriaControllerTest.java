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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CategoriaControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private InMemServicoRepository repository;

    @BeforeEach
    void setUp() {
        repository.reset();
    }

    @Test
    @DisplayName("CT-O5-01: GET /api/v1/categorias retorna categorias publicadas ordenadas por nome com totalServicos e header no-store")
    void getCategorias_retorna200ComCategoriasOrdenadasEHeaderNoStore() throws Exception {
        Instant agora = Instant.parse("2026-10-20T14:00:00Z");

        Servico saude1 = new Servico(
            "srv-farmacia-basica-01", "ver-01",
            "Retirada de Medicamentos na Farmácia Básica", "retirada de medicamentos na farmacia basica",
            "Remédios gratuitos", "remedios gratuitos",
            "org-sms", "Secretaria Municipal da Saúde (SMS)", EsferaGoverno.MUNICIPAL,
            agora, agora
        ).comCategoria("saude", "Saúde", "Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde");

        Servico saude2 = new Servico(
            "srv-vacinacao-idoso-01", "ver-02",
            "Vacinação da Pessoa Idosa nas UBS", "vacinacao da pessoa idosa nas ubs",
            "Vacinas gratuitas", "vacinas gratuitas",
            "org-sms", "Secretaria Municipal da Saúde (SMS)", EsferaGoverno.MUNICIPAL,
            agora, agora
        ).comCategoria("saude", "Saúde", "Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde");

        Servico assistencia = new Servico(
            "srv-cras-aracaju-01", "ver-03",
            "Atendimento Social no CRAS", "atendimento social no cras",
            "Apoio social", "apoio social",
            "org-semfas", "Secretaria Municipal da Assistência Social (SEMFAS)", EsferaGoverno.MUNICIPAL,
            agora, agora
        ).comCategoria("assistencia-social", "Assistência Social e Benefícios", "CRAS, CadÚnico e apoio para famílias e idosos");

        repository.adicionar(saude1);
        repository.adicionar(saude2);
        repository.adicionar(assistencia);

        mockMvc.perform(get("/api/v1/categorias")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.data.categorias", hasSize(2)))
            .andExpect(jsonPath("$.data.categorias[0].slug").value("assistencia-social"))
            .andExpect(jsonPath("$.data.categorias[0].nome").value("Assistência Social e Benefícios"))
            .andExpect(jsonPath("$.data.categorias[0].descricao").value("CRAS, CadÚnico e apoio para famílias e idosos"))
            .andExpect(jsonPath("$.data.categorias[0].totalServicos").value(1))
            .andExpect(jsonPath("$.data.categorias[1].slug").value("saude"))
            .andExpect(jsonPath("$.data.categorias[1].nome").value("Saúde"))
            .andExpect(jsonPath("$.data.categorias[1].totalServicos").value(2));
    }

    @Test
    @DisplayName("GET /api/v1/categorias com parâmetro de query desconhecido retorna 400 PARAMETRO_DESCONHECIDO")
    void getCategorias_comParametroQueryDesconhecido_retorna400ParametroDesconhecido() throws Exception {
        mockMvc.perform(get("/api/v1/categorias")
                .param("invalido", "1")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("PARAMETRO_DESCONHECIDO"))
            .andExpect(jsonPath("$.error.details[0].field").value("invalido"));
    }
}
