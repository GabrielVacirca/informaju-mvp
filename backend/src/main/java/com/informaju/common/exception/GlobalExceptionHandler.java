package com.informaju.common.exception;

import com.informaju.common.api.ApiErrorResponse;
import com.informaju.common.api.ApiErrorResponse.DetalheErro;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.util.List;
import java.util.UUID;

/**
 * Tratamento global padronizado de exceções HTTP da API InformAju (ADR-021).
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(ContratoException.class)
    public ResponseEntity<ApiErrorResponse> handleContratoException(ContratoException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        List<DetalheErro> detalhes = ex.getDetails().stream()
            .map(d -> new DetalheErro(d.field(), d.code()))
            .toList();

        ApiErrorResponse body = ApiErrorResponse.of(ex.getCode(), ex.getMessage(), requestId, detalhes);
        return ResponseEntity.status(ex.getStatus()).body(body);
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ApiErrorResponse> handleTypeMismatch(MethodArgumentTypeMismatchException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        String paramName = ex.getName();

        List<DetalheErro> detalhes = List.of(new DetalheErro(paramName, "FORMATO_INVALIDO"));
        ApiErrorResponse body = ApiErrorResponse.of(
            "REQUISICAO_INVALIDA",
            "Parâmetro com formato inválido: " + paramName,
            requestId,
            detalhes
        );
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(body);
    }

    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ResponseEntity<ApiErrorResponse> handleMissingParameter(MissingServletRequestParameterException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        String paramName = ex.getParameterName();

        if ("termo".equals(paramName)) {
            ApiErrorResponse body = ApiErrorResponse.of(
                "TERMO_OBRIGATORIO",
                "Informe ao menos uma palavra ou nome para realizar a pesquisa.",
                requestId,
                List.of(new DetalheErro("termo", "VAZIO"))
            );
            return ResponseEntity.status(HttpStatus.UNPROCESSABLE_ENTITY).body(body);
        }

        ApiErrorResponse body = ApiErrorResponse.of(
            "REQUISICAO_INVALIDA",
            "Parâmetro obrigatório ausente: " + paramName,
            requestId,
            List.of(new DetalheErro(paramName, "AUSENTE"))
        );
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(body);
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ApiErrorResponse> handleGenericException(Exception ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        log.error("Erro interno inesperado [requestId={}]", requestId, ex);

        ApiErrorResponse body = ApiErrorResponse.of(
            "ERRO_INTERNO",
            "Ocorreu um erro interno temporário no InformAju. Por favor, tente novamente.",
            requestId,
            List.of()
        );
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(body);
    }

    private String obterOuGerarRequestId(HttpServletRequest request) {
        if (request != null) {
            Object reqIdAttr = request.getAttribute("requestId");
            if (reqIdAttr instanceof String reqIdStr && !reqIdStr.isBlank()) {
                return reqIdStr;
            }
            String headerId = request.getHeader("X-Request-Id");
            if (headerId != null && !headerId.isBlank()) {
                return headerId;
            }
        }
        return "req-" + UUID.randomUUID().toString().substring(0, 8);
    }
}
