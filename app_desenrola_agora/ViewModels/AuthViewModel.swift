import Foundation
import Observation

/// Equivalente à `AuthViewModel` do Android.
///
/// Nota: no Android, a `AuthViewModelFactory.kt` existe porque o
/// `ViewModelProvider` do sistema exige um construtor sem argumentos para
/// poder recriar o ViewModel sozinho (ex.: rotação de tela). No SwiftUI,
/// quem guarda o ciclo de vida é a própria View (via `@State`), então um
/// `init` recebendo o repositório por injeção de dependência já resolve —
/// não existe (nem é necessário) um `AuthViewModelFactory.swift`.
@Observable
final class AuthViewModel {
    private let repository: AuthRepository

    private(set) var usuario: Usuario?
    private(set) var erro: String?

    /// Enquanto `true`, o app continua no fluxo de entrada mesmo com usuário
    /// logado (para mostrar a tela "Conta criada" depois do cadastro).
    var segurarFluxoDeEntrada = false
    /// Acesso ao repositório pelas funções do fluxo novo (extensão abaixo).
    var repositorioAuth: AuthRepository { repository }
    var repositorioSocial: AutenticacaoSocial? { repository as? AutenticacaoSocial }

    private var tarefaObservacao: Task<Void, Never>?

    init(repository: AuthRepository) {
        self.repository = repository
        observarUsuario()
    }

    deinit {
        tarefaObservacao?.cancel()
    }

    private func observarUsuario() {
        tarefaObservacao = Task {
            for await usuarioAtual in repository.observarUsuarioLogado() {
                usuario = usuarioAtual
            }
        }
    }

    func criarConta(email: String, senha: String) {
        Task {
            erro = nil
            if case .failure(let e) = await repository.criarConta(email: email, senha: senha) {
                erro = e.localizedDescription
            }
        }
    }

    func login(email: String, senha: String) {
        Task {
            erro = nil
            if case .failure(let e) = await repository.login(email: email, senha: senha) {
                erro = e.localizedDescription
            }
        }
    }

    func logout() {
        repository.logout()
    }
}

// MARK: - Nova identidade: fluxo de entrada
//
// Acréscimos para as telas novas. Reaproveitam `criarConta`/`login` do
// repositório (a lógica de autenticação não mudou); só esperam a resposta,
// para as telas mostrarem "carregando", e traduzem os erros.

extension AuthViewModel {
    private var social: AutenticacaoSocial? { repositorioSocial }

    /// Cadastro por e-mail. Segura o fluxo de entrada para mostrar "Conta criada"
    /// (o Firebase entra na conta sozinho logo depois de criá-la).
    func cadastrar(email: String, senha: String) async -> Result<Void, ErroAuth> {
        segurarFluxoDeEntrada = true
        switch await repositorioAuth.criarConta(email: email, senha: senha) {
        case .success:
            await social?.enviarConfirmacaoDeEmail()
            return .success(())
        case .failure(let erro):
            segurarFluxoDeEntrada = false
            return .failure(traduzir(erro))
        }
    }

    func entrar(email: String, senha: String) async -> Result<Void, ErroAuth> {
        segurarFluxoDeEntrada = false
        switch await repositorioAuth.login(email: email, senha: senha) {
        case .success: return .success(())
        case .failure(let erro): return .failure(traduzir(erro))
        }
    }

    /// Login/cadastro com Google ou Apple. Devolve `true` quando a conta é nova.
    /// No cadastro, conta nova segura o fluxo para mostrar "Conta criada";
    /// conta que já existia entra direto no app.
    func entrarComProvedor(_ provedor: ProvedorSocial, paraCadastro: Bool) async -> Result<Bool, ErroAuth> {
        guard let social else { return .failure(.provedorNaoConfigurado) }
        segurarFluxoDeEntrada = paraCadastro
        do {
            let resultado = provedor == .google
                ? try await social.entrarComGoogle()
                : try await social.entrarComApple()
            if !(paraCadastro && resultado.contaNova) { segurarFluxoDeEntrada = false }
            return .success(resultado.contaNova)
        } catch {
            segurarFluxoDeEntrada = false
            return .failure(error)
        }
    }

    func enviarRecuperacaoDeSenha(email: String) async -> Result<Void, ErroAuth> {
        guard let social else { return .failure(.provedorNaoConfigurado) }
        do {
            try await social.enviarRecuperacaoDeSenha(email: email)
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    /// "Começar agora" / "Fazer isso depois": libera a entrada no app.
    func liberarEntrada() {
        segurarFluxoDeEntrada = false
    }

    private func traduzir(_ erro: Error) -> ErroAuth {
        social?.classificar(erro) ?? .outro
    }
}
