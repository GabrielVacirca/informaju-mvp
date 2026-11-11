package com.informaju.common.filter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.slf4j.MDC;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import java.io.IOException;

import static org.assertj.core.api.Assertions.assertThat;

class RequestTraceFilterTest {

    private final RequestTraceFilter filter = new RequestTraceFilter();

    @Test
    @DisplayName("Quando X-Request-Id é fornecido, ele é propagado para o atributo, header e MDC, e limpo no final")
    void devePropagarHeaderRequestIdExistenteELimparMdc() throws ServletException, IOException {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.addHeader("X-Request-Id", "req-meu-id-123");
        MockHttpServletResponse response = new MockHttpServletResponse();

        final String[] mdcCapture = new String[1];

        FilterChain chain = (req, res) -> {
            mdcCapture[0] = MDC.get("requestId");
            assertThat(req.getAttribute("requestId")).isEqualTo("req-meu-id-123");
        };

        filter.doFilter(request, response, chain);

        assertThat(mdcCapture[0]).isEqualTo("req-meu-id-123");
        assertThat(response.getHeader("X-Request-Id")).isEqualTo("req-meu-id-123");
        assertThat(MDC.get("requestId")).isNull();
    }

    @Test
    @DisplayName("Quando X-Request-Id não é fornecido, um novo req-xxxx é gerado e propagado")
    void deveGerarNovoRequestIdQuandoAusente() throws ServletException, IOException {
        MockHttpServletRequest request = new MockHttpServletRequest();
        MockHttpServletResponse response = new MockHttpServletResponse();

        final String[] attrCapture = new String[1];
        final String[] mdcCapture = new String[1];

        FilterChain chain = (req, res) -> {
            attrCapture[0] = (String) req.getAttribute("requestId");
            mdcCapture[0] = MDC.get("requestId");
        };

        filter.doFilter(request, response, chain);

        assertThat(attrCapture[0]).isNotNull().startsWith("req-");
        assertThat(mdcCapture[0]).isEqualTo(attrCapture[0]);
        assertThat(response.getHeader("X-Request-Id")).isEqualTo(attrCapture[0]);
        assertThat(MDC.get("requestId")).isNull();
    }

    @Test
    @DisplayName("MDC é limpo mesmo quando a requisição lança exceção")
    void deveLimparMdcMesmoComExcecaoNaCadeia() {
        MockHttpServletRequest request = new MockHttpServletRequest();
        MockHttpServletResponse response = new MockHttpServletResponse();

        FilterChain chain = (req, res) -> {
            throw new RuntimeException("Falha simulada");
        };

        try {
            filter.doFilter(request, response, chain);
        } catch (Exception ignored) {}

        assertThat(MDC.get("requestId")).isNull();
    }
}
