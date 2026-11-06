package com.informaju.catalogo.dto;

import java.time.Instant;
import java.util.List;

/**
 * Payload completo com dados detalhados da versão publicada de um serviço público.
 */
public record DetalheServicoDto(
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
) {}
