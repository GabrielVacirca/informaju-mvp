package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Item individual dentro de um bloco publicado (ex: um documento exigido ou uma etapa).
 */
public record ItemPublicadoDto(
    String itemId,
    int ordem,
    String texto,
    List<String> referenciaIds,
    String urlOficial,
    NaturezaItemPublicado natureza,
    boolean requerConfirmacaoOficial
) {
    /**
     * Construtor delegante para retrocompatibilidade com payloads e testes da Onda 1.
     */
    public ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial) {
        this(itemId, ordem, texto, referenciaIds, urlOficial, null, false);
    }
}
