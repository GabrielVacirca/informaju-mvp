package com.informaju.catalogo.dto;

/**
 * Representação da abrangência territorial e aplicabilidade de um serviço.
 */
public record AplicabilidadeDto(
    String municipio,
    String uf,
    String descricao
) {
    public AplicabilidadeDto(String descricao) {
        this("Aracaju", "SE", descricao);
    }
}
