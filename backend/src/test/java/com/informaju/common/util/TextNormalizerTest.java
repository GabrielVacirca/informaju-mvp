package com.informaju.common.util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class TextNormalizerTest {

    @Test
    @DisplayName("Deve remover acentos e converter para minúsculas conforme CT-01")
    void shouldRemoveAccentsAndLowercase() {
        String input = "Assistência Social - CRAS";
        String normalized = TextNormalizer.normalize(input);
        assertThat(normalized).isEqualTo("assistencia social - cras");
    }

    @Test
    @DisplayName("Deve tratar strings vazias ou nulas com segurança")
    void shouldHandleNullOrBlank() {
        assertThat(TextNormalizer.normalize(null)).isEmpty();
        assertThat(TextNormalizer.normalize("   ")).isEmpty();
    }
}
