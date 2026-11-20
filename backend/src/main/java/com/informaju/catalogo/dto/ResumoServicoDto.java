package com.informaju.catalogo.dto;

import java.time.Instant;

/**
 * Projeção resumida de um serviço público para listagem e busca (ADR-021 / Onda 4 MVP-09).
 */
public record ResumoServicoDto(
    String servicoId,
    String versaoPublicadaId,
    String nome,
    String explicacaoBreve,
    OrgaoDto orgao,
    Instant publicadaEm,
    String dataAtualizacaoFormatada,
    Long diasDesdeAtualizacao,
    String rotuloAtualizacao
) {}
