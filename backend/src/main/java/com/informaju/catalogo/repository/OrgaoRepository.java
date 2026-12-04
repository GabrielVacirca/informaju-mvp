package com.informaju.catalogo.repository;

import com.informaju.catalogo.domain.Orgao;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * Repositório Spring Data JPA para órgãos públicos responsáveis pelos serviços do catálogo.
 */
@Repository
public interface OrgaoRepository extends JpaRepository<Orgao, String> {
}
