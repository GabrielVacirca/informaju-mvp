package com.informaju.catalogo.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.informaju.catalogo.domain.EsferaGoverno;
import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.domain.TipoBlocoPublicado;
import com.informaju.catalogo.dto.BuscaServicosResponse;
import com.informaju.catalogo.dto.CategoriaResumoDto;
import com.informaju.catalogo.dto.DetalheServicoResponse;
import com.informaju.catalogo.dto.ListaCategoriasResponse;
import com.informaju.catalogo.dto.SituacaoBusca;
import com.informaju.catalogo.repository.ServicoRepository;
import com.informaju.common.exception.ContratoException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.data.domain.Example;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.repository.query.FluentQuery;
import org.springframework.http.HttpStatus;

import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.Optional;
import java.util.function.Function;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ServicoServiceTest {

    private TestableServicoRepository fakeRepository;
    private TermoNormalizador termoNormalizador;
    private ConteudoDetalheParser conteudoDetalheParser;
    private ServicoService servicoService;

    @BeforeEach
    void setUp() {
        fakeRepository = new TestableServicoRepository();
        termoNormalizador = new TermoNormalizador();
        ObjectMapper objectMapper = new ObjectMapper().registerModule(new JavaTimeModule());
        conteudoDetalheParser = new ConteudoDetalheParser(objectMapper);
        servicoService = new ServicoService(fakeRepository, termoNormalizador, conteudoDetalheParser);
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, 1001})
    @DisplayName("Lança 422 VALOR_FORA_DO_LIMITE para página fora do intervalo 1 a 1000")
    void deveRejeitarPaginaForaDoLimite(int pagina) {
        ContratoException ex = assertThrows(
            ContratoException.class,
            () -> servicoService.buscarServicos("cras", pagina, 20, "req-test")
        );
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex.getStatus());
        assertEquals("VALOR_FORA_DO_LIMITE", ex.getCode());
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -5, 51})
    @DisplayName("Lança 422 VALOR_FORA_DO_LIMITE para tamanhoPagina fora do intervalo 1 a 50")
    void deveRejeitarTamanhoPaginaForaDoLimite(int tamanhoPagina) {
        ContratoException ex = assertThrows(
            ContratoException.class,
            () -> servicoService.buscarServicos("cras", 1, tamanhoPagina, "req-test")
        );
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex.getStatus());
        assertEquals("VALOR_FORA_DO_LIMITE", ex.getCode());
    }

    @Test
    @DisplayName("Catálogo sem publicações retorna situacao CATALOGO_SEM_PUBLICACAO com precedência")
    void deveRetornarCatalogoSemPublicacaoQuandoBancoVazio() {
        fakeRepository.totalCount = 0L;

        BuscaServicosResponse response = servicoService.buscarServicos("cras", 1, 20, "req-test");

        assertEquals(SituacaoBusca.CATALOGO_SEM_PUBLICACAO, response.meta().situacao());
        assertEquals(0, response.data().size());
        assertEquals(0, response.meta().totalItens());
        assertEquals(0, response.meta().totalPaginas());
        assertFalse(response.meta().hasProxima());
        assertFalse(fakeRepository.buscarPorTermoChamado);
    }

    @Test
    @DisplayName("Catálogo com serviços, mas sem resultados para o termo, retorna SEM_CORRESPONDENCIA")
    void deveRetornarSemCorrespondenciaQuandoTermoNaoEncontrado() {
        fakeRepository.totalCount = 10L;
        fakeRepository.resultadoBusca = new PageImpl<>(Collections.emptyList(), PageRequest.of(0, 20), 0);

        BuscaServicosResponse response = servicoService.buscarServicos("termoinexistente", 1, 20, "req-test");

        assertEquals(SituacaoBusca.SEM_CORRESPONDENCIA, response.meta().situacao());
        assertEquals(0, response.data().size());
        assertEquals(0, response.meta().totalItens());
        assertEquals(0, response.meta().totalPaginas());
        assertFalse(response.meta().hasProxima());
    }

    @Test
    @DisplayName("Retorna RESULTADOS com dados mapeados quando há itens encontrados")
    void deveRetornarResultadosComMapeamentoDto() {
        Instant agora = Instant.now();
        Servico s = new Servico(
            "srv-cras-aracaju-01",
            "ver-pub-2026-001",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Apoio e acolhimento para famílias...",
            "apoio e acolhimento para familias...",
            "org-semfas-aju",
            "Secretaria Municipal da Assistência Social",
            EsferaGoverno.MUNICIPAL,
            agora,
            agora
        );

        fakeRepository.totalCount = 1L;
        fakeRepository.resultadoBusca = new PageImpl<>(List.of(s), PageRequest.of(0, 20), 1);

        BuscaServicosResponse response = servicoService.buscarServicos("CRAS", 1, 20, "req-test");

        assertEquals(SituacaoBusca.RESULTADOS, response.meta().situacao());
        assertEquals(1, response.data().size());
        assertEquals("srv-cras-aracaju-01", response.data().get(0).servicoId());
        assertEquals("ver-pub-2026-001", response.data().get(0).versaoPublicadaId());
        assertEquals("Atendimento Social no CRAS", response.data().get(0).nome());
        assertEquals("Secretaria Municipal da Assistência Social", response.data().get(0).orgao().nome());
        assertEquals(EsferaGoverno.MUNICIPAL, response.data().get(0).orgao().esfera());
        assertEquals(1, response.meta().totalItens());
        assertEquals(1, response.meta().totalPaginas());
        assertFalse(response.meta().hasProxima());
    }

    @Test
    @DisplayName("Página além das existentes retorna 200 com lista vazia e situacao PAGINA_FORA_DO_RESULTADO")
    void deveRetornarPaginaForaDoResultadoQuandoPaginaExcedeTotalExistente() {
        fakeRepository.totalCount = 5L;
        fakeRepository.resultadoBusca = new PageImpl<>(Collections.emptyList(), PageRequest.of(1, 20), 5);

        BuscaServicosResponse response = servicoService.buscarServicos("cras", 2, 20, "req-test");

        assertEquals(SituacaoBusca.PAGINA_FORA_DO_RESULTADO, response.meta().situacao());
        assertTrue(response.data().isEmpty());
        assertEquals(5, response.meta().totalItens());
        assertEquals(1, response.meta().totalPaginas());
        assertFalse(response.meta().hasProxima());
    }

    @Test
    @DisplayName("hasLimiteNavegacao é true quando totalPaginas excede 1000 e hasProxima respeita teto")
    void deveCalcularLimiteNavegacaoCorretamente() {
        fakeRepository.totalCount = 30000L;
        fakeRepository.resultadoBusca = new PageImpl<>(Collections.emptyList(), PageRequest.of(0, 20), 30000);

        BuscaServicosResponse response = servicoService.buscarServicos("cras", 1, 20, "req-test");

        assertEquals(1500, response.meta().totalPaginas());
        assertTrue(response.meta().hasLimiteNavegacao());
        assertTrue(response.meta().hasProxima());
    }

    // --- Testes de Detalhes do Serviço (Feature 02 - Issue #10) ---

    @ParameterizedTest
    @ValueSource(strings = {"", "   ", "srv cras!", "srv@123", "id com espaços", "servico#1", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"})
    @DisplayName("Lança 400 REQUISICAO_INVALIDA com ID_INVALIDO quando servicoId tem formato incorreto")
    void deveLancar400QuandoServicoIdForInvalido(String idInvalido) {
        ContratoException ex = assertThrows(
            ContratoException.class,
            () -> servicoService.buscarDetalhePorId(idInvalido, "req-test")
        );
        assertEquals(HttpStatus.BAD_REQUEST, ex.getStatus());
        assertEquals("REQUISICAO_INVALIDA", ex.getCode());
        assertNotNull(ex.getDetails());
        assertFalse(ex.getDetails().isEmpty());
        assertEquals("servicoId", ex.getDetails().get(0).field());
        assertEquals("ID_INVALIDO", ex.getDetails().get(0).code());
    }

    @Test
    @DisplayName("Lança 400 REQUISICAO_INVALIDA quando servicoId for nulo")
    void deveLancar400QuandoServicoIdForNulo() {
        ContratoException ex = assertThrows(
            ContratoException.class,
            () -> servicoService.buscarDetalhePorId(null, "req-test")
        );
        assertEquals(HttpStatus.BAD_REQUEST, ex.getStatus());
        assertEquals("REQUISICAO_INVALIDA", ex.getCode());
    }

    @Test
    @DisplayName("Lança 404 SERVICO_NAO_DISPONIVEL quando servicoId não existe ou não está publicado")
    void deveLancar404QuandoServicoNaoForEncontrado() {
        fakeRepository.servicoExistente = null;

        ContratoException ex = assertThrows(
            ContratoException.class,
            () -> servicoService.buscarDetalhePorId("srv-cras-inexistente", "req-test")
        );
        assertEquals(HttpStatus.NOT_FOUND, ex.getStatus());
        assertEquals("SERVICO_NAO_DISPONIVEL", ex.getCode());
        assertEquals("As informações deste serviço não estão disponíveis para consulta no momento.", ex.getMessage());
    }

    @Test
    @DisplayName("Retorna detalhes completos do serviço com blocos e referências quando ID existe")
    void deveRetornarDetalhesCompletosParaServicoExistente() {
        Instant agora = Instant.now();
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
            "Apoio e acolhimento para famílias...",
            "apoio e acolhimento para familias...",
            "org-semfas-aju",
            "Secretaria Municipal da Assistência Social",
            EsferaGoverno.MUNICIPAL,
            agora,
            agora,
            "Explicação detalhada do CRAS para o cidadão.",
            "Disponível para residentes de Aracaju/SE.",
            "Informações orientativas baseadas em fontes oficiais.",
            jsonDetalhes
        );

        fakeRepository.servicoExistente = s;

        DetalheServicoResponse response = servicoService.buscarDetalhePorId("srv-cras-aracaju-01", "req-detalhe-123");

        assertNotNull(response);
        assertEquals("req-detalhe-123", response.meta().requestId());
        assertEquals("srv-cras-aracaju-01", response.data().servicoId());
        assertEquals("ver-pub-2026-001", response.data().versaoPublicadaId());
        assertEquals("Atendimento Social no CRAS", response.data().nome());
        assertEquals("Explicação detalhada do CRAS para o cidadão.", response.data().explicacao());
        assertEquals("Aracaju", response.data().aplicabilidade().municipio());
        assertEquals("SE", response.data().aplicabilidade().uf());
        assertEquals("Disponível para residentes de Aracaju/SE.", response.data().aplicabilidade().descricao());
        assertEquals("Informações orientativas baseadas em fontes oficiais.", response.data().limitesOrientacao());
        assertEquals(1, response.data().referencias().size());
        assertEquals("ref-semfas-01", response.data().referencias().get(0).referenciaId());
        assertEquals(1, response.data().blocos().size());
        assertEquals(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS, response.data().blocos().get(0).tipo());
        assertEquals(1, response.data().blocos().get(0).itens().size());
        assertEquals("item-doc-01", response.data().blocos().get(0).itens().get(0).itemId());
    }

    // --- Testes da Onda 5: Categorias de Serviços (MVP-13 / Issue #45) ---

    @Test
    @DisplayName("CT-O5-01: Deve listar categorias publicadas ordenadas com total de serviços")
    void deveListarCategoriasPublicadasOrdenadas() {
        fakeRepository.categoriasPublicadas = List.of(
            new CategoriaResumoDto("assistencia-social", "Assistência Social e Benefícios", "CRAS e CadÚnico", 2L),
            new CategoriaResumoDto("saude", "Saúde", "Vacinas e remédios gratuitos", 3L)
        );

        ListaCategoriasResponse response = servicoService.listarCategorias();

        assertNotNull(response);
        assertEquals(2, response.categorias().size());
        assertEquals("assistencia-social", response.categorias().get(0).slug());
        assertEquals("Assistência Social e Benefícios", response.categorias().get(0).nome());
        assertEquals(2L, response.categorias().get(0).totalServicos());
        assertEquals("saude", response.categorias().get(1).slug());
        assertEquals(3L, response.categorias().get(1).totalServicos());
    }

    @Test
    @DisplayName("CT-O5-02: Deve buscar serviços apenas por categoria válida mesmo quando termo for nulo ou em branco")
    void deveBuscarServicosApenasPorCategoriaSemTermo() {
        Instant agora = Instant.now();
        Servico s = new Servico(
            "srv-farmacia-basica-01",
            "ver-pub-2026-005",
            "Retirada de Medicamentos na Farmácia Básica",
            "retirada de medicamentos na farmacia basica",
            "Dispensação gratuita de remédios...",
            "dispensacao gratuita de remedios...",
            "org-sms-aju",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            agora,
            agora
        ).comCategoria("saude", "Saúde", "Vacinas e remédios gratuitos");

        fakeRepository.totalCount = 1L;
        fakeRepository.resultadoBusca = new PageImpl<>(List.of(s), PageRequest.of(0, 20), 1);

        BuscaServicosResponse response = servicoService.buscarServicos(null, "  SAUDE ", 1, 20, "req-cat-1");

        assertEquals(SituacaoBusca.RESULTADOS, response.meta().situacao());
        assertTrue(fakeRepository.buscarPorCategoriaChamado);
        assertEquals("saude", fakeRepository.ultimaCategoriaBuscada);
        assertEquals(1, response.data().size());
        assertEquals("saude", response.data().get(0).categoriaSlug());
        assertEquals("Saúde", response.data().get(0).categoriaNome());
    }

    @Test
    @DisplayName("CT-O5-02: Deve buscar serviços combinando termo e categoria quando ambos forem informados")
    void deveBuscarServicosCombinandoTermoECategoria() {
        Instant agora = Instant.now();
        Servico s = new Servico(
            "srv-farmacia-basica-01",
            "ver-pub-2026-005",
            "Retirada de Medicamentos na Farmácia Básica",
            "retirada de medicamentos na farmacia basica",
            "Dispensação gratuita de remédios...",
            "dispensacao gratuita de remedios...",
            "org-sms-aju",
            "Secretaria Municipal da Saúde (SMS)",
            EsferaGoverno.MUNICIPAL,
            agora,
            agora
        ).comCategoria("saude", "Saúde", "Vacinas e remédios gratuitos");

        fakeRepository.totalCount = 1L;
        fakeRepository.resultadoBusca = new PageImpl<>(List.of(s), PageRequest.of(0, 20), 1);

        BuscaServicosResponse response = servicoService.buscarServicos("Farmácia", "saude", 1, 20, "req-cat-termo");

        assertEquals(SituacaoBusca.RESULTADOS, response.meta().situacao());
        assertTrue(fakeRepository.buscarPorTermoECategoriaChamado);
        assertEquals("farmacia", fakeRepository.ultimoTermoBuscado);
        assertEquals("saude", fakeRepository.ultimaCategoriaBuscada);
        assertEquals(1, response.data().size());
    }

    @ParameterizedTest
    @ValueSource(strings = {"saude@123", "categoria com espaco", "saude_invalida", "saude/123", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"})
    @DisplayName("CT-O5-02: Deve rejeitar categoria com formato inválido lançando 400 PARAMETRO_INVALIDO")
    void deveRejeitarCategoriaComFormatoInvalidoCom400ParametroInvalido(String categoriaInvalida) {
        ContratoException ex = assertThrows(
            ContratoException.class,
            () -> servicoService.buscarServicos(null, categoriaInvalida, 1, 20, "req-cat-inv")
        );
        assertEquals(HttpStatus.BAD_REQUEST, ex.getStatus());
        assertEquals("PARAMETRO_INVALIDO", ex.getCode());
        assertEquals("categoria", ex.getDetails().get(0).field());
    }

    @Test
    @DisplayName("Deve mapear categoriaSlug e categoriaNome no DetalheServicoDto quando presentes")
    void deveMapearCategoriaSlugECategoriaNomeEmDetalhe() {
        Instant agora = Instant.now();
        Servico s = new Servico(
            "srv-cras-aracaju-01",
            "ver-pub-2026-001",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Breve",
            "breve",
            "org-semfas-aju",
            "SEMFAS",
            EsferaGoverno.MUNICIPAL,
            agora,
            agora,
            "Explicação completa",
            "Aracaju/SE",
            "Limites",
            "{\"referencias\":[],\"blocos\":[]}"
        ).comCategoria("assistencia-social", "Assistência Social e Benefícios", "CRAS e CadÚnico");

        fakeRepository.servicoExistente = s;

        DetalheServicoResponse detalhe = servicoService.buscarDetalhePorId("srv-cras-aracaju-01", "req-det-cat");

        assertEquals("assistencia-social", detalhe.data().categoriaSlug());
        assertEquals("Assistência Social e Benefícios", detalhe.data().categoriaNome());
    }

    private static class TestableServicoRepository implements ServicoRepository {
        long totalCount = 0L;
        Page<Servico> resultadoBusca = new PageImpl<>(Collections.emptyList());
        boolean buscarPorTermoChamado = false;
        boolean buscarPorCategoriaChamado = false;
        boolean buscarPorTermoECategoriaChamado = false;
        String ultimoTermoBuscado = null;
        String ultimaCategoriaBuscada = null;
        List<CategoriaResumoDto> categoriasPublicadas = Collections.emptyList();
        Servico servicoExistente = null;

        @Override
        public long count() {
            return totalCount;
        }

        @Override
        public Page<Servico> buscarPorTermo(String termo, Pageable pageable) {
            this.buscarPorTermoChamado = true;
            this.ultimoTermoBuscado = termo;
            return resultadoBusca;
        }

        @Override
        public List<CategoriaResumoDto> listarCategoriasPublicadas() {
            return categoriasPublicadas;
        }

        @Override
        public Page<Servico> buscarPorCategoria(String categoriaSlug, Pageable pageable) {
            this.buscarPorCategoriaChamado = true;
            this.ultimaCategoriaBuscada = categoriaSlug;
            return resultadoBusca;
        }

        @Override
        public Page<Servico> buscarPorTermoECategoria(String termo, String categoriaSlug, Pageable pageable) {
            this.buscarPorTermoECategoriaChamado = true;
            this.ultimoTermoBuscado = termo;
            this.ultimaCategoriaBuscada = categoriaSlug;
            return resultadoBusca;
        }

        @Override
        public Optional<Servico> findById(String s) {
            if (servicoExistente != null && servicoExistente.getId().equals(s)) {
                return Optional.of(servicoExistente);
            }
            return Optional.empty();
        }

        @Override public void flush() {}
        @Override public <S extends Servico> S saveAndFlush(S entity) { return entity; }
        @Override public <S extends Servico> List<S> saveAllAndFlush(Iterable<S> entities) { return Collections.emptyList(); }
        @Override public void deleteAllInBatch(Iterable<Servico> entities) {}
        @Override public void deleteAllByIdInBatch(Iterable<String> strings) {}
        @Override public void deleteAllInBatch() {}
        @Override public Servico getOne(String s) { return null; }
        @Override public Servico getById(String s) { return null; }
        @Override public Servico getReferenceById(String s) { return null; }
        @Override public <S extends Servico> Optional<S> findOne(Example<S> example) { return Optional.empty(); }
        @Override public <S extends Servico> List<S> findAll(Example<S> example) { return Collections.emptyList(); }
        @Override public <S extends Servico> List<S> findAll(Example<S> example, Sort sort) { return Collections.emptyList(); }
        @Override public <S extends Servico> Page<S> findAll(Example<S> example, Pageable pageable) { return Page.empty(); }
        @Override public <S extends Servico> long count(Example<S> example) { return 0; }
        @Override public <S extends Servico> boolean exists(Example<S> example) { return false; }
        @Override public <S extends Servico, R> R findBy(Example<S> example, Function<FluentQuery.FetchableFluentQuery<S>, R> queryFunction) { return null; }
        @Override public <S extends Servico> S save(S entity) { return entity; }
        @Override public <S extends Servico> List<S> saveAll(Iterable<S> entities) { return Collections.emptyList(); }
        @Override public boolean existsById(String s) { return false; }
        @Override public List<Servico> findAll() { return Collections.emptyList(); }
        @Override public List<Servico> findAllById(Iterable<String> strings) { return Collections.emptyList(); }
        @Override public void deleteById(String s) {}
        @Override public void delete(Servico entity) {}
        @Override public void deleteAllById(Iterable<? extends String> strings) {}
        @Override public void deleteAll(Iterable<? extends Servico> entities) {}
        @Override public void deleteAll() {}
        @Override public List<Servico> findAll(Sort sort) { return Collections.emptyList(); }
        @Override public Page<Servico> findAll(Pageable pageable) { return Page.empty(); }
    }
}
