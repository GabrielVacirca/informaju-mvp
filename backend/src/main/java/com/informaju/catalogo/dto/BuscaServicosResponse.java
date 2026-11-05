package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Envelope de sucesso da operação de busca GET /api/v1/servicos.
 */
public record BuscaServicosResponse(
    List<ResumoServicoDto> data,
    MetaBuscaDto meta
) {}

