package com.informaju.catalogo.service;

import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

/**
 * Utilitário responsável pela validação e normalização de termos de busca
 * em estrita conformidade com o Contrato Oficial do Primeiro Corte (ADR-021 e Critério CT-24).
 */
@Component
public class TermoNormalizador {

    private static final int LIMITE_BRUTO_PONTOS_CODIGO = 2048;
    private static final int LIMITE_NORMALIZADO_MAX = 200;

    private static final Pattern PATTERN_MARCAS = Pattern.compile("\\p{M}+");
    private static final Pattern PATTERN_ESPACOS = Pattern.compile("[\\p{javaWhitespace}\\p{Zs}]+");

    /**
     * Valida e normaliza o termo de busca textual.
     *
     * @param termoBruto termo de entrada
     * @return termo normalizado (em minúsculas, sem acentos, com espaços colapsados e trimmed)
     */
    public String normalizar(String termoBruto) {
        if (termoBruto == null) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "TERMO_OBRIGATORIO",
                "Informe ao menos uma palavra ou nome para realizar a pesquisa.",
                List.of(new DetalheErro("termo", "VAZIO"))
            );
        }

        int totalPontosCodigo = termoBruto.codePointCount(0, termoBruto.length());

        // 1. Limite bruto de pontos de código
        if (totalPontosCodigo > LIMITE_BRUTO_PONTOS_CODIGO) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "TERMO_MUITO_LONGO",
                "O termo de busca excede o limite máximo permitido de 2048 caracteres.",
                List.of(new DetalheErro("termo", "MUITO_LONGO"))
            );
        }

        // 2. Validação prévia à normalização (Critério CT-24):
        // Exige ao menos um ponto de código que NÃO pertença à categoria M nem à propriedade White_Space.
        // Impede que marcas isoladas (ex: U+0301 ou U+0345) virem letras no case folding.
        boolean temCaractereSignificativo = false;

        for (int i = 0; i < termoBruto.length(); ) {
            int cp = termoBruto.codePointAt(i);
            int type = Character.getType(cp);
            boolean isMarca = (type == Character.NON_SPACING_MARK ||
                               type == Character.COMBINING_SPACING_MARK ||
                               type == Character.ENCLOSING_MARK);
            boolean isEspaco = Character.isWhitespace(cp) || Character.isSpaceChar(cp);

            // Caracteres das categorias Cc e Cf não permitidos, exceto os que forem White_Space
            if ((type == Character.CONTROL || type == Character.FORMAT) && !isEspaco) {
                throw new ContratoException(
                    HttpStatus.UNPROCESSABLE_ENTITY,
                    "TERMO_INVALIDO",
                    "O termo contém caracteres de controle inválidos.",
                    List.of(new DetalheErro("termo", "INVALIDO"))
                );
            }

            if (!isMarca && !isEspaco) {
                temCaractereSignificativo = true;
            }

            i += Character.charCount(cp);
        }

        if (!temCaractereSignificativo) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "TERMO_OBRIGATORIO",
                "Informe ao menos uma palavra ou nome para realizar a pesquisa.",
                List.of(new DetalheErro("termo", "VAZIO"))
            );
        }

        // 3. Pipeline de normalização aprovado no contrato:
        // NFD -> Case Folding padrão -> NFD novamente -> remoção de marcas M -> colapso de espaços -> trim
        String nfd = Normalizer.normalize(termoBruto, Normalizer.Form.NFD);
        String caseFolded = nfd.toLowerCase(Locale.ROOT);
        String nfd2 = Normalizer.normalize(caseFolded, Normalizer.Form.NFD);
        String semMarcas = PATTERN_MARCAS.matcher(nfd2).replaceAll("");
        String espacosColapsados = PATTERN_ESPACOS.matcher(semMarcas).replaceAll(" ").trim();

        // 4. Validação final pós-normalização
        int tamanhoFinal = espacosColapsados.codePointCount(0, espacosColapsados.length());
        if (tamanhoFinal == 0) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "TERMO_OBRIGATORIO",
                "Informe ao menos uma palavra ou nome para realizar a pesquisa.",
                List.of(new DetalheErro("termo", "VAZIO"))
            );
        }

        if (tamanhoFinal > LIMITE_NORMALIZADO_MAX) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "TERMO_MUITO_LONGO",
                "O termo normalizado excede o limite máximo permitido de 200 caracteres.",
                List.of(new DetalheErro("termo", "MUITO_LONGO"))
            );
        }

        return espacosColapsados;
    }
}
