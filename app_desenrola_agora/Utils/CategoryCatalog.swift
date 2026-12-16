import SwiftUI

/// De onde veio a categoria de uma transação (campo `categoriaFonte` no Firestore).
/// Equivale ao `categorySource` do documento de arquitetura:
/// `.usuario` = editada à mão, e o servidor NUNCA muda.
enum CategoriaFonte: String {
    case usuario, regra, estrutural, marca, mcc, pluggy, padrao
}

struct CategoriaDefinicao: Identifiable {
    let id: String
    let nomeExibicao: String
    let aliasesAntigos: [String]
    let cor: Color
    let icone: String
    /// false = não é gasto novo (pagamento de fatura, entre minhas contas, investimento):
    /// fica fora do "Gasto do mês" e do gráfico.
    let contaNoTotal: Bool
}

/// Catálogo único de categorias do app (nomes, cores e ícones).
/// CONTRATO com o servidor: os mesmos `id` e nomes de backend/lib/categorias/catalogo.js.
/// Quem DECIDE a categoria agora é o servidor; o app só exibe e deixa corrigir.
enum CategoryCatalog {
    static let todas: [CategoriaDefinicao] = [
        item("mercado", "Mercado", 0x4A90D9, "cart.fill", aliases: ["Alimentação"]),
        item("restaurantes", "Restaurantes", 0xE67E22, "fork.knife"),
        item("delivery", "Delivery", 0xFF6B6B, "takeoutbag.and.cup.and.straw.fill"),
        item("transporte", "Transporte", 0x2E8B57, "car.fill"),
        item("transporte_app", "Transporte por app", 0x27AE60, "car.circle.fill"),
        item("compras_online", "Compras online", 0xF39C12, "shippingbox.fill"),
        item("compras", "Compras", 0xD35400, "bag.fill"),
        item("assinaturas", "Assinaturas", 0xC0392B, "play.rectangle.fill"),
        item("lazer", "Lazer", 0xE74C3C, "gamecontroller.fill"),
        item("moradia", "Moradia", 0xD9A441, "house.fill"),
        item("contas_de_casa", "Contas de casa", 0xF0C05A, "bolt.fill"),
        item("celular_internet", "Celular/Internet", 0x8E44AD, "wifi", aliases: ["Telecomunicações"]),
        item("saude", "Saúde", 0x16A085, "heart.fill"),
        item("educacao", "Educação", 0x2980B9, "book.fill"),
        item("tarifas", "Tarifas e juros", 0x95A5A6, "building.columns.fill"),
        item("transferencias", "Transferências", 0x34495E, "arrow.left.arrow.right"),
        item("pagamento_fatura", "Pagamento de fatura", 0x7F8C8D, "creditcard.fill",
             total: false, aliases: ["Cartao de crédito", "Cartão de crédito"]),
        item("entre_minhas_contas", "Entre minhas contas", 0xBDC3C7, "arrow.triangle.2.circlepath",
             total: false),
        item("investimentos", "Investimentos", 0x1ABC9C, "chart.line.uptrend.xyaxis", total: false),
        item("receitas", "Receitas", 0x2E7D32, "arrow.down.circle.fill"),
        item("outros", "Outros", 0xB0AFAF, "questionmark.circle.fill"),
    ]

    private static func item(
        _ id: String, _ nome: String, _ cor: UInt, _ icone: String,
        total: Bool = true, aliases: [String] = []
    ) -> CategoriaDefinicao {
        CategoriaDefinicao(id: id, nomeExibicao: nome, aliasesAntigos: aliases,
                           cor: Color(hex: cor), icone: icone, contaNoTotal: total)
    }

    static var outros: CategoriaDefinicao {
        todas.first(where: { $0.id == "outros" })!
    }

    static func porId(_ id: String) -> CategoriaDefinicao? {
        todas.first(where: { $0.id == id })
    }

    /// Resolve qualquer texto salvo no Firestore (nome atual, id ou nome antigo).
    /// Texto desconhecido aparece como ele mesmo, com uma cor de reserva.
    static func resolver(_ textoSalvo: String) -> CategoriaDefinicao {
        if let atual = todas.first(where: {
            $0.id == textoSalvo || $0.nomeExibicao.caseInsensitiveCompare(textoSalvo) == .orderedSame
        }) {
            return atual
        }
        if let antiga = todas.first(where: { $0.aliasesAntigos.contains(textoSalvo) }) {
            return antiga
        }
        if textoSalvo.trimmingCharacters(in: .whitespaces).isEmpty {
            return outros
        }
        return CategoriaDefinicao(
            id: textoSalvo, nomeExibicao: textoSalvo, aliasesAntigos: [],
            cor: corReserva(paraTexto: textoSalvo), icone: "tag.fill", contaNoTotal: true
        )
    }

    /// Cor estável (a mesma em toda abertura do app) para categorias fora do catálogo.
    private static func corReserva(paraTexto texto: String) -> Color {
        let paleta: [Color] = [
            Color(hex: 0xCCCCFF), Color(hex: 0xB3B3E6), Color(hex: 0x9999CC),
            Color(hex: 0x8080B3), Color(hex: 0x666699)
        ]
        let soma = texto.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return paleta[abs(soma) % paleta.count]
    }
}

extension Transacao {
    /// A categoria para exibir: pelo `categoriaId` (Fase 2) ou, nos documentos antigos, pelo texto.
    var categoriaDefinicao: CategoriaDefinicao {
        if let id = categoriaId, let definicao = CategoryCatalog.porId(id) {
            return definicao
        }
        return CategoryCatalog.resolver(categoria)
    }

    /// false para pagamento de fatura, entre minhas contas e investimentos.
    var contaNoTotal: Bool { categoriaDefinicao.contaNoTotal }

    /// true quando a usuária escolheu a categoria à mão.
    var categoriaEditadaAMao: Bool { categoriaFonte == CategoriaFonte.usuario.rawValue }
}
