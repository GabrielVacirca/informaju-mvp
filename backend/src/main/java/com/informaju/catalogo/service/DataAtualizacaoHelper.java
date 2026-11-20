package com.informaju.catalogo.service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.Locale;

/**
 * Utilitário para formatação em linguagem simples e classificação de frescor temporal (MVP-09).
 */
public final class DataAtualizacaoHelper {

    private static final ZoneId ZONA_ARACAJU = ZoneId.of("America/Maceio");
    private static final Locale LOCALE_PT_BR = Locale.of("pt", "BR");
    private static final DateTimeFormatter FORMATADOR_EXTENSO =
        DateTimeFormatter.ofPattern("d 'de' MMMM 'de' yyyy", LOCALE_PT_BR);

    private DataAtualizacaoHelper() {
    }

    /**
     * Formata o instante de publicação por extenso em português claro (ex: "20 de outubro de 2026").
     */
    public static String formatar(Instant publicadaEm) {
        if (publicadaEm == null) {
            return null;
        }
        return publicadaEm.atZone(ZONA_ARACAJU).toLocalDate().format(FORMATADOR_EXTENSO);
    }

    /**
     * Calcula a quantidade de dias corridos desde a data de publicação até a data de referência.
     */
    public static Long diasDesde(Instant publicadaEm, LocalDate dataReferencia) {
        if (publicadaEm == null || dataReferencia == null) {
            return null;
        }
        LocalDate dataPublicacao = publicadaEm.atZone(ZONA_ARACAJU).toLocalDate();
        long dias = ChronoUnit.DAYS.between(dataPublicacao, dataReferencia);
        return Math.max(0L, dias);
    }

    /**
     * Classifica o frescor temporal da informação conforme o contrato da Onda 4 (MVP-09):
     * - <= 90 dias: "Atualizado recentemente"
     * - 91 a 180 dias: "Informação verificada"
     * - > 180 dias: "Recomendamos confirmar com o órgão"
     */
    public static String rotulo(Long diasDesdeAtualizacao) {
        if (diasDesdeAtualizacao == null) {
            return null;
        }
        if (diasDesdeAtualizacao <= 90) {
            return "Atualizado recentemente";
        }
        if (diasDesdeAtualizacao <= 180) {
            return "Informação verificada";
        }
        return "Recomendamos confirmar com o órgão";
    }

    /**
     * Calcula todos os metadados temporais em uma única leitura do relógio local de Aracaju.
     */
    public static MetadadosAtualizacao calcular(Instant publicadaEm) {
        if (publicadaEm == null) {
            return new MetadadosAtualizacao(null, null, null);
        }
        LocalDate hoje = LocalDate.now(ZONA_ARACAJU);
        Long dias = diasDesde(publicadaEm, hoje);
        return new MetadadosAtualizacao(formatar(publicadaEm), dias, rotulo(dias));
    }

    public record MetadadosAtualizacao(
        String dataAtualizacaoFormatada,
        Long diasDesdeAtualizacao,
        String rotuloAtualizacao
    ) {}
}
