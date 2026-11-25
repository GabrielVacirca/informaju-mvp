package com.informaju.catalogo.service;

import com.informaju.catalogo.client.GeminiApiClient;
import com.informaju.catalogo.client.GeminiApiClient.GeminiLinguagemSimples;
import com.informaju.catalogo.client.GeminiApiClient.ServicoDetalhePrompt;
import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.domain.TipoBlocoPublicado;
import com.informaju.catalogo.dto.BlocoPublicadoDto;
import com.informaju.catalogo.dto.FonteOficialSimplesDto;
import com.informaju.catalogo.dto.ItemPublicadoDto;
import com.informaju.catalogo.dto.OrientacaoLinguagemSimplesResponse;
import com.informaju.catalogo.dto.OrigemLinguagemSimples;
import com.informaju.catalogo.dto.ReferenciaPublicaDto;
import com.informaju.catalogo.repository.ServicoRepository;
import com.informaju.catalogo.service.ConteudoDetalheParser.ConteudoDetalhes;
import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Serviço de orquestração para geração de orientação em linguagem simples (Onda 5 MVP-12).
 * Garante contexto fechado no registro oficial publicado, preenchimento exclusivo de fontesOficiais
 * a partir do banco, preservação de limites e alertas ADR-017, sanitização HTML e fallback estruturado determinístico.
 */
@Service
public class OrientacaoLinguagemSimplesService {

    private static final Logger log = LoggerFactory.getLogger(OrientacaoLinguagemSimplesService.class);

    private static final Pattern SERVICO_ID_PATTERN = Pattern.compile("^[a-zA-Z0-9_-]{1,128}$");
    private static final Pattern PATTERN_SCRIPT_STYLE_BLOCO =
        Pattern.compile("<(script|style)\\b[^>]*>.*?</\\1>", Pattern.CASE_INSENSITIVE | Pattern.DOTALL);
    private static final Pattern PATTERN_HTML_TAGS = Pattern.compile("<[^>]*>");

    private static final int MAX_CHARS_RESUMO = 500;
    private static final int MAX_CHARS_ITEM = 300;
    private static final int MAX_ITENS_LISTA = 8;

    private static final String AVISO_TRANSPARENCIA_IA =
        "Esta explicação foi simplificada com apoio de inteligência artificial a partir das informações oficiais cadastradas. "
        + "Ela não substitui a fonte oficial nem garante direito ao serviço.";

    private static final String AVISO_TRANSPARENCIA_FALLBACK =
        "Esta explicação resumida foi montada diretamente a partir das informações oficiais cadastradas no InformAju. "
        + "Ela não substitui o órgão público responsável.";

    private static final String PONTO_ATENCAO_PADRAO =
        "O InformAju não substitui o órgão público responsável; confirme sempre as condições nos canais oficiais.";

    private final GeminiApiClient geminiApiClient;
    private final ServicoRepository servicoRepository;
    private final ConteudoDetalheParser conteudoDetalheParser;

    public OrientacaoLinguagemSimplesService(
        GeminiApiClient geminiApiClient,
        ServicoRepository servicoRepository,
        ConteudoDetalheParser conteudoDetalheParser
    ) {
        this.geminiApiClient = Objects.requireNonNull(geminiApiClient, "geminiApiClient é obrigatório");
        this.servicoRepository = Objects.requireNonNull(servicoRepository, "servicoRepository é obrigatório");
        this.conteudoDetalheParser = Objects.requireNonNull(conteudoDetalheParser, "conteudoDetalheParser é obrigatório");
    }

    /**
     * Gera a orientação em linguagem simples para um serviço publicado.
     * Não utiliza @Transactional no método externo para não reter conexão de banco durante chamada HTTP à IA.
     */
    public OrientacaoLinguagemSimplesResponse gerarOrientacao(String servicoId) {
        if (servicoId == null || !SERVICO_ID_PATTERN.matcher(servicoId).matches()) {
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "REQUISICAO_INVALIDA",
                "O identificador do serviço informado é inválido.",
                List.of(new DetalheErro("servicoId", "ID_INVALIDO"))
            );
        }

        Servico servico = servicoRepository.findById(servicoId)
            .orElseThrow(() -> new ContratoException(
                HttpStatus.NOT_FOUND,
                "SERVICO_NAO_DISPONIVEL",
                "As informações deste serviço não estão disponíveis para consulta no momento."
            ));

        ConteudoDetalhes conteudo = conteudoDetalheParser.parse(servico.getConteudoDetalhesJson());

