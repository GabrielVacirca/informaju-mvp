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
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ServicoControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private InMemServicoRepository repository;

    @BeforeEach
    void setUp() {
        repository.reset();
    }

    @Test
    @DisplayName("GET /api/v1/servicos com termo válido retorna 200 OK, dados mapeados e header no-store")
    void deveRetornarResultadosParaTermoValido() throws Exception {
        Servico s = new Servico(
            "srv-cras-aracaju-01",
            "ver-pub-2026-001",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Apoio e acolhimento para famílias em vulnerabilidade...",
            "apoio e acolhimento para familias em vulnerabilidade...",
            "org-semfas-aju",
            "Secretaria Municipal da Assistência Social (SEMFAS)",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-14T10:00:00Z"),
            Instant.now()
        );
        repository.adicionar(s);

        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "CRAS")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.data", hasSize(1)))
            .andExpect(jsonPath("$.data[0].servicoId").value("srv-cras-aracaju-01"))
            .andExpect(jsonPath("$.data[0].versaoPublicadaId").value("ver-pub-2026-001"))
            .andExpect(jsonPath("$.data[0].nome").value("Atendimento Social no CRAS"))
            .andExpect(jsonPath("$.data[0].orgao.orgaoId").value("org-semfas-aju"))
            .andExpect(jsonPath("$.data[0].orgao.esfera").value("MUNICIPAL"))
            .andExpect(jsonPath("$.meta.pagina").value(1))
            .andExpect(jsonPath("$.meta.tamanhoPagina").value(20))
            .andExpect(jsonPath("$.meta.totalItens").value(1))
            .andExpect(jsonPath("$.meta.totalPaginas").value(1))
            .andExpect(jsonPath("$.meta.maxPagina").value(1000))
            .andExpect(jsonPath("$.meta.hasLimiteNavegacao").value(false))
            .andExpect(jsonPath("$.meta.hasProxima").value(false))
            .andExpect(jsonPath("$.meta.situacao").value("RESULTADOS"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos para termo sem correspondência retorna 200 OK com data vazia e SEM_CORRESPONDENCIA")
    void deveRetornarSemCorrespondenciaParaTermoNaoEncontrado() throws Exception {
        Servico s = new Servico(
            "srv-cras-01", "ver-01", "CRAS", "cras",
            "Descricao", "descricao", "org-01", "Org", EsferaGoverno.MUNICIPAL, Instant.now(), Instant.now()
        );
        repository.adicionar(s);

        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "palavraqueinexiste")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data", empty()))
            .andExpect(jsonPath("$.meta.totalItens").value(0))
            .andExpect(jsonPath("$.meta.totalPaginas").value(0))
            .andExpect(jsonPath("$.meta.situacao").value("SEM_CORRESPONDENCIA"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos sem termo retorna 422 Unprocessable Entity com TERMO_OBRIGATORIO")
    void deveRetornar422QuandoTermoAusente() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("TERMO_OBRIGATORIO"))
            .andExpect(jsonPath("$.error.message").value("Informe ao menos uma palavra ou nome para realizar a pesquisa."))
            .andExpect(jsonPath("$.error.details[0].field").value("termo"))
            .andExpect(jsonPath("$.error.details[0].code").value("VAZIO"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos com termo em branco retorna 422 Unprocessable Entity")
    void deveRetornar422QuandoTermoEmBranco() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "   ")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("TERMO_OBRIGATORIO"))
            .andExpect(jsonPath("$.error.details[0].field").value("termo"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos com pagina fora do limite (0 ou >1000) retorna 422 VALOR_FORA_DO_LIMITE")
    void deveRetornar422ParaPaginaInvalida() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "cras")
                .param("pagina", "0")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("VALOR_FORA_DO_LIMITE"))
            .andExpect(jsonPath("$.error.details[0].field").value("pagina"));

        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "cras")
                .param("pagina", "1001")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("VALOR_FORA_DO_LIMITE"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos com tamanhoPagina fora do limite (>50) retorna 422 VALOR_FORA_DO_LIMITE")
    void deveRetornar422ParaTamanhoPaginaInvalido() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "cras")
                .param("tamanhoPagina", "51")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.error.code").value("VALOR_FORA_DO_LIMITE"))
            .andExpect(jsonPath("$.error.details[0].field").value("tamanhoPagina"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos com formato de página alfanumérico retorna 400 REQUISICAO_INVALIDA")
    void deveRetornar400ParaFormatoInvalido() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "cras")
                .param("pagina", "abc")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("REQUISICAO_INVALIDA"))
            .andExpect(jsonPath("$.error.details[0].field").value("pagina"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos com parâmetro desconhecido retorna 400 PARAMETRO_DESCONHECIDO")
    void deveRetornar400ParaParametroDesconhecido() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .param("termo", "cras")
                .param("parametroInvalido", "teste")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("PARAMETRO_DESCONHECIDO"))
            .andExpect(jsonPath("$.error.details[0].field").value("parametroInvalido"));
    }

    // --- Novos Testes de Detalhes do Serviço (Feature 02 - Issue #10) ---

    @Test
    @DisplayName("GET /api/v1/servicos/{id} existente retorna 200 OK com dados completos e Cache-Control no-store")
    void deveRetornarDetalhesDoServicoQuandoIdExiste() throws Exception {
        String jsonDetalhes = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-semfas-01",
                  "fonteId": "fonte-semfas-portal",
                  "nome": "Portal da Assistência Social de Aracaju",
                  "orgaoNome": "Prefeitura Municipal de Aracaju",
                  "url": "https://www.aracaju.se.gov.br/assistenciasocial",
                  "trechoOuSecao": "Serviços CRAS",
                  "dataNaFonte": "2026-10-01",
                  "camposSustentados": ["nome", "explicacao", "blocos"],
                  "verificacao": {
                    "estado": "ULTIMA_TENTATIVA_SUCESSO",
                    "tentativaRegistradaEm": "2026-10-14T08:00:00Z",
                    "ultimaVerificacaoBemSucedidaEm": "2026-10-14T08:00:00Z",
                    "aviso": null
                  }
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "itens": [
                    {
                      "itemId": "item-doc-01",
                      "ordem": 1,
                      "texto": "Documento de identidade com foto (RG ou CNH).",
                      "referenciaIds": ["ref-semfas-01"],
                      "urlOficial": null
                    }
                  ]
                }
              ]
            }
            """;

        Servico s = new Servico(
            "srv-cras-aracaju-01",
            "ver-pub-2026-001",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Apoio e acolhimento para famílias em vulnerabilidade...",
            "apoio e acolhimento para familias em vulnerabilidade...",
            "org-semfas-aju",
            "Secretaria Municipal da Assistência Social (SEMFAS)",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-14T10:00:00Z"),
            Instant.now(),
            "O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais.",
            "Disponível para residentes de Aracaju/SE.",
            "Informações orientativas baseadas em fontes oficiais.",
            jsonDetalhes
        );
        repository.adicionar(s);

        mockMvc.perform(get("/api/v1/servicos/srv-cras-aracaju-01")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.data.servicoId").value("srv-cras-aracaju-01"))
            .andExpect(jsonPath("$.data.versaoPublicadaId").value("ver-pub-2026-001"))
            .andExpect(jsonPath("$.data.nome").value("Atendimento Social no CRAS"))
            .andExpect(jsonPath("$.data.explicacao").value("O Centro de Referência de Assistência Social (CRAS) é a porta de entrada para os serviços sociais."))
            .andExpect(jsonPath("$.data.orgao.orgaoId").value("org-semfas-aju"))
            .andExpect(jsonPath("$.data.orgao.nome").value("Secretaria Municipal da Assistência Social (SEMFAS)"))
            .andExpect(jsonPath("$.data.orgao.esfera").value("MUNICIPAL"))
            .andExpect(jsonPath("$.data.aplicabilidade.municipio").value("Aracaju"))
            .andExpect(jsonPath("$.data.aplicabilidade.uf").value("SE"))
            .andExpect(jsonPath("$.data.aplicabilidade.descricao").value("Disponível para residentes de Aracaju/SE."))
            .andExpect(jsonPath("$.data.limitesOrientacao").value("Informações orientativas baseadas em fontes oficiais."))
            .andExpect(jsonPath("$.data.referencias", hasSize(1)))
            .andExpect(jsonPath("$.data.referencias[0].referenciaId").value("ref-semfas-01"))
            .andExpect(jsonPath("$.data.blocos", hasSize(1)))
            .andExpect(jsonPath("$.data.blocos[0].tipo").value("DOCUMENTOS_REQUISITOS"))
            .andExpect(jsonPath("$.data.blocos[0].itens", hasSize(1)))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].itemId").value("item-doc-01"))
            .andExpect(jsonPath("$.meta.requestId", notNullValue()));
    }

    @Test
    @DisplayName("GET /api/v1/servicos/{id} para ID inexistente retorna 404 SERVICO_NAO_DISPONIVEL")
    void deveRetornar404QuandoServicoNaoExisteOuNaoPublicado() throws Exception {
        mockMvc.perform(get("/api/v1/servicos/srv-inexistente")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isNotFound())
            .andExpect(jsonPath("$.error.code").value("SERVICO_NAO_DISPONIVEL"))
            .andExpect(jsonPath("$.error.message").value("As informações deste serviço não estão disponíveis para consulta no momento."));
    }

    @Test
    @DisplayName("GET /api/v1/servicos/{id} com formato inválido retorna 400 REQUISICAO_INVALIDA com ID_INVALIDO")
    void deveRetornar400QuandoServicoIdForInvalido() throws Exception {
        mockMvc.perform(get("/api/v1/servicos/@invalido!")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("REQUISICAO_INVALIDA"))
            .andExpect(jsonPath("$.error.details[0].field").value("servicoId"))
            .andExpect(jsonPath("$.error.details[0].code").value("ID_INVALIDO"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos/{id} com parâmetro de query retorna 400 PARAMETRO_DESCONHECIDO")
    void deveRetornar400QuandoHouverParametroDeQueryNaUrlDeDetalhes() throws Exception {
        mockMvc.perform(get("/api/v1/servicos/srv-cras-aracaju-01")
                .param("filtro", "cras")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.error.code").value("PARAMETRO_DESCONHECIDO"))
            .andExpect(jsonPath("$.error.details[0].field").value("filtro"));
    }

    // --- Novos Cenários da Onda 2 (Issue #20 - F05/F06 e RequestTraceFilter) ---

    @Test
    @DisplayName("GET /api/v1/servicos/{id} com dados da Onda 2 retorna natureza, situacao e propaga X-Request-Id")
    void deveRetornarCamposOnda2EPropagarXRequestIdNoHeaderEBody() throws Exception {
        String jsonOnda2 = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-semfas-01",
                  "nome": "Portal SEMFAS",
                  "url": "https://www.aracaju.se.gov.br/assistenciasocial"
                }
              ],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "situacao": "COM_ITENS",
                  "referenciaIds": ["ref-semfas-01"],
                  "itens": [
                    {
                      "itemId": "item-doc-01",
                      "ordem": 1,
                      "texto": "Documento com foto",
                      "natureza": "OBRIGATORIO",
                      "requerConfirmacaoOficial": true,
                      "referenciaIds": ["ref-semfas-01"],
                      "urlOficial": "https://aracaju.se.gov.br"
                    }
                  ]
                }
              ]
            }
            """;

        Servico s = new Servico(
            "srv-onda2-01",
            "ver-pub-2026-002",
            "Serviço Onda 2",
            "servico onda 2",
            "Breve",
            "breve",
            "org-1",
            "Org Teste",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-14T10:00:00Z"),
            Instant.now(),
            "Explicação completa",
            "Aracaju/SE",
            "Limites",
            jsonOnda2
        );
        repository.adicionar(s);

        mockMvc.perform(get("/api/v1/servicos/srv-onda2-01")
                .header("X-Request-Id", "req-onda2-teste-123")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(header().string("X-Request-Id", "req-onda2-teste-123"))
            .andExpect(header().string("Cache-Control", "no-store"))
            .andExpect(jsonPath("$.meta.requestId").value("req-onda2-teste-123"))
            .andExpect(jsonPath("$.data.blocos[0].situacao").value("COM_ITENS"))
            .andExpect(jsonPath("$.data.blocos[0].referenciaIds[0]").value("ref-semfas-01"))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].natureza").value("OBRIGATORIO"))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].requerConfirmacaoOficial").value(true))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].urlOficial").value("https://aracaju.se.gov.br"));
    }

    @Test
    @DisplayName("Propaga X-Request-Id do cabeçalho em envelopes de erro (400, 422)")
    void devePropagarXRequestIdEmEnvelopesDeErro() throws Exception {
        mockMvc.perform(get("/api/v1/servicos")
                .header("X-Request-Id", "req-erro-trace-999")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(header().string("X-Request-Id", "req-erro-trace-999"))
            .andExpect(jsonPath("$.error.requestId").value("req-erro-trace-999"));

        mockMvc.perform(get("/api/v1/servicos/srv-inexistente")
                .header("X-Request-Id", "req-404-trace-888")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isNotFound())
            .andExpect(header().string("X-Request-Id", "req-404-trace-888"))
            .andExpect(jsonPath("$.error.requestId").value("req-404-trace-888"));
    }

    @Test
    @DisplayName("GET /api/v1/servicos/{id} com bloco sem itens normaliza para SEM_DADOS_CONFIRMADOS")
    void deveRetornarBlocoComSituacaoSemDadosConfirmadosQuandoItensVazio() throws Exception {
        String jsonVazio = """
            {
              "referencias": [],
              "blocos": [
                {
                  "tipo": "DOCUMENTOS_REQUISITOS",
                  "situacao": "SEM_DADOS_CONFIRMADOS",
                  "itens": []
                }
              ]
            }
            """;

        Servico s = new Servico(
            "srv-sem-dados-01",
            "ver-pub-2026-003",
            "Serviço Sem Dados",
            "servico sem dados",
            "Breve",
            "breve",
            "org-1",
            "Org Teste",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-14T10:00:00Z"),
            Instant.now(),
            "Explicação",
            "Aracaju/SE",
            "Limites",
            jsonVazio
        );
        repository.adicionar(s);

        mockMvc.perform(get("/api/v1/servicos/srv-sem-dados-01")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.blocos[0].situacao").value("SEM_DADOS_CONFIRMADOS"))
            .andExpect(jsonPath("$.data.blocos[0].itens", empty()));
    }

    @Test
    @DisplayName("Onda 3: GET /api/v1/servicos/{id} retorna bloco ATENDIMENTO com canais estruturados, links e horários")
    void deveRetornarBlocoAtendimentoComCanaisEstruturadosOnda3() throws Exception {
        String jsonOnda3 = """
            {
              "referencias": [
                {
                  "referenciaId": "ref-semfas-01",
                  "nome": "Portal SEMFAS",
                  "url": "https://www.aracaju.se.gov.br/assistenciasocial"
                }
              ],
              "blocos": [
                {
                  "tipo": "ATENDIMENTO",
                  "situacao": "COM_ITENS",
                  "referenciaIds": ["ref-semfas-01"],
                  "itens": [
                    {
                      "itemId": "item-atend-01",
                      "ordem": 1,
                      "texto": "CRAS Centro",
                      "canalTipo": "PRESENCIAL",
                      "horario": "Segunda a sexta-feira, das 07h às 16h",
                      "exigeAgendamento": false,
                      "contato": "Procure a unidade do CRAS em Aracaju/SE.",
                      "referenciaIds": ["ref-semfas-01"]
                    },
                    {
                      "itemId": "item-atend-02",
                      "ordem": 2,
                      "texto": "Central Telefônica",
                      "canalTipo": "TELEFONICO",
                      "horario": "Segunda a sexta-feira, das 08h às 17h",
                      "exigeAgendamento": false,
                      "contato": "(79) 3179-1450",
                      "referenciaIds": ["ref-semfas-01"]
                    },
                    {
                      "itemId": "item-atend-03",
                      "ordem": 3,
                      "texto": "Portal Online SEMFAS",
                      "canalTipo": "DIGITAL",
                      "horario": "Disponível 24 horas pela internet",
                      "exigeAgendamento": true,
                      "contato": "Agendamento online",
                      "urlOficial": "https://www.aracaju.se.gov.br/assistenciasocial",
                      "referenciaIds": ["ref-semfas-01"]
                    }
                  ]
                }
              ]
            }
            """;

        Servico s = new Servico(
            "srv-onda3-atend-01",
            "ver-pub-2026-003",
            "Serviço Atendimento Onda 3",
            "servico atendimento onda 3",
            "Breve",
            "breve",
            "org-1",
            "Org Teste",
            EsferaGoverno.MUNICIPAL,
            Instant.parse("2026-10-14T10:00:00Z"),
            Instant.now(),
            "Explicação",
            "Aracaju/SE",
            "Limites",
            jsonOnda3
        );
        repository.adicionar(s);

        mockMvc.perform(get("/api/v1/servicos/srv-onda3-atend-01")
                .contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.data.blocos[0].tipo").value("ATENDIMENTO"))
            .andExpect(jsonPath("$.data.blocos[0].itens", hasSize(3)))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].canalTipo").value("PRESENCIAL"))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].horario").value("Segunda a sexta-feira, das 07h às 16h"))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].exigeAgendamento").value(false))
            .andExpect(jsonPath("$.data.blocos[0].itens[0].contato").value("Procure a unidade do CRAS em Aracaju/SE."))
            .andExpect(jsonPath("$.data.blocos[0].itens[1].canalTipo").value("TELEFONICO"))
            .andExpect(jsonPath("$.data.blocos[0].itens[1].contato").value("(79) 3179-1450"))
            .andExpect(jsonPath("$.data.blocos[0].itens[2].canalTipo").value("DIGITAL"))
            .andExpect(jsonPath("$.data.blocos[0].itens[2].urlOficial").value("https://www.aracaju.se.gov.br/assistenciasocial"))
            .andExpect(jsonPath("$.data.blocos[0].itens[2].exigeAgendamento").value(true));
    }
}
