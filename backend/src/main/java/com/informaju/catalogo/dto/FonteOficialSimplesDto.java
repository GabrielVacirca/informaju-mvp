package com.informaju.catalogo.dto;

/**
 * Referência de fonte oficial vinculada à orientação em linguagem simples (Onda 5 MVP-12).
 * Sempre preenchida diretamente do banco de dados, nunca gerada pelo modelo de IA.
 */
public record FonteOficialSimplesDto(
    String referenciaId,
    String titulo,
    String orgaoNome,
    String urlOficial
) {}
