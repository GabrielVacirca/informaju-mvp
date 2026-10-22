/**
 * Módulo Atualização (ADR-018)
 *
 * Responsabilidade: Orquestração do pipeline de ingestão e fila técnica durável no PostgreSQL (ADR-025 e ADR-027).
 * - Polling com transações curtas e FOR UPDATE SKIP LOCKED
 * - Gestão de estados CRIADO, EM_PROCESSAMENTO, CONCLUIDO, FALHA_PERMANENTE
 * - Política de 5 tentativas com backoff exponencial
 */
package com.informaju.atualizacao;
