# Prompt para o Claude Code: conectar pelo Meu Pluggy (e bancos com autorização externa) dentro do app

> Cole no Claude Code, aberto na pasta `/Users/cw/Documents/app_desenrola_agora/`, a frase:
> **"Leia `docs/prompt_conexao_oauth.md` e faça o que ele pede."**

---

## Contexto

Projeto iOS **Desenrola Agora** (SwiftUI, iOS 27, Swift 5, isolamento padrão `MainActor`, pastas sincronizadas com o disco). Eu sou iniciante.

A tela de conexão de banco (`app_desenrola_agora/Pluggy/ConnectBankView.swift`) mostra o widget **Pluggy Connect** dentro de um `WKWebView`, que carrega `Pluggy/pluggy_connect_ios.html`. A ponte JavaScript → Swift fica em `Pluggy/PluggyConnectBridge.swift`.

**O problema:** com o banco de teste (Sandbox) tudo funciona, porque o usuário e a senha são digitados no próprio widget. Mas quando escolho o conector **MeuPluggy**, o widget mostra "Ao clicar em Conectar, iremos direcioná-lo ao site do MeuPluggy" e, ao tocar em **Conectar**, **nada acontece**. Bancos reais pelo Open Finance devem ter o mesmo problema.

**A causa, já identificada no código:** o `WKWebView` não permite que a página abra janelas novas:

- falta `config.preferences.javaScriptCanOpenWindowsAutomatically = true`;
- o `WKWebView` não tem `uiDelegate`, então o pedido de abrir uma janela nova (`window.open` / `target="_blank"`) é ignorado em silêncio.

## O que fazer (rodada 1: só abrir a página de autorização)

Altere **só** `app_desenrola_agora/Pluggy/ConnectBankView.swift`:

1. Na configuração do `WKWebView`, ative `javaScriptCanOpenWindowsAutomatically`.
2. Faça o `Coordinator` adotar `WKUIDelegate` e defina `webView.uiDelegate = context.coordinator`.
3. Implemente `webView(_:createWebViewWith:for:windowFeatures:)`: pegue a URL do pedido e **abra numa tela do Safari por cima do app** (`SFSafariViewController`, de `SafariServices`), apresentada a partir do view controller que estiver no topo. Devolva `nil` (não crie um segundo `WKWebView`).
4. No `WKNavigationDelegate`, implemente `webView(_:decidePolicyFor:decisionHandler:)` para o caso de o widget tentar trocar a **página principal** (não um iframe) por um endereço `https` externo: cancele essa navegação e abra a URL no mesmo `SFSafariViewController`. Assim o widget não é substituído e a ponte com o Swift não se perde. **Não** intercepte navegações de iframes nem o carregamento inicial do `pluggy_connect_ios.html`.
5. Quando o usuário fechar o Safari (botão **OK**/Concluído), o app volta para o widget, que continua aberto no `WKWebView`.
6. Para diagnóstico, faça um `print` com **apenas o domínio** de cada URL aberta (por exemplo, `PluggyConnect: abrindo janela externa meu.pluggy.ai`). **Nunca imprima a URL inteira**: ela pode conter tokens.

**Não faça nesta rodada:** não use `oauthRedirectUri`, não crie esquema de URL (deep link), não mexa em `Info.plist`, no servidor (`backend/`) nem em outros arquivos. Se você concluir que o widget não consegue retomar a conexão sem isso, **pare e me explique**; isso fica para uma rodada 2.

## Regras

1. Altere só o `ConnectBankView.swift`.
2. Não mexa em `backend/`, nas configurações do projeto, no `FinanceApp.swift` nem no `AppDelegate.swift`. Não adicione pacotes (`SafariServices` já vem no iOS). Não faça commit nem push.
3. Mantenha o comportamento atual do Sandbox (Pluggy Bank, `user-ok` / `password-ok`) funcionando igual.

## Como verificar

1. Compile:
   `xcodebuild -project app_desenrola_agora.xcodeproj -scheme app_desenrola_agora -destination 'platform=iOS Simulator,name=iPhone 17' build`
   O resultado esperado é **BUILD SUCCEEDED**.
2. Me diga quais mudanças fez e como eu testo:
   - no simulador: Configurações → **Conectar novo banco** → **MeuPluggy** → **Conectar**;
   - **resultado esperado:** abre uma tela do Safari com o site do Meu Pluggy, e no console do Xcode aparece `PluggyConnect: abrindo janela externa ...`;
   - o Sandbox (Pluggy Bank) continua conectando como antes.
