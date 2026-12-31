# Orbit Suporte Remoto

Este fork mantém o aplicativo Windows da Orbit. A versão distribuída sai da branch `orbit-windows` em `https://github.com/OrbitAutomacao/rustdesk`.

## Publicar uma nova versão Windows

1. Faça as alterações na branch `orbit-windows` e envie os commits ao GitHub.
2. A publicação da branch inicia `.github/workflows/orbit-windows.yml`. Também é possível iniciar o workflow manualmente pelo GitHub Actions.
3. Aguarde o build terminar (o workflow não executa os testes Rust). O job `publish-orbit-release` cria a release `orbit-v<VERSION>-<numero da execução>` com `Orbit-Suporte-Remoto-Windows-x64.exe`, `SHA256SUMS.txt` e `orbit-update.json`.
4. Confira o SHA-256 do instalador antes de distribuí-lo. Instale e teste login, conexão remota e duas sessões em janelas separadas.

## Versão de teste

Envie para uma branch `orbit-teste/<nome>`. O workflow compila e deixa o instalador nos artefatos da execução, sem criar release. Os clientes não recebem nada.

## Aviso de versão nova

O aplicativo lê `orbit-update.json` da última release ao abrir (`src/orbit_update.rs`) e compara o número da execução com o que foi compilado nele (`ORBIT_BUILD`). Se houver versão nova, a tela inicial mostra "Atualizar agora", que baixa o instalador, confere tamanho e SHA-256 e atualiza. A opção "Atualização automática" das configurações faz o mesmo sem perguntar e vem desligada. Versões até a `orbit-v1.5.3-7` não têm essa checagem e precisam ser atualizadas à mão uma vez.

## Tela inicial

Quem recebe suporte vê a tela simples (`flutter/lib/desktop/pages/orbit_home_page.dart`). "Área do técnico", ou o login na conta, abre a tela completa.

O código define o servidor de ID, o relay, a chave pública e a API em `src/common.rs` (`load_custom_client`). A troca desses endereços exige novo build. Nunca coloque senhas, tokens, chaves privadas ou dados de clientes no repositório.

## Outros componentes

- API e regras de acesso: `https://github.com/OrbitAutomacao/rustdesk-api`.
- Portal em português e cliente web: `https://github.com/OrbitAutomacao/rustdesk-api-web`.
- Servidor de ID (`hbbs`): a instalação atual usa a correção de troca de chaves do [PR rustdesk-server#706](https://github.com/rustdesk/rustdesk-server/pull/706). O procedimento de reprodução e reversão está no `ORBIT.md` do repositório da API.

O aplicativo, o portal, a API e o servidor de ID têm ciclos de publicação independentes. Enviar esta branch gera um instalador; não atualiza o VPS.

## Grupos de computadores pelo app

Com login de administrador, o botão direito em um computador tem "Colocar em um grupo", e a aba de grupos tem um botão para criar grupo. O app usa as mesmas chamadas do portal (`/api/admin/device_group` e `/api/admin/peer`), com as mesmas regras de grupo privado; não exige mudança no servidor. Tirar um computador de um grupo não é possível: a API ignora o grupo zero. A aba de grupos só lista computadores que têm um usuário definido no portal.
