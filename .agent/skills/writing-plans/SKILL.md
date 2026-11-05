---
name: writing-plans
description: Cria planos de implementação detalhados, fatiados e verificáveis antes de escrever qualquer código. Use sempre no início de uma nova issue ou funcionalidade para planejar a sequência de arquivos e testes.
---

# Planejamento Estruturado de Implementação (Writing Plans)

Antes de escrever qualquer linha de código em uma tarefa, o agente deve obrigatoriamente produzir um plano passo a passo e aguardar a validação do desenvolvedor.

## Princípios do Planejamento no InformAju
1. **Fatias Verticais Pequenas:** Divida a tarefa em etapas de no máximo 15 a 30 minutos de trabalho cada.
2. **Ordem Estrita de Camadas:**
   - No Backend: `Entity` ➔ `DTO (record)` ➔ `Repository` ➔ `Teste (TDD)` ➔ `Service` ➔ `Controller`.
   - No Frontend Web: `Types` ➔ `Service API` ➔ `Componentes` ➔ `Testes Vitest`.
   - No Mobile: `Models (fromJson)` ➔ `Data Client` ➔ `Widgets` ➔ `Widget Tests`.
3. **Respeito aos Contratos Oficiais:** Consulte sempre `docs/features/` antes de inventar nomes de endpoints ou campos JSON.

## Estrutura Obrigatória do Plano Entregue ao Desenvolvedor
Ao receber um pedido de funcionalidade, responda apenas com:
1. **Resumo do Objetivo:** O que a funcionalidade faz para o cidadão 50+.
2. **Arquivos a Criar ou Modificar:** Lista exata dos caminhos dos arquivos.
3. **Contrato de Dados:** O JSON esperado ou assinatura dos métodos.
4. **Passo a Passo com Testes (TDD):** A sequência em que cada teste e implementação será executada.
5. **Critérios de Aceite:** O que precisa estar verde antes de abrir o Pull Request.

> ⛔ **Regra:** Não crie arquivos de código no projeto durante a fase de planejamento. Aguarde o usuário dizer "Plano aprovado, pode prosseguir" ou similar.
