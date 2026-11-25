package com.informaju.catalogo.dto;

import java.util.List;

/**
 * Payload de resposta do endpoint POST /api/v1/servicos/{servicoId}/linguagem-simples (Onda 5 MVP-12).
 */
public record OrientacaoLinguagemSimplesResponse(
    String servicoId,
    String servicoNome,
    String resumoSimples,
    String paraQuemServe,
    List<String> passosPrincipais,
    List<String> documentosPrincipais,
    List<String> pontosDeAtencao,
    List<FonteOficialSimplesDto> fontesOficiais,
    String avisoTransparencia,
    OrigemLinguagemSimples origem
) {}
