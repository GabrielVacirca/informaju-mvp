package com.informaju.catalogo.service;

import com.informaju.catalogo.client.GeminiApiClient;
import com.informaju.catalogo.client.GeminiApiClient.GeminiInterpretacao;
import com.informaju.catalogo.client.GeminiApiClient.RecomendacaoIa;
import com.informaju.catalogo.client.GeminiApiClient.ServicoCatalogoPrompt;
import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.NecessidadeBuscaRequest;
import com.informaju.catalogo.dto.NecessidadeBuscaResponse;
import com.informaju.catalogo.dto.OrigemBuscaNecessidade;
import com.informaju.catalogo.dto.ServicoRecomendadoDto;
import com.informaju.catalogo.repository.ServicoRepository;
import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Serviço de orquestração para descoberta de serviços públicos a partir da necessidade (Onda 4 MVP-11).
 * Aplica salvaguarda estrita anti-alucinação (RN-06 / ADR-029), sanitização de saída e fallback automático para busca textual.
 */
@Service
public class DescobertaNecessidadeService {

    private static final Logger log = LoggerFactory.getLogger(DescobertaNecessidadeService.class);

    private static final int TAMANHO_MINIMO = 3;
    private static final int TAMANHO_MAXIMO = 500;
    private static final int LIMITE_RECOMENDACOES = 5;
    private static final int MAX_PALAVRAS_FALLBACK = 15;

    private static final Pattern PATTERN_MARCAS = Pattern.compile("\\p{M}+");
    private static final Pattern PATTERN_PONTUACAO = Pattern.compile("[^a-z0-9\\s]+");
    private static final Pattern PATTERN_SCRIPT_STYLE_BLOCO =
        Pattern.compile("<(script|style)\\b[^>]*>.*?</\\1>", Pattern.CASE_INSENSITIVE | Pattern.DOTALL);
    private static final Pattern PATTERN_HTML_TAGS = Pattern.compile("<[^>]*>");

    private static final String AVISO_TRANSPARENCIA_IA =
        "Esta orientação foi sugerida com apoio de inteligência artificial para auxiliar sua localização. "
        + "O InformAju não substitui os órgãos públicos. Confirme sempre as condições oficiais nos canais de atendimento.";

    private static final String AVISO_TRANSPARENCIA_FALLBACK =
        "A busca foi realizada pelo catálogo oficial de serviços de Aracaju.";

    private static final String ORIENTACAO_PADRAO_FALLBACK =
        "Encontramos serviços relacionados à sua busca no catálogo municipal de Aracaju.";

    private static final String ORIENTACAO_SEM_CORRESPONDENCIA_FALLBACK =
        "Não encontramos um serviço específico para este relato no momento. "
        + "Tente buscar por palavras-chave simples ou procure o CRAS ou UBS mais próximo.";

    private static final String MOTIVO_PADRAO_FALLBACK =
        "Serviço relacionado aos termos informados na pesquisa.";

    private static final Set<String> STOPWORDS_PT = Set.of(
        "para", "como", "onde", "pelo", "pela", "pelos", "pelas",
        "meus", "minha", "minhas", "mais", "menos", "muito", "muita",
        "esse", "essa", "este", "esta", "isso", "isto", "aquele", "aquela",
        "pode", "podem", "preciso", "precisa", "quero", "queria", "fazer",
        "tenho", "tinha", "estou", "estao", "sobre", "entre",
        "com", "sem", "por", "que", "uma", "uns", "umas", "dos", "das",
        "nos", "nas", "meu", "sua", "seu", "nao", "tem", "foi", "ser",
        "ter", "era", "ate", "aos", "num", "numa", "bom", "boa", "dia",
        "tarde", "noite", "nome", "anos", "moro", "bairro", "tempo",
        "gostaria", "saber", "informacao", "importante", "hoje", "perto", "fica"
    );

    private final GeminiApiClient geminiApiClient;
    private final ServicoRepository servicoRepository;

    public DescobertaNecessidadeService(
        GeminiApiClient geminiApiClient,
        ServicoRepository servicoRepository
    ) {
        this.geminiApiClient = geminiApiClient;
        this.servicoRepository = servicoRepository;
    }

