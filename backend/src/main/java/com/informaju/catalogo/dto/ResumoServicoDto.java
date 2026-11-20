package com.informaju.catalogo.dto;

import com.informaju.catalogo.service.DataAtualizacaoHelper;
import com.informaju.catalogo.service.DataAtualizacaoHelper.MetadadosAtualizacao;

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
) {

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
            DataAtualizacaoHelper.calcular(publicadaEm)
        );
    }

    private ResumoServicoDto(
        String servicoId,
        String versaoPublicadaId,
        String nome,
        String explicacaoBreve,
        OrgaoDto orgao,
        Instant publicadaEm,
        MetadadosAtualizacao metadados
    ) {
        this(
            servicoId,
            versaoPublicadaId,
            nome,
            explicacaoBreve,
            orgao,
            publicadaEm,
            metadados.dataAtualizacaoFormatada(),
            metadados.diasDesdeAtualizacao(),
            metadados.rotuloAtualizacao()
        );
    }
}
