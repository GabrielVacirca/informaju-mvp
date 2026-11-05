package com.informaju.catalogo.repository;

import com.informaju.catalogo.domain.Servico;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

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
}

