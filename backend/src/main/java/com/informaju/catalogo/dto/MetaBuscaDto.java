package com.informaju.catalogo.dto;

/**
 * Metadados de paginação e estado da busca de serviços (ADR-021).
 */
public record MetaBuscaDto(
    String requestId,
    int pagina,
    int tamanhoPagina,
    long totalItens,
    int totalPaginas,
    int maxPagina,
    boolean hasLimiteNavegacao,
    boolean hasProxima,
    SituacaoBusca situacao
) {}

