import SwiftUI

// MARK: - Design tokens da nova identidade (telas de entrada)
//
// Fonte única das cores, tipos e medidas das telas de abertura, boas-vindas,
// cadastro e login. As telas novas NÃO usam cores fixas: sempre estes tokens.

/// Cores da marca (tabela "Cores" da especificação).
enum Marca {
    static let brand900 = Color(hex: 0x2E1065) // texto escuro sobre fundos claros
    static let brand800 = Color(hex: 0x3B0764) // roxo mais profundo
    static let brand700 = Color(hex: 0x4C1D95) // fundo principal das telas de entrada
    static let brand650 = Color(hex: 0x5B21B6) // cartões/caixas sobre o fundo, letra D
    static let brand600 = Color(hex: 0x6D28D9) // fundo do ícone, trilhos, círculos numerados
    static let brand500 = Color(hex: 0x7C3AED) // destaques
    static let brand450 = Color(hex: 0x8B5CF6) // alça da carteira
    static let brand400 = Color(hex: 0xA78BFA) // cartão da frente, bordas secundárias, costura
    static let brand300 = Color(hex: 0xC4B5FD) // destaques claros, "agora" no logo
    static let brand200 = Color(hex: 0xDDD0FF) // cartão de trás
    static let brand150 = Color(hex: 0xE9DFFF) // textos secundários sobre roxo, campos carregando
    static let brand100 = Color(hex: 0xF3EEFF) // corpo da carteira, cartões claros

    static let textoApoio = Color(hex: 0xD8C8FF) // text.onBrandMuted
    static let divisor = Color(hex: 0x7C5BC4)
    static let branco = Color(hex: 0xFFFFFF)
    static let fundoApple = Color(hex: 0x0B0613)  // apple.bg
    static let placeholder = Color(hex: 0x8A7DA6)
    static let sobreposicao = Color(hex: 0x0B0613, opacity: 0.6) // overlay

    static let erroBorda = Color(hex: 0xF87171)        // error.border
    static let erroTextoSobreMarca = Color(hex: 0xFECACA) // error.textOnBrand
    static let erroIcone = Color(hex: 0xFCA5A5)        // error.icon / senha fraca
    static let erroFaixaFundo = Color(hex: 0xFEE2E2)   // error.bannerBg
    static let erroFaixaTexto = Color(hex: 0x7F1D1D)   // error.bannerText
    static let erroFaixaIcone = Color(hex: 0xB91C1C)   // error.bannerIcon
}

/// Medidas e formas (seção "Medidas e formas").
enum MedidasEntrada {
    static let margemLateral: CGFloat = 24
    static let margemSuperior: CGFloat = 56
    static let margemSuperiorBoasVindas: CGFloat = 72
    static let margemInferior: CGFloat = 36

    static let alturaBotao: CGFloat = 56
    static let raioBotao: CGFloat = 16
    static let alturaCampo: CGFloat = 56
    static let raioCampo: CGFloat = 14
    static let bordaCampo: CGFloat = 2

    static let espacoEntreBotoes: CGFloat = 12
    static let espacoRotuloCampo: CGFloat = 8
    static let areaToqueMinima: CGFloat = 44
}

/// Escala tipográfica com a Plus Jakarta Sans.
/// `relativeTo` faz o texto acompanhar o tamanho de fonte do sistema.
enum TipoEntrada {
    enum Peso: String {
        case regular = "PlusJakartaSans-Regular"
        case semibold = "PlusJakartaSans-SemiBold"
        case bold = "PlusJakartaSans-Bold"
        case extrabold = "PlusJakartaSans-ExtraBold"
    }

    static func fonte(_ tamanho: CGFloat, _ peso: Peso, relativoA estilo: Font.TextStyle = .body) -> Font {
        .custom(peso.rawValue, size: tamanho, relativeTo: estilo)
    }

    static let titulo = fonte(30, .extrabold, relativoA: .largeTitle)          // h1
    static let nomeApp = fonte(38, .extrabold, relativoA: .largeTitle)
    static let subtitulo = fonte(16, .regular)
    static let fraseBoasVindas = fonte(17, .regular)
    static let botaoPrincipal = fonte(17, .bold)
    static let botaoSecundario = fonte(16, .bold)
    static let rotuloCampo = fonte(14, .semibold, relativoA: .subheadline)
    static let textoCampo = fonte(16, .regular)
    static let mensagem = fonte(14, .regular, relativoA: .subheadline)          // ajuda e erro
    static let link = fonte(14, .semibold, relativoA: .subheadline)
    static let legal = fonte(12, .regular, relativoA: .caption)
    static let etapa = fonte(13, .semibold, relativoA: .footnote)
    static let secao = fonte(17, .bold, relativoA: .headline)

    /// Espaço extra entre linhas para chegar à altura de linha pedida
    /// (ex.: 1.5 em 16 px → 8 px a mais que o tamanho da fonte).
    static func entrelinha(_ tamanho: CGFloat, alturaDeLinha: CGFloat) -> CGFloat {
        max(0, tamanho * alturaDeLinha - tamanho * 1.2)
    }
}
