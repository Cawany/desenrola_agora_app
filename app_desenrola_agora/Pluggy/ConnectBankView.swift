import SwiftUI
import WebKit
import AuthenticationServices
import FirebaseAuth

/// Tela para conexão de novas contas bancárias via widget Pluggy Connect.
struct ConnectBankView: View {
    let aoConectarComSucesso: (String) -> Void
    let aoFechar: () -> Void

    @State private var connectToken: String?
    @State private var erro: String?

    var body: some View {
        Group {
            if let erro {
                VStack(spacing: 16) {
                    Text(erro)
                    Button("Voltar", action: aoFechar)
                }
                .padding(24)
            } else if let connectToken {
                PluggyWebView(
                    connectToken: connectToken,
                    aoConectar: aoConectarComSucesso,
                    aoErrar: { erro = $0 },
                    aoFechar: aoFechar
                )
            } else {
                ProgressView()
            }
        }
        .task { await prepararConexao() }
    }

    private func prepararConexao() async {
        do {
            let uid = Auth.auth().currentUser?.uid
            connectToken = try await PluggyBackendClient.shared.gerarConnectToken(clientUserId: uid)
        } catch {
            erro = "Erro ao preparar conexão: \(error.localizedDescription)"
        }
    }
}

private struct PluggyWebView: UIViewRepresentable {
    let connectToken: String
    let aoConectar: (String) -> Void
    let aoErrar: (String) -> Void
    let aoFechar: () -> Void

    func makeUIView(context: Context) -> WKWebView {
        let controller = WKUserContentController()
        let coordinator = context.coordinator
        let bridge = PluggyConnectBridge(
            aoConectar: aoConectar,
            aoErrar: aoErrar,
            aoFechar: aoFechar,
            aoAbrirAutorizacao: { [weak coordinator] url in
                print("PluggyConnect: abrindo autorização → \(PluggyWebView.Coordinator.urlSegura(url))")
                coordinator?.abrirAutorizacao(em: url)
            }
        )
        controller.add(bridge, name: PluggyConnectBridge.nomeDoCanal)
        context.coordinator.bridge = bridge // mantém referência forte

        let config = WKWebViewConfiguration()
        config.userContentController = controller
        // Permite que o widget peça janelas novas (window.open / target="_blank"),
        // necessário para o MeuPluggy e os bancos do Open Finance.
        config.preferences.javaScriptCanOpenWindowsAutomatically = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.isInspectable = true // DIAGNÓSTICO TEMPORÁRIO: permite inspecionar pelo Safari

        if let url = Bundle.main.url(forResource: "pluggy_connect_ios", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(connectToken: connectToken)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate,
                             ASWebAuthenticationPresentationContextProviding {
        let connectToken: String
        var bridge: PluggyConnectBridge?
        /// Referência forte à janela de autorização enquanto ela estiver aberta.
        private var sessaoDeAutorizacao: ASWebAuthenticationSession?

        init(connectToken: String) {
            self.connectToken = connectToken
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript("iniciarConexao('\(connectToken)')")
        }

        // MARK: Diagnóstico de navegação

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            // DIAGNÓSTICO TEMPORÁRIO: registra navegações de TODOS os quadros.
            if let url = navigationAction.request.url, !url.isFileURL {
                let quadro: String
                switch navigationAction.targetFrame?.isMainFrame {
                case true?:  quadro = "principal"
                case false?: quadro = "iframe"
                case nil:    quadro = "sem quadro (targetFrame nil → janela nova)"
                }
                let gesto = navigationAction.navigationType == .linkActivated ? ", toque em link" : ""
                print("PluggyConnect: navegação [\(quadro)\(gesto)] → \(Self.urlSegura(url))")
            }
            decisionHandler(.allow)
        }

        // MARK: Janelas novas pedidas pelo widget

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            guard let url = navigationAction.request.url else { return nil }
            print("PluggyConnect: janela pedida → \(Self.urlSegura(url))")
            abrirAutorizacao(em: url)
            return nil // não cria um segundo WKWebView
        }

        func abrirAutorizacao(em url: URL) {
            sessaoDeAutorizacao?.cancel()

            let sessao = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: "desenrolaagora"
            ) { [weak self] urlDeRetorno, erro in
                Task { @MainActor in
                    self?.sessaoDeAutorizacao = nil
                }
                if let urlDeRetorno {
                    print("PluggyConnect: retorno → \(Self.urlSegura(urlDeRetorno))")
                }
                if let erro {
                    if let erroDaSessao = erro as? ASWebAuthenticationSessionError,
                       erroDaSessao.code == .canceledLogin {
                        // Fechar a janela não é erro: o widget continua aberto
                        // e deve detectar sozinho que a autorização terminou.
                        return
                    }
                    print("PluggyConnect: erro na janela de autorização → \(erro.localizedDescription)")
                }
            }
            sessao.presentationContextProvider = self
            sessao.prefersEphemeralWebBrowserSession = false
            sessaoDeAutorizacao = sessao
            sessao.start()
        }

        /// Texto da URL para o console sem os valores dos parâmetros
        /// (o endereço do widget pode carregar o connectToken).
        static func urlSegura(_ url: URL) -> String {
            guard var partes = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
                return "(url inválida)"
            }
            partes.queryItems = partes.queryItems?.map { URLQueryItem(name: $0.name, value: "…") }
            if partes.fragment != nil { partes.fragment = "…" }
            partes.user = nil
            partes.password = nil
            return partes.string ?? "(url inválida)"
        }

        // MARK: ASWebAuthenticationPresentationContextProviding

        func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
            let cenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let cena = cenas.first { $0.activationState == .foregroundActive } ?? cenas.first
            return cena?.keyWindow ?? cena?.windows.first ?? ASPresentationAnchor()
        }
    }
}
