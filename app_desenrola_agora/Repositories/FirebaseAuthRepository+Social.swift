import Foundation
import UIKit
import AuthenticationServices
import CryptoKit
import FirebaseCore
import FirebaseAuth
import GoogleSignIn

/// Acréscimos ao `FirebaseAuthRepository`: login com Google e Apple, e-mail de
/// confirmação, recuperação de senha e tradução dos erros do Firebase.
/// Os métodos originais (`criarConta`, `login`, `logout`...) não mudaram.
extension FirebaseAuthRepository: AutenticacaoSocial {

    // MARK: Google

    func entrarComGoogle() async throws(ErroAuth) -> ResultadoLoginSocial {
        // O client ID vem do GoogleService-Info.plist (chave CLIENT_ID), nunca do código.
        guard let clientID = FirebaseApp.app()?.options.clientID, !clientID.isEmpty else {
            print("LoginGoogle: CLIENT_ID ausente no GoogleService-Info.plist")
            throw .provedorNaoConfigurado
        }
        // Sem o URL scheme registrado o SDK do Google encerra o app; checamos antes.
        let esquemaEsperado = clientID.split(separator: ".").reversed().joined(separator: ".")
        guard Self.urlSchemeRegistrado(esquemaEsperado) else {
            print("LoginGoogle: URL scheme do Google ausente (GOOGLE_REVERSED_CLIENT_ID)")
            throw .provedorNaoConfigurado
        }
        guard let tela = JanelaAtiva.controladorNoTopo() else { throw .outro }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)

        let resultadoGoogle: GIDSignInResult
        do {
            resultadoGoogle = try await GIDSignIn.sharedInstance.signIn(withPresenting: tela)
        } catch {
            let ns = error as NSError
            if ns.domain == kGIDSignInErrorDomain, ns.code == GIDSignInError.canceled.rawValue {
                throw .cancelado
            }
            throw classificar(error)
        }

