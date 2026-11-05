package com.informaju.common.exception;

import org.springframework.http.HttpStatus;

import java.util.Collections;
import java.util.List;

/**
 * Exceção de negócio para violações do contrato da API REST InformAju.
 */
public class ContratoException extends RuntimeException {

    private final HttpStatus status;
    private final String code;
    private final List<DetalheErro> details;

    public record DetalheErro(String field, String code) {}

    public ContratoException(HttpStatus status, String code, String message) {
        this(status, code, message, Collections.emptyList());
    }

    public ContratoException(HttpStatus status, String code, String message, List<DetalheErro> details) {
        super(message);
        this.status = status;
        this.code = code;
        this.details = details != null ? List.copyOf(details) : Collections.emptyList();
    }

    public HttpStatus getStatus() {
        return status;
    }

    public String getCode() {
        return code;
    }

    public List<DetalheErro> getDetails() {
        return details;
    }
}

