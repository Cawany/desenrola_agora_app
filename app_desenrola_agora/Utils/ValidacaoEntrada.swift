import Foundation

/// Validação de e-mail e regras de senha do cadastro.
/// Funções puras (sem tela nem servidor), prontas para testes unitários.
enum ValidacaoEntrada {

    // MARK: E-mail

    private static let padraoEmail = #/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/#

    /// Remove espaços nas pontas e confere o formato `nome@dominio.ext`.
    static func emailValido(_ texto: String) -> Bool {
        let limpo = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        return limpo.wholeMatch(of: padraoEmail) != nil
    }

    static func emailLimpo(_ texto: String) -> String {
        texto.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Senha

    enum RegraSenha: CaseIterable, Hashable {
        case tamanho, maiuscula, numero, especial

        var texto: String {
            switch self {
            case .tamanho: "Pelo menos 8 caracteres"
            case .maiuscula: "Uma letra maiúscula"
            case .numero: "Um número"
            case .especial: "Um caractere especial (!@#$%)"
            }
        }

        func atendida(por senha: String) -> Bool {
            switch self {
            case .tamanho: senha.count >= 8
            case .maiuscula: senha.contains { $0.isUppercase }
            case .numero: senha.contains { $0.isNumber }
            // Especial = qualquer caractere que não seja letra, número ou espaço.
            case .especial: senha.contains { !$0.isLetter && !$0.isNumber && !$0.isWhitespace }
            }
        }
    }

    static func regrasAtendidas(_ senha: String) -> Set<RegraSenha> {
        Set(RegraSenha.allCases.filter { $0.atendida(por: senha) })
    }

    static func senhaValida(_ senha: String) -> Bool {
        regrasAtendidas(senha).count == RegraSenha.allCases.count
    }

    enum ForcaSenha: Equatable {
        case fraca, media, forte

        var rotulo: String {
            switch self {
            case .fraca: "Fraca"
            case .media: "Média"
            case .forte: "Forte"
            }
        }
    }

    /// 0–1 regra: fraca · 2–3: média · 4: forte. `nil` quando o campo está vazio.
    static func forca(_ senha: String) -> ForcaSenha? {
        guard !senha.isEmpty else { return nil }
        switch regrasAtendidas(senha).count {
        case 0...1: return .fraca
        case 2...3: return .media
        default: return .forte
        }
    }
}
