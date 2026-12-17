import Foundation
@testable import app_desenrola_agora

/// Calendário fixo: os testes não dependem do fuso nem da data de quem roda.
let calendarioSP: Calendar = {
    var calendario = Calendar(identifier: .gregorian)
    calendario.timeZone = TimeZone(identifier: "America/Sao_Paulo")!
    return calendario
}()

func dia(_ ano: Int, _ mes: Int, _ dia: Int, hora: Int = 12) -> Date {
    calendarioSP.date(from: DateComponents(year: ano, month: mes, day: dia, hour: hora))!
}

@MainActor
func transacao(
    _ valor: Double, _ categoriaId: String?, em data: Date = dia(2026, 12, 10),
    tipo: String = "DESPESA", loja: String = "LOJA", categoria: String = "",
    chave: String? = nil, nome: String? = nil, oculta: Bool? = nil
) -> Transacao {
    Transacao(
        id: UUID().uuidString, valor: valor, loja: loja, categoria: categoria,
        data: Int64(data.timeIntervalSince1970 * 1000), tipo: tipo,
        categoriaId: categoriaId, favorecidoChave: chave, favorecidoNome: nome, ocultoRelatorios: oculta
    )
}
