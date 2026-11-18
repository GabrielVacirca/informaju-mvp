package com.informaju.catalogo.dto;

import com.informaju.catalogo.service.DataAtualizacaoHelper;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;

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
) {

    private static final ZoneId ZONA_ARACAJU = ZoneId.of("America/Maceio");

    public ResumoServicoDto(
        String servicoId,
        String versaoPublicadaId,
        String nome,
        String explicacaoBreve,
        OrgaoDto orgao,
        Instant publicadaEm
    ) {
        this(
            servicoId,
            versaoPublicadaId,
            nome,
            explicacaoBreve,
            orgao,
            publicadaEm,
            DataAtualizacaoHelper.formatar(publicadaEm),
            DataAtualizacaoHelper.diasDesde(publicadaEm, LocalDate.now(ZONA_ARACAJU)),
            DataAtualizacaoHelper.rotulo(DataAtualizacaoHelper.diasDesde(publicadaEm, LocalDate.now(ZONA_ARACAJU)))
        );
    }
}
