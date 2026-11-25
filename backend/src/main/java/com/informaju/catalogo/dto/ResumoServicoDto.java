package com.informaju.catalogo.dto;

import java.time.Instant;

/**
 * Projeção resumida de um serviço público para listagem e busca (ADR-021 / Onda 4 MVP-09 / Onda 5 MVP-13).
 */
public record ResumoServicoDto(
    String servicoId,
    String versaoPublicadaId,
    String nome,
    String explicacaoBreve,
    OrgaoDto orgao,
    Instant publicadaEm,
    String dataAtualizacaoFormatada,
    Long diasDesdeAtualizacao,
    String rotuloAtualizacao,
    String categoriaSlug,
    String categoriaNome
) {
    /**
     * Construtor delegante para retrocompatibilidade com chamadas da Onda 4 (9 parâmetros).
     */
    public ResumoServicoDto(
        String servicoId,
        String versaoPublicadaId,
        String nome,
        String explicacaoBreve,
        OrgaoDto orgao,
        Instant publicadaEm,
        String dataAtualizacaoFormatada,
        Long diasDesdeAtualizacao,
        String rotuloAtualizacao
    ) {
        this(
            servicoId,
            versaoPublicadaId,
            nome,
            explicacaoBreve,
            orgao,
            publicadaEm,
            dataAtualizacaoFormatada,
            diasDesdeAtualizacao,
            rotuloAtualizacao,
            null,
            null
        );
    }
}