    public NecessidadeBuscaResponse descobrir(NecessidadeBuscaRequest request) {
        String relatoOriginal = validarENormalizarEntrada(request);

        if (geminiApiClient.isConfigurado()) {
            List<Servico> todosServicos = servicoRepository.findAll();
            Map<String, Servico> catalogoPorId = new LinkedHashMap<>();
            List<ServicoCatalogoPrompt> catalogoPrompt = new ArrayList<>(todosServicos.size());

            for (Servico s : todosServicos) {
                catalogoPorId.put(s.getId(), s);
                catalogoPrompt.add(new ServicoCatalogoPrompt(s.getId(), s.getNome(), s.getExplicacaoBreve()));
            }

            Optional<GeminiInterpretacao> interpretacaoOpt =
                geminiApiClient.interpretarNecessidade(relatoOriginal, catalogoPrompt);

            if (interpretacaoOpt.isPresent()) {
                GeminiInterpretacao interpretacao = interpretacaoOpt.get();
                List<ServicoRecomendadoDto> validados = filtrarEValidarContraCatalogo(
                    interpretacao.recomendacoes(),
                    catalogoPorId
                );

                if (!validados.isEmpty()) {
                    String termoInterpretado = sanitizarTextoLivre(interpretacao.termoInterpretado(), 160);
                    if (termoInterpretado.isBlank()) {
                        termoInterpretado = relatoOriginal;
                    }

                    String orientacaoGeral = sanitizarTextoLivre(interpretacao.orientacaoGeral(), 400);
                    if (orientacaoGeral.isBlank()) {
                        orientacaoGeral = ORIENTACAO_PADRAO_FALLBACK;
                    }

                    return new NecessidadeBuscaResponse(
                        relatoOriginal,
                        termoInterpretado,
                        orientacaoGeral,
                        validados,
                        AVISO_TRANSPARENCIA_IA,
                        OrigemBuscaNecessidade.GEMINI_AI
                    );
                }
                log.info("Nenhum ID retornado pelo Gemini corresponde a serviço real no banco; acionando fallback textual.");
            }
        }

        return executarFallbackTextual(relatoOriginal);
    }

    private String validarENormalizarEntrada(NecessidadeBuscaRequest request) {
        if (request == null || request.obterTextoNormalizado() == null || request.obterTextoNormalizado().isBlank()) {
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "REQUISICAO_INVALIDA",
                "Informe ao menos uma palavra ou relato da sua necessidade para realizar a busca.",
                List.of(new DetalheErro("descricaoNecessidade", "VAZIO"))
            );
        }

