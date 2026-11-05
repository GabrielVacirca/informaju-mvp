package com.informaju.catalogo.service;

import com.informaju.catalogo.domain.EsferaGoverno;
import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.BuscaServicosResponse;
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
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class ServicoServiceTest {

    private TestableServicoRepository fakeRepository;
    private TermoNormalizador termoNormalizador;
    private ServicoService servicoService;

    @BeforeEach
    void setUp() {
        fakeRepository = new TestableServicoRepository();
        termoNormalizador = new TermoNormalizador();
        servicoService = new ServicoService(fakeRepository, termoNormalizador);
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

    private static class TestableServicoRepository implements ServicoRepository {
        long totalCount = 0L;
        Page<Servico> resultadoBusca = new PageImpl<>(Collections.emptyList());
        boolean buscarPorTermoChamado = false;

        @Override
        public long count() {
            return totalCount;
        }

        @Override
        public Page<Servico> buscarPorTermo(String termo, Pageable pageable) {
            this.buscarPorTermoChamado = true;
            return resultadoBusca;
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
        @Override public Optional<Servico> findById(String s) { return Optional.empty(); }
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