        guard let idToken = resultadoGoogle.user.idToken?.tokenString else { throw .outro }
        let credencial = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: resultadoGoogle.user.accessToken.tokenString
        )
        return try await entrar(com: credencial)
    }

    // MARK: Apple

    func entrarComApple() async throws(ErroAuth) -> ResultadoLoginSocial {
        let nonce = Self.nonceAleatorio()
        let pedido = ASAuthorizationAppleIDProvider().createRequest()
        pedido.requestedScopes = [.fullName, .email]
        pedido.nonce = Self.sha256(nonce)

        let credencialApple: ASAuthorizationAppleIDCredential
        do {
            credencialApple = try await AutorizacaoApple().pedir(pedido)
        } catch let erro as ASAuthorizationError where erro.code == .canceled {
            throw .cancelado
        } catch {
            print("LoginApple: falha na autorização → \((error as NSError).code)")
            throw (error as? ASAuthorizationError)?.code == .unknown ? ErroAuth.provedorNaoConfigurado : ErroAuth.outro
        }

        guard let tokenData = credencialApple.identityToken,
              let idToken = String(data: tokenData, encoding: .utf8) else { throw .outro }

        // A Apple só manda nome e e-mail no PRIMEIRO login: passar `fullName`
        // aqui faz o Firebase guardar o nome nesse momento.
        let credencial = OAuthProvider.appleCredential(
            withIDToken: idToken,
            rawNonce: nonce,
            fullName: credencialApple.fullName
        )
        return try await entrar(com: credencial)
    }

    // MARK: E-mail

    func enviarConfirmacaoDeEmail() async {
        guard let usuario = Auth.auth().currentUser, !usuario.isEmailVerified else { return }
        do {
            try await usuario.sendEmailVerification()
        } catch {
            print("Auth: não foi possível enviar o e-mail de confirmação (\((error as NSError).code))")
        }
    }

    func enviarRecuperacaoDeSenha(email: String) async throws(ErroAuth) {
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            throw classificar(error)
        }
    }

    // MARK: Erros

    func classificar(_ erro: Error) -> ErroAuth {
        if let erroAuth = erro as? ErroAuth { return erroAuth }
        let ns = erro as NSError
        guard ns.domain == AuthErrors.domain, let codigo = AuthErrorCode(rawValue: ns.code) else {
            return ns.domain == NSURLErrorDomain ? .semConexao : .outro
        }
        switch codigo {
        case .invalidEmail: return .emailInvalido
        case .wrongPassword, .userNotFound, .invalidCredential, .userDisabled: return .credenciaisInvalidas
        case .emailAlreadyInUse: return .emailJaCadastrado
        case .weakPassword: return .senhaFraca
        case .accountExistsWithDifferentCredential, .credentialAlreadyInUse: return .contaComOutroMetodo
        case .networkError, .tooManyRequests: return .semConexao
        case .operationNotAllowed: return .provedorNaoConfigurado
        default: return .outro
        }
    }

    // MARK: Apoio

    private func entrar(com credencial: AuthCredential) async throws(ErroAuth) -> ResultadoLoginSocial {
        do {
            let resultado = try await Auth.auth().signIn(with: credencial)
            return ResultadoLoginSocial(
                usuario: Usuario(uid: resultado.user.uid, email: resultado.user.email ?? ""),
                contaNova: resultado.additionalUserInfo?.isNewUser ?? false
            )
        } catch {
            throw classificar(error)
        }
    }

    private static func urlSchemeRegistrado(_ esquema: String) -> Bool {
        let tipos = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        return tipos
            .flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
            .contains { $0.caseInsensitiveCompare(esquema) == .orderedSame }
    }

    /// Texto aleatório de uso único exigido pelo Firebase no login com a Apple.
    private static func nonceAleatorio(tamanho: Int = 32) -> String {
        let caracteres = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var gerador = SystemRandomNumberGenerator()
        return String((0..<tamanho).map { _ in caracteres.randomElement(using: &gerador)! })
    }

    private static func sha256(_ texto: String) -> String {
        SHA256.hash(data: Data(texto.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - Janela do sistema da Apple em formato async

/// Abre a janela "Iniciar sessão com a Apple" e devolve a credencial.
private final class AutorizacaoApple: NSObject, ASAuthorizationControllerDelegate,
                                      ASAuthorizationControllerPresentationContextProviding {
    private var continuacao: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?
    private var controlador: ASAuthorizationController?

    func pedir(_ pedido: ASAuthorizationAppleIDRequest) async throws -> ASAuthorizationAppleIDCredential {
        try await withCheckedThrowingContinuation { continuacao in
            self.continuacao = continuacao
            let controlador = ASAuthorizationController(authorizationRequests: [pedido])
            controlador.delegate = self
            controlador.presentationContextProvider = self
            self.controlador = controlador // referência forte enquanto a janela estiver aberta
            controlador.performRequests()
        }
    }

    func authorizationController(controller: ASAuthorizationController,
                                 didCompleteWithAuthorization authorization: ASAuthorization) {
        if let credencial = authorization.credential as? ASAuthorizationAppleIDCredential {
            continuacao?.resume(returning: credencial)
        } else {
            continuacao?.resume(throwing: ASAuthorizationError(.unknown))
        }
        continuacao = nil
        controlador = nil
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        continuacao?.resume(throwing: error)
        continuacao = nil
        controlador = nil
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        JanelaAtiva.janela() ?? ASPresentationAnchor()
    }
}

// MARK: - Janela ativa

enum JanelaAtiva {
    static func janela() -> UIWindow? {
        let cenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let cena = cenas.first { $0.activationState == .foregroundActive } ?? cenas.first
        return cena?.keyWindow ?? cena?.windows.first
    }

    /// Tela que está por cima de todas, para apresentar a janela do Google.
    static func controladorNoTopo() -> UIViewController? {
        var atual = janela()?.rootViewController
        while let apresentado = atual?.presentedViewController { atual = apresentado }
        return atual
    }
}
