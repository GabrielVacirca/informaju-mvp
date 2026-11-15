package com.informaju.catalogo.service;

import java.util.regex.Pattern;

/**
 * Validador e formatador defensivo para números de telefone brasileiros com DDD (F09 / CT-O3-03).
 * Suporta telefones fixos (10 dígitos) e móveis (11 dígitos).
 */
public final class TelefoneValidador {

    private static final Pattern DIGITOS = Pattern.compile("\\D");
    private static final Pattern PADRAO_FIXO = Pattern.compile("^[1-9]{2}[2-5][0-9]{7}$");
    private static final Pattern PADRAO_MOVEL = Pattern.compile("^[1-9]{2}9[0-9]{8}$");

    private TelefoneValidador() {}

    /**
     * Remove todos os caracteres que não sejam dígitos numéricos.
     */
    public static String apenasDigitos(String telefone) {
        if (telefone == null) {
            return "";
        }
        return DIGITOS.matcher(telefone).replaceAll("");
    }

    /**
     * Valida se a string fornecida representa um telefone fixo (10 dígitos) ou móvel (11 dígitos)
     * com DDD brasileiro válido (11 a 99).
     */
    public static boolean ehValido(String telefone) {
        String digitos = apenasDigitos(telefone);
        return PADRAO_FIXO.matcher(digitos).matches() || PADRAO_MOVEL.matcher(digitos).matches();
    }

    /**
     * Formata o telefone no padrão canônico:
     * - Fixo: (XX) XXXX-XXXX
     * - Móvel: (XX) 9XXXX-XXXX
     * Se o número for inválido, retorna a string original inalterada.
     */
    public static String formatar(String telefone) {
        String digitos = apenasDigitos(telefone);
        if (PADRAO_FIXO.matcher(digitos).matches()) {
            return String.format("(%s) %s-%s",
                digitos.substring(0, 2),
                digitos.substring(2, 6),
                digitos.substring(6, 10));
        }
        if (PADRAO_MOVEL.matcher(digitos).matches()) {
            return String.format("(%s) %s-%s",
                digitos.substring(0, 2),
                digitos.substring(2, 7),
                digitos.substring(7, 11));
        }
        return telefone;
    }

    /**
     * Retorna o número formatado caso válido; se nulo ou inválido, retorna o valor original sem exceções.
     */
    public static String formatarOuMesmo(String telefone) {
        if (telefone == null) {
            return null;
        }
        if (ehValido(telefone)) {
            return formatar(telefone);
        }
        return telefone;
    }

    /**
     * Gera a URI segura de chamada no formato "tel:+55XXXXXXXXXXX" contendo apenas dígitos.
     * Retorna null se o telefone não for válido ou for nulo.
     */
    public static String gerarUriTel(String telefone) {
        if (!ehValido(telefone)) {
            return null;
        }
        String digitos = apenasDigitos(telefone);
        return "tel:+55" + digitos;
    }
}
