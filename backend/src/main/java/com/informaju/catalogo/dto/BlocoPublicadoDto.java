package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.TipoBlocoPublicado;

import java.util.List;

/**
 * Bloco estruturado publicado de um serviço (Documentos/Requisitos, Etapas ou Atendimento).
 */
public record BlocoPublicadoDto(
    TipoBlocoPublicado tipo,
    List<ItemPublicadoDto> itens
) {}
