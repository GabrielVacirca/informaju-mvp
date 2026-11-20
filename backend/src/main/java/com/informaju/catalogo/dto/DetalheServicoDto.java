package com.informaju.catalogo.dto;

import com.informaju.catalogo.service.DataAtualizacaoHelper;
import com.informaju.catalogo.service.DataAtualizacaoHelper.MetadadosAtualizacao;

import java.time.Instant;
import java.util.List;

/**
 * Payload completo com dados detalhados da versão publicada de um serviço público (ADR-021 / Onda 4 MVP-09).
 */
public record DetalheServicoDto(
    String servicoId,
    String versaoPublicadaId,
    String nome,
    String explicacao,
    OrgaoDto orgao,
    AplicabilidadeDto aplicabilidade,
    Instant publicadaEm,
    String dataAtualizacaoFormatada,
    Long diasDesdeAtualizacao,
    String rotuloAtualizacao,
    String limitesOrientacao,
    List<ReferenciaPublicaDto> referencias,
    List<BlocoPublicadoDto> blocos
) {

    public DetalheServicoDto(
        String servicoId,
        String versaoPublicadaId,
        String nome,
        String explicacao,
        OrgaoDto orgao,
        AplicabilidadeDto aplicabilidade,
        Instant publicadaEm,
        String limitesOrientacao,
        List<ReferenciaPublicaDto> referencias,
        List<BlocoPublicadoDto> blocos
    ) {
        this(
            servicoId,
            versaoPublicadaId,
            nome,
            explicacao,
            orgao,
            aplicabilidade,
            publicadaEm,
            DataAtualizacaoHelper.calcular(publicadaEm),
            limitesOrientacao,
            referencias,
            blocos
        );
    }

    private DetalheServicoDto(
        String servicoId,
        String versaoPublicadaId,
        String nome,
        String explicacao,
        OrgaoDto orgao,
        AplicabilidadeDto aplicabilidade,
        Instant publicadaEm,
        MetadadosAtualizacao metadados,
        String limitesOrientacao,
        List<ReferenciaPublicaDto> referencias,
        List<BlocoPublicadoDto> blocos
    ) {
        this(
            servicoId,
            versaoPublicadaId,
            nome,
            explicacao,
            orgao,
            aplicabilidade,
            publicadaEm,
            metadados.dataAtualizacaoFormatada(),
            metadados.diasDesdeAtualizacao(),
            metadados.rotuloAtualizacao(),
            limitesOrientacao,
            referencias,
            blocos
        );
    }
}
