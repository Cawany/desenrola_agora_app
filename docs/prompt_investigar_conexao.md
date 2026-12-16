# Prompt para o Claude Code: investigar por que o "Conectar" do MeuPluggy não faz nada

> Cole no Claude Code, aberto na pasta `/Users/cw/Documents/app_desenrola_agora/`, a frase:
> **"Leia `docs/prompt_investigar_conexao.md` e faça o que ele pede."**

---

## Seu papel nesta tarefa

Você vai **investigar com evidências** antes de consertar. Eu sou iniciante: explique cada passo em português simples, diga **onde** cada coisa acontece (💻 Terminal, 🔨 Xcode, 🌐 navegador) e, quando precisar que eu rode o app e copie algo, diga exatamente o quê.

**Não invente.** Separe sempre: o que você **confirmou** (no código, nos registros ou na documentação), o que é **hipótese** e o que **falta testar**.

## O sintoma

Projeto iOS **Desenrola Agora** (SwiftUI, iOS 27, Swift 5, isolamento padrão `MainActor`, pastas sincronizadas com o disco). Testes no simulador iPhone 17.

1. No app: **Configurações → Conectar novo banco** abre o widget **Pluggy Connect**.
2. Escolho **MeuPluggy** → **Continuar** → aparece "Verificação de Segurança", com o texto "Ao clicar em Conectar, iremos direcioná-lo ao site do MeuPluggy".
3. Toco em **Conectar**: **nada acontece.** Nenhuma janela abre, nenhuma mensagem aparece.
4. No console do Xcode, com o filtro `PluggyConnect`, **não aparece nenhuma linha**.

Com o banco de teste (Sandbox) a conexão funciona, porque usuário e senha são digitados dentro do widget.

## O que já foi feito (rodada 1)

Em `app_desenrola_agora/Pluggy/ConnectBankView.swift` (struct `PluggyWebView`):
- `config.preferences.javaScriptCanOpenWindowsAutomatically = true`;
- `webView.uiDelegate = context.coordinator`;
- `webView(_:createWebViewWith:for:windowFeatures:)` registra `PluggyConnect: janela pedida → …` e abre a URL numa `ASWebAuthenticationSession` (`callbackURLScheme: "desenrolaagora"`), retornando `nil`;
- `decidePolicyFor` registra `PluggyConnect: navegação → …`, mas **só do quadro principal**.

Nada disso registrou nada. Então o widget **não chegou a pedir janela nova ao app**, ou pediu de um jeito que esses pontos não pegam.

### Arquivos envolvidos
- `app_desenrola_agora/Pluggy/ConnectBankView.swift`: o `WKWebView` e o `Coordinator`.
- `app_desenrola_agora/Pluggy/pluggy_connect_ios.html`: carrega `https://cdn.pluggy.ai/pluggy-connect/latest/pluggy-connect.js` e cria `new PluggyConnect({ connectToken, includeSandbox: true, onSuccess, onError, onClose })`. A página é carregada como **arquivo local** (`loadFileURL`), e o widget roda num **iframe** de outro domínio.
- `app_desenrola_agora/Pluggy/PluggyConnectBridge.swift`: canal `pluggyBridge`, eventos `sucesso`, `erro`, `fechar`.
- `backend/lib/pluggy/cliente.js`: `criarConnectToken(clientUserId)` chama `POST /connect_token` com `{ options: { clientUserId } }`. O servidor é publicado na Vercel com `vercel --prod`, que **eu** rodo.

## Hipóteses para investigar (confirme ou descarte cada uma)

