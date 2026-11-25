package com.informaju.catalogo.controller;

import com.informaju.catalogo.dto.BuscaServicosResponse;
import com.informaju.catalogo.dto.DetalheServicoResponse;
import com.informaju.catalogo.dto.NecessidadeBuscaRequest;
import com.informaju.catalogo.dto.NecessidadeBuscaResponse;
import com.informaju.catalogo.dto.OrientacaoLinguagemSimplesResponse;
import com.informaju.catalogo.service.DescobertaNecessidadeService;
import com.informaju.catalogo.service.OrientacaoLinguagemSimplesService;
import com.informaju.catalogo.service.ServicoService;
import com.informaju.common.api.ApiResponse;
import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import com.informaju.common.filter.RequestTraceFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

/**
 * Controller REST público para busca, consulta e descoberta por necessidade no catálogo de serviços (ADR-021 / Onda 4).
 */
@RestController
@RequestMapping("/api/v1/servicos")
public class ServicoController {

    private static final Set<String> PARAMETROS_PERMITIDOS_BUSCA = Set.of("termo", "categoria", "pagina", "tamanhoPagina");

    private final ServicoService servicoService;
    private final DescobertaNecessidadeService descobertaNecessidadeService;
    private final OrientacaoLinguagemSimplesService orientacaoLinguagemSimplesService;

    public ServicoController(
        ServicoService servicoService,
        DescobertaNecessidadeService descobertaNecessidadeService,
        OrientacaoLinguagemSimplesService orientacaoLinguagemSimplesService
    ) {
        this.servicoService = Objects.requireNonNull(servicoService, "servicoService é obrigatório");
        this.descobertaNecessidadeService = Objects.requireNonNull(descobertaNecessidadeService, "descobertaNecessidadeService é obrigatório");
        this.orientacaoLinguagemSimplesService = Objects.requireNonNull(orientacaoLinguagemSimplesService, "orientacaoLinguagemSimplesService é obrigatório");
    }

    /**
     * Endpoint público de busca de serviços: GET /api/v1/servicos
     */
    @GetMapping
    public ResponseEntity<BuscaServicosResponse> buscarServicos(
        @RequestParam(name = "termo", required = false) String termo,
        @RequestParam(name = "categoria", required = false) String categoria,
        @RequestParam(name = "pagina", required = false, defaultValue = "1") Integer pagina,
        @RequestParam(name = "tamanhoPagina", required = false, defaultValue = "20") Integer tamanhoPagina,
        HttpServletRequest request
    ) {
        validarParametrosPermitidos(request, PARAMETROS_PERMITIDOS_BUSCA);

        boolean semCategoria = categoria == null || categoria.isBlank();
        if (semCategoria && termo == null) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "TERMO_OBRIGATORIO",
                "Informe ao menos uma palavra ou nome para realizar a pesquisa.",
                List.of(new DetalheErro("termo", "VAZIO"))
            );
        }

        String requestId = resolverRequestId(request);
        BuscaServicosResponse response = servicoService.buscarServicos(termo, categoria, pagina, tamanhoPagina, requestId);

        return responderSemCache(response);
    }

    /**
     * Endpoint público de descoberta por necessidade com IA e fallback resiliente (Onda 4 MVP-11):
     * POST /api/v1/servicos/busca-necessidade
     */
    @PostMapping("/busca-necessidade")
    public ResponseEntity<ApiResponse<NecessidadeBuscaResponse>> buscarPorNecessidade(
        @Valid @RequestBody(required = false) NecessidadeBuscaRequest request
    ) {
        if (request == null || request.obterTextoNormalizado() == null || request.obterTextoNormalizado().isBlank()) {
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "REQUISICAO_INVALIDA",
                "Informe ao menos uma palavra ou relato da sua necessidade para realizar a busca.",
                List.of(new DetalheErro("descricaoNecessidade", "VAZIO"))
            );
        }

        NecessidadeBuscaResponse response = descobertaNecessidadeService.descobrir(request);
        return responderSemCache(ApiResponse.ok(response));
    }

    /**
     * Endpoint público de detalhes do serviço: GET /api/v1/servicos/{servicoId}
     */
    @GetMapping("/{servicoId}")
    public ResponseEntity<DetalheServicoResponse> buscarDetalhePorId(
        @PathVariable("servicoId") String servicoId,
        HttpServletRequest request
    ) {
        validarSemParametrosQuery(request);

        String requestId = resolverRequestId(request);
        DetalheServicoResponse response = servicoService.buscarDetalhePorId(servicoId, requestId);

        return responderSemCache(response);
    }

    /**
     * Endpoint público de orientação em linguagem simples com IA e fallback estruturado (Onda 5 MVP-12):
     * POST /api/v1/servicos/{servicoId}/linguagem-simples
     */
    @PostMapping("/{servicoId}/linguagem-simples")
    public ResponseEntity<ApiResponse<OrientacaoLinguagemSimplesResponse>> gerarOrientacaoLinguagemSimples(
        @PathVariable("servicoId") String servicoId,
        HttpServletRequest request
    ) {
        validarSemParametrosQuery(request);

        OrientacaoLinguagemSimplesResponse response = orientacaoLinguagemSimplesService.gerarOrientacao(servicoId);
        return responderSemCache(ApiResponse.ok(response));
    }

    private void validarParametrosPermitidos(HttpServletRequest request, Set<String> permitidos) {
        if (request != null && request.getParameterMap() != null) {
            for (String paramName : request.getParameterMap().keySet()) {
                if (!permitidos.contains(paramName)) {
                    throw new ContratoException(
                        HttpStatus.BAD_REQUEST,
                        "PARAMETRO_DESCONHECIDO",
                        "Parâmetro não reconhecido na requisição pública: " + paramName,
                        List.of(new DetalheErro(paramName, "DESCONHECIDO"))
                    );
                }
            }
        }
    }

    private void validarSemParametrosQuery(HttpServletRequest request) {
        if (request != null && request.getParameterMap() != null && !request.getParameterMap().isEmpty()) {
            String paramDesconhecido = request.getParameterMap().keySet().iterator().next();
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "PARAMETRO_DESCONHECIDO",
                "A rota de detalhes não aceita parâmetros de query: " + paramDesconhecido,
                List.of(new DetalheErro(paramDesconhecido, "DESCONHECIDO"))
            );
        }
    }

    private String resolverRequestId(HttpServletRequest request) {
        if (request != null) {
            Object reqIdAttr = request.getAttribute(RequestTraceFilter.REQUEST_ID_ATTR);
            if (reqIdAttr instanceof String reqIdStr && !reqIdStr.isBlank()) {
                return reqIdStr;
            }
            String headerId = request.getHeader(RequestTraceFilter.REQUEST_ID_HEADER);
            if (headerId != null && !headerId.isBlank()) {
                return headerId.trim();
            }
        }
        return "req-" + UUID.randomUUID().toString().substring(0, 8);
    }

    private <T> ResponseEntity<T> responderSemCache(T body) {
        return ResponseEntity.ok()
            .header(HttpHeaders.CACHE_CONTROL, "no-store")
            .body(body);
    }
}
