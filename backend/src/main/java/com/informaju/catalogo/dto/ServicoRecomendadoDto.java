package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.EsferaGoverno;

/**
 * Projeção de um serviço público recomendado a partir do relato de necessidade (Onda 4 MVP-11).
 */
public record ServicoRecomendadoDto(
    String id,
    String nome,
    String explicacaoBreve,
    String orgaoNome,
    EsferaGoverno orgaoEsfera,
    String motivoRecomendacao
) {}
