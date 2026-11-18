package com.informaju.catalogo.service;

import com.informaju.catalogo.domain.EsferaGoverno;
import com.informaju.catalogo.dto.AplicabilidadeDto;
import com.informaju.catalogo.dto.DetalheServicoDto;
import com.informaju.catalogo.dto.OrgaoDto;
import com.informaju.catalogo.dto.ResumoServicoDto;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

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
    @DisplayName("Construtores legados de ResumoServicoDto e DetalheServicoDto devem preencher data e rótulo automaticamente")
    void construtoresLegadosDevemPreencherDataERotulo() {
        OrgaoDto orgao = new OrgaoDto("org-01", "SMS", EsferaGoverno.MUNICIPAL);
        Instant publicadaEm = Instant.parse("2026-10-20T14:00:00Z");

        ResumoServicoDto resumo = new ResumoServicoDto(
            "srv-01", "ver-01", "Serviço", "Explicação", orgao, publicadaEm
        );
        DetalheServicoDto detalhe = new DetalheServicoDto(
            "srv-01", "ver-01", "Serviço", "Explicação completa", orgao,
            new AplicabilidadeDto("Aracaju", "SE", ""), publicadaEm, "Limites", List.of(), List.of()
        );

        assertThat(resumo.dataAtualizacaoFormatada()).isEqualTo("20 de outubro de 2026");
        assertThat(resumo.diasDesdeAtualizacao()).isNotNull();
        assertThat(resumo.rotuloAtualizacao()).isNotBlank();

        assertThat(detalhe.dataAtualizacaoFormatada()).isEqualTo("20 de outubro de 2026");
        assertThat(detalhe.diasDesdeAtualizacao()).isNotNull();
        assertThat(detalhe.rotuloAtualizacao()).isNotBlank();
    }
}
