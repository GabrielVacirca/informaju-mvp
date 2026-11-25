package com.informaju.catalogo.repository;

import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.CategoriaResumoDto;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Repositório Spring Data JPA para serviços públicos.
 */
@Repository
public interface ServicoRepository extends JpaRepository<Servico, String> {

    /**
     * Busca serviços públicos por trecho no nome ou explicação normalizada,
     * ordenados estritamente pela regra do ADR-021:
     * 1. Nome exato
     * 2. Trecho no nome
     * 3. Trecho somente na explicação
     * Desempate por: nome normalizado ASC, id ASC.
     *
     * @param termo termo já validado e normalizado
     * @param pageable paginação solicitada
     * @return página de serviços encontrados
     */
    @Query(
        value = """
            SELECT s FROM Servico s
            WHERE s.nomeNormalizado LIKE %:termo% OR s.explicacaoNormalizada LIKE %:termo%
            ORDER BY CASE
                WHEN s.nomeNormalizado = :termo THEN 1
                WHEN s.nomeNormalizado LIKE %:termo% THEN 2
                ELSE 3
            END ASC, s.nomeNormalizado ASC, s.id ASC
        """,
        countQuery = """
            SELECT COUNT(s) FROM Servico s
            WHERE s.nomeNormalizado LIKE %:termo% OR s.explicacaoNormalizada LIKE %:termo%
        """
    )
    Page<Servico> buscarPorTermo(@Param("termo") String termo, Pageable pageable);

    /**
     * Lista as categorias cidadãs que possuem ao menos um serviço publicado,
     * ordenadas alfabeticamente pelo nome da categoria (Onda 5 MVP-13).
     */
    @Query("""
        SELECT new com.informaju.catalogo.dto.CategoriaResumoDto(
            s.categoriaSlug,
            MAX(s.categoriaNome),
            MAX(s.categoriaDescricao),
            COUNT(s)
        )
        FROM Servico s
        WHERE s.categoriaSlug IS NOT NULL AND s.categoriaSlug <> ''
        GROUP BY s.categoriaSlug
        ORDER BY MAX(s.categoriaNome) ASC, s.categoriaSlug ASC
    """)
    List<CategoriaResumoDto> listarCategoriasPublicadas();

    /**
     * Busca serviços públicos filtrados exclusivamente por categoria_slug (Onda 5 MVP-13).
     */
    @Query(
        value = """
            SELECT s FROM Servico s
            WHERE s.categoriaSlug = :categoriaSlug
            ORDER BY s.nomeNormalizado ASC, s.id ASC
        """,
        countQuery = """
            SELECT COUNT(s) FROM Servico s
            WHERE s.categoriaSlug = :categoriaSlug
        """
    )
    Page<Servico> buscarPorCategoria(@Param("categoriaSlug") String categoriaSlug, Pageable pageable);

    /**
     * Busca serviços públicos combinando filtro de categoria_slug e busca textual por termo (Onda 5 MVP-13).
     */
    @Query(
        value = """
            SELECT s FROM Servico s
            WHERE s.categoriaSlug = :categoriaSlug
              AND (s.nomeNormalizado LIKE %:termo% OR s.explicacaoNormalizada LIKE %:termo%)
            ORDER BY CASE
                WHEN s.nomeNormalizado = :termo THEN 1
                WHEN s.nomeNormalizado LIKE %:termo% THEN 2
                ELSE 3
            END ASC, s.nomeNormalizado ASC, s.id ASC
        """,
        countQuery = """
            SELECT COUNT(s) FROM Servico s
            WHERE s.categoriaSlug = :categoriaSlug
              AND (s.nomeNormalizado LIKE %:termo% OR s.explicacaoNormalizada LIKE %:termo%)
        """
    )
    Page<Servico> buscarPorTermoECategoria(
        @Param("termo") String termo,
        @Param("categoriaSlug") String categoriaSlug,
        Pageable pageable
    );
}
