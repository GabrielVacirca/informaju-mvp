package com.informaju.catalogo.dto;

import java.time.Instant;
import java.util.List;

/**
 * Payload completo com dados detalhados da versão publicada de um serviço público (ADR-021 / Onda 4 MVP-09 / Onda 5 MVP-13).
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
    List<BlocoPublicadoDto> blocos,
    String categoriaSlug,
    String categoriaNome
) {
    /**
     * Construtor delegante para retrocompatibilidade com chamadas da Onda 4 (13 parâmetros).
     */
    public DetalheServicoDto(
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
        this(
            servicoId,
            versaoPublicadaId,
            nome,
            explicacao,
            orgao,
            aplicabilidade,
            publicadaEm,
            dataAtualizacaoFormatada,
            diasDesdeAtualizacao,
            rotuloAtualizacao,
            limitesOrientacao,
            referencias,
            blocos,
            null,
            null
        );
    }
}
