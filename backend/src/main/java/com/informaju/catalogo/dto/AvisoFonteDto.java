package com.informaju.catalogo.dto;

/**
 * Aviso operacional sobre a integridade ou disponibilidade da fonte oficial vinculada.
 */
public record AvisoFonteDto(
    String codigo,
    String fonteId,
    String mensagem
) {}
