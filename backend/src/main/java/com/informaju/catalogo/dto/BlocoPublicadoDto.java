package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.TipoBlocoPublicado;

import java.util.Collections;
import java.util.List;

/**
 * Bloco estruturado publicado de um serviço (Documentos/Requisitos, Etapas ou Atendimento).
 */
public record BlocoPublicadoDto(
    TipoBlocoPublicado tipo,
    List<ItemPublicadoDto> itens,
    SituacaoBlocoPublicado situacao,
    List<String> referenciaIds
) {
    /**
     * Construtor delegante para retrocompatibilidade com payloads e testes da Onda 1.
     */
    public BlocoPublicadoDto(TipoBlocoPublicado tipo, List<ItemPublicadoDto> itens) {
        this(
            tipo,
            itens != null ? itens : Collections.emptyList(),
            (itens != null && !itens.isEmpty()) ? SituacaoBlocoPublicado.COM_ITENS : SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS,
            Collections.emptyList()
        );
    }
}
