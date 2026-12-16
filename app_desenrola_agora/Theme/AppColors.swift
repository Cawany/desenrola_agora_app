import SwiftUI

/// Pequeno helper que falta nativamente no SwiftUI: criar uma Color a partir
/// de um hex, do mesmo jeito que `Color(0xFFCCCCFF)` funciona direto no Compose.
extension Color {
    init(hex: UInt, opacity: Double = 1) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// Equivalente ao Color.kt do Android.
enum AppColors {
    static let blackPrimary = Color(hex: 0x000000)
    static let purplePrimary = Color(hex: 0xCCCCFF)
    static let purple80 = Color(hex: 0xD0BCFF)
    static let purpleGrey80 = Color(hex: 0xCCC2DC)
    static let pink80 = Color(hex: 0xEFB8C8)
    static let purple40 = Color(hex: 0x6650A4)
    static let purpleGrey40 = Color(hex: 0x625B71)
    static let pink40 = Color(hex: 0x7D5260)
}

// MARK: Paletas lilas - design system

extension AppColors {
    static let purpleDark_1 = Color(hex: 0x6D28D9)
    static let purpleLight_1 = Color(hex: 0xA78BFA)
    static let purpleLight_2 = Color(hex: 0xD6C7FF)
    static let purpleLight_3 = Color(hex: 0xE9E3FF)
    static let lightPurple_1 = Color(hex: 0xF5F3FF)
}

// papel das cores design system
enum AtribuicaoDasCores {
    /// Botão "+", ícone da engrenagem, ícone da aba selecionada.
    static let destaque = AppColors.purpleDark_1
    /// Ícones das abas não selecionadas.
    static let inativo = AppColors.purpleLight_1
    /// Pílula atrás da aba selecionada.
    static let abaSelecionada = AppColors.purpleLight_2
    /// Card "Gasto do mês".
    static let gastoDoMes = AppColors.purpleLight_3
    /// Círculo atrás da engrenagem.
    static let engrenagemIcon = AppColors.purpleLight_3
    /// Superfícies suaves (ex.: linhas de transação, se quiser tingi-las — hoje cinza do sistema).
    static let superficiesClaras = AppColors.lightPurple_1
}

// MARK: - Cores adaptáveis (modo claro e escuro)

extension Color {
    /// Cria uma cor que muda sozinha conforme o modo do iPhone:
    /// usa `claro` no modo claro e `escuro` no modo escuro.
    init(claro: UInt, escuro: UInt) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: escuro))
                : UIColor(Color(hex: claro))
        })
    }
}

/// Cores que se adaptam ao modo claro/escuro (usadas no Dashboard e no gráfico da Home).
enum CoresAdaptaveis {
    /// Fundo da tela (branco no claro, preto do sistema no escuro).
    static let fundoTela = Color(.systemBackground)
    /// Cartões, seletor de período e cartão do gráfico da Home.
    static let superficie = Color(claro: 0xF5F3FF, escuro: 0x221D33)
    /// Trilho da barra de progresso e tracinho dos dias sem gasto.
    static let trilho = Color(claro: 0xE9E3FF, escuro: 0x3A3150)
    /// Textos cinza (secundários).
    static let textoSecundario = Color(claro: 0x6B6878, escuro: 0xA9A4B8)
    /// Fundo do item ativo do seletor e quadrado da posição no ranking.
    static let seletorAtivo = Color(claro: 0xFFFFFF, escuro: 0x3A3150)
    /// Texto do item ativo do seletor.
    static let textoDestaque = Color(claro: 0x4C1D95, escuro: 0xE9E3FF)
}
