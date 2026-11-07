package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Item individual dentro de um bloco publicado (ex: um documento exigido ou uma etapa).
 */
public record ItemPublicadoDto(
    String itemId,
    int ordem,
    String texto,
    List<String> referenciaIds,
    String urlOficial
) {}