- **H1 · Pop-up bloqueado dentro do iframe.** O widget roda num iframe de outro domínio. Se o iframe não tiver `allow-popups` no `sandbox`, ou se o `window.open` acontecer **depois** de uma chamada de rede (sem "gesto do usuário"), o WebKit pode bloquear em silêncio, antes de chegar ao `uiDelegate`.
- **H2 · Navegação dentro do iframe.** O widget pode trocar a página **dentro do próprio iframe** (`location.href`), e o registro atual só olha o quadro principal.
- **H3 · Falta o `oauthRedirectUri` no Connect Token.** O guia de OAuth da Pluggy (<https://docs.pluggy.ai/docs/oauth-support-guide>) diz que, em celular, é preciso informar `oauthRedirectUri` em `options` do Connect Token, e que para apps nativos dá para usar um deep link. Pode ser que, em ambiente móvel e sem esse campo, o widget não siga adiante.
- **H4 · O widget avisa por evento e espera que a página abra a URL.** Talvez o Pluggy Connect mande um evento (por um callback como `onEvent`, ou por `postMessage`) com a URL de autorização, esperando que a página hospedeira a abra.
- **H5 · Página local (`file://`).** Carregar o HTML como arquivo local pode atrapalhar a comunicação entre a página e o iframe ou a abertura de janelas.

## O que fazer

### Etapa 1 · Pesquisa (sem mudar código)
1. Leia a documentação oficial da Pluggy sobre o **Pluggy Connect** (opções do widget, callbacks como `onEvent`/`onOpen`, eventos de OAuth, uso em WebView/iOS) e o guia de OAuth acima. Comece por <https://docs.pluggy.ai>.
2. Se existir um SDK ou exemplo **oficial** para iOS nativo ou WebView, veja como ele trata o OAuth. **Não instale nada**: só leia.
3. Me dê um resumo curto: o que a documentação **confirma** sobre cada hipótese, com o link de cada afirmação.

### Etapa 2 · Diagnóstico no app (mudanças só para registrar)
Acrescente registros para descobrir o que o widget faz quando toco em **Conectar**. Tudo com o prefixo `PluggyConnect:` e **sem registrar tokens nem dados pessoais** (só nomes de eventos, URLs e atributos):

1. **`pluggy_connect_ios.html`:**
   - um callback `onEvent` (se a documentação confirmar que existe), repassando ao app o **nome** de cada evento e as **chaves** do payload, e o valor só de campos que forem URLs;
   - uma "escuta" de `window.addEventListener('message', …)` registrando a **origem** e o **tipo** das mensagens vindas do iframe;
   - uma troca temporária de `window.open` na página que registre as chamadas e depois chame o original;
   - depois que o widget abrir, os atributos `sandbox` e `allow` do iframe do widget.
   Repasse tudo ao app por um evento novo da ponte (por exemplo, `evento: 'diagnostico'`) e imprima no console.
2. **`PluggyConnectBridge.swift`:** trate o evento novo `diagnostico` imprimindo `PluggyConnect: diagnóstico → …`. Os eventos existentes ficam como estão.
3. **`ConnectBankView.swift`:**
   - registre as navegações de **todos** os quadros (não só do principal), indicando se é o principal ou um iframe;
   - registre as navegações com `targetFrame == nil`;
   - ligue `webView.isInspectable = true`, só para diagnóstico.

Compile:
`xcodebuild -project app_desenrola_agora.xcodeproj -scheme app_desenrola_agora -destination 'platform=iOS Simulator,name=iPhone 17' build`
O resultado esperado é **BUILD SUCCEEDED**.

Depois, **me peça** para rodar o app (**Cmd+R**), repetir **Configurações → Conectar novo banco → MeuPluggy → Continuar → Conectar** e colar aqui as linhas `PluggyConnect:` do console do Xcode.

### Etapa 3 · Conclusão e proposta
Com os registros que eu colar:
1. Diga qual hipótese foi **confirmada**, com a evidência (a linha do registro).
2. Proponha a correção, explicando o que muda e por quê.
3. Se a correção mexer no **servidor** (por exemplo, `oauthRedirectUri` em `backend/lib/pluggy/cliente.js`) ou nas **configurações do app** (URL Types / deep link `desenrolaagora://` no alvo, Info.plist), **me pergunte antes de alterar**, mostrando exatamente o que vai mudar. Mudança no servidor só vale depois do `vercel --prod`, e **eu** rodo esse comando.
4. Depois de corrigido e testado, **retire** o diagnóstico temporário (troca do `window.open`, escuta de `message`, registros detalhados e `isInspectable`), mantendo só o necessário.

## Regras

1. Sem a minha confirmação, altere só `Pluggy/ConnectBankView.swift`, `Pluggy/pluggy_connect_ios.html` e `Pluggy/PluggyConnectBridge.swift`.
2. Não mexa em `FinanceApp.swift`, `AppDelegate.swift` nem nos arquivos das telas (`Views/`, `Components/`).
3. Não adicione pacotes (Swift Package Manager) nem dependências no `backend/`.
4. Nunca imprima nem salve o `connectToken`, a API key da Pluggy, senhas ou dados de conta.
5. Não faça commit nem push.
