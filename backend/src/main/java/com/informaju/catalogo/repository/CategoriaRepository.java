package com.informaju.catalogo.repository;

import com.informaju.catalogo.domain.Categoria;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * Repositório Spring Data JPA para categorias de serviços públicos.
 */
@Repository
public interface CategoriaRepository extends JpaRepository<Categoria, String> {
}
