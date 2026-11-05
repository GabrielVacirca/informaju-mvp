---
name: systematic-debugging
description: Método sistemático de depuração e resolução de problemas pela causa-raiz, evitando suposições cegas ou alterações desnecessárias no código.
---

# Depuração Sistemática (Systematic Debugging)

Quando um teste falhar, um comando quebrar ou ocorrer um erro de compilação/runtime, nunca altere o código às cegas tentando adivinhar a solução.

## O Protocolo de 4 Fases:

### 1. Coletar Evidências Brutas
- Leia a mensagem de erro completa e o stack trace.
- No Docker: use `docker logs <container_name>`.
- No Maven: use `.\mvnw.cmd test -e` ou execute o teste isolado na IDE.
- No Node: inspecione a linha exata no log do Vitest.

### 2. Isolar a Causa-Raiz
- Formule uma hipótese clara baseada no log (ex: "O erro é timeout de conexão com o banco" ou "A porta 5432 já está em uso").
- Não suponha que uma biblioteca está quebrada antes de verificar credenciais, caminhos e variáveis de ambiente.

### 3. Propor a Correção Mínima
- Aplique apenas a alteração estritamente necessária para corrigir o defeito identificado.
- Não altere múltiplos arquivos não relacionados ao mesmo tempo.

### 4. Verificar e Prevenir Regressões
- Execute o teste ou comando novamente para comprovar que o erro sumiu.
- Garanta que as funcionalidades adjacentes continuam passando verde.
