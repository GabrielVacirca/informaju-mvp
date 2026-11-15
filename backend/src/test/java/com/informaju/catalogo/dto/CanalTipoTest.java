package com.informaju.catalogo.dto;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class CanalTipoTest {

    @Test
    @DisplayName("deString converte valores válidos ignorando maiúsculas e minúsculas")
    void deveConverterValoresValidos() {
        assertThat(CanalTipo.deString("PRESENCIAL")).isEqualTo(CanalTipo.PRESENCIAL);
        assertThat(CanalTipo.deString("presencial")).isEqualTo(CanalTipo.PRESENCIAL);
        assertThat(CanalTipo.deString("DIGITAL")).isEqualTo(CanalTipo.DIGITAL);
        assertThat(CanalTipo.deString("digital")).isEqualTo(CanalTipo.DIGITAL);
        assertThat(CanalTipo.deString("TELEFONICO")).isEqualTo(CanalTipo.TELEFONICO);
        assertThat(CanalTipo.deString("telefonico")).isEqualTo(CanalTipo.TELEFONICO);
        assertThat(CanalTipo.deString("  TELEFONICO  ")).isEqualTo(CanalTipo.TELEFONICO);
    }

    @ParameterizedTest
    @ValueSource(strings = {"", "   ", "OUTRO", "INVALIDO", "PRESENCIAL_ONLINE", "WHATSAPP"})
    @DisplayName("deString degrada para null sem exceção em caso de valores desconhecidos ou vazios")
    void deveDegradarParaNullEmCasoDeValoresDesconhecidos(String input) {
        assertThat(CanalTipo.deString(input)).isNull();
    }

    @Test
    @DisplayName("deString trata null retornando null sem lançar exceção")
    void deveTratarNullSemExcecao() {
        assertThat(CanalTipo.deString(null)).isNull();
    }

    @Test
    @DisplayName("ItemPublicadoDto construtor de 5 argumentos preserva retrocompatibilidade da Onda 1")
    void devePreservarConstrutorOnda1() {
        ItemPublicadoDto dto = new ItemPublicadoDto("item-1", 1, "Texto", List.of("ref-1"), "https://aracaju.se.gov.br");
        assertThat(dto.itemId()).isEqualTo("item-1");
        assertThat(dto.ordem()).isEqualTo(1);
        assertThat(dto.texto()).isEqualTo("Texto");
        assertThat(dto.referenciaIds()).containsExactly("ref-1");
        assertThat(dto.urlOficial()).isEqualTo("https://aracaju.se.gov.br");
        assertThat(dto.natureza()).isNull();
        assertThat(dto.requerConfirmacaoOficial()).isFalse();
        assertThat(dto.canalTipo()).isNull();
        assertThat(dto.horario()).isNull();
        assertThat(dto.exigeAgendamento()).isNull();
        assertThat(dto.contato()).isNull();
    }

    @Test
    @DisplayName("ItemPublicadoDto construtor de 7 argumentos preserva retrocompatibilidade da Onda 2")
    void devePreservarConstrutorOnda2() {
        ItemPublicadoDto dto = new ItemPublicadoDto(
            "item-2", 2, "Texto 2", List.of("ref-2"), null, NaturezaItemPublicado.OBRIGATORIO, true
        );
        assertThat(dto.itemId()).isEqualTo("item-2");
        assertThat(dto.ordem()).isEqualTo(2);
        assertThat(dto.natureza()).isEqualTo(NaturezaItemPublicado.OBRIGATORIO);
        assertThat(dto.requerConfirmacaoOficial()).isTrue();
        assertThat(dto.canalTipo()).isNull();
        assertThat(dto.horario()).isNull();
        assertThat(dto.exigeAgendamento()).isNull();
        assertThat(dto.contato()).isNull();
    }

    @Test
    @DisplayName("ItemPublicadoDto canônico da Onda 3 aceita e expõe todos os 11 campos")
    void deveSuportarContratoOnda3Completo() {
        ItemPublicadoDto dto = new ItemPublicadoDto(
            "item-atend-01",
            1,
            "CRAS Central",
            List.of("ref-semfas-01"),
            null,
            null,
            false,
            CanalTipo.PRESENCIAL,
            "Segunda a sexta das 07h às 16h",
            false,
            "Rua Central, 123"
        );
        assertThat(dto.canalTipo()).isEqualTo(CanalTipo.PRESENCIAL);
        assertThat(dto.horario()).isEqualTo("Segunda a sexta das 07h às 16h");
        assertThat(dto.exigeAgendamento()).isFalse();
        assertThat(dto.contato()).isEqualTo("Rua Central, 123");
    }
}
