package com.informaju.catalogo.dto;

/**
 * Modalidade do canal de atendimento (F09 / MVP-07, Critério 2).
 */
public enum CanalTipo {
    PRESENCIAL,
    DIGITAL,
    TELEFONICO;

    /**
     * Converte uma string no tipo de canal de forma resiliente (RN-01).
     * Ignora espaços e diferenças de caixa; valores desconhecidos ou nulos retornam null.
     */
    public static CanalTipo deString(String valor) {
        if (valor == null || valor.isBlank()) {
            return null;
        }
        try {
            return CanalTipo.valueOf(valor.trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            return null;
        }
    }
}
