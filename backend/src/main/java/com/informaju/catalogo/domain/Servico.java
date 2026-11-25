package com.informaju.catalogo.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.Objects;

/**
 * Entidade JPA representativa de um Serviço Público publicado no catálogo.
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

    @Column(name = "orgao_id", length = 128, nullable = false)
    private String orgaoId;

    @Column(name = "orgao_nome", length = 255, nullable = false)
    private String orgaoNome;

    @Enumerated(EnumType.STRING)
    @Column(name = "orgao_esfera", length = 32, nullable = false)
    private EsferaGoverno orgaoEsfera;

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

    @Column(name = "categoria_slug", length = 64)
    private String categoriaSlug;

    @Column(name = "categoria_nome", length = 128)
    private String categoriaNome;

    @Column(name = "categoria_descricao", columnDefinition = "TEXT")
    private String categoriaDescricao;

    public Servico() {
    }

    public Servico(String id, String versaoPublicadaId, String nome, String nomeNormalizado,
                   String explicacaoBreve, String explicacaoNormalizada, String orgaoId,
                   String orgaoNome, EsferaGoverno orgaoEsfera, Instant publicadaEm, Instant criadoEm) {
        this.id = id;
        this.versaoPublicadaId = versaoPublicadaId;
        this.nome = nome;
        this.nomeNormalizado = nomeNormalizado;
        this.explicacaoBreve = explicacaoBreve;
        this.explicacaoNormalizada = explicacaoNormalizada;
        this.orgaoId = orgaoId;
        this.orgaoNome = orgaoNome;
        this.orgaoEsfera = orgaoEsfera;
        this.publicadaEm = publicadaEm;
        this.criadoEm = criadoEm;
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

    public Servico comCategoria(String categoriaSlug, String categoriaNome, String categoriaDescricao) {
        this.categoriaSlug = categoriaSlug;
        this.categoriaNome = categoriaNome;
        this.categoriaDescricao = categoriaDescricao;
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

    public String getOrgaoId() {
        return orgaoId;
    }

    public void setOrgaoId(String orgaoId) {
        this.orgaoId = orgaoId;
    }

    public String getOrgaoNome() {
        return orgaoNome;
    }

    public void setOrgaoNome(String orgaoNome) {
        this.orgaoNome = orgaoNome;
    }

    public EsferaGoverno getOrgaoEsfera() {
        return orgaoEsfera;
    }

    public void setOrgaoEsfera(EsferaGoverno orgaoEsfera) {
        this.orgaoEsfera = orgaoEsfera;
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
        return categoriaSlug;
    }

    public void setCategoriaSlug(String categoriaSlug) {
        this.categoriaSlug = categoriaSlug;
    }

    public String getCategoriaNome() {
        return categoriaNome;
    }

    public void setCategoriaNome(String categoriaNome) {
        this.categoriaNome = categoriaNome;
    }

    public String getCategoriaDescricao() {
        return categoriaDescricao;
    }

    public void setCategoriaDescricao(String categoriaDescricao) {
        this.categoriaDescricao = categoriaDescricao;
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
