<img src="frontend-web/public/assets/informaju-horizontal.svg" alt="InformAju" width="220">

# InformAju — Guia de serviços públicos de Aracaju

O InformAju ajuda pessoas com **50 anos ou mais** e familiares a encontrar e entender orientações sobre serviços públicos de Aracaju (SE). Em vez de navegar por vários portais, a pessoa pode pesquisar sem cadastro, conferir o que está disponível sobre documentos e atendimento e seguir para a fonte oficial.

**Projeto acadêmico · MVP Silver Economy 2026.2 · Aplicações Web e Flutter**

[Executar localmente](#execute-localmente) · [Guia para avaliadores](GUIA-EXECUCAO-LOCAL.md) · [Arquitetura e decisões](docs/development/DECISOES-DE-ARQUITETURA.md)

## Conheça o produto

![Tela inicial do InformAju com busca por palavra-chave, ajuste de tamanho do texto e seis categorias de serviços](assets/portfolio/busca-web.png)

<details>
<summary>Ver a tela de detalhes da Web em tamanho de celular</summary>

<img src="assets/portfolio/detalhes-web-mobile.png" alt="Página de detalhes do CRAS em tela estreita, com órgão responsável, data e ação de compartilhamento" width="360">

</details>

- **Encontrar:** busca por palavras-chave, exploração por categoria e sugestões a partir de uma necessidade descrita pela pessoa.
- **Entender:** detalhes com fontes, data da orientação e, quando registrados no catálogo, documentos, próximos passos e canais de atendimento.
- **Usar e compartilhar:** ajuste do tamanho do texto, navegação por teclado na Web e links diretos para compartilhar orientações.
- **Usar IA quando disponível:** Gemini apoia a busca por necessidade e a explicação em linguagem simples. Se não estiver configurado ou falhar, o sistema oferece uma alternativa baseada no catálogo.

> O InformAju não é um canal governamental e não garante acesso, elegibilidade ou atendimento. Confirme as instruções na fonte oficial. O catálogo inicial é um recorte, não uma lista completa de serviços da cidade.

## Execute localmente

Com **Git** e **Docker com Compose** instalados e o Docker em execução:

```bash
git clone https://github.com/GabrielVacirca/informaju-mvp.git
cd informaju-mvp
docker compose --profile usabilidade up -d --build
```

Abra **http://localhost:3000** e pesquise **CRAS**. Não é necessário instalar Java, Node.js ou PostgreSQL no computador. O primeiro build precisa de internet; uma chave Gemini é **opcional** para a demonstração local. Enquanto o repositório estiver privado, o clone exige acesso concedido pela equipe.

O [guia de execução local](GUIA-EXECUCAO-LOCAL.md) explica como abrir a aplicação no celular pela mesma rede, configurar sua própria chave, verificar o ambiente, testar o cliente Flutter no Chrome e parar os containers sem apagar o banco.

## Arquitetura

```mermaid
flowchart LR
    WEB["Web · React / Nginx"] --> API["API REST · Java / Spring Boot"]
    MOBILE["Cliente mobile · Flutter"] --> API
    API --> DB["PostgreSQL · pg_trgm"]
    API --> IA["Gemini API · opcional no ambiente local"]
```

| Camada | Tecnologia e decisão |
| --- | --- |
| Web | React 19, TypeScript, Vite e Tailwind CSS. O Nginx serve a aplicação e encaminha as chamadas à API no Docker. |
| Mobile | Flutter e Dart. O cliente consome a mesma API da Web. |
| Backend | Monólito modular em Java 21, Spring Boot 3.4.3 e Spring Data JPA/Hibernate (arquitetura MVC com entidades normalizadas). |
| Dados | PostgreSQL 18 normalizado em 3FN (`orgaos`, `categorias` e `servicos` com chaves estrangeiras) e extensão `pg_trgm` para busca por trechos. Scripts SQL preparam o catálogo inicial. |
| IA | Integração com o Google Gemini no backend. As recomendações são limitadas ao catálogo e a orientação aponta para as fontes cadastradas. |

**Decisões de projeto:** compartilhar a API entre os dois clientes evita duplicar as regras de catálogo; manter fontes e data visíveis ajuda a pessoa a conferir a orientação; ter alternativas à IA evita que uma falha do provedor impeça a consulta.

## Testes e documentação

| Área | Como verificar |
| --- | --- |
| Backend, em `backend/` | `./mvnw test` (Linux/macOS) ou `.\mvnw.cmd test` (Windows), com JDK 21. |
| Web, em `frontend-web/` | `npm ci`, `npm test` e `npm run build`, com Node.js 22. |
| Mobile, em `mobile/` | `flutter pub get`, `flutter test` e `flutter analyze`, com Flutter SDK. |
| Ambiente integrado | Siga a [verificação rápida do guia local](GUIA-EXECUCAO-LOCAL.md#verificação-rápida-opcional), sem precisar de chave Gemini. |

O [histórico de entregas](docs/tasks/todo.md) reúne a homologação de 25/11/2026 e o resultado das suítes naquele marco. A [integração contínua](.github/workflows/ci.yml) executa verificações de backend, Web e mobile.

- [`backend/`](backend/) — API e regras de catálogo.
- [`frontend-web/`](frontend-web/) — experiência Web.
- [`mobile/`](mobile/) — cliente Flutter.
- [`scripts/db/`](scripts/db/) — inicialização do banco e catálogo inicial.
- [`docs/`](docs/) — arquitetura, decisões de produto e documentação de design.
- [Manual da equipe](docs/development/MANUAL-DE-DESENVOLVIMENTO.md) · [Contexto interno](AI-START-HERE.md).

## Equipe e distribuição

Desenvolvido pela equipe InformAju no projeto **MVP Silver Economy 2026.2**, com coordenação de [Gabriel Vacirca](https://github.com/GabrielVacirca). Veja as contribuições no [histórico do repositório](https://github.com/GabrielVacirca/informaju-mvp/graphs/contributors).

O projeto não declara uma licença geral de redistribuição. O acesso ao código não autoriza a redistribuição de materiais acadêmicos ou de terceiros. Não versionamos chaves Gemini, arquivos `.env` reais nem credenciais de nuvem.
