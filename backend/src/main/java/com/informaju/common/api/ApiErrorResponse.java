package com.informaju.common.api;

import java.util.List;

/**
 * Envelope padrão oficial de erro da API InformAju (ADR-021).
 */
public record ApiErrorResponse(ErrorBody error) {

    public record ErrorBody(
        String code,
        String message,
        String requestId,
        List<DetalheErro> details
    ) {}

    public record DetalheErro(
        String field,
        String code
    ) {}

    public static ApiErrorResponse of(String code, String message, String requestId, List<DetalheErro> details) {
        return new ApiErrorResponse(new ErrorBody(code, message, requestId, details != null ? details : List.of()));
    }
}

