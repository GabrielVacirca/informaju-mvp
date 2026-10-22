# Reconciliação do parecer sobre contratos do primeiro corte

**Versão:** 0.2.2
**Status:** histórico dos três ciclos; contratos aprovados posteriormente no ADR-021, sem testes de runtime
**Atualizado em:** 14/10/2026
**Origem:** pareceres colados por Gabriel sobre propostas v0.1.0/v0.2.0, no fluxo de revisão em sessão separada. Não foi executado subagente nesta sessão. Modelo, identidade e execução do revisor não foram verificados por ferramenta.

## Primeiro parecer — achados e reconciliação da v0.1.0

| Achado do parecer | Classificação após conferir o documento | Tratamento na v0.2.0 | Alcance da aprovação |
|---|---|---|---|
| 1. Candidatas concorrentes substituem publicação nova | Válido e acionável: revisão candidata não protege a base pública. | Base esperada ligada à análise; comparação transacional, conflito e reanálise; CT-13. | Regra aprovada no ADR-020; detalhamento do contrato pendente. |
| 2. Comando de catálogo sem entrada/procedência definida | Válido e acionável: garantia verbal, não prova de bypass existente. | Separação CI-05/08; proposta de recibo opaco ligado a gravação transacional do participante autorizado; CT-14. | Mecanismo técnico ainda em proposta; implementação/teste futuro obrigatório. |
| 3. Classificação ausente | Válido e acionável: ausência não distingue rotina de caso não analisado. | Bloqueio aprovado; CI-09 propõe registro humano mínimo e invalidação por revisão/análise; CT-15. | Bloqueio aprovado no ADR-020; schema/política completos da triagem pendentes. |
| 4. Evento para várias candidatas versus modelo 1.1.0 | Válido e acionável: cardinalidade inconsistente. | Modelo aprovado passa a v1.2.0 com evento → várias candidatas e unicidade evento/serviço. | Alteração específica aprovada expressamente no ADR-020. |
| 5. Correção não transforma referências suficientemente | Válido e acionável: nova evidência pode ficar só no histórico. | Invariantes de transformação de conteúdo/vínculos, remoção de órfãos e cobertura da explicação breve; CT-16. | Detalhe técnico ainda em proposta. |
| 6. Falha interna de metadados sem resultado definido | Ambiguidade acionável e trade-off de disponibilidade. | 503 nos detalhes aprovado; falha oficial com registro legível mantém 200/aviso; validação/ambiguidade de conteúdo não viram falha oficial; CT-17. | Decisão de comportamento aprovada no ADR-020; enum/schema revisados pendentes de validação integral. |
| 7. Máximo de página ausente | Válido e acionável: tamanho da resposta não limita domínio/custo. | Teto proposto de página 1000, erros antes de consultar e sinalização de limite; CT-18. Custo real ainda precisa de medição. | Máximo e formato adicionais não aprovados; não são garantia de desempenho. |
| README dizia que não havia proposta | Válido e acionável: guia de retomada desatualizado. | README passa a indicar contratos v0.2.0 em proposta e decisões específicas aprovadas. | Correção de estado documental, não nova aprovação. |

## Segundo parecer — seis lacunas da v0.2.0

Todos os achados abaixo foram conferidos contra o texto e classificados como válidos e acionáveis. São lacunas documentais, não provas de falha de software em execução.

