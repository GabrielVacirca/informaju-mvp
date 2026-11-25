package com.informaju.catalogo.service;

import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.AplicabilidadeDto;
import com.informaju.catalogo.dto.BuscaServicosResponse;
import com.informaju.catalogo.dto.CategoriaResumoDto;
import com.informaju.catalogo.dto.DetalheServicoDto;
import com.informaju.catalogo.dto.DetalheServicoResponse;
import com.informaju.catalogo.dto.ListaCategoriasResponse;
import com.informaju.catalogo.dto.MetaBuscaDto;
import com.informaju.catalogo.dto.MetaDetalheDto;
import com.informaju.catalogo.dto.OrgaoDto;
import com.informaju.catalogo.dto.ResumoServicoDto;
import com.informaju.catalogo.dto.SituacaoBusca;
import com.informaju.catalogo.repository.ServicoRepository;
import com.informaju.catalogo.service.ConteudoDetalheParser.ConteudoDetalhes;
import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

/**
 * Serviço de aplicação para busca, categorias e consulta ao catálogo de serviços públicos.
 */
@Service
public class ServicoService {

    private static final int MAX_PAGINA_CONTRATUAL = 1000;
    private static final int MIN_PAGINA = 1;
    private static final int MIN_TAMANHO_PAGINA = 1;
    private static final int MAX_TAMANHO_PAGINA = 50;

    private static final Pattern SERVICO_ID_PATTERN = Pattern.compile("^[a-zA-Z0-9_-]{1,128}$");
    private static final Pattern CATEGORIA_SLUG_PATTERN = Pattern.compile("^[a-z0-9-]{1,64}$");

    private static final String MUNICIPIO_PADRAO = "Aracaju";
    private static final String UF_PADRAO = "SE";

    private final ServicoRepository servicoRepository;
    private final TermoNormalizador termoNormalizador;
    private final ConteudoDetalheParser conteudoDetalheParser;

    public ServicoService(ServicoRepository servicoRepository,
                          TermoNormalizador termoNormalizador,
                          ConteudoDetalheParser conteudoDetalheParser) {
        this.servicoRepository = servicoRepository;
        this.termoNormalizador = termoNormalizador;
        this.conteudoDetalheParser = conteudoDetalheParser;
    }

    /**
     * Lista as categorias que possuem ao menos um serviço publicado, ordenadas alfabeticamente (Onda 5 MVP-13).
     */
    @Transactional(readOnly = true)
    public ListaCategoriasResponse listarCategorias() {
        List<CategoriaResumoDto> categorias = servicoRepository.listarCategoriasPublicadas();
        return new ListaCategoriasResponse(categorias != null ? categorias : Collections.emptyList());
    }

    /**
     * Sobrecarga retrocompatível da busca paginada por termo sem filtro de categoria (Ondas 1 a 4).
     */
    @Transactional(readOnly = true)
    public BuscaServicosResponse buscarServicos(String termo, int pagina, int tamanhoPagina, String requestId) {
        return buscarServicos(termo, null, pagina, tamanhoPagina, requestId);
    }

