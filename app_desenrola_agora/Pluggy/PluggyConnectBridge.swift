import Foundation
import WebKit

/// Equivalente à `PluggyConnectBridge.kt`.
///
/// Diferença importante: `@JavascriptInterface` no Android expõe TRÊS
/// métodos separados que o JavaScript chama diretamente. O WKWebView tem UM
/// ÚNICO ponto de entrada — `userContentController(_:didReceive:)` — que
/// recebe todas as mensagens; cabe a nós distinguir qual evento é qual. Por
/// isso o HTML do widget (veja `pluggy_connect_ios.html`) manda um payload
/// com um campo "evento", em vez de chamar três funções diferentes.
final class PluggyConnectBridge: NSObject, WKScriptMessageHandler {
    private let aoConectar: (String) -> Void
    private let aoErrar: (String) -> Void
    private let aoFechar: () -> Void
    /// Abre a página de autorização do banco/MeuPluggy (OAuth).
    private let aoAbrirAutorizacao: (URL) -> Void

    /// Precisa ser IDÊNTICO ao nome usado em
    /// `window.webkit.messageHandlers.<nome>.postMessage(...)` no HTML —
    /// o mesmo papel do nome `"AndroidBridge"` no `addJavascriptInterface`.
    static let nomeDoCanal = "pluggyBridge"

    init(
        aoConectar: @escaping (String) -> Void,
        aoErrar: @escaping (String) -> Void,
        aoFechar: @escaping () -> Void,
        aoAbrirAutorizacao: @escaping (URL) -> Void
    ) {
        self.aoConectar = aoConectar
        self.aoErrar = aoErrar
        self.aoFechar = aoFechar
        self.aoAbrirAutorizacao = aoAbrirAutorizacao
    }

    /// Equivalente conjunto às três funções `@JavascriptInterface` do Android.
    /// Diferente de lá, não precisamos de `Handler(Looper.getMainLooper())`
    /// aqui — o WKWebView já garante que este método roda na main thread.
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let corpo = message.body as? [String: Any],
              let evento = corpo["evento"] as? String else { return }

        switch evento {
        case "sucesso":
            if let itemId = corpo["itemId"] as? String {
                aoConectar(itemId)
            }
        case "erro":
            aoErrar(corpo["mensagem"] as? String ?? "Erro desconhecido")
        case "fechar":
            aoFechar()
        case "abrirOauth":
            // Só aceita endereços HTTPS vindos do widget.
            if let texto = corpo["url"] as? String,
               let url = URL(string: texto),
               url.scheme?.lowercased() == "https" {
                aoAbrirAutorizacao(url)
            }
        case "diagnostico":
            // DIAGNÓSTICO TEMPORÁRIO: o HTML já manda o texto sem tokens nem dados pessoais.
            print("PluggyConnect: diagnóstico → \(corpo["detalhe"] as? String ?? "(vazio)")")
        default:
            break
        }
    }
}