| Achado | Correção proposta na v0.3.0 | Verificação futura |
|---|---|---|
| Classificações contraditórias continuam utilizáveis | Referência única vigente por candidata, registros históricos imutáveis e substituição comparada/serializada contra publicação. C1 substituída não é alternativa válida a C2. | CT-19 |
| Correção direta pode faltar auditoria | CI-11 calcula plano sem salvar; CI-10 exige recibo real de histórico/invalidação para confirmar junto do conteúdo. Recibo de decisão não vale como edição. | CT-20 |
| CI-07 não devolve comparação da análise | Retorno completo da candidata/base/evidência/diferenças no snapshot registrado; interface não associa comparação velha ao novo ID; retry conserva snapshot. | CT-21 |
| Item novo não tem identificação de evidência na entrada | União explícita de operações e alvos, chaves locais e IDs persistentes gerados/remapeados pelo servidor; remoção tem alvo de operação no histórico. | CT-22 |
| Processamento por serviço não conclui evento inteiro corretamente | Plano fechado de destinos CI-12; conclusões atômicas por par; projeção CI-13 por registros CI-14; retomada não salta destinos pendentes nem confunde criação com publicação. | CT-23 |
| Normalização pode esvaziar termo ou divergir em comprimento | Limite bruto separado, normalização definida e limite funcional no resultado; termo vazio após normalizar não consulta. | CT-24 |

Gabriel solicitou “corrija esses pontos”. Isso autoriza a revisão documental, não registra aprovação integral da Tarefa 6, dos tipos/limites novos ou de tecnologia. O modelo lógico aprovado v1.2.0 e os ADRs permanecem inalterados neste segundo lote; projeções e contratos novos são detalhes propostos.

## Terceiro ciclo — ajuste delimitado de U+0345

Gabriel trouxe material que repete os seis achados da v0.2.0 e acrescenta um contraexemplo da v0.3.0: U+0345 é marca Mn, mas case folding o transforma em letra U+03B9 antes da remoção de marcas. A promessa universal de rejeitar entradas compostas só por marcas/espaços não era satisfeita pela ordem do algoritmo. Achado válido e acionável, confirmado documentalmente nas tabelas oficiais Unicode 17.0.0 citadas no contrato; nenhum teste do produto foi executado.

V0.3.1 preserva a rejeição proposta: verifica a entrada original decodificada após limites/formato e antes de NFD/case folding, mantendo também a validação final. CT-24 inclui U+0345 isolado e junto de outras marcas/espaços. Não foi escolhida a alternativa de aceitar marca isolada que vire letra. Não se altera ADR/modelo aprovado ou funcionalidade de IA por esse refinamento.

O complemento do terceiro ciclo não afirma conferência integral nova dos outros cinco pontos; repetição do parecer antigo não significa que todos continuem ausentes na v0.3.0, nem comprova sua solução em runtime. A nova v0.3.1 não foi examinada independentemente. O ciclo iterativo termina aqui: próxima ação é decisão de Gabriel sobre o pacote ou ajuste delimitado/simplificação, sem quarto ciclo automático.

## Registro humano e limites

Gabriel respondeu “concordo” às quatro recomendações apresentadas: bloquear publicação com base pública alterada; evento gerar candidatas de vários serviços; classificação ausente/inválida bloquear publicação; falha interna dos metadados produzir indisponibilidade temporária dos detalhes. O ADR-020 registra esse lote com autoria dele pela equipe.

Não houve resposta específica solicitando uma segunda opinião em outro modelo; nenhuma foi executada nesta sessão. Foram recebidos dois pareceres e o complemento delimitado do terceiro ciclo. Pacote integral v0.3.1, mecanismo transacional e tipos/limites propostos dependem da decisão de Gabriel; nenhum material recebido aprova a Tarefa 6. Nenhuma garantia foi testada em runtime e o checkpoint de arquitetura permanece pendente. Se persistirem lacunas substantivas, apresentar opções de ajuste/simplificação, não prolongar automaticamente a revisão.

**Aprovação humana posterior, em 14/10/2026:** Gabriel declarou explicitamente aprovação dos contratos v0.3.1, mantendo as pendências e pedindo preparar o checkpoint sem implementação. Contratos registrados como v1.0.0 no ADR-021; Tarefa 6 concluída no nível documental. As condições de pendência do pacote nos parágrafos anteriores são histórico da revisão, não o estado atual de aprovação. Isso não afirma nova revisão independente ou testes de runtime; o checkpoint de arquitetura permanece preparado em v0.1.0, sem aprovação própria.