        String texto = request.obterTextoNormalizado();
        if (texto.length() < TAMANHO_MINIMO || texto.length() > TAMANHO_MAXIMO) {
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "REQUISICAO_INVALIDA",
                "O relato da necessidade deve ter entre 3 e 500 caracteres.",
                List.of(new DetalheErro("descricaoNecessidade", "TAMANHO_INVALIDO"))
            );
        }

        int contagemAlfanumericos = 0;
        for (int i = 0; i < texto.length(); ) {
            int cp = texto.codePointAt(i);
            int type = Character.getType(cp);
            boolean isEspaco = Character.isWhitespace(cp) || Character.isSpaceChar(cp);
            if ((type == Character.CONTROL || type == Character.FORMAT) && !isEspaco) {
                throw new ContratoException(
                    HttpStatus.BAD_REQUEST,
                    "REQUISICAO_INVALIDA",
                    "O relato contém caracteres inválidos.",
                    List.of(new DetalheErro("descricaoNecessidade", "INVALIDO"))
                );
            }
            if (Character.isLetterOrDigit(cp)) {
                contagemAlfanumericos++;
            }
            i += Character.charCount(cp);
        }

        if (contagemAlfanumericos < TAMANHO_MINIMO) {
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "REQUISICAO_INVALIDA",
                "Informe ao menos uma palavra válida descrevendo sua necessidade.",
                List.of(new DetalheErro("descricaoNecessidade", "INVALIDO"))
            );
        }

        return texto;
    }

    /**
     * Salvaguarda estrita anti-alucinação (RN-06):
     * Verifica em memória se cada servicoId retornado pela IA existe realmente no catálogo carregado.
     * Qualquer ID inexistente é sumariamente descartado sem consultas N+1 adicionais.
     */
    private List<ServicoRecomendadoDto> filtrarEValidarContraCatalogo(
        List<RecomendacaoIa> recomendacoesIa,
        Map<String, Servico> catalogoPorId
    ) {
        if (recomendacoesIa == null || recomendacoesIa.isEmpty()) {
            return List.of();
        }

        Map<String, ServicoRecomendadoDto> recomendadosUnicos = new LinkedHashMap<>();

        for (RecomendacaoIa rec : recomendacoesIa) {
            if (rec == null || rec.servicoId() == null || rec.servicoId().isBlank()) {
                continue;
            }
            if (recomendadosUnicos.containsKey(rec.servicoId())) {
                continue;
            }

            Servico s = catalogoPorId.get(rec.servicoId());
            if (s != null) {
                String motivoLimpo = sanitizarTextoLivre(rec.motivo(), 240);
                String motivo = !motivoLimpo.isBlank() ? motivoLimpo : MOTIVO_PADRAO_FALLBACK;

                recomendadosUnicos.put(
                    s.getId(),
                    new ServicoRecomendadoDto(
                        s.getId(),
                        s.getNome(),
                        s.getExplicacaoBreve(),
                        s.getOrgaoNome(),
                        s.getOrgaoEsfera(),
                        motivo
                    )
                );

                if (recomendadosUnicos.size() >= LIMITE_RECOMENDACOES) {
                    break;
                }
            } else {
                log.warn("Salvaguarda anti-alucinação: ID sugerido pela IA não existe no banco e foi descartado: {}", rec.servicoId());
            }
        }

        return new ArrayList<>(recomendadosUnicos.values());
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
            .trim();
        if (semHtml.length() > maxChars) {
            return semHtml.substring(0, maxChars).trim();
        }
        return semHtml;
    }

    private NecessidadeBuscaResponse executarFallbackTextual(String relatoOriginal) {
        String normalizadoSemPontuacao = normalizarSemPontuacao(relatoOriginal);

        Map<String, Servico> encontrados = new LinkedHashMap<>();

        if (!normalizadoSemPontuacao.isBlank() && normalizadoSemPontuacao.length() <= 180) {
            Page<Servico> buscaDireta = servicoRepository.buscarPorTermo(
                normalizadoSemPontuacao,
                PageRequest.of(0, LIMITE_RECOMENDACOES)
            );
            if (buscaDireta != null && buscaDireta.hasContent()) {
                for (Servico s : buscaDireta.getContent()) {
                    encontrados.put(s.getId(), s);
                }
            }
        }

        if (encontrados.isEmpty() && !normalizadoSemPontuacao.isBlank()) {
            Set<String> termosCandidatos = extrairPalavrasChaveRelevantes(normalizadoSemPontuacao);
            for (String palavra : termosCandidatos) {
                Page<Servico> porPalavra = servicoRepository.buscarPorTermo(
                    palavra,
                    PageRequest.of(0, LIMITE_RECOMENDACOES)
                );
                if (porPalavra != null && porPalavra.hasContent()) {
                    for (Servico s : porPalavra.getContent()) {
                        encontrados.putIfAbsent(s.getId(), s);
                        if (encontrados.size() >= LIMITE_RECOMENDACOES) {
                            break;
                        }
                    }
                }
                if (encontrados.size() >= LIMITE_RECOMENDACOES) {
                    break;
                }
            }
        }

        List<ServicoRecomendadoDto> recomendados = encontrados.values().stream()
            .limit(LIMITE_RECOMENDACOES)
            .map(s -> new ServicoRecomendadoDto(
                s.getId(),
                s.getNome(),
                s.getExplicacaoBreve(),
                s.getOrgaoNome(),
                s.getOrgaoEsfera(),
                MOTIVO_PADRAO_FALLBACK
            ))
            .toList();

        String orientacao = recomendados.isEmpty()
            ? ORIENTACAO_SEM_CORRESPONDENCIA_FALLBACK
            : ORIENTACAO_PADRAO_FALLBACK;

        return new NecessidadeBuscaResponse(
            relatoOriginal,
            relatoOriginal,
            orientacao,
            recomendados,
            AVISO_TRANSPARENCIA_FALLBACK,
            OrigemBuscaNecessidade.FALLBACK_TEXTUAL
        );
    }

    private String normalizarSemPontuacao(String texto) {
        String nfd = Normalizer.normalize(texto, Normalizer.Form.NFD);
        String semAcentos = PATTERN_MARCAS.matcher(nfd).replaceAll("").toLowerCase(Locale.ROOT);
        return PATTERN_PONTUACAO.matcher(semAcentos).replaceAll(" ").replaceAll("\\s+", " ").trim();
    }

    private Set<String> extrairPalavrasChaveRelevantes(String textoLimpo) {
        Set<String> selecionadas = new LinkedHashSet<>();
        String[] tokens = textoLimpo.split("\\s+");
        for (String token : tokens) {
            if (token.length() >= 3 && !STOPWORDS_PT.contains(token)) {
                selecionadas.add(token);
                if (selecionadas.size() >= MAX_PALAVRAS_FALLBACK) {
                    break;
                }
            }
        }
        return selecionadas;
    }
}
