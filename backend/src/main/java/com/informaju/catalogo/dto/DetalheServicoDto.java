package com.informaju.catalogo.dto;

import com.informaju.catalogo.service.DataAtualizacaoHelper;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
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

    private static final ZoneId ZONA_ARACAJU = ZoneId.of("America/Maceio");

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
            DataAtualizacaoHelper.formatar(publicadaEm),
            DataAtualizacaoHelper.diasDesde(publicadaEm, LocalDate.now(ZONA_ARACAJU)),
            DataAtualizacaoHelper.rotulo(DataAtualizacaoHelper.diasDesde(publicadaEm, LocalDate.now(ZONA_ARACAJU))),
            limitesOrientacao,
            referencias,
            blocos
        );
    }
}
