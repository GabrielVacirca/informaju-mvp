package com.informaju.catalogo.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertSame;

class ModeloRelacionalNormalizadoTest {

    @Test
    void entidadesOrgaoECategoriaDevemAssociarAoServicoEm3FN() {
        Instant agora = Instant.parse("2026-10-14T10:00:00Z");
        Orgao semfas = new Orgao(
            "org-semfas-aju",
            "Secretaria Municipal da Assistência Social (SEMFAS)",
            EsferaGoverno.MUNICIPAL,
            agora
        );
        Categoria assistencia = new Categoria(
            "assistencia-social",
            "Assistência Social e Benefícios",
            "CRAS, CadÚnico e apoio para famílias e idosos",
            agora
        );

        Servico servico = new Servico(
            "srv-cras-aracaju-01",
            "ver-pub-2026-001",
            "Atendimento Social no CRAS",
            "atendimento social no cras",
            "Apoio social no CRAS.",
            "apoio social no cras",
            semfas,
            agora,
            agora
        ).comCategoria(assistencia);

        assertSame(semfas, servico.getOrgao());
        assertSame(assistencia, servico.getCategoria());
        assertEquals("org-semfas-aju", servico.getOrgaoId());
        assertEquals("Secretaria Municipal da Assistência Social (SEMFAS)", servico.getOrgaoNome());
        assertEquals(EsferaGoverno.MUNICIPAL, servico.getOrgaoEsfera());
        assertEquals("assistencia-social", servico.getCategoriaSlug());
        assertEquals("Assistência Social e Benefícios", servico.getCategoriaNome());
        assertEquals("CRAS, CadÚnico e apoio para famílias e idosos", servico.getCategoriaDescricao());
    }

    @Test
    void servicoSemCategoriaDeveRetornarMetadadosDeCategoriaNulos() {
        Orgao sms = new Orgao("org-sms-aju", "SMS Aracaju", EsferaGoverno.MUNICIPAL);
        Servico servico = new Servico(
            "srv-vacinacao-01",
            "ver-001",
            "Vacinação",
            "vacinacao",
            "Vacinas nas UBS.",
            "vacinas nas ubs",
            sms,
            Instant.now(),
            Instant.now()
        ).comCategoria(null, null, null);

        assertNull(servico.getCategoria());
        assertNull(servico.getCategoriaSlug());
        assertNull(servico.getCategoriaNome());
        assertNull(servico.getCategoriaDescricao());
    }

    @Test
    void equalsEHashCodeDeOrgaoECategoriaBaseadosEmChavePrimaria() {
        Orgao o1 = new Orgao("org-smtt-aju", "SMTT", EsferaGoverno.MUNICIPAL);
        Orgao o2 = new Orgao("org-smtt-aju", "SMTT Atualizado", EsferaGoverno.MUNICIPAL);
        Orgao o3 = new Orgao("org-sms-aju", "SMS", EsferaGoverno.MUNICIPAL);

        Categoria c1 = new Categoria("saude", "Saúde", "Descrição 1");
        Categoria c2 = new Categoria("saude", "Saúde Pública", "Descrição 2");
        Categoria c3 = new Categoria("impostos-financas", "Impostos", "Descrição 3");

        assertEquals(o1, o2);
        assertEquals(o1.hashCode(), o2.hashCode());
        assertNotEquals(o1, o3);

        assertEquals(c1, c2);
        assertEquals(c1.hashCode(), c2.hashCode());
        assertNotEquals(c1, c3);
    }
}
