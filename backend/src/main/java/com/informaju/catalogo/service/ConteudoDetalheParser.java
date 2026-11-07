package com.informaju.catalogo.service;

import com.fasterxml.jackson.core.JacksonException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.dto.BlocoPublicadoDto;
import com.informaju.catalogo.dto.ReferenciaPublicaDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.util.Collections;
import java.util.List;

/**
 * Utilitário para deserialização segura do payload JSON de referências e blocos de detalhes do serviço.
 */
@Component
public class ConteudoDetalheParser {

    private static final Logger log = LoggerFactory.getLogger(ConteudoDetalheParser.class);

    private final ObjectMapper objectMapper;

    public ConteudoDetalheParser(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public record ConteudoDetalhes(
        List<ReferenciaPublicaDto> referencias,
        List<BlocoPublicadoDto> blocos
    ) {}

    public ConteudoDetalhes parse(String conteudoJson) {
        if (conteudoJson == null || conteudoJson.isBlank()) {
            return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
        }

        try {
            ConteudoDetalhes deserializado = objectMapper.readValue(conteudoJson, ConteudoDetalhes.class);
            List<ReferenciaPublicaDto> referencias = deserializado.referencias() != null
                ? deserializado.referencias()
                : Collections.emptyList();
            List<BlocoPublicadoDto> blocos = deserializado.blocos() != null
                ? deserializado.blocos()
                : Collections.emptyList();
            return new ConteudoDetalhes(referencias, blocos);
        } catch (JacksonException e) {
            // Em caso de falha de deserialização de JSON, preserva resiliência sem mascarar outros erros de runtime
            log.error("Erro ao processar JSON de detalhes do serviço. Payload malformado no banco.", e);
            return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
        }
    }
}
