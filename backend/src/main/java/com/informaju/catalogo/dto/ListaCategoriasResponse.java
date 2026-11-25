package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Payload de resposta da listagem pública de categorias do catálogo (Onda 5 MVP-13).
 */
public record ListaCategoriasResponse(
    List<CategoriaResumoDto> categorias
) {}
