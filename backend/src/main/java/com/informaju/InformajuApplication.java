package com.informaju;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Ponto de entrada do Backend Monólito Modular InformAju.
 *
 * Módulos internos (ADR-018):
 * - catalogo: Catálogo de serviços públicos validados
 * - fontes: Gestão de fontes oficiais e conectores (ex: CRAS)
 * - atualizacao: Fila durável e orquestração assíncrona
 * - governanca: Revisão, aprovação e controle editorial
 * - acessos: Autenticação interna e sessões
 * - orientacaoia: Assistente de linguagem simples e IA restrita
 */
@SpringBootApplication
public class InformajuApplication {

    public static void main(String[] args) {
        SpringApplication.run(InformajuApplication.class, args);
    }
}
