# InformAju Mobile (`informaju_mobile`)

Aplicativo móvel do **InformAju — Guia de Serviços Públicos em Aracaju**, desenvolvido em **Flutter 3.29+ / Dart 3.7+** com foco em acessibilidade e ergonomia digital para o público **50+** (identidade visual **Acesso v1.1.0**, alvos mínimos de toque >= 48x48dp e resiliência a fonte ampliada em `200%`).

## Tecnologias e Dependências Principais

- **Flutter SDK:** `>=3.29.0` / **Dart SDK:** `>=3.7.0 <4.0.0`
- **`http` (`^1.3.0`):** Consumo da API REST pública (`/api/v1/servicos` e `/api/v1/servicos/{servicoId}`) com timeout de 5s e tratamento semântico de `404`, `422`, `429` (`Retry-After`) e falhas de rede.
- **`intl` (`^0.20.3`):** Formatação padronizada de datas em `pt_BR` (`dd/MM/yyyy`) centralizada em `lib/core/formatters/data_formatter.dart`.

## Estrutura em Camadas (`lib/`)

- `lib/core/`: Design tokens (`theme.dart`) e utilitários (`formatters/data_formatter.dart`).
- `lib/data/models/`: DTOs imutáveis defensivos (`List.unmodifiable`) em conformidade com ADR-021 e ADR-017.
- `lib/data/datasources/`: Cliente HTTP `CatalogoApiClient`. Aceita `INFORMAJU_API_BASE_URL` em tempo de compilação; sem configuração explícita, usa endereços locais por plataforma.
- `lib/ui/screens/`: `BuscaServicosScreen` e `DetalhesServicoScreen` integradas com preservação de termo, paginação, posição de rolagem (`PageStorageKey`) e foco no card de origem.
- `lib/ui/widgets/`: Componentes de busca, paginação e módulos de detalhes (`aviso_fonte_banner.dart`, `secao_explicacao.dart`, `bloco_conteudo.dart`, `secao_fontes_oficiais.dart`, `feedback_detalhes.dart`).

## Execute e verifique

O [guia de execução local](../GUIA-EXECUCAO-LOCAL.md#6-flutter-e-desenvolvimento) explica como subir a API Docker e rodar o cliente Flutter no Chrome, incluindo a configuração opcional de `INFORMAJU_WEB_ORIGIN` para links compartilhados. Este checkout não contém o projeto nativo `android/`; a geração de APK não faz parte da instalação documentada.

```bash
cd mobile
flutter pub get
flutter analyze
flutter test
```

- **Análise estática atual:** `0 issues` no `flutter analyze`.
- **Suíte automatizada atual:** `151/151` testes unitários e de widgets aprovados (Ondas 1 a 5 completas).
