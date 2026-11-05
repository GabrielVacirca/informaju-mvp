---
name: security-and-hardening
description: Segurança de dados, validação de entradas, proteção contra SQL Injection e salvaguardas no InformAju.
---

# Segurança, Sanitização & Hardening (InformAju)

Como lidamos com informações públicas governamentais e dados de cidadãos, seguimos as seguintes salvaguardas estritas:

## 1. Prevenção de SQL Injection
- Todas as consultas ao banco de dados no Spring Boot devem usar parâmetros nomeados do JPA ou `@Param` com PreparedStatement.
- Nunca faça concatenação manual de strings em consultas SQL (`"WHERE nome = '" + termo + "'"` é estritamente proibido).

## 2. Validação Rigorosa de Entradas (Bean Validation)
- Todo endpoint do Controller deve validar seus dados de entrada com anotações `@Valid`:
  - `@NotBlank`
  - `@Size(min = 1, max = 200)`
- Entradas inválidas devem retornar `422 Unprocessable Entity` ou `400 Bad Request` com o formato padronizado de erro do InformAju.

## 3. Gestão de Segredos e Credenciais
- Proibido salvar senhas, chaves de API ou tokens dentro do código-fonte.
- Credenciais sensíveis (como `GEMINI_API_KEY`) devem ser lidas exclusivamente de variáveis de ambiente (`System.getenv(...)` ou `application.yml` via `${VAR}`).
