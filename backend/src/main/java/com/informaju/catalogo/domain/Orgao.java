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
 * Entidade JPA normalizada representativa de um Órgão ou Instituição Pública responsável por serviços.
 */
@Entity
@Table(name = "orgaos")
public class Orgao {

    @Id
    @Column(name = "id", length = 128, nullable = false)
    private String id;

    @Column(name = "nome", length = 255, nullable = false)
    private String nome;

    @Enumerated(EnumType.STRING)
    @Column(name = "esfera", length = 32, nullable = false)
    private EsferaGoverno esfera;

    @Column(name = "criado_em")
    private Instant criadoEm;

    public Orgao() {
    }

    public Orgao(String id, String nome, EsferaGoverno esfera) {
        this(id, nome, esfera, null);
    }

    public Orgao(String id, String nome, EsferaGoverno esfera, Instant criadoEm) {
        this.id = id;
        this.nome = nome;
        this.esfera = esfera;
        this.criadoEm = criadoEm;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public EsferaGoverno getEsfera() {
        return esfera;
    }

    public void setEsfera(EsferaGoverno esfera) {
        this.esfera = esfera;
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
        Orgao orgao = (Orgao) o;
        return Objects.equals(id, orgao.id);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id);
    }
}