        List<String> documentosOficiais = extrairTextosDoBloco(conteudo.blocos(), TipoBlocoPublicado.DOCUMENTOS_REQUISITOS);
        List<String> etapasOficiais = extrairTextosDoBloco(conteudo.blocos(), TipoBlocoPublicado.ETAPAS);
        List<String> canaisOficiais = extrairTextosDoBloco(conteudo.blocos(), TipoBlocoPublicado.ATENDIMENTO);
        List<String> avisosFontes = extrairAvisosDeFontes(conteudo.referencias());
        List<FonteOficialSimplesDto> fontesOficiais = mapearFontesOficiaisDoBanco(servico, conteudo.referencias());

        if (geminiApiClient.isConfigurado()) {
            ServicoDetalhePrompt prompt = new ServicoDetalhePrompt(
                servico.getId(),
                servico.getNome(),
                servico.getOrgaoNome(),
                servico.getExplicacaoBreve(),
                servico.getExplicacao(),
                servico.getAplicabilidadeDescricao(),
                servico.getLimitesOrientacao(),
                documentosOficiais,
                etapasOficiais,
                canaisOficiais,
                avisosFontes
            );

            Optional<GeminiLinguagemSimples> respostaIaOpt = geminiApiClient.gerarLinguagemSimples(prompt);
            if (respostaIaOpt.isPresent()) {
                GeminiLinguagemSimples ia = respostaIaOpt.get();
                String resumoLimpo = sanitizarTextoLivre(ia.resumoSimples(), MAX_CHARS_RESUMO);
                String paraQuemLimpo = sanitizarTextoLivre(ia.paraQuemServe(), MAX_CHARS_RESUMO);

                if (!resumoLimpo.isBlank() && !paraQuemLimpo.isBlank()) {
                    List<String> passosLimpos = sanitizarLista(ia.passosPrincipais());
                    if (passosLimpos.isEmpty() && !etapasOficiais.isEmpty()) {
                        passosLimpos = etapasOficiais;
                    }

                    List<String> docsLimpos = sanitizarLista(ia.documentosPrincipais());
                    if (docsLimpos.isEmpty() && !documentosOficiais.isEmpty()) {
                        docsLimpos = documentosOficiais;
                    }

                    List<String> pontosAtencao = consolidarPontosDeAtencao(
                        sanitizarLista(ia.pontosDeAtencao()),
                        servico.getLimitesOrientacao(),
                        avisosFontes
                    );

                    return new OrientacaoLinguagemSimplesResponse(
                        servico.getId(),
                        servico.getNome(),
                        resumoLimpo,
                        paraQuemLimpo,
                        passosLimpos,
                        docsLimpos,
                        pontosAtencao,
                        fontesOficiais,
                        AVISO_TRANSPARENCIA_IA,
                        OrigemLinguagemSimples.GEMINI_AI
                    );
                }
                log.info("Resposta do Gemini para linguagem-simples do serviço '{}' veio com campos essenciais vazios; acionando fallback estruturado.", servicoId);
            }
        }

