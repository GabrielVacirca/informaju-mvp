package com.informaju.catalogo.dto;

import java.time.Instant;

/**
 * Detalhes da verificação da fonte oficial sustentadora das informações.
 */
public record VerificacaoFonteDto(
    EstadoVerificacaoFonte estado,
    Instant tentativaRegistradaEm,
    Instant ultimaVerificacaoBemSucedidaEm,
    AvisoFonteDto aviso
) {}
