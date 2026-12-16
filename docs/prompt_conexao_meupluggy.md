# Prompt para o Claude Code: conectar Meu Pluggy e bancos reais pelo app (rodada 1)

> Cole no Claude Code, aberto na pasta `/Users/cw/Documents/app_desenrola_agora/`, a frase:
> **"Leia `docs/prompt_conexao_meupluggy.md` e faça o que ele pede."**

---

## Contexto

Projeto iOS **Desenrola Agora** (SwiftUI, iOS 27, Swift 5, isolamento padrão `MainActor`, pastas sincronizadas com o disco). Eu sou iniciante.

A tela de conexão de bancos é `app_desenrola_agora/Pluggy/ConnectBankView.swift`. Ela abre o widget **Pluggy Connect** dentro de um `WKWebView`, carregando `Pluggy/pluggy_connect_ios.html`. A ponte JS → Swift é `Pluggy/PluggyConnectBridge.swift` (eventos `sucesso`, `erro`, `fechar`).

**O problema:** com o banco de teste (Pluggy Bank) tudo funciona, porque usuário e senha são digitados no próprio widget. Mas no conector **MeuPluggy** (e nos bancos reais do Open Finance), o botão **"Conectar"** do widget precisa **abrir outra página** (o site do Meu Pluggy ou do banco) para eu autorizar. No app, tocar em "Conectar" **não faz nada**.

**A causa, já identificada no código:** o `WKWebView` em `PluggyWebView.makeUIView`:
- não liga `configuration.preferences.javaScriptCanOpenWindowsAutomatically`;
- não tem `uiDelegate`, então os pedidos de janela nova (`window.open` / `target="_blank"`) são ignorados em silêncio.

## O que fazer (rodada 1)

Em `Pluggy/ConnectBankView.swift`, dentro de `PluggyWebView`:

1. Em `makeUIView`, antes de criar o `WKWebView`: `config.preferences.javaScriptCanOpenWindowsAutomatically = true`. Depois de criar: `webView.uiDelegate = context.coordinator`.
2. Faça o `Coordinator` adotar também `WKUIDelegate` e implemente `webView(_:createWebViewWith:for:windowFeatures:)`:
   - pegue a URL de `navigationAction.request.url`;
   - registre no console: `print("PluggyConnect: janela pedida → \(url)")` (só a URL, nada mais);
   - abra essa URL numa **`ASWebAuthenticationSession`** (import `AuthenticationServices`), com `callbackURLScheme: "desenrolaagora"` e `prefersEphemeralWebBrowserSession = false`;
   - **retorne `nil`** (não crie um segundo WKWebView).
3. A sessão precisa de um `presentationContextProvider`: implemente `ASWebAuthenticationPresentationContextProviding` devolvendo a janela ativa da cena (`UIApplication.shared.connectedScenes` → `UIWindowScene` → `keyWindow`). Ajuste o que for preciso para compilar com o isolamento `MainActor` do projeto.
4. **Guarde uma referência forte** à sessão no `Coordinator` enquanto ela estiver aberta (senão ela some antes de aparecer).
5. No completion da sessão:
   - se vier uma URL de retorno, registre `print("PluggyConnect: retorno → \(url)")`;
   - se o erro for `ASWebAuthenticationSessionError.canceledLogin` (quando eu fecho a janela), **não trate como erro**: o widget continua aberto e deve detectar sozinho que a autorização terminou;
   - qualquer outro erro: `print("PluggyConnect: erro na janela de autorização → \(error.localizedDescription)")`.
6. Implemente também, no `Coordinator` (que já é `WKNavigationDelegate`), `webView(_:decidePolicyFor:decisionHandler:)` só para **registrar** no console navegações do quadro principal para fora do arquivo local (`print("PluggyConnect: navegação → \(url)")`) e **permitir** todas (`.allow`). Isso é só diagnóstico.

## Regras

1. Altere **só** `Pluggy/ConnectBankView.swift`. **Não** mexa em `pluggy_connect_ios.html`, `PluggyConnectBridge.swift`, `RootView.swift`, nos arquivos de `backend/`, nas configurações do projeto (nada de URL Types, capabilities ou Info.plist nesta rodada), no `FinanceApp.swift` nem no `AppDelegate.swift`.
2. Não adicione pacotes. `AuthenticationServices` e `WebKit` são da Apple.
3. Não registre no console tokens, o `connectToken` nem dados pessoais: só URLs de navegação.
4. Não faça commit nem push.

## Como verificar

1. Compile para o simulador:
   `xcodebuild -project app_desenrola_agora.xcodeproj -scheme app_desenrola_agora -destination 'platform=iOS Simulator,name=iPhone 17' build`
   O resultado esperado é **BUILD SUCCEEDED**.
2. Me diga quais arquivos alterou e como eu testo:
   - no simulador (**Cmd+R**), **Configurações → Conectar novo banco → MeuPluggy → Conectar**;
   - deve aparecer uma janela do sistema pedindo para "usar pluggy.ai para entrar" (ou parecido) e, em seguida, a página do Meu Pluggy;
   - depois de autorizar, fechar a janela se ela não fechar sozinha e observar se o widget mostra sucesso e se as contas aparecem em "Contas conectadas";
   - em qualquer caso, olhar o painel de baixo do Xcode e copiar as linhas que começam com `PluggyConnect:`.
