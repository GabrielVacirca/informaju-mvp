package com.informaju.catalogo.service;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.assertj.core.api.Assertions.assertThat;

class TelefoneValidadorTest {

    @Test
    @DisplayName("Telefone fixo com DDD válido é aceito, formatado e gera URI tel: correta")
    void deveValidarTelefoneFixoValidoComDdd() {
        String raw = "7931791450";
        assertThat(TelefoneValidador.ehValido(raw)).isTrue();
        assertThat(TelefoneValidador.formatar(raw)).isEqualTo("(79) 3179-1450");
        assertThat(TelefoneValidador.formatarOuMesmo(raw)).isEqualTo("(79) 3179-1450");
        assertThat(TelefoneValidador.gerarUriTel(raw)).isEqualTo("tel:+557931791450");
    }

    @Test
    @DisplayName("Telefone móvel com DDD válido (9 dígitos) é aceito, formatado e gera URI tel: correta")
    void deveValidarTelefoneMovelValidoComDdd() {
        String raw = "79998765432";
        assertThat(TelefoneValidador.ehValido(raw)).isTrue();
        assertThat(TelefoneValidador.formatar(raw)).isEqualTo("(79) 99876-5432");
        assertThat(TelefoneValidador.formatarOuMesmo(raw)).isEqualTo("(79) 99876-5432");
        assertThat(TelefoneValidador.gerarUriTel(raw)).isEqualTo("tel:+5579998765432");
    }

    @Test
    @DisplayName("Telefone com pontuação existente é sanitizado e aceito com formatação canônica")
    void deveSanitizarEPreservarTelefoneComPontuacao() {
        String formatadoFixo = "(79) 3179-1450";
        assertThat(TelefoneValidador.ehValido(formatadoFixo)).isTrue();
        assertThat(TelefoneValidador.formatar(formatadoFixo)).isEqualTo("(79) 3179-1450");
        assertThat(TelefoneValidador.gerarUriTel(formatadoFixo)).isEqualTo("tel:+557931791450");

        String formatadoMovel = "(79) 99876-5432";
        assertThat(TelefoneValidador.ehValido(formatadoMovel)).isTrue();
        assertThat(TelefoneValidador.formatar(formatadoMovel)).isEqualTo("(79) 99876-5432");
        assertThat(TelefoneValidador.gerarUriTel(formatadoMovel)).isEqualTo("tel:+5579998765432");
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "", "   ", "79", "31791450", "998765432", // sem DDD
        "0831791450", "0031791450", // DDD inválido começando em 0
        "7931791450999", // dígitos demais
        "abc", "telefone", "79-fixo-aju"
    })
    @DisplayName("Números malformados ou incompletos são rejeitados")
    void deveRejeitarNumerosInvalidos(String input) {
        assertThat(TelefoneValidador.ehValido(input)).isFalse();
        assertThat(TelefoneValidador.gerarUriTel(input)).isNull();
    }

    @Test
    @DisplayName("Tentativa de injeção de script ou protocolo não gera URI de chamada")
    void deveProtegerContraInjecaoDeProtocoloOuScript() {
        String injecaoJs = "javascript:alert(1)";
        assertThat(TelefoneValidador.ehValido(injecaoJs)).isFalse();
        assertThat(TelefoneValidador.gerarUriTel(injecaoJs)).isNull();
        assertThat(TelefoneValidador.formatarOuMesmo(injecaoJs)).isEqualTo(injecaoJs);

        String injecaoTel = "tel:190;postd=123";
        assertThat(TelefoneValidador.ehValido(injecaoTel)).isFalse();
        assertThat(TelefoneValidador.gerarUriTel(injecaoTel)).isNull();
    }

    @Test
    @DisplayName("Valor nulo é tratado de forma defensiva")
    void deveTratarNuloDefensivamente() {
        assertThat(TelefoneValidador.ehValido(null)).isFalse();
        assertThat(TelefoneValidador.apenasDigitos(null)).isEmpty();
        assertThat(TelefoneValidador.gerarUriTel(null)).isNull();
        assertThat(TelefoneValidador.formatarOuMesmo(null)).isNull();
    }
}
