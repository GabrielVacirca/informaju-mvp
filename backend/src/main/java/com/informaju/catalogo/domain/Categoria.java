package com.informaju.catalogo.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.Objects;

/**
 * Entidade JPA normalizada representativa de uma Categoria temática de serviços públicos (Onda 5 MVP-13).
 */
@Entity
@Table(name = "categorias")
public class Categoria {

    @Id
    @Column(name = "slug", length = 64, nullable = false)
    private String slug;

    @Column(name = "nome", length = 128, nullable = false)
    private String nome;

    @Column(name = "descricao", columnDefinition = "TEXT", nullable = false)
    private String descricao;

    @Column(name = "criado_em")
    private Instant criadoEm;

    public Categoria() {
    }

    public Categoria(String slug, String nome, String descricao) {
        this(slug, nome, descricao, null);
    }

    public Categoria(String slug, String nome, String descricao, Instant criadoEm) {
        this.slug = slug;
        this.nome = nome;
        this.descricao = descricao;
        this.criadoEm = criadoEm;
    }

    public String getSlug() {
        return slug;
    }

    public void setSlug(String slug) {
        this.slug = slug;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public String getDescricao() {
        return descricao;
    }

    public void setDescricao(String descricao) {
        this.descricao = descricao;
    }

    public Instant getCriadoEm() {
        return criadoEm;
    }

    public void setCriadoEm(Instant criadoEm) {
        this.criadoEm = criadoEm;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Categoria categoria = (Categoria) o;
        return Objects.equals(slug, categoria.slug);
    }

    @Override
    public int hashCode() {
        return Objects.hash(slug);
    }
}
