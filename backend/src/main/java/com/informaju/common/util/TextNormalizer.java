package com.informaju.common.util;

import java.text.Normalizer;
import java.util.regex.Pattern;

/**
 * Utilitário de normalização de termos de busca e texto conforme CT-01 e ADR-021.
 * Remove acentos, caracteres diacríticos e espaços excedentes.
 */
public final class TextNormalizer {

    private static final Pattern DIACRITICS_PATTERN = Pattern.compile("\\p{InCombiningDiacriticalMarks}+");

    private TextNormalizer() {
        // Construtor privado para utilitário estático
    }

    public static String normalize(String input) {
        if (input == null || input.isBlank()) {
            return "";
        }
        String trimmed = input.strip();
        String decomposed = Normalizer.normalize(trimmed, Normalizer.Form.NFD);
        return DIACRITICS_PATTERN.matcher(decomposed).replaceAll("").toLowerCase();
    }
}
