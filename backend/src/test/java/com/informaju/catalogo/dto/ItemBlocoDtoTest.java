package com.informaju.catalogo.dto;

import com.informaju.catalogo.domain.TipoBlocoPublicado;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

class ItemBlocoDtoTest {

    @Test
    @DisplayName("ItemPublicadoDto com 5 argumentos preserva compatibilidade retroativa e defaults")
    void devePreservarCompatibilidadeItemLegado() {
        ItemPublicadoDto item = new ItemPublicadoDto("id-1", 1, "RG", List.of("ref-1"), "https://gov.br");
        assertThat(item.itemId()).isEqualTo("id-1");
        assertThat(item.ordem()).isEqualTo(1);
        assertThat(item.texto()).isEqualTo("RG");
        assertThat(item.referenciaIds()).containsExactly("ref-1");
        assertThat(item.urlOficial()).isEqualTo("https://gov.br");
        assertThat(item.natureza()).isNull();
        assertThat(item.requerConfirmacaoOficial()).isFalse();
    }

    @Test
    @DisplayName("ItemPublicadoDto com 7 argumentos instancia todos os novos campos da Onda 2")
    void deveInstanciarItemOnda2Completo() {
        ItemPublicadoDto item = new ItemPublicadoDto(
            "id-1", 1, "Certidão", List.of("ref-1"), "https://gov.br",
            NaturezaItemPublicado.OBRIGATORIO, true
        );
        assertThat(item.natureza()).isEqualTo(NaturezaItemPublicado.OBRIGATORIO);
        assertThat(item.requerConfirmacaoOficial()).isTrue();
    }

    @Test
    @DisplayName("BlocoPublicadoDto com 2 argumentos infere situacao COM_ITENS se houver itens")
    void deveInferirSituacaoComItens() {
        ItemPublicadoDto item = new ItemPublicadoDto("id-1", 1, "Doc", List.of(), null);
        BlocoPublicadoDto bloco = new BlocoPublicadoDto(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS, List.of(item));
        assertThat(bloco.situacao()).isEqualTo(SituacaoBlocoPublicado.COM_ITENS);
        assertThat(bloco.referenciaIds()).isEmpty();
    }

    @Test
    @DisplayName("BlocoPublicadoDto com 2 argumentos infere situacao SEM_DADOS_CONFIRMADOS se lista vazia")
    void deveInferirSituacaoSemDadosConfirmadosParaListaVazia() {
        BlocoPublicadoDto bloco = new BlocoPublicadoDto(TipoBlocoPublicado.DOCUMENTOS_REQUISITOS, Collections.emptyList());
        assertThat(bloco.situacao()).isEqualTo(SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS);
        assertThat(bloco.referenciaIds()).isEmpty();
    }
}

