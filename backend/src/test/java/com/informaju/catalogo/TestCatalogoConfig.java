package com.informaju.catalogo;

import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.CategoriaResumoDto;
import com.informaju.catalogo.repository.ServicoRepository;
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.data.domain.Example;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.repository.query.FluentQuery;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.function.Function;

/**
 * Configuração de suporte para testes automatizados com profile 'test'.
 * Fornece uma implementação em memória de ServicoRepository quando DataSource e JPA estão desabilitados.
 */
@Configuration
@Profile("test")
public class TestCatalogoConfig {

    @Bean
    @ConditionalOnMissingBean(ServicoRepository.class)
    public ServicoRepository testServicoRepository() {
        return new InMemServicoRepository();
    }

    public static class InMemServicoRepository implements ServicoRepository {
        private final List<Servico> servicos = new CopyOnWriteArrayList<>();

        public void reset() {
            servicos.clear();
        }

        public void adicionar(Servico servico) {
            servicos.add(servico);
        }

        @Override
        public long count() {
            return servicos.size();
        }

        @Override
        public Page<Servico> buscarPorTermo(String termo, Pageable pageable) {
            List<Servico> filtrados = servicos.stream()
                .filter(s -> s.getNomeNormalizado().contains(termo) || s.getExplicacaoNormalizada().contains(termo))
                .sorted(comparadorRelevanciaTermo(termo))
                .toList();

            return paginar(filtrados, pageable);
        }

        @Override
        public List<CategoriaResumoDto> listarCategoriasPublicadas() {
            Map<String, List<Servico>> porSlug = new LinkedHashMap<>();
            for (Servico s : servicos) {
                if (s.getCategoriaSlug() != null && !s.getCategoriaSlug().isBlank()) {
                    porSlug.computeIfAbsent(s.getCategoriaSlug(), k -> new ArrayList<>()).add(s);
                }
            }

            List<CategoriaResumoDto> resultado = new ArrayList<>();
            for (Map.Entry<String, List<Servico>> entry : porSlug.entrySet()) {
                List<Servico> grupo = entry.getValue();
                Servico primeiro = grupo.get(0);
                resultado.add(new CategoriaResumoDto(
                    entry.getKey(),
                    primeiro.getCategoriaNome(),
                    primeiro.getCategoriaDescricao(),
                    grupo.size()
                ));
            }

            resultado.sort(Comparator
                .comparing((CategoriaResumoDto c) -> c.nome() != null ? c.nome() : "")
                .thenComparing(CategoriaResumoDto::slug));
            return List.copyOf(resultado);
        }

        @Override
        public Page<Servico> buscarPorCategoria(String categoriaSlug, Pageable pageable) {
            List<Servico> filtrados = servicos.stream()
                .filter(s -> Objects.equals(s.getCategoriaSlug(), categoriaSlug))
                .sorted(Comparator
                    .comparing((Servico s) -> s.getNomeNormalizado() != null ? s.getNomeNormalizado() : "")
                    .thenComparing(Servico::getId))
                .toList();

            return paginar(filtrados, pageable);
        }

        @Override
        public Page<Servico> buscarPorTermoECategoria(String termo, String categoriaSlug, Pageable pageable) {
            List<Servico> filtrados = servicos.stream()
                .filter(s -> Objects.equals(s.getCategoriaSlug(), categoriaSlug))
                .filter(s -> s.getNomeNormalizado().contains(termo) || s.getExplicacaoNormalizada().contains(termo))
                .sorted(comparadorRelevanciaTermo(termo))
                .toList();

            return paginar(filtrados, pageable);
        }

        private Comparator<Servico> comparadorRelevanciaTermo(String termo) {
            return Comparator
                .comparingInt((Servico s) -> {
                    String nomeNorm = s.getNomeNormalizado() != null ? s.getNomeNormalizado() : "";
                    if (nomeNorm.equals(termo)) {
                        return 1;
                    }
                    if (nomeNorm.contains(termo)) {
                        return 2;
                    }
                    return 3;
                })
                .thenComparing(s -> s.getNomeNormalizado() != null ? s.getNomeNormalizado() : "")
                .thenComparing(Servico::getId);
        }

        private Page<Servico> paginar(List<Servico> filtrados, Pageable pageable) {
            int start = (int) pageable.getOffset();
            if (start >= filtrados.size()) {
                return new PageImpl<>(Collections.emptyList(), pageable, filtrados.size());
            }
            int end = Math.min(start + pageable.getPageSize(), filtrados.size());
            return new PageImpl<>(filtrados.subList(start, end), pageable, filtrados.size());
        }

        @Override
        public Optional<Servico> findById(String s) {
            return servicos.stream()
                .filter(servico -> Objects.equals(servico.getId(), s))
                .findFirst();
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
        @Override public boolean existsById(String s) { return servicos.stream().anyMatch(srv -> Objects.equals(srv.getId(), s)); }
        @Override public List<Servico> findAll() { return List.copyOf(servicos); }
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
