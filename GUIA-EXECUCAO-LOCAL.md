# Guia de execução local

Use este guia para testar o InformAju no computador ou em outro aparelho na mesma rede. A demonstração Web roda em containers e é independente do deploy da apresentação.

## 1. Prepare o computador

- Instale o [Git](https://git-scm.com/downloads) e o [Docker com Compose](https://docs.docker.com/compose/install/). No Windows e macOS, o Docker Desktop já inclui o Compose; abra-o antes de começar. No Windows, use containers Linux.
- Confirme que `git --version`, `docker compose version` e `docker info` funcionam. A primeira compilação precisa de internet para baixar imagens e dependências.
- Com o repositório privado, o clone exige uma conta GitHub com acesso concedido pela equipe.

## 2. Inicie a demonstração Web

```bash
git clone https://github.com/GabrielVacirca/informaju-mvp.git
cd informaju-mvp
docker compose --profile usabilidade up -d --build
```

Não é necessário instalar Java, Node.js, PostgreSQL ou Flutter para este caminho. O Compose inicializa o banco com `scripts/db/` e espera a API ficar saudável antes de iniciar a Web.

1. Rode `docker compose --profile usabilidade ps -a`. O backend e a Web devem ficar `healthy`; o serviço `db-sync` termina com código `0`.
2. Abra **http://localhost:3000**.
3. Busque **CRAS**, abra um resultado e veja a fonte oficial. Volte, explore uma categoria e experimente o controle de tamanho do texto. Também é possível abrir o [link direto para os detalhes do CRAS](http://localhost:3000/servicos/srv-cras-aracaju-01).

### Verificação rápida (opcional)

Os scripts conferem a página inicial, o catálogo e a rota direta de detalhes pelo mesmo endereço da Web. Não chamam o Gemini.

```powershell
# Windows PowerShell
powershell -NoProfile -File .\scripts\verificar-ambiente-local.ps1
```

```bash
# Linux/macOS (requer curl)
bash scripts/verificar-ambiente-local.sh
```

Para outra porta ou acesso pela rede, passe a URL Web como argumento, por exemplo `http://192.168.1.42:3000`.

## 3. Teste no celular pela rede local

1. Conecte o computador e o celular à mesma rede confiável.
2. Descubra o IPv4 do computador: no Windows, use `ipconfig`; no macOS, consulte **Ajustes do Sistema → Rede**; no Linux, use `ip -4 addr`.
3. No navegador do celular, abra `http://IP_DO_COMPUTADOR:3000`. `localhost` no celular aponta para o próprio celular.
4. Se a página só abrir no computador, confira se o Wi-Fi permite comunicação entre aparelhos. Redes de convidados, VPNs e redes institucionais podem impedir esse acesso. Se necessário, permita entrada TCP apenas para a porta Web na rede privada do computador. Não desative o firewall nem abra portas no roteador.

O navegador precisa acessar apenas a porta da Web; o Nginx encaminha a API internamente. A porta `8080` é para clientes diretos, como o Flutter nativo quando disponível. PostgreSQL (`5432`) e Adminer (`8081`) só escutam no próprio computador. Em redes não confiáveis, use `INFORMAJU_LAN_BIND=127.0.0.1` no `.env` para deixar também a Web e a API restritas à máquina.

Este Compose é para demonstração local por HTTP. Não o publique na internet nem use as credenciais locais do banco em produção.

## 4. Ative a IA real, se quiser

Sem chave, a busca comum e o catálogo funcionam normalmente. Busca por necessidade e linguagem simples usam alternativas baseadas no catálogo; **essas respostas não são geradas por IA**.

Para testar o Gemini real, crie uma chave própria no [Google AI Studio](https://aistudio.google.com/app/apikey). Se ainda não houver um `.env`, copie o exemplo usando o comando do seu terminal:

```powershell
Copy-Item .env.example .env
```

```bash
cp .env.example .env
```

Preencha `GEMINI_API_KEY` no `.env` e rode novamente `docker compose --profile usabilidade up -d`. Não compartilhe a chave nem inclua CPF, endereço pessoal ou outros dados sensíveis nos relatos: ao usar IA real, o texto da busca por necessidade é enviado ao Gemini. A IA depende de internet, modelo habilitado e cota; o provedor pode cobrar conforme o plano. Se a chamada falhar, a aplicação pode voltar ao modo de contingência. Os links oficiais também precisam de internet.

## 5. Pare, atualize ou resolva problemas

| Situação | O que fazer |
| --- | --- |
| Parar e preservar os dados | `docker compose --profile usabilidade down` |
| Retomar ou recompilar após atualizar o código | `docker compose --profile usabilidade up -d --build` |
| Ver mensagens de inicialização | `docker compose --profile usabilidade logs --tail=80 db-sync backend frontend-web` |
| Porta já em uso | Mude no `.env` a variável correspondente (`INFORMAJU_WEB_PORT`, `INFORMAJU_API_PORT`, `INFORMAJU_DB_PORT` ou `INFORMAJU_ADMINER_PORT`) e execute `up -d` novamente. Use a nova porta nas URLs. |
| Verificar a API pelo proxy | Abra `http://localhost:3000/api/v1/health`; espere uma resposta JSON com `status` igual a `UP`. |

> **Atenção:** `down -v` remove o volume do banco e os dados locais. Use apenas se realmente quiser apagar o ambiente de teste e tiver preservado o que precisa. O comando normal de parada não usa `-v`.

## 6. Flutter e desenvolvimento

Para avaliação em celular, o caminho mais curto é abrir a Web responsiva no navegador como descrito acima. Para testar o **cliente Flutter no Chrome** no próprio computador, com Flutter stable e a API Docker já iniciada, rode na pasta `mobile/`:

```bash
flutter pub get
flutter run -d chrome --dart-define=INFORMAJU_API_BASE_URL=http://localhost:8080/api/v1
```

O cliente também aceita `INFORMAJU_WEB_ORIGIN` com o endereço da Web React, para incluir links da aplicação no compartilhamento. Para links úteis a outro aparelho na rede, use o IP do computador, não `localhost`.

Para executar no **emulador Android** (que acessa o computador hospedeiro por `10.0.2.2`) ou gerar um **APK** para instalar em celular físico na mesma rede Wi-Fi (exige JDK 17–21 e Android SDK configurados):

```bash
# Emulador Android
flutter run -d android --dart-define=INFORMAJU_API_BASE_URL=http://10.0.2.2:8080/api/v1

# Gerar APK apontando para a API na rede local
flutter build apk --release --dart-define=INFORMAJU_API_BASE_URL=http://IP_DO_COMPUTADOR:8080/api/v1
```

Para desenvolvimento sem containers na aplicação, consulte o [manual da equipe](docs/development/MANUAL-DE-DESENVOLVIMENTO.md). A configuração nativa de banco do backend usa `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME` e `SPRING_DATASOURCE_PASSWORD` no **ambiente do processo Java**; o `.env.example` da raiz destina-se ao Docker Compose.
