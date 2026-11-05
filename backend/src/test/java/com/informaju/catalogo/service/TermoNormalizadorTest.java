package com.informaju.catalogo.service;

import com.informaju.common.exception.ContratoException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.http.HttpStatus;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class TermoNormalizadorTest {

    private final TermoNormalizador normalizador = new TermoNormalizador();

    @Test
    @DisplayName("Normaliza termo simples para minúsculas sem acentos")
    void deveNormalizarTermoSimples() {
        assertEquals("cras", normalizador.normalizar("CRAS"));
        assertEquals("assistencia social", normalizador.normalizar("Assistência Social"));
        assertEquals("saude", normalizador.normalizar("Saúde"));
    }

    @Test
    @DisplayName("Colapsa múltiplos espaços contíguos e remove espaços nas pontas")
    void deveColapsarEspacos() {
        assertEquals("cesta basica", normalizador.normalizar("   Cesta    Básica   "));
        assertEquals("atendimento no cras", normalizador.normalizar("Atendimento\t\n  no   CRAS"));
    }

    @Test
    @DisplayName("Garante equivalência canônica entre é (U+00E9) e e + U+0301")
    void deveGarantirEquivalenciaCanonica() {
        String composto = "\u00E9"; // 'é' em forma composta NFC
        String decomposto = "e\u0301"; // 'e' + U+0301 NFD

        assertEquals("e", normalizador.normalizar(composto));
        assertEquals("e", normalizador.normalizar(decomposto));
        assertEquals(normalizador.normalizar(composto), normalizador.normalizar(decomposto));
    }

    @ParameterizedTest
    @ValueSource(strings = {"", "   ", "\t\t", "\n\r "})
    @DisplayName("Lança 422 TERMO_OBRIGATORIO para entradas nulas ou compostas apenas por espaços")
    void deveRejeitarTermoVazioOuSomenteEspacos(String entrada) {
        ContratoException ex = assertThrows(ContratoException.class, () -> normalizador.normalizar(entrada));
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex.getStatus());
        assertEquals("TERMO_OBRIGATORIO", ex.getCode());
    }

    @Test
    @DisplayName("Lança 422 TERMO_OBRIGATORIO para termo nulo")
    void deveRejeitarTermoNulo() {
        ContratoException ex = assertThrows(ContratoException.class, () -> normalizador.normalizar(null));
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex.getStatus());
        assertEquals("TERMO_OBRIGATORIO", ex.getCode());
    }

    @Test
    @DisplayName("CT-24: Rejeita marcas isoladas (U+0301 e U+0345) antes de case folding com 422 TERMO_OBRIGATORIO")
    void deveRejeitarMarcasIsoladasSemConverterEmLetra() {
        // U+0301 é acento agudo combinante (Mn)
        ContratoException ex1 = assertThrows(ContratoException.class, () -> normalizador.normalizar("\u0301"));
        assertEquals("TERMO_OBRIGATORIO", ex1.getCode());

        // U+0345 é ypogegrammeni (Mn) que no case folding comum vira U+03B9 (Ll). Deve ser rejeitado antes!
        ContratoException ex2 = assertThrows(ContratoException.class, () -> normalizador.normalizar("\u0345"));
        assertEquals("TERMO_OBRIGATORIO", ex2.getCode());

        // Combinação de marcas e espaços
        ContratoException ex3 = assertThrows(ContratoException.class, () -> normalizador.normalizar("  \u0301  \u0345  "));
        assertEquals("TERMO_OBRIGATORIO", ex3.getCode());
    }

    @Test
    @DisplayName("Lança 422 TERMO_INVALIDO para caracteres de controle vedados (Cc/Cf que não são White_Space)")
    void deveRejeitarCaracteresDeControleVedados() {
        // \u0000 (NUL - Cc)
        ContratoException ex1 = assertThrows(ContratoException.class, () -> normalizador.normalizar("cras\u0000"));
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex1.getStatus());
        assertEquals("TERMO_INVALIDO", ex1.getCode());

        // \u200E (Left-to-Right Mark - Cf)
        ContratoException ex2 = assertThrows(ContratoException.class, () -> normalizador.normalizar("cras\u200E"));
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex2.getStatus());
        assertEquals("TERMO_INVALIDO", ex2.getCode());
    }

    @Test
    @DisplayName("Lança 422 TERMO_MUITO_LONGO para entrada bruta com mais de 2048 pontos de código")
    void deveRejeitarEntradaBrutaAcimaDe2048() {
        String textoLongo = "a".repeat(2049);
        ContratoException ex = assertThrows(ContratoException.class, () -> normalizador.normalizar(textoLongo));
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex.getStatus());
        assertEquals("TERMO_MUITO_LONGO", ex.getCode());
    }

    @Test
    @DisplayName("Lança 422 TERMO_MUITO_LONGO para termo que após normalização excede 200 pontos de código")
    void deveRejeitarTermoNormalizadoAcimaDe200() {
        String texto201 = "a".repeat(201);
        ContratoException ex = assertThrows(ContratoException.class, () -> normalizador.normalizar(texto201));
        assertEquals(HttpStatus.UNPROCESSABLE_ENTITY, ex.getStatus());
        assertEquals("TERMO_MUITO_LONGO", ex.getCode());
    }
}

