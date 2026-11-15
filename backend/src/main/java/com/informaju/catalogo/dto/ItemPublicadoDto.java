package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Item individual dentro de um bloco publicado (ex: documento exigido, etapa ou canal de atendimento).
 * Suporta evolução retrocompatível (ADR-021) mantendo construtores da Onda 1 e Onda 2.
 */
public record ItemPublicadoDto(
    String itemId,
    int ordem,
    String texto,
    List<String> referenciaIds,
    String urlOficial,
    NaturezaItemPublicado natureza,
    boolean requerConfirmacaoOficial,
    CanalTipo canalTipo,
    String horario,
    Boolean exigeAgendamento,
    String contato
) {
    /**
     * Construtor delegante para retrocompatibilidade com payloads e testes da Onda 1 (5 parâmetros).
     */
    public ItemPublicadoDto(String itemId, int ordem, String texto, List<String> referenciaIds, String urlOficial) {
        this(itemId, ordem, texto, referenciaIds, urlOficial, null, false, null, null, null, null);
    }

    /**
     * Construtor delegante para retrocompatibilidade com payloads e testes da Onda 2 (7 parâmetros).
     */
    public ItemPublicadoDto(
        String itemId,
        int ordem,
        String texto,
        List<String> referenciaIds,
        String urlOficial,
        NaturezaItemPublicado natureza,
        boolean requerConfirmacaoOficial
    ) {
        this(itemId, ordem, texto, referenciaIds, urlOficial, natureza, requerConfirmacaoOficial, null, null, null, null);
    }
}
