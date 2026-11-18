package com.informaju.common.exception;

import com.informaju.common.api.ApiErrorResponse;
import com.informaju.common.api.ApiErrorResponse.DetalheErro;
import jakarta.servlet.http.HttpServletRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.HttpMediaTypeNotSupportedException;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * Tratamento global padronizado de exceções HTTP da API InformAju (ADR-021 / Onda 4).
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

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ApiErrorResponse> handleValidationException(MethodArgumentNotValidException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);

        List<FieldError> ordenados = ex.getBindingResult().getFieldErrors().stream()
            .sorted(Comparator.comparing(FieldError::getField)
                .thenComparing(fe -> fe.getCode() != null ? fe.getCode() : ""))
            .toList();

        Map<String, DetalheErro> unicosPorCampo = new LinkedHashMap<>();
        for (FieldError fe : ordenados) {
            unicosPorCampo.putIfAbsent(fe.getField(), new DetalheErro(fe.getField(), "INVALIDO"));
        }

        String mensagem = ordenados.stream()
            .findFirst()
            .map(fe -> fe.getDefaultMessage() != null ? fe.getDefaultMessage() : "Parâmetro inválido.")
            .orElse("Dados de entrada inválidos.");

        ApiErrorResponse body = ApiErrorResponse.of(
            "REQUISICAO_INVALIDA",
            mensagem,
            requestId,
            List.copyOf(unicosPorCampo.values())
        );
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(body);
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ApiErrorResponse> handleUnreadableBody(HttpMessageNotReadableException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        ApiErrorResponse body = ApiErrorResponse.of(
            "REQUISICAO_INVALIDA",
            "O corpo da requisição está ausente ou em formato JSON inválido.",
            requestId,
            List.of()
        );
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(body);
    }

    @ExceptionHandler(HttpMediaTypeNotSupportedException.class)
    public ResponseEntity<ApiErrorResponse> handleUnsupportedMediaType(HttpMediaTypeNotSupportedException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        ApiErrorResponse body = ApiErrorResponse.of(
            "MIDIA_NAO_SUPORTADA",
            "O formato de conteúdo enviado não é suportado. Utilize application/json.",
            requestId,
            List.of()
        );
        return ResponseEntity.status(HttpStatus.UNSUPPORTED_MEDIA_TYPE).body(body);
    }

    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public ResponseEntity<ApiErrorResponse> handleMethodNotSupported(HttpRequestMethodNotSupportedException ex, HttpServletRequest request) {
        String requestId = obterOuGerarRequestId(request);
        ApiErrorResponse body = ApiErrorResponse.of(
            "METODO_NAO_SUPORTADO",
            "Método HTTP não suportado para esta rota.",
            requestId,
            List.of()
        );
        return ResponseEntity.status(HttpStatus.METHOD_NOT_ALLOWED).body(body);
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
