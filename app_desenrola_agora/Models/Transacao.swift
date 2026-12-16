import Foundation

/// Equivalente ao `data class Transacao` do Android — reescrito a partir do
/// arquivo real `Transacao.kt`. `data` é um `Int64` (milissegundos desde epoch).
///
/// Fase 2: quatro campos novos de categorização. São OPCIONAIS de propósito:
/// documentos antigos não têm esses campos e, se eles fossem obrigatórios,
/// o app descartaria essas transações ao ler o Firestore.
struct Transacao: Codable, Identifiable, Equatable {
    var id: String = ""
    var userId: String = ""
    var valor: Double = 0.0
    var loja: String = ""
    var categoria: String = ""
    var banco: String = ""
    var formaPagamento: String = ""
    var data: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var tipo: String = "DESPESA"

    // Fase 2: categorização (gravados pelo servidor e pela tela "Corrigir categoria")
    var categoriaId: String? = nil       // id do CategoryCatalog, ex.: "delivery"
    var categoriaFonte: String? = nil    // "usuario", "regra", "marca"... (veja CategoriaFonte)
    var favorecidoChave: String? = nil   // chave da memória do favorecido
    var favorecidoNome: String? = nil    // nome para mostrar ("Imobiliária Lar")

    /// Conveniência que não existe no Kotlin original.
    var dataComoDate: Date {
        Date(timeIntervalSince1970: Double(data) / 1000)
    }

    /// Equivalente exato ao `fun isReceita(): Boolean` do Kotlin.
    var isReceita: Bool {
        if tipo.caseInsensitiveCompare("RECEITA") == .orderedSame
            || tipo.caseInsensitiveCompare("ENTRADA") == .orderedSame {
            return true
        }
        let c = categoria.lowercased()
        let l = loja.lowercased()
        return c.contains("salary") || c.contains("salário") || c.contains("salario") || c.contains("renda")
            || l.contains("salario") || l.contains("salário")
    }
}
