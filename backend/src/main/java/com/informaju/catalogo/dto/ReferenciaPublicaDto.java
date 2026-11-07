package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Referência pública oficial que fundamenta as informações exibidas do serviço.
 */
public record ReferenciaPublicaDto(
    String referenciaId,
    String fonteId,
    String nome,
    String orgaoNome,
    String url,
    String trechoOuSecao,
    String dataNaFonte,
    List<String> camposSustentados,
    VerificacaoFonteDto verificacao
) {}
