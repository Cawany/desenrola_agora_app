import Foundation

/// Situação de uma categoria em relação ao limite do mês.
enum StatusLimite: Equatable {
    /// Abaixo de 80%.
    case dentro(percentual: Int, restam: Double)
    /// De 80% a 100%, inclusive.
    case perto(percentual: Int)
    /// Acima de 100%.
    case passou(excesso: Double)

    /// `nil` quando não há limite definido.
    static func de(gasto: Double, limite: Double?) -> StatusLimite? {
        guard let limite, limite > 0 else { return nil }
        // Em centavos inteiros, para 80% exatos não virarem 79,999%.
        let gastoCentavos = Int((gasto * 100).rounded())
        let limiteCentavos = Int((limite * 100).rounded())
        guard limiteCentavos > 0 else { return nil }

        let percentual = gastoCentavos * 100 / limiteCentavos
        if gastoCentavos > limiteCentavos {
            return .passou(excesso: Double(gastoCentavos - limiteCentavos) / 100)
        }
        if gastoCentavos * 100 >= limiteCentavos * 80 { return .perto(percentual: percentual) }
        return .dentro(percentual: percentual, restam: Double(limiteCentavos - gastoCentavos) / 100)
    }
}
