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

import static org.hamcrest.Matchers.empty;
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
class ServicoControllerOnda5Test {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private InMemServicoRepository repository;

    @BeforeEach
    void setUp() {
        repository.reset();

        Instant publicadaEm = Instant.parse("2026-10-20T14:00:00Z");

        String jsonFarmacia = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-sms-farmacia",
                  "fonteId": "fonte-sms-farmacia",
                  "nome": "Prefeitura de Aracaju — Assistência Farmacêutica",
                  "orgaoNome": "Secretaria Municipal da Saúde (SMS)",
                  "url": "https://saude.aracaju.se.gov.br",
                  "trechoOuSecao": "Farmácia Básica",
                  "dataNaFonte": "2026-10-15",
                  "camposSustentados": ["nome", "explicacao", "blocos"]
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "situacao": "COM_ITENS",
                  "referenciaIds": ["ref-sms-farmacia"],
                  "itens": [
                    {
                      "itemId": "item-farm-doc-01",
                      "ordem": 1,
                      "texto": "Receita médica original dentro do prazo de validade.",
                      "natureza": "OBRIGATORIO",
                      "requerConfirmacaoOficial": false,
                      "referenciaIds": ["ref-sms-farmacia"]
                    }
                  ]
                },
                {
                  "tipo": "ETAPAS",
                  "situacao": "COM_ITENS",
                  "referenciaIds": ["ref-sms-farmacia"],
                  "itens": [
                    {
                      "itemId": "item-farm-etapa-01",
                      "ordem": 1,
                      "texto": "Apresente a receita no balcão da farmácia da UBS do seu bairro.",
                      "requerConfirmacaoOficial": false,
                      "referenciaIds": ["ref-sms-farmacia"]
                    }
                  ]
                }
              ]
            }
            """;

        Servico farmacia = new Servico(
            "srv-farmacia-basica-01",
            "ver-pub-2026-005",
            "Retirada de Medicamentos na Farmácia Básica",
            "retirada de medicamentos na farmacia basica",
            "Dispensação gratuita de remédios essenciais para pressão e diabetes nas UBS de Aracaju.",
            "dispensacao gratuita de remedios essenciais para pressao e diabetes nas ubs de aracaju",
            "org-sms-aju",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            publicadaEm,
            Instant.now(),
            "O Programa de Assistência Farmacêutica disponibiliza medicamentos gratuitos pelo SUS.",
            "Munícipes de Aracaju com receita médica válida do SUS.",
            "A entrega depende da disponibilidade do remédio no estoque da unidade.",
            jsonFarmacia
        ).comCategoria("saude", "Saúde", "Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde");

        Servico vacinacao = new Servico(
            "srv-vacinacao-idoso-01",
            "ver-pub-2026-004",
            "Vacinação da Pessoa Idosa nas UBS",
            "vacinacao da pessoa idosa nas ubs",
            "Aplicação gratuita de vacinas contra Gripe e Covid-19 para idosos.",
            "aplicacao gratuita de vacinas contra gripe e covid-19 para idosos",
            "org-sms-aju",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            publicadaEm,
            Instant.now()
        ).comCategoria("saude", "Saúde", "Vacinas, remédios gratuitos e atendimento médico nas unidades de saúde");

        Servico cras = new Servico(
            "srv-cras-aracaju-01",
            "ver-pub-2026-001",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Apoio e acolhimento para famílias em vulnerabilidade social.",
            "apoio e acolhimento para familias em vulnerabilidade social",
            "org-semfas-aju",
            "Secretaria Municipal da Assistência Social (SEMFAS)",
            EsferaGoverno.MUNICIPAL,
            publicadaEm,
            Instant.now()
        ).comCategoria("assistencia-social", "Assistência Social e Benefícios", "CRAS, CadÚnico e apoio para famílias e idosos");

        repository.adicionar(farmacia);
        repository.adicionar(vacinacao);
        repository.adicionar(cras);
    }

    @Test
    @DisplayName("CT-O5-02: GET /api/v1/servicos?categoria=saude sem termo retorna 200 OK apenas com serviços da categoria")
    void ctO502_getServicos_apenasComCategoriaValida_retorna200EApenasServicosDaCategoria() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("categoria", "saude")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.data", hasSize(2)))
            .andExpect(jsonPath("$.data[0].categoriaSlug").value("saude"))
            .andExpect(jsonPath("$.data[0].categoriaNome").value("Saúde"))
            .andExpect(jsonPath("$.data[1].categoriaSlug").value("saude"))
            .andExpect(jsonPath("$.meta.situacao").value("RESULTADOS"))
            .andExpect(jsonPath("$.meta.totalItens").value(2));
    }

    @Test
    @DisplayName("CT-O5-02: GET /api/v1/servicos combinando categoria e termo filtra por ambos")
    void ctO502_getServicos_combinandoCategoriaETermo_filtraAmbos() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("categoria", "saude")
                .param("termo", "vacina")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data", hasSize(1)))
            .andExpect(jsonPath("$.data[0].servicoId").value("srv-vacinacao-idoso-01"))
            .andExpect(jsonPath("$.data[0].categoriaSlug").value("saude"));
    }

    @Test
    @DisplayName("CT-O5-02: GET /api/v1/servicos com categoria válida sem serviços correspondentes retorna 200 SEM_CORRESPONDENCIA")
    void ctO502_getServicos_comCategoriaValidaSemServicos_retorna200SemCorrespondencia() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("categoria", "impostos-financas")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data", empty()))
            .andExpect(jsonPath("$.meta.situacao").value("SEM_CORRESPONDENCIA"));
    }

    @Test
    @DisplayName("CT-O5-02: GET /api/v1/servicos com categoria de formato inválido retorna 400 PARAMETRO_INVALIDO")
    void ctO502_getServicos_comCategoriaInvalida_retorna400ParametroInvalido() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("categoria", "saude@invalida!")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("PARAMETRO_INVALIDO"))
            .andExpect(jsonPath("$.error.details[0].field").value("categoria"));
    }

    @Test
    @DisplayName("CT-O5-03: GET /api/v1/servicos sem termo e sem categoria preserva 422 TERMO_OBRIGATORIO")
    void ctO503_getServicos_semTermoESemCategoria_preserva422TermoObrigatorio() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("TERMO_OBRIGATORIO"));

        mockMvc.perform(get("/api/v1/servicos")
                .param("categoria", "   ")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("TERMO_OBRIGATORIO"));
    }

    @Test
    @DisplayName("CT-O5-05: POST /api/v1/servicos/{id}/linguagem-simples sem chave Gemini retorna 200 com FALLBACK_ESTRUTURADO e fontes do banco")
    void ctO505_postLinguagemSimples_semChaveGemini_retorna200ComFallbackEstruturadoEFontesDoBanco() throws Exception {
        mockMvc.perform(post("/api/v1/servicos/srv-farmacia-basica-01/linguagem-simples")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.success").value(true))
            .andExpect(jsonPath("$.data.servicoId").value("srv-farmacia-basica-01"))
            .andExpect(jsonPath("$.data.servicoNome").value("Retirada de Medicamentos na Farmácia Básica"))
            .andExpect(jsonPath("$.data.origem").value("FALLBACK_ESTRUTURADO"))
            .andExpect(jsonPath("$.data.resumoSimples", notNullValue()))
            .andExpect(jsonPath("$.data.paraQuemServe", notNullValue()))
            .andExpect(jsonPath("$.data.passosPrincipais", hasSize(1)))
            .andExpect(jsonPath("$.data.documentosPrincipais", hasSize(1)))
            .andExpect(jsonPath("$.data.pontosDeAtencao", hasSize(1)))
            .andExpect(jsonPath("$.data.fontesOficiais", hasSize(1)))
            .andExpect(jsonPath("$.data.fontesOficiais[0].referenciaId").value("ref-sms-farmacia"))
            .andExpect(jsonPath("$.data.fontesOficiais[0].urlOficial").value("https://saude.aracaju.se.gov.br"))
            .andExpect(jsonPath("$.data.avisoTransparencia", notNullValue()));
    }

    @Test
    @DisplayName("CT-O5-06: POST /api/v1/servicos/{id}/linguagem-simples retorna 404 para inexistente e 400 para ID inválido")
    void ctO506_postLinguagemSimples_erros404E400PreservamContratoAdr021() throws Exception {
        mockMvc.perform(post("/api/v1/servicos/srv-inexistente-999/linguagem-simples")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isNotFound())
            .andExpect(jsonPath("$.error.code").value("SERVICO_NAO_DISPONIVEL"));

        mockMvc.perform(post("/api/v1/servicos/@id-invalido!/linguagem-simples")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("REQUISICAO_INVALIDA"))
            .andExpect(jsonPath("$.error.details[0].field").value("servicoId"))
            .andExpect(jsonPath("$.error.details[0].code").value("ID_INVALIDO"));

        mockMvc.perform(post("/api/v1/servicos/srv-farmacia-basica-01/linguagem-simples")
                .param("extra", "nao-permitido")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("PARAMETRO_DESCONHECIDO"))
            .andExpect(jsonPath("$.error.details[0].field").value("extra"));
    }
}
