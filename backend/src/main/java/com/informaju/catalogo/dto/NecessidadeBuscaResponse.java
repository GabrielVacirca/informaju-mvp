package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Payload de resposta da descoberta por necessidade com orientação e serviços recomendados (Onda 4 MVP-11).
 */
public record NecessidadeBuscaResponse(
    String termoOriginal,
    String termoInterpretado,
    String orientacaoGeral,
    List<ServicoRecomendadoDto> servicosRecomendados,
    String avisoTransparencia,
    OrigemBuscaNecessidade origem
) {}
