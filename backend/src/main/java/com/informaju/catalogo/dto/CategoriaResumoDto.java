package com.informaju.catalogo.dto;

/**
 * Projeção resumida de uma categoria cidadã com contagem de serviços publicados (Onda 5 MVP-13).
 */
public record CategoriaResumoDto(
    String slug,
    String nome,
    String descricao,
    long totalServicos
) {}
