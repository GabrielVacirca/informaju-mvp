package com.informaju.catalogo.service;

import com.informaju.catalogo.service.DataAtualizacaoHelper.MetadadosAtualizacao;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;

class DataAtualizacaoHelperTest {

    @Test
    @DisplayName("Deve formatar Instant de publicação por extenso em português claro")
    void deveFormatarDataPorExtenso() {
        Instant instant = Instant.parse("2026-10-20T14:00:00Z");

        String formatada = DataAtualizacaoHelper.formatar(instant);

        assertThat(formatada).isEqualTo("20 de outubro de 2026");
    }

    @Test
    @DisplayName("Deve retornar null ao formatar ou calcular dias com Instant nulo")
    void deveTratarNullComSeguranca() {
        assertThat(DataAtualizacaoHelper.formatar(null)).isNull();
        assertThat(DataAtualizacaoHelper.diasDesde(null, LocalDate.of(2026, 11, 17))).isNull();
        assertThat(DataAtualizacaoHelper.rotulo(null)).isNull();
    }

    @Test
    @DisplayName("Deve calcular dias desde atualização corretamente")
    void deveCalcularDiasDesdeAtualizacao() {
        Instant instant = Instant.parse("2026-10-20T14:00:00Z");
        LocalDate hoje = LocalDate.of(2026, 11, 17);

        Long dias = DataAtualizacaoHelper.diasDesde(instant, hoje);

        assertThat(dias).isEqualTo(28L);
    }

    @Test
    @DisplayName("Deve classificar rótulo como 'Atualizado recentemente' para até 90 dias")
    void deveClassificarRotuloRecenteAte90Dias() {
        assertThat(DataAtualizacaoHelper.rotulo(0L)).isEqualTo("Atualizado recentemente");
        assertThat(DataAtualizacaoHelper.rotulo(28L)).isEqualTo("Atualizado recentemente");
        assertThat(DataAtualizacaoHelper.rotulo(90L)).isEqualTo("Atualizado recentemente");
    }

    @Test
    @DisplayName("Deve classificar rótulo como 'Informação verificada' entre 91 e 180 dias")
    void deveClassificarRotuloInformacaoVerificadaEntre91E180Dias() {
        assertThat(DataAtualizacaoHelper.rotulo(91L)).isEqualTo("Informação verificada");
        assertThat(DataAtualizacaoHelper.rotulo(180L)).isEqualTo("Informação verificada");
    }

    @Test
    @DisplayName("Deve classificar rótulo como 'Recomendamos confirmar com o órgão' acima de 180 dias")
    void deveClassificarRotuloConfirmarComOrgaoAcimaDe180Dias() {
        assertThat(DataAtualizacaoHelper.rotulo(181L)).isEqualTo("Recomendamos confirmar com o órgão");
        assertThat(DataAtualizacaoHelper.rotulo(365L)).isEqualTo("Recomendamos confirmar com o órgão");
    }

    @Test
    @DisplayName("calcular deve retornar todos os metadados consistentes para data válida e campos nulos para entrada nula")
    void calcularDeveRetornarMetadadosCompletosETratarNulo() {
        Instant publicadaEm = Instant.parse("2026-10-20T14:00:00Z");

        MetadadosAtualizacao metadados = DataAtualizacaoHelper.calcular(publicadaEm);

        assertThat(metadados.dataAtualizacaoFormatada()).isEqualTo("20 de outubro de 2026");
        assertThat(metadados.diasDesdeAtualizacao()).isNotNull().isGreaterThanOrEqualTo(0L);
        assertThat(metadados.rotuloAtualizacao()).isNotBlank();

        MetadadosAtualizacao nulo = DataAtualizacaoHelper.calcular(null);
        assertThat(nulo.dataAtualizacaoFormatada()).isNull();
        assertThat(nulo.diasDesdeAtualizacao()).isNull();
        assertThat(nulo.rotuloAtualizacao()).isNull();
    }
}
