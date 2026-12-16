import Foundation

/// Equivalente exato ao `AuthRepository.kt` real. Diferença em relação ao
/// palpite do lote anterior: `criarConta`/`login` devolvem o `Usuario` em
/// caso de sucesso (equivalente ao `Result<Usuario>` do Kotlin), não só
/// confirmação de que deu certo.
protocol AuthRepository {
    func observarUsuarioLogado() -> AsyncStream<Usuario?>
    func criarConta(email: String, senha: String) async -> Result<Usuario, Error>
    func login(email: String, senha: String) async -> Result<Usuario, Error>
    func logout()
}

// MARK: - Nova identidade: login social, e-mail de confirmação e erros traduzidos
//
// Acréscimos ao contrato original (os métodos acima continuam iguais).

/// Erros de autenticação já traduzidos para o que as telas precisam mostrar.
enum ErroAuth: Error, Equatable {
    case emailInvalido
    case credenciaisInvalidas      // e-mail ou senha incorretos (não dizemos qual)
    case emailJaCadastrado
    case senhaFraca
    case contaComOutroMetodo       // e-mail já usado com outra forma de entrar
    case semConexao
    case cancelado                 // a pessoa fechou a janela do Google/Apple
    case provedorNaoConfigurado    // Google/Apple ainda não ligados no projeto
    case outro
}

/// Resultado de um login com Google ou Apple.
struct ResultadoLoginSocial {
    let usuario: Usuario
    /// `true` quando a conta acabou de ser criada neste login.
    let contaNova: Bool
}

protocol AutenticacaoSocial {
    func entrarComGoogle() async throws(ErroAuth) -> ResultadoLoginSocial
    func entrarComApple() async throws(ErroAuth) -> ResultadoLoginSocial
    /// Envia o link de confirmação para o e-mail do usuário logado (melhor esforço).
    func enviarConfirmacaoDeEmail() async
    func enviarRecuperacaoDeSenha(email: String) async throws(ErroAuth)
    /// Traduz um erro devolvido por `criarConta`/`login` para `ErroAuth`.
    func classificar(_ erro: Error) -> ErroAuth
}
