package com.informaju.catalogo.service;

import java.net.URI;
import java.net.URISyntaxException;

/**
 * Validador estrito para URLs de fontes oficiais e itens publicados (ADR-021).
 */
public final class UrlOficialValidador {

    private UrlOficialValidador() {}

    /**
     * Valida se a URL fornecida é um endereço web seguro e válido.
     * Requer esquema HTTP ou HTTPS, host não nulo e ausência de credenciais (userInfo).
     *
     * @param url URL candidata a validação
     * @return a URL aparada e validada, ou null caso inválida
     */
    public static String validarOuNulo(String url) {
        if (url == null || url.isBlank()) {
            return null;
        }

        String urlAparada = url.trim();

        try {
            URI uri = new URI(urlAparada);

            String scheme = uri.getScheme();
            if (scheme == null) {
                return null;
            }
            String schemeLower = scheme.toLowerCase();
            if (!"http".equals(schemeLower) && !"https".equals(schemeLower)) {
                return null;
            }

            if (uri.getUserInfo() != null && !uri.getUserInfo().isBlank()) {
                return null;
            }

            String host = uri.getHost();
            if (host == null || host.isBlank()) {
                return null;
            }

            return urlAparada;
        } catch (URISyntaxException e) {
            return null;
        }
    }
}
