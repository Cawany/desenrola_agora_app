import Foundation

/// Documento único `usuarios/{uid}/preferencias/geral`.
/// Todos os campos são opcionais: o documento pode não existir ou estar incompleto.
struct Preferencias: Codable, Equatable {
    var orcamentoMensal: Double? = nil
    var diaInicioMes: Int? = nil
    var ocultarValoresAoAbrir: Bool? = nil
    var entrarComFaceID: Bool? = nil
    var contarEntreContasComoGasto: Bool? = nil

    /// De 1 a 28 (existe em todos os meses). Padrão: 1.
    var diaInicioMesEfetivo: Int { min(max(diaInicioMes ?? 1, 1), 28) }
}
