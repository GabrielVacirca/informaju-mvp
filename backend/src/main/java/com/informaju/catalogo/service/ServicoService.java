package com.informaju.catalogo.service;

import com.informaju.catalogo.domain.Servico;
import com.informaju.catalogo.dto.BuscaServicosResponse;
import com.informaju.catalogo.dto.MetaBuscaDto;
import com.informaju.catalogo.dto.OrgaoDto;
import com.informaju.catalogo.dto.ResumoServicoDto;
import com.informaju.catalogo.dto.SituacaoBusca;
import com.informaju.catalogo.repository.ServicoRepository;
import com.informaju.common.exception.ContratoException;
import com.informaju.common.exception.ContratoException.DetalheErro;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collections;
import java.util.List;

/**
 * Serviço de aplicação para busca e consulta ao catálogo de serviços públicos.
 */
@Service
public class ServicoService {

    private static final int MAX_PAGINA_CONTRATUAL = 1000;
    private static final int MIN_PAGINA = 1;
    private static final int MIN_TAMANHO_PAGINA = 1;
    private static final int MAX_TAMANHO_PAGINA = 50;

    private final ServicoRepository servicoRepository;
    private final TermoNormalizador termoNormalizador;

    public ServicoService(ServicoRepository servicoRepository, TermoNormalizador termoNormalizador) {
        this.servicoRepository = servicoRepository;
        this.termoNormalizador = termoNormalizador;
    }

    /**
     * Executa a busca paginada no catálogo público aplicando normalização, ranking e validações contratuais.
     *
     * @param termo termo de busca digitado pelo usuário
     * @param pagina número da página (base 1, 1 a 1000)
     * @param tamanhoPagina quantidade de itens por página (1 a 50)
     * @param requestId identificador da requisição para rastreabilidade
     * @return resposta com envelope data e meta
     */
    @Transactional(readOnly = true)
    public BuscaServicosResponse buscarServicos(String termo, int pagina, int tamanhoPagina, String requestId) {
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

        // 2. Normalização e validação do termo
        String termoNormalizado = termoNormalizador.normalizar(termo);

        // 3. Precedência de Catálogo Sem Publicação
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

        // 4. Execução da busca paginada com ranking contratual
        // Spring Data PageRequest usa base 0
        Page<Servico> pageResult = servicoRepository.buscarPorTermo(
            termoNormalizado,
            PageRequest.of(pagina - 1, tamanhoPagina)
        );

        long totalItens = pageResult.getTotalElements();
        int totalPaginas = totalItens == 0 ? 0 : (int) Math.ceil((double) totalItens / tamanhoPagina);

        // 5. Determinação da situação da busca
        SituacaoBusca situacao;
        if (totalItens == 0) {
            situacao = SituacaoBusca.SEM_CORRESPONDENCIA;
        } else if (pagina > totalPaginas) {
            situacao = SituacaoBusca.PAGINA_FORA_DO_RESULTADO;
        } else {
            situacao = SituacaoBusca.RESULTADOS;
        }

        boolean hasLimiteNavegacao = totalPaginas > MAX_PAGINA_CONTRATUAL;
        boolean hasProxima = pagina < totalPaginas && pagina < MAX_PAGINA_CONTRATUAL;

        // 6. Mapeamento de entidades para DTOs públicos
        List<ResumoServicoDto> dtos = (situacao == SituacaoBusca.PAGINA_FORA_DO_RESULTADO)
            ? Collections.emptyList()
            : pageResult.getContent().stream()
                .map(this::converterParaDto)
                .toList();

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

        return new BuscaServicosResponse(dtos, meta);
    }

    private ResumoServicoDto converterParaDto(Servico servico) {
        OrgaoDto orgaoDto = new OrgaoDto(
            servico.getOrgaoId(),
            servico.getOrgaoNome(),
            servico.getOrgaoEsfera()
        );

        return new ResumoServicoDto(
            servico.getId(),
            servico.getVersaoPublicadaId(),
            servico.getNome(),
            servico.getExplicacaoBreve(),
            orgaoDto,
            servico.getPublicadaEm()
        );
    }
}

