import SwiftUI

// MARK: - Design tokens das abas (Início, Transações, Gastos, Categorias, "+" e Configurações)
//
// Fonte única de cores, fontes e medidas das abas, com par claro/escuro.
// As telas de entrada (login) têm os próprios tokens, em `EntradaTokens.swift`.

/// Um par de cores de categoria: o ícone e o fundo do círculo atrás dele.
struct CorDeCategoria {
    let icone: Color
    let fundo: Color
}

enum CorAbas {
    // Marca: superfícies
    /// Bloco de resumo do Início e do orçamento. Texto branco por cima.
    static let brand700 = Color(claro: 0x4C1D95, escuro: 0x4C1D95)
    /// Cartões dentro do bloco roxo.
    static let brand650 = Color(claro: 0x5B21B6, escuro: 0x5B21B6)
    /// Botão principal, botão "+" e bloco de Gastos. Texto branco por cima.
    static let brand600 = Color(claro: 0x6D28D9, escuro: 0x6D28D9)
    /// Barra de limite "ok".
    static let brand500 = Color(claro: 0x7C3AED, escuro: 0xA78BFA)
    /// Barras do gráfico e borda de item selecionado.
    static let brand400 = Color(claro: 0xA78BFA, escuro: 0xA78BFA)
    /// Barras de meses não selecionados.
    static let brand300 = Color(claro: 0xC4B5FD, escuro: 0x7C6BB5)
    /// Bordas de chips e filtros, trilho de chave desligada.
    static let brand200 = Color(claro: 0xDDD0FF, escuro: 0x4A3F66)
    /// Fundo da aba ativa e selos.
    static let brand150 = Color(claro: 0xEDE4FF, escuro: 0x3A3150)
    /// Fundos de segmentados, divisórias leves, trilhos de barra.
    static let brand100 = Color(claro: 0xF3EEFF, escuro: 0x3A3150)
    /// Fundos de cartões e blocos de gráfico.
    static let brand50 = Color(claro: 0xFAF7FF, escuro: 0x221D33)

    // Papéis que precisam de outra cor no escuro (o roxo da marca some no fundo preto)
    /// Links e textos clicáveis.
    static let acao = Color(claro: 0x6D28D9, escuro: 0xC4B5FD)
    /// Títulos de grupo e barra selecionada do gráfico.
    static let destaque = Color(claro: 0x4C1D95, escuro: 0xDDD0FF)
    /// Ícone da aba ativa.
    static let iconeAtivo = Color(claro: 0x5B21B6, escuro: 0xDDD0FF)
    /// Fundo de chip ou aba-pílula selecionada. Texto branco por cima.
    static let chipSelecionado = Color(claro: 0x4C1D95, escuro: 0x6D28D9)

    // Fundos
    static let fundoTela = Color(.systemBackground)
    /// Barra de abas e menu rápido.
    static let barra = Color(claro: 0xFFFFFF, escuro: 0x221D33)

    // Textos
    static let textoPrimario = Color(claro: 0x1E1433, escuro: 0xF4F1FA)
    static let textoSecundario = Color(claro: 0x6B5B85, escuro: 0xA9A4B8)
    static let textoTerciario = Color(claro: 0x574A72, escuro: 0xC9C3D6)
    /// Só sobre os blocos roxos, que são iguais nos dois modos.
    static let textoSobreRoxo = Color(hex: 0xFFFFFF)

    // Tipos de transação
    static let entrada = Color(claro: 0x15803D, escuro: 0x4ADE80)
    static let entradaFundo = Color(claro: 0xDCFCE7, escuro: 0x14351F)
    static let transferencia = Color(claro: 0x475569, escuro: 0xCBD5E1)
    static let transferenciaFundo = Color(claro: 0xE2E8F0, escuro: 0x334155)

    // Limites e avisos
    static let pertoBarra = Color(claro: 0xD97706, escuro: 0xFBBF24)
    static let pertoTexto = Color(claro: 0xB45309, escuro: 0xFBBF24)
    static let passouBarra = Color(claro: 0xDC2626, escuro: 0xF87171)
    static let passouTexto = Color(claro: 0xB91C1C, escuro: 0xFCA5A5)
    static let avisoFundo = Color(claro: 0xFFF7ED, escuro: 0x3A2412)
    static let avisoBorda = Color(claro: 0xFED7AA, escuro: 0x7C4A1E)
    static let avisoTexto = Color(claro: 0x7C2D12, escuro: 0xFED7AA)
}

/// Cores de categoria: as 7 da especificação e a paleta das categorias criadas pela pessoa.
enum PaletaCategoria {
    static let roxo = par(0x7C3AED, 0xEDE4FF, 0xC4B5FD, 0x35255F)
    static let azul = par(0x2563EB, 0xDBEAFE, 0x93C5FD, 0x1E2F52)
    static let verde = par(0x15803D, 0xDCFCE7, 0x86EFAC, 0x14351F)
    static let laranja = par(0xEA580C, 0xFFEDD5, 0xFDBA74, 0x43240F)
    static let rosa = par(0xDB2777, 0xFCE7F3, 0xF9A8D4, 0x451A33)
    static let ambar = par(0xB45309, 0xFEF3C7, 0xFBBF24, 0x3D2C0B)
    static let turquesa = par(0x0F766E, 0xCCFBF1, 0x5EEAD4, 0x12383A)
    static let cinza = par(0x475569, 0xE2E8F0, 0xCBD5E1, 0x334155)
    /// Só da categoria "Transferências" (um cinza mais claro que o da paleta).
    static let transferencias = par(0x64748B, 0xE2E8F0, 0xCBD5E1, 0x334155)

    private static func par(
        _ icone: UInt, _ fundo: UInt, _ iconeEscuro: UInt, _ fundoEscuro: UInt
    ) -> CorDeCategoria {
        CorDeCategoria(
            icone: Color(claro: icone, escuro: iconeEscuro),
            fundo: Color(claro: fundo, escuro: fundoEscuro)
        )
    }
}

/// Plus Jakarta Sans nas abas. Todas acompanham o tamanho de fonte do sistema.
/// O projeto não tem o peso 500: onde a especificação pede 500, use regular ou semibold.
enum TipoAbas {
    static let tituloTela = TipoEntrada.fonte(26, .extrabold, relativoA: .largeTitle) // tracking -0,4
    static let tituloSecao = TipoEntrada.fonte(18, .extrabold, relativoA: .title3)
    static let valorDestaque = TipoEntrada.fonte(36, .extrabold, relativoA: .largeTitle)
    static let texto = TipoEntrada.fonte(15, .regular)
    static let textoForte = TipoEntrada.fonte(15, .bold)
    static let legenda = TipoEntrada.fonte(13, .regular, relativoA: .footnote)
    static let legendaMenor = TipoEntrada.fonte(12, .regular, relativoA: .caption)
}

enum MedidasAbas {
    static let margemLateral: CGFloat = 20
    static let raioCartao: CGFloat = 18
    static let raioBloco: CGFloat = 24
    static let circuloIcone: CGFloat = 42
    static let areaToqueMinima: CGFloat = 44

    static let alturaBarra: CGFloat = 64
    static let margemBarra: CGFloat = 16
    static let margemInferiorBarra: CGFloat = 4
    static let espacoBarra: CGFloat = 12
}
