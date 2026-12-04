package com.informaju.catalogo.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.Objects;

/**
 * Entidade JPA representativa de um Serviço Público publicado no catálogo.
 * Relaciona-se de forma normalizada (3FN) com {@link Orgao} e {@link Categoria}.
 */
@Entity
@Table(name = "servicos")
public class Servico {

    @Id
    @Column(name = "id", length = 128, nullable = false)
    private String id;

    @Column(name = "versao_publicada_id", length = 128, nullable = false)
    private String versaoPublicadaId;

    @Column(name = "nome", length = 255, nullable = false)
    private String nome;

    @Column(name = "nome_normalizado", length = 255, nullable = false)
    private String nomeNormalizado;

    @Column(name = "explicacao_breve", columnDefinition = "TEXT", nullable = false)
    private String explicacaoBreve;

    @Column(name = "explicacao_normalizada", columnDefinition = "TEXT", nullable = false)
    private String explicacaoNormalizada;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "orgao_id", nullable = false)
    private Orgao orgao;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "categoria_slug")
    private Categoria categoria;

    @Column(name = "publicada_em", nullable = false)
    private Instant publicadaEm;

    @Column(name = "criado_em")
    private Instant criadoEm;

    @Column(name = "explicacao", columnDefinition = "TEXT")
    private String explicacao;

    @Column(name = "aplicabilidade_descricao", columnDefinition = "TEXT")
    private String aplicabilidadeDescricao;

    @Column(name = "limites_orientacao", columnDefinition = "TEXT")
    private String limitesOrientacao;

    /**
     * Snapshot imutável da versão publicada contendo os blocos adicionais e referências oficiais.
     * Em arquiteturas evolutivas, a persistência de blocos complexos em snapshots adota o modelo de documentos;
     * o schema deste JSON é estritamente governado pelos DTOs de saída do contrato (ADR-021) para prevenir quebras.
     */
    @Column(name = "conteudo_detalhes_json", columnDefinition = "TEXT")
    private String conteudoDetalhesJson;

    public Servico() {
    }

    public Servico(String id, String versaoPublicadaId, String nome, String nomeNormalizado,
                   String explicacaoBreve, String explicacaoNormalizada, Orgao orgao,
                   Instant publicadaEm, Instant criadoEm) {
        this.id = id;
        this.versaoPublicadaId = versaoPublicadaId;
        this.nome = nome;
        this.nomeNormalizado = nomeNormalizado;
        this.explicacaoBreve = explicacaoBreve;
        this.explicacaoNormalizada = explicacaoNormalizada;
        this.orgao = orgao;
        this.publicadaEm = publicadaEm;
        this.criadoEm = criadoEm;
    }

    public Servico(String id, String versaoPublicadaId, String nome, String nomeNormalizado,
                   String explicacaoBreve, String explicacaoNormalizada, String orgaoId,
                   String orgaoNome, EsferaGoverno orgaoEsfera, Instant publicadaEm, Instant criadoEm) {
        this(
            id,
            versaoPublicadaId,
            nome,
            nomeNormalizado,
            explicacaoBreve,
            explicacaoNormalizada,
            new Orgao(orgaoId, orgaoNome, orgaoEsfera),
            publicadaEm,
            criadoEm
        );
    }

    public Servico(String id, String versaoPublicadaId, String nome, String nomeNormalizado,
                   String explicacaoBreve, String explicacaoNormalizada, String orgaoId,
                   String orgaoNome, EsferaGoverno orgaoEsfera, Instant publicadaEm, Instant criadoEm,
                   String explicacao, String aplicabilidadeDescricao, String limitesOrientacao,
                   String conteudoDetalhesJson) {
        this(id, versaoPublicadaId, nome, nomeNormalizado, explicacaoBreve, explicacaoNormalizada,
                orgaoId, orgaoNome, orgaoEsfera, publicadaEm, criadoEm);
        this.explicacao = explicacao;
        this.aplicabilidadeDescricao = aplicabilidadeDescricao;
        this.limitesOrientacao = limitesOrientacao;
        this.conteudoDetalhesJson = conteudoDetalhesJson;
    }

    public Servico comDetalhes(String explicacao, String aplicabilidadeDescricao,
                               String limitesOrientacao, String conteudoDetalhesJson) {
        this.explicacao = explicacao;
        this.aplicabilidadeDescricao = aplicabilidadeDescricao;
        this.limitesOrientacao = limitesOrientacao;
        this.conteudoDetalhesJson = conteudoDetalhesJson;
        return this;
    }

    public Servico comCategoria(Categoria categoria) {
        this.categoria = categoria;
        return this;
    }

    public Servico comCategoria(String categoriaSlug, String categoriaNome, String categoriaDescricao) {
        if (categoriaSlug == null || categoriaSlug.isBlank()) {
            this.categoria = null;
        } else {
            this.categoria = new Categoria(categoriaSlug, categoriaNome, categoriaDescricao);
        }
        return this;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getVersaoPublicadaId() {
        return versaoPublicadaId;
    }

    public void setVersaoPublicadaId(String versaoPublicadaId) {
        this.versaoPublicadaId = versaoPublicadaId;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public String getNomeNormalizado() {
        return nomeNormalizado;
    }

    public void setNomeNormalizado(String nomeNormalizado) {
        this.nomeNormalizado = nomeNormalizado;
    }

    public String getExplicacaoBreve() {
        return explicacaoBreve;
    }

    public void setExplicacaoBreve(String explicacaoBreve) {
        this.explicacaoBreve = explicacaoBreve;
    }

    public String getExplicacaoNormalizada() {
        return explicacaoNormalizada;
    }

    public void setExplicacaoNormalizada(String explicacaoNormalizada) {
        this.explicacaoNormalizada = explicacaoNormalizada;
    }

    public Orgao getOrgao() {
        return orgao;
    }

    public void setOrgao(Orgao orgao) {
        this.orgao = orgao;
    }

    public String getOrgaoId() {
        return orgao != null ? orgao.getId() : null;
    }

    public void setOrgaoId(String orgaoId) {
        if (this.orgao == null) {
            this.orgao = new Orgao();
        }
        this.orgao.setId(orgaoId);
    }

    public String getOrgaoNome() {
        return orgao != null ? orgao.getNome() : null;
    }

    public void setOrgaoNome(String orgaoNome) {
        if (this.orgao == null) {
            this.orgao = new Orgao();
        }
        this.orgao.setNome(orgaoNome);
    }

    public EsferaGoverno getOrgaoEsfera() {
        return orgao != null ? orgao.getEsfera() : null;
    }

    public void setOrgaoEsfera(EsferaGoverno orgaoEsfera) {
        if (this.orgao == null) {
            this.orgao = new Orgao();
        }
        this.orgao.setEsfera(orgaoEsfera);
    }

    public Categoria getCategoria() {
        return categoria;
    }

    public void setCategoria(Categoria categoria) {
        this.categoria = categoria;
    }

    public Instant getPublicadaEm() {
        return publicadaEm;
    }

    public void setPublicadaEm(Instant publicadaEm) {
        this.publicadaEm = publicadaEm;
    }

    public Instant getCriadoEm() {
        return criadoEm;
    }

    public void setCriadoEm(Instant criadoEm) {
        this.criadoEm = criadoEm;
    }

    public String getExplicacao() {
        return explicacao;
    }

    public void setExplicacao(String explicacao) {
        this.explicacao = explicacao;
    }

    public String getAplicabilidadeDescricao() {
        return aplicabilidadeDescricao;
    }

    public void setAplicabilidadeDescricao(String aplicabilidadeDescricao) {
        this.aplicabilidadeDescricao = aplicabilidadeDescricao;
    }

    public String getLimitesOrientacao() {
        return limitesOrientacao;
    }

    public void setLimitesOrientacao(String limitesOrientacao) {
        this.limitesOrientacao = limitesOrientacao;
    }

    public String getConteudoDetalhesJson() {
        return conteudoDetalhesJson;
    }

    public void setConteudoDetalhesJson(String conteudoDetalhesJson) {
        this.conteudoDetalhesJson = conteudoDetalhesJson;
    }

    public String getCategoriaSlug() {
        return categoria != null ? categoria.getSlug() : null;
    }

    public void setCategoriaSlug(String categoriaSlug) {
        if (categoriaSlug == null) {
            this.categoria = null;
            return;
        }
        if (this.categoria == null) {
            this.categoria = new Categoria();
        }
        this.categoria.setSlug(categoriaSlug);
    }

    public String getCategoriaNome() {
        return categoria != null ? categoria.getNome() : null;
    }

    public void setCategoriaNome(String categoriaNome) {
        if (this.categoria == null) {
            this.categoria = new Categoria();
        }
        this.categoria.setNome(categoriaNome);
    }

    public String getCategoriaDescricao() {
        return categoria != null ? categoria.getDescricao() : null;
    }

    public void setCategoriaDescricao(String categoriaDescricao) {
        if (this.categoria == null) {
            this.categoria = new Categoria();
        }
        this.categoria.setDescricao(categoriaDescricao);
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Servico servico = (Servico) o;
        return Objects.equals(id, servico.id);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id);
    }
}
