import SwiftUI
import UIKit

/// Telas que entram na pilha de navegação do fluxo de entrada.
enum EtapaEntrada: Hashable {
    case cadastroEscolha
    case cadastroEmail
    case cadastroSenha(email: String)
    case loginEscolha
    case loginEmail(emailPreenchido: String?)
}

/// Como a conta foi criada (muda o aviso da tela "Conta criada").
enum TipoContaCriada: Equatable {
    case email(String)
    case google
    case apple
}

/// Estado do fluxo de entrada: pilha de telas e atalhos entre cadastro e login.
@Observable
final class FluxoEntrada {
    var caminho: [EtapaEntrada] = []
    /// Quando preenchido, mostra "Conta criada" no lugar da pilha (não dá para voltar).
    var contaCriada: TipoContaCriada?
    /// E-mail que o Firebase recusou por já ter conta (mensagem na etapa de e-mail).
    var emailJaCadastrado: String?

    func voltar() { if !caminho.isEmpty { caminho.removeLast() } }

    /// "Já tem conta? Entrar": Voltar a partir daqui leva às boas-vindas.
    func irParaLogin() { caminho = [.loginEscolha] }
    /// "Ainda não tem conta? Criar conta".
    func irParaCadastro() { caminho = [.cadastroEscolha] }
    /// "Este e-mail já tem uma conta. Entrar?": abre o login de e-mail já preenchido.
    func irParaLoginComEmail(_ email: String) { caminho = [.loginEscolha, .loginEmail(emailPreenchido: email)] }
}

/// Raiz do fluxo de entrada: abertura animada/boas-vindas e as telas de cadastro e login.
struct FluxoEntradaView: View {
    let authViewModel: AuthViewModel
    /// A animação de abertura toca uma vez por abertura do app.
    @Binding var aberturaJaTocou: Bool

    @State private var fluxo = FluxoEntrada()

    var body: some View {
        Group {
            if let tipo = fluxo.contaCriada {
                ContaCriadaView(tipo: tipo, aoConcluir: { authViewModel.liberarEntrada() })
                    .transition(.opacity)
            } else {
                NavigationStack(path: $fluxo.caminho) {
                    BoasVindasView(
                        animar: !aberturaJaTocou,
                        usuarioLogado: authViewModel.usuario != nil && !authViewModel.segurarFluxoDeEntrada,
                        aoTerminarAbertura: { aberturaJaTocou = true },
                        aoCriarConta: { fluxo.caminho.append(.cadastroEscolha) },
                        aoJaTenhoConta: { fluxo.caminho.append(.loginEscolha) }
                    )
                    .navigationDestination(for: EtapaEntrada.self) { etapa in
                        destino(etapa)
                    }
                }
            }
        }
        .environment(fluxo)
        .environment(authViewModel)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2) // acompanha a fonte do sistema com limite
        .animation(.easeInOut(duration: 0.25), value: fluxo.contaCriada)
        #if DEBUG
        .onAppear(perform: abrirTelaDeDemonstracao)
        #endif
    }

    #if DEBUG
    /// Só em builds de desenvolvimento: abre direto uma tela, para conferir com o Figma.
    /// Uso: rodar com o argumento `-telaEntradaDemo <nome>` (Edit Scheme → Arguments).
    /// Nomes: cadastroEscolha, cadastroEmail, cadastroSenha, loginEscolha, loginEmail,
    /// contaCriadaEmail, contaCriadaGoogle, contaCriadaApple.
    private func abrirTelaDeDemonstracao() {
        guard let nome = UserDefaults.standard.string(forKey: "telaEntradaDemo") else { return }
        aberturaJaTocou = true
        switch nome {
        case "cadastroEscolha": fluxo.caminho = [.cadastroEscolha]
        case "cadastroEmail": fluxo.caminho = [.cadastroEscolha, .cadastroEmail]
        case "cadastroSenha": fluxo.caminho = [.cadastroEscolha, .cadastroEmail, .cadastroSenha(email: "voce@exemplo.com")]
        case "loginEscolha": fluxo.caminho = [.loginEscolha]
        case "loginEmail": fluxo.caminho = [.loginEscolha, .loginEmail(emailPreenchido: nil)]
        case "contaCriadaEmail": fluxo.contaCriada = .email("voce@exemplo.com")
        case "contaCriadaGoogle": fluxo.contaCriada = .google
        case "contaCriadaApple": fluxo.contaCriada = .apple
        default: break
        }
    }
    #endif

    @ViewBuilder
    private func destino(_ etapa: EtapaEntrada) -> some View {
        switch etapa {
        case .cadastroEscolha: EscolhaFormaView(modo: .cadastro)
        case .cadastroEmail: CadastroEmailView()
        case .cadastroSenha(let email): CadastroSenhaView(email: email)
        case .loginEscolha: EscolhaFormaView(modo: .login)
        case .loginEmail(let email): LoginEmailView(emailInicial: email ?? "")
        }
    }
}

// MARK: - Gesto de voltar com a barra de navegação escondida

/// As telas de entrada escondem a barra (o botão Voltar é próprio), o que desliga
/// o gesto de deslizar da borda para voltar. Isto o liga de novo.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