    /**
     * Executa a busca paginada no catálogo público aplicando normalização, filtro opcional de categoria,
     * ranking e validações contratuais (ADR-021 / Onda 5 MVP-13).
     */
    @Transactional(readOnly = true)
    public BuscaServicosResponse buscarServicos(
        String termo,
        String categoria,
        int pagina,
        int tamanhoPagina,
        String requestId
    ) {
        // 1. Validação de parâmetros de paginação antes de qualquer consulta ao banco
        if (pagina < MIN_PAGINA || pagina > MAX_PAGINA_CONTRATUAL) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "VALOR_FORA_DO_LIMITE",
                "O número da página deve estar entre 1 e 1000.",
                List.of(new DetalheErro("pagina", "FORA_DO_LIMITE"))
            );
        }

        if (tamanhoPagina < MIN_TAMANHO_PAGINA || tamanhoPagina > MAX_TAMANHO_PAGINA) {
            throw new ContratoException(
                HttpStatus.UNPROCESSABLE_ENTITY,
                "VALOR_FORA_DO_LIMITE",
                "O tamanho da página deve estar entre 1 e 50.",
                List.of(new DetalheErro("tamanhoPagina", "FORA_DO_LIMITE"))
            );
        }

        // 2. Normalização e validação de categoria (quando informada)
        String categoriaNormalizada = null;
        if (categoria != null && !categoria.isBlank()) {
            categoriaNormalizada = categoria.trim().toLowerCase(Locale.ROOT);
            if (!CATEGORIA_SLUG_PATTERN.matcher(categoriaNormalizada).matches()) {
                throw new ContratoException(
                    HttpStatus.BAD_REQUEST,
                    "PARAMETRO_INVALIDO",
                    "A categoria informada possui formato inválido.",
                    List.of(new DetalheErro("categoria", "FORMATO_INVALIDO"))
                );
            }
        }

        // 3. Normalização e validação do termo (obrigatório quando categoria estiver ausente)
        String termoNormalizado = null;
        if (categoriaNormalizada == null || (termo != null && !termo.isBlank())) {
            termoNormalizado = termoNormalizador.normalizar(termo);
        }

        // 4. Precedência de Catálogo Sem Publicação
        long totalCatalogo = servicoRepository.count();
        if (totalCatalogo == 0) {
            MetaBuscaDto meta = new MetaBuscaDto(
                requestId,
                pagina,
                tamanhoPagina,
                0,
                0,
                MAX_PAGINA_CONTRATUAL,
                false,
                false,
                SituacaoBusca.CATALOGO_SEM_PUBLICACAO
            );
            return new BuscaServicosResponse(Collections.emptyList(), meta);
        }

        // 5. Execução da busca paginada (por categoria, termo+categoria ou apenas termo)
        PageRequest pageRequest = PageRequest.of(pagina - 1, tamanhoPagina);
        Page<Servico> pageResult;
        if (categoriaNormalizada != null && termoNormalizado != null) {
            pageResult = servicoRepository.buscarPorTermoECategoria(termoNormalizado, categoriaNormalizada, pageRequest);
        } else if (categoriaNormalizada != null) {
            pageResult = servicoRepository.buscarPorCategoria(categoriaNormalizada, pageRequest);
        } else {
            pageResult = servicoRepository.buscarPorTermo(termoNormalizado, pageRequest);
        }

        long totalItens = pageResult.getTotalElements();
        int totalPaginas = totalItens == 0 ? 0 : (int) Math.ceil((double) totalItens / tamanhoPagina);

        // 6. Determinação da situação da busca
        SituacaoBusca situacao;
        if (totalItens == 0) {
            situacao = SituacaoBusca.SEM_CORRESPONDENCIA;
        } else if (pagina > totalPaginas) {
            situacao = SituacaoBusca.PAGINA_FORA_DO_RESULTADO;
        } else {
            situacao = SituacaoBusca.RESULTADOS;
        }

        boolean hasLimiteNavegacao = totalPaginas > MAX_PAGINA_CONTRATUAL;
        boolean hasProxima = (pagina < totalPaginas) && (pagina < MAX_PAGINA_CONTRATUAL);

        MetaBuscaDto meta = new MetaBuscaDto(
            requestId,
            pagina,
            tamanhoPagina,
            totalItens,
            totalPaginas,
            MAX_PAGINA_CONTRATUAL,
            hasLimiteNavegacao,
            hasProxima,
            situacao
        );

        List<ResumoServicoDto> dtos = (situacao == SituacaoBusca.PAGINA_FORA_DO_RESULTADO)
            ? Collections.emptyList()
            : pageResult.getContent().stream()
                .map(this::mapearParaResumoDto)
                .toList();

        return new BuscaServicosResponse(dtos, meta);
    }

    /**
     * Busca os detalhes completos da versão publicada de um serviço público pelo seu identificador único.
     *
     * @param servicoId identificador único do serviço
     * @param requestId identificador da requisição para rastreabilidade
     * @return payload envelope com dados detalhados e metadados
     */
    @Transactional(readOnly = true)
    public DetalheServicoResponse buscarDetalhePorId(String servicoId, String requestId) {
        // 1. Validação estrita do formato do servicoId
        if (servicoId == null || !SERVICO_ID_PATTERN.matcher(servicoId).matches()) {
            throw new ContratoException(
                HttpStatus.BAD_REQUEST,
                "REQUISICAO_INVALIDA",
                "O identificador do serviço informado é inválido.",
                List.of(new DetalheErro("servicoId", "ID_INVALIDO"))
            );
        }

        // 2. Consulta ao repositório
        Servico servico = servicoRepository.findById(servicoId)
            .orElseThrow(() -> new ContratoException(
                HttpStatus.NOT_FOUND,
                "SERVICO_NAO_DISPONIVEL",
                "As informações deste serviço não estão disponíveis para consulta no momento."
            ));

        // 3. Deserialização resiliente de blocos e referências oficiais
        ConteudoDetalhes conteudo = conteudoDetalheParser.parse(servico.getConteudoDetalhesJson());

        // 4. Mapeamento para DTO imutável de detalhes
        OrgaoDto orgaoDto = mapearOrgao(servico);

        AplicabilidadeDto aplicabilidadeDto = new AplicabilidadeDto(
            MUNICIPIO_PADRAO,
            UF_PADRAO,
            servico.getAplicabilidadeDescricao() != null ? servico.getAplicabilidadeDescricao() : ""
        );

        DataAtualizacaoHelper.MetadadosAtualizacao atualizacao = DataAtualizacaoHelper.calcular(servico.getPublicadaEm());

        DetalheServicoDto detalheDto = new DetalheServicoDto(
            servico.getId(),
            servico.getVersaoPublicadaId(),
            servico.getNome(),
            servico.getExplicacao(),
            orgaoDto,
            aplicabilidadeDto,
            servico.getPublicadaEm(),
            atualizacao.dataAtualizacaoFormatada(),
            atualizacao.diasDesdeAtualizacao(),
            atualizacao.rotuloAtualizacao(),
            servico.getLimitesOrientacao(),
            conteudo.referencias(),
            conteudo.blocos(),
            servico.getCategoriaSlug(),
            servico.getCategoriaNome()
        );

        return new DetalheServicoResponse(detalheDto, new MetaDetalheDto(requestId));
    }

    private ResumoServicoDto mapearParaResumoDto(Servico s) {
        DataAtualizacaoHelper.MetadadosAtualizacao atualizacao = DataAtualizacaoHelper.calcular(s.getPublicadaEm());
        return new ResumoServicoDto(
            s.getId(),
            s.getVersaoPublicadaId(),
            s.getNome(),
            s.getExplicacaoBreve(),
            mapearOrgao(s),
            s.getPublicadaEm(),
            atualizacao.dataAtualizacaoFormatada(),
            atualizacao.diasDesdeAtualizacao(),
            atualizacao.rotuloAtualizacao(),
            s.getCategoriaSlug(),
            s.getCategoriaNome()
        );
    }

    private OrgaoDto mapearOrgao(Servico s) {
        return new OrgaoDto(
            s.getOrgaoId(),
            s.getOrgaoNome(),
            s.getOrgaoEsfera()
        );
    }
}
