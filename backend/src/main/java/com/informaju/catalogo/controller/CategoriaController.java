package com.informaju.catalogo.controller;

import com.informaju.catalogo.dto.ListaCategoriasResponse;
import com.informaju.catalogo.service.ServicoService;
import com.informaju.common.api.ApiResponse;
import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Objects;

/**
 * Controller REST público para listagem de categorias de serviços públicos (Onda 5 MVP-13).
 */
@RestController
@RequestMapping("/api/v1/categorias")
public class CategoriaController {

    private final ServicoService servicoService;

    public CategoriaController(ServicoService servicoService) {
        this.servicoService = Objects.requireNonNull(servicoService, "servicoService é obrigatório");
    }

    /**
     * Endpoint público de listagem de categorias com serviços publicados: GET /api/v1/categorias
     */
    @GetMapping
    public ResponseEntity<ApiResponse<ListaCategoriasResponse>> listarCategorias(HttpServletRequest request) {
        validarSemParametrosQuery(request);

        ListaCategoriasResponse response = servicoService.listarCategorias();
        return ResponseEntity.ok()
            .header(HttpHeaders.CACHE_CONTROL, "no-store")
            .body(ApiResponse.ok(response));
    }

    private void validarSemParametrosQuery(HttpServletRequest request) {
        if (request != null && request.getParameterMap() != null && !request.getParameterMap().isEmpty()) {
            String paramDesconhecido = request.getParameterMap().keySet().iterator().next();
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "PARAMETRO_DESCONHECIDO",
                "A rota de categorias não aceita parâmetros de query: " + paramDesconhecido,
                List.of(new DetalheErro(paramDesconhecido, "DESCONHECIDO"))
            );
        }
    }
}