        return construirFallbackEstruturado(
            servico,
            documentosOficiais,
            etapasOficiais,
            avisosFontes,
            fontesOficiais
        );
    }

    private OrientacaoLinguagemSimplesResponse construirFallbackEstruturado(
        Servico servico,
        List<String> documentosOficiais,
        List<String> etapasOficiais,
        List<String> avisosFontes,
        List<FonteOficialSimplesDto> fontesOficiais
    ) {
        String resumoSimples = servico.getExplicacaoBreve();
        if (resumoSimples == null || resumoSimples.isBlank()) {
            resumoSimples = servico.getExplicacao() != null && !servico.getExplicacao().isBlank()
                ? servico.getExplicacao()
                : servico.getNome();
        }
        resumoSimples = sanitizarTextoLivre(resumoSimples, MAX_CHARS_RESUMO);

        String paraQuemServe = servico.getAplicabilidadeDescricao();
        if (paraQuemServe == null || paraQuemServe.isBlank()) {
            paraQuemServe = "Moradores de Aracaju/SE que atendam aos requisitos do serviço junto ao órgão responsável ("
                + servico.getOrgaoNome() + ").";
        } else {
            paraQuemServe = sanitizarTextoLivre(paraQuemServe, MAX_CHARS_RESUMO);
        }

        List<String> pontosAtencao = consolidarPontosDeAtencao(
            List.of(),
            servico.getLimitesOrientacao(),
            avisosFontes
        );

        return new OrientacaoLinguagemSimplesResponse(
            servico.getId(),
            servico.getNome(),
            resumoSimples,
            paraQuemServe,
            etapasOficiais,
            documentosOficiais,
            pontosAtencao,
            fontesOficiais,
            AVISO_TRANSPARENCIA_FALLBACK,
            OrigemLinguagemSimples.FALLBACK_ESTRUTURADO
        );
    }

    private List<String> extrairTextosDoBloco(List<BlocoPublicadoDto> blocos, TipoBlocoPublicado tipoDesejado) {
        if (blocos == null || blocos.isEmpty()) {
            return List.of();
        }
        List<String> itensTexto = new ArrayList<>();
        for (BlocoPublicadoDto bloco : blocos) {
            if (bloco != null && bloco.tipo() == tipoDesejado && bloco.itens() != null) {
                for (ItemPublicadoDto item : bloco.itens()) {
                    if (item != null && item.texto() != null && !item.texto().isBlank()) {
                        String limpo = sanitizarTextoLivre(item.texto(), MAX_CHARS_ITEM);
                        if (!limpo.isBlank()) {
                            itensTexto.add(limpo);
                            if (itensTexto.size() >= MAX_ITENS_LISTA) {
                                break;
                            }
                        }
                    }
                }
            }
        }
        return List.copyOf(itensTexto);
    }

    private List<String> extrairAvisosDeFontes(List<ReferenciaPublicaDto> referencias) {
        if (referencias == null || referencias.isEmpty()) {
            return List.of();
        }
        Set<String> avisos = new LinkedHashSet<>();
        for (ReferenciaPublicaDto ref : referencias) {
            if (ref != null && ref.verificacao() != null && ref.verificacao().aviso() != null) {
                String msg = ref.verificacao().aviso().mensagem();
                if (msg != null && !msg.isBlank()) {
                    String limpa = sanitizarTextoLivre(msg, MAX_CHARS_ITEM);
                    if (!limpa.isBlank()) {
                        avisos.add(limpa);
                    }
                }
            }
        }
        return List.copyOf(avisos);
    }

    private List<FonteOficialSimplesDto> mapearFontesOficiaisDoBanco(
        Servico servico,
        List<ReferenciaPublicaDto> referencias
    ) {
        if (referencias == null || referencias.isEmpty()) {
            return List.of();
        }
        List<FonteOficialSimplesDto> fontes = new ArrayList<>();
        for (ReferenciaPublicaDto ref : referencias) {
            if (ref == null) {
                continue;
            }
            String refId = ref.referenciaId() != null && !ref.referenciaId().isBlank()
                ? ref.referenciaId()
                : "ref-" + servico.getId();
            String titulo = ref.nome() != null && !ref.nome().isBlank()
                ? ref.nome()
                : servico.getNome();
            String orgaoNome = ref.orgaoNome() != null && !ref.orgaoNome().isBlank()
                ? ref.orgaoNome()
                : servico.getOrgaoNome();
            String urlValida = UrlOficialValidador.validarOuNulo(ref.url());

            fontes.add(new FonteOficialSimplesDto(refId, titulo, orgaoNome, urlValida));
        }
        return List.copyOf(fontes);
    }

    private List<String> consolidarPontosDeAtencao(
        List<String> pontosIa,
        String limitesOrientacao,
        List<String> avisosFontes
    ) {
        Set<String> consolidados = new LinkedHashSet<>();
        if (pontosIa != null) {
            for (String p : pontosIa) {
                if (p != null && !p.isBlank()) {
                    consolidados.add(p);
                }
            }
        }
        if (limitesOrientacao != null && !limitesOrientacao.isBlank()) {
            String limiteLimpo = sanitizarTextoLivre(limitesOrientacao, MAX_CHARS_ITEM);
            if (!limiteLimpo.isBlank()) {
                consolidados.add(limiteLimpo);
            }
        }
        if (avisosFontes != null) {
            for (String aviso : avisosFontes) {
                if (aviso != null && !aviso.isBlank()) {
                    consolidados.add(aviso);
                }
            }
        }
        if (consolidados.isEmpty()) {
            consolidados.add(PONTO_ATENCAO_PADRAO);
        }
        return List.copyOf(consolidados);
    }

    private List<String> sanitizarLista(List<String> entradas) {
        if (entradas == null || entradas.isEmpty()) {
            return List.of();
        }
        List<String> limpos = new ArrayList<>();
        for (String item : entradas) {
            String limpo = sanitizarTextoLivre(item, MAX_CHARS_ITEM);
            if (!limpo.isBlank()) {
                limpos.add(limpo);
                if (limpos.size() >= MAX_ITENS_LISTA) {
                    break;
                }
            }
        }
        return List.copyOf(limpos);
    }

    private String sanitizarTextoLivre(String texto, int maxChars) {
        if (texto == null || texto.isBlank()) {
            return "";
        }
        String semScripts = PATTERN_SCRIPT_STYLE_BLOCO.matcher(texto).replaceAll(" ");
        String semHtml = PATTERN_HTML_TAGS.matcher(semScripts)
            .replaceAll(" ")
            .replace("<", "")
            .replace(">", "")
            .replaceAll("\\s+", " ")
            .replaceAll("\\s+([.,;:!?])", "$1")
            .trim();
        if (semHtml.length() > maxChars) {
            return semHtml.substring(0, maxChars).trim();
        }
        return semHtml;
    }
}
