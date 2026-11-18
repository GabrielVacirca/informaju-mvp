package com.informaju.catalogo.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Payload de entrada para busca por necessidade em linguagem natural (Onda 4 MVP-11).
 */
public record NecessidadeBuscaRequest(
    @JsonAlias({"textoNecessidade"})
    @NotBlank(message = "Informe ao menos uma palavra ou relato da sua necessidade para realizar a busca.")
    @Size(min = 3, max = 500, message = "O relato da necessidade deve ter entre 3 e 500 caracteres.")
    String descricaoNecessidade
) {

    /**
     * Retorna o texto da necessidade com espaços e quebras de linha normalizados.
     */
    public String obterTextoNormalizado() {
        if (descricaoNecessidade == null) {
            return null;
        }
        return descricaoNecessidade.replaceAll("\\s+", " ").trim();
    }
}
