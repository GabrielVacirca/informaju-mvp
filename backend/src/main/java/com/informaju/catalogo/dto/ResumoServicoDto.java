package com.informaju.catalogo.dto;

import java.time.Instant;

/**
 * Projeção resumida de um serviço público para listagem e busca (ADR-021).
 */
public record ResumoServicoDto(
    String servicoId,
    String versaoPublicadaId,
    String nome,
    String explicacaoBreve,
    OrgaoDto orgao,
    Instant publicadaEm
) {}

