package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.EsferaGoverno;

/**
 * Representação pública do órgão responsável por um serviço.
 */
public record OrgaoDto(
    String orgaoId,
    String nome,
    EsferaGoverno esfera
) {}

