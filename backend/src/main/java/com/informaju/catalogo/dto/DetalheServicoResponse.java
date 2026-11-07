package com.informaju.catalogo.dto;

/**
 * Envelope de resposta de sucesso para o endpoint de detalhes do serviço público.
 */
public record DetalheServicoResponse(
    DetalheServicoDto data,
    MetaDetalheDto meta
) {}
