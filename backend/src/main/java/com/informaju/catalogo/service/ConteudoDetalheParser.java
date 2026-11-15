package com.informaju.catalogo.service;

import com.fasterxml.jackson.core.JacksonException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.informaju.catalogo.domain.TipoBlocoPublicado;
import com.informaju.catalogo.dto.AvisoFonteDto;
import com.informaju.catalogo.dto.BlocoPublicadoDto;
import com.informaju.catalogo.dto.CanalTipo;
import com.informaju.catalogo.dto.EstadoVerificacaoFonte;
import com.informaju.catalogo.dto.ItemPublicadoDto;
import com.informaju.catalogo.dto.NaturezaItemPublicado;
import com.informaju.catalogo.dto.ReferenciaPublicaDto;
import com.informaju.catalogo.dto.SituacaoBlocoPublicado;
import com.informaju.catalogo.dto.VerificacaoFonteDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Utilitário para deserialização segura e normalização de referências e blocos de detalhes do serviço (ADR-021).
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
            JsonNode root = objectMapper.readTree(conteudoJson);
            if (root == null || !root.isObject()) {
                return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
            }

            List<ReferenciaPublicaDto> referencias = parseReferencias(root.get("referencias"));
            List<BlocoPublicadoDto> blocos = parseBlocos(root.get("blocos"));

            return new ConteudoDetalhes(referencias, blocos);
        } catch (JacksonException e) {
            log.error("Erro ao processar JSON de detalhes do serviço. Payload malformado no banco.", e);
            return new ConteudoDetalhes(Collections.emptyList(), Collections.emptyList());
        }
    }

    private List<ReferenciaPublicaDto> parseReferencias(JsonNode referenciasNode) {
        if (referenciasNode == null || !referenciasNode.isArray()) {
            return Collections.emptyList();
        }

        List<ReferenciaPublicaDto> lista = new ArrayList<>();
        for (JsonNode refNode : referenciasNode) {
            if (refNode == null || !refNode.isObject()) continue;

            String referenciaId = textoOuNull(refNode.get("referenciaId"));
            String fonteId = textoOuNull(refNode.get("fonteId"));
            String nome = textoOuNull(refNode.get("nome"));
            String orgaoNome = textoOuNull(refNode.get("orgaoNome"));
            String rawUrl = textoOuNull(refNode.get("url"));
            String url = UrlOficialValidador.validarOuNulo(rawUrl);
            String trechoOuSecao = textoOuNull(refNode.get("trechoOuSecao"));
            String dataNaFonte = textoOuNull(refNode.get("dataNaFonte"));

            List<String> camposSustentados = listaStrings(refNode.get("camposSustentados"));
            VerificacaoFonteDto verificacao = parseVerificacao(refNode.get("verificacao"));

            lista.add(new ReferenciaPublicaDto(
                referenciaId,
                fonteId,
                nome,
                orgaoNome,
                url,
                trechoOuSecao,
                dataNaFonte,
                camposSustentados,
                verificacao
            ));
        }

        return List.copyOf(lista);
    }

    private VerificacaoFonteDto parseVerificacao(JsonNode node) {
        if (node == null || !node.isObject()) return null;

        String estadoStr = textoOuNull(node.get("estado"));
        EstadoVerificacaoFonte estado = null;
        if (estadoStr != null) {
            try {
                estado = EstadoVerificacaoFonte.valueOf(estadoStr);
            } catch (IllegalArgumentException ignored) {
                // estado desconhecido degrada para null
            }
        }

        Instant tentativaRegistradaEm = parseInstant(node.get("tentativaRegistradaEm"));
        Instant ultimaVerificacaoBemSucedidaEm = parseInstant(node.get("ultimaVerificacaoBemSucedidaEm"));
        AvisoFonteDto aviso = parseAvisoFonte(node.get("aviso"));

        return new VerificacaoFonteDto(estado, tentativaRegistradaEm, ultimaVerificacaoBemSucedidaEm, aviso);
    }

    private Instant parseInstant(JsonNode node) {
        String texto = textoOuNull(node);
        if (texto == null) return null;
        try {
            return Instant.parse(texto);
        } catch (Exception e) {
            return null;
        }
    }

    private AvisoFonteDto parseAvisoFonte(JsonNode node) {
        if (node == null || !node.isObject()) return null;
        String codigo = textoOuNull(node.get("codigo"));
        String fonteId = textoOuNull(node.get("fonteId"));
        String mensagem = textoOuNull(node.get("mensagem"));
        return new AvisoFonteDto(codigo, fonteId, mensagem);
    }

    private List<BlocoPublicadoDto> parseBlocos(JsonNode blocosNode) {
        if (blocosNode == null || !blocosNode.isArray()) {
            return Collections.emptyList();
        }

        List<BlocoPublicadoDto> lista = new ArrayList<>();
        Set<TipoBlocoPublicado> tiposProcessados = new HashSet<>();

        for (JsonNode bNode : blocosNode) {
            if (bNode == null || !bNode.isObject()) continue;

            String tipoStr = textoOuNull(bNode.get("tipo"));
            if (tipoStr == null) continue;

            TipoBlocoPublicado tipo;
            try {
                tipo = TipoBlocoPublicado.valueOf(tipoStr);
            } catch (IllegalArgumentException ignored) {
                continue; // Tipo desconhecido ignora bloco para manter estabilidade
            }

            // Deduplicação: se o tipo já foi processado, ignora blocos repetidos
            if (!tiposProcessados.add(tipo)) {
                continue;
            }

            List<ItemPublicadoDto> itens = parseItens(bNode.get("itens"));

            // Normalização de invariantes situacao x itens
            SituacaoBlocoPublicado situacao;
            if (itens.isEmpty()) {
                situacao = SituacaoBlocoPublicado.SEM_DADOS_CONFIRMADOS;
            } else {
                situacao = SituacaoBlocoPublicado.COM_ITENS;
            }

            List<String> referenciaIds = listaStrings(bNode.get("referenciaIds"));

            lista.add(new BlocoPublicadoDto(tipo, itens, situacao, referenciaIds));
        }

        return List.copyOf(lista);
    }

    private List<ItemPublicadoDto> parseItens(JsonNode itensNode) {
        if (itensNode == null || !itensNode.isArray()) {
            return Collections.emptyList();
        }

        List<ItemPublicadoDto> itens = new ArrayList<>();
        int index = 0;

        for (JsonNode iNode : itensNode) {
            if (iNode == null || !iNode.isObject()) continue;
            index++;

            String itemId = textoOuNull(iNode.get("itemId"));
            int ordem = iNode.has("ordem") && iNode.get("ordem").isInt() ? iNode.get("ordem").asInt() : index;
            if (ordem < 1) {
                ordem = index;
            }

            String texto = textoOuNull(iNode.get("texto"));
            List<String> referenciaIds = listaStrings(iNode.get("referenciaIds"));
            String rawUrl = textoOuNull(iNode.get("urlOficial"));
            String urlOficial = UrlOficialValidador.validarOuNulo(rawUrl);

            // Parse seguro de Natureza
            String naturezaStr = textoOuNull(iNode.get("natureza"));
            NaturezaItemPublicado natureza = null;
            if (naturezaStr != null) {
                try {
                    natureza = NaturezaItemPublicado.valueOf(naturezaStr);
                } catch (IllegalArgumentException ignored) {
                    natureza = null;
                }
            }

            boolean requerConfirmacaoOficial = iNode.has("requerConfirmacaoOficial")
                && iNode.get("requerConfirmacaoOficial").asBoolean(false);

            // Parse seguro de CanalTipo (Onda 3)
            String canalTipoStr = textoOuNull(iNode.get("canalTipo"));
            CanalTipo canalTipo = CanalTipo.deString(canalTipoStr);

            // Horário (Onda 3)
            String horario = textoOuNull(iNode.get("horario"));

            // Exige Agendamento (Onda 3)
            Boolean exigeAgendamento = null;
            if (iNode.has("exigeAgendamento") && !iNode.get("exigeAgendamento").isNull()) {
                if (iNode.get("exigeAgendamento").isBoolean()) {
                    exigeAgendamento = iNode.get("exigeAgendamento").asBoolean();
                }
            }

            // Contato com normalização para canal telefônico (Onda 3)
            String rawContato = textoOuNull(iNode.get("contato"));
            String contato = rawContato;
            if (canalTipo == CanalTipo.TELEFONICO && rawContato != null) {
                contato = TelefoneValidador.formatarOuMesmo(rawContato);
            }

            itens.add(new ItemPublicadoDto(
                itemId,
                ordem,
                texto,
                referenciaIds,
                urlOficial,
                natureza,
                requerConfirmacaoOficial,
                canalTipo,
                horario,
                exigeAgendamento,
                contato
            ));
        }

        return List.copyOf(itens);
    }

    private String textoOuNull(JsonNode node) {
        if (node == null || node.isNull()) return null;
        return node.asText();
    }

    private List<String> listaStrings(JsonNode arrayNode) {
        if (arrayNode == null || !arrayNode.isArray()) return Collections.emptyList();
        List<String> result = new ArrayList<>();
        for (JsonNode n : arrayNode) {
            if (n != null && !n.isNull()) {
                result.add(n.asText());
            }
        }
        return List.copyOf(result);
    }
}
