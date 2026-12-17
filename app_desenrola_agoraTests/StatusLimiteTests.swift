import Testing
@testable import app_desenrola_agora

@MainActor
struct StatusLimiteTests {
    @Test func abaixoDe80() {
        #expect(StatusLimite.de(gasto: 79.99, limite: 100) == .dentro(percentual: 79, restam: 20.01))
        #expect(StatusLimite.de(gasto: 0, limite: 100) == .dentro(percentual: 0, restam: 100))
    }

    @Test func de80a100() {
        #expect(StatusLimite.de(gasto: 80, limite: 100) == .perto(percentual: 80))
        #expect(StatusLimite.de(gasto: 100, limite: 100) == .perto(percentual: 100))
    }

    @Test func acimaDe100() {
        #expect(StatusLimite.de(gasto: 100.01, limite: 100) == .passou(excesso: 0.01))
        #expect(StatusLimite.de(gasto: 150, limite: 100) == .passou(excesso: 50))
    }

    @Test func semLimite() {
        #expect(StatusLimite.de(gasto: 50, limite: nil) == nil)
        #expect(StatusLimite.de(gasto: 50, limite: 0) == nil)
    }
}
