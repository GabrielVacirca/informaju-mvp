package com.informaju.catalogo.service;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

import static org.assertj.core.api.Assertions.assertThat;

class UrlOficialValidadorTest {

    @ParameterizedTest
    @ValueSource(strings = {
        "https://www.aracaju.se.gov.br/assistenciasocial",
        "http://aracaju.se.gov.br/servico?id=123&aba=documentos",
        "https://gov.br/pt-br/orgaos/ministerio-do-desenvolvimento-social"
    })
    @DisplayName("URLs oficiais válidas com http/https e host válido são aceitas")
    void deveAceitarUrlsValidas(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isEqualTo(url);
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = { "   ", "\t\n" })
    @DisplayName("URLs nulas ou em branco retornam null")
    void deveRetornarNullParaUrlsNulasOuVazias(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "javascript:alert(1)",
        "data:text/html,<html>malicioso</html>",
        "file:///etc/passwd",
        "ftp://servidor.gov.br/arquivo.pdf",
        "intent://scan/#Intent;scheme=zxing;package=com.google.zxing.client.android;end"
    })
    @DisplayName("URLs com esquemas executáveis ou não-HTTP retornam null")
    void deveRejeitarEsquemasNaoHttp(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "https://usuario:senha@aracaju.se.gov.br/admin",
        "http://admin:secret@portal.gov.br",
        "https://token@servicos.se.gov.br"
    })
    @DisplayName("URLs com userInfo/credenciais embutidas retornam null")
    void deveRejeitarUrlsComUserInfo(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "http://",
        "https://",
        "https:///caminho-sem-host",
        "http://?query=1"
    })
    @DisplayName("URLs sem host válido retornam null")
    void deveRejeitarUrlsSemHost(String url) {
        assertThat(UrlOficialValidador.validarOuNulo(url)).isNull();
    }

    @Test
    @DisplayName("URLs com espaços no início ou fim são devidamente trimadas")
    void deveApararUrlsComEspacosNasExtremidades() {
        String url = "  https://www.aracaju.se.gov.br/assistenciasocial  ";
        assertThat(UrlOficialValidador.validarOuNulo(url)).isEqualTo("https://www.aracaju.se.gov.br/assistenciasocial");
    }
}
