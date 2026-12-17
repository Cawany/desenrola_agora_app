import Foundation
import Testing
@testable import app_desenrola_agora

@MainActor
struct CalculadoraResumoTests {
    private let hoje = dia(2026, 12, 16)

    private var exemplos: [Transacao] {
        [
            transacao(100, "mercado"),
            transacao(50, "lazer", em: dia(2026, 12, 12)),
            transacao(1000, "receitas", tipo: "RECEITA"),
            transacao(200, "transferencias"),
            transacao(70, "transferencias", tipo: "RECEITA"), // recebido: não é saída
            transacao(300, "entre_minhas_contas"),
            transacao(300, "entre_minhas_contas", tipo: "RECEITA"),
            transacao(800, "pagamento_fatura"),
            transacao(400, "investimentos"),
            transacao(999, "mercado", em: dia(2026, 11, 30)), // outro mês
            transacao(25, "mercado", oculta: true),
        ]
    }

    private func resumo(
        _ lista: [Transacao], _ periodo: PeriodoResumo? = nil, inicio: Int = 1,
        transferencias: Bool = false, entreContas: Bool = false
    ) -> ResumoFinanceiro {
        CalculadoraResumo.calcular(
            lista, periodo: periodo ?? .mes(contendo: hoje), diaInicioMes: inicio,
            incluirTransferencias: transferencias, contarEntreContasComoGasto: entreContas,
            calendario: calendarioSP
        )
    }

    @Test func totaisPorTipo() {
        let r = resumo(exemplos)
        #expect(r.gastos == 150)
        #expect(r.entradas == 1000)
        #expect(r.transferencias == 200)
        #expect(r.saidas == 350)
        #expect(r.total == 150)
        #expect(r.quantidade == 2)
    }

    @Test func chaveIncluirTransferenciasSoSomaParaOutraPessoa() {
        let r = resumo(exemplos, transferencias: true)
        #expect(r.total == 350)
        #expect(r.gastos == 150)
    }

    @Test func chaveEntreContasNaoValeParaFaturaNemInvestimento() {
        #expect(resumo(exemplos, entreContas: true).gastos == 450)
    }

    @Test func faturaNuncaSomaComTudoLigado() {
        let r = resumo([transacao(800, "pagamento_fatura")], transferencias: true, entreContas: true)
        #expect(r.total == 0 && r.saidas == 0)
    }

    @Test(arguments: [false, true])
    func detalhesSomamOTotal(incluir: Bool) {
        let r = resumo(exemplos, transferencias: incluir)
        #expect(r.porCategoria.reduce(0) { $0 + $1.valor } == r.total)
        #expect(r.porDia.reduce(0) { $0 + $1.valor } == r.total)
        #expect(r.porMes.reduce(0) { $0 + $1.valor } == r.total)
        #expect(r.porDestinatario.reduce(0) { $0 + $1.valor } == r.total)
    }

    @Test func mesComecandoNoDia10() {
        let lista = [
            transacao(1, "mercado", em: dia(2026, 12, 9, hora: 23)),
            transacao(2, "mercado", em: dia(2026, 12, 10, hora: 0)),
            transacao(4, "mercado", em: dia(2027, 1, 9, hora: 23)),
            transacao(8, "mercado", em: dia(2027, 1, 10, hora: 0)),
        ]
        #expect(resumo(lista, inicio: 10).total == 6)
        // Antes do dia 10, ainda vale o mês que começou em novembro.
        #expect(resumo(lista, .mes(contendo: dia(2026, 12, 5)), inicio: 10).total == 1)
        #expect(resumo(lista, inicio: 10).porDia.count == 31)
    }

    @Test func seteDiasDeCalendario() {
        let lista = [
            transacao(1, "mercado", em: dia(2026, 12, 9, hora: 23)),
            transacao(2, "mercado", em: dia(2026, 12, 10, hora: 0)),
            transacao(4, "mercado", em: dia(2026, 12, 16, hora: 23)),
        ]
        let r = resumo(lista, .ultimos7Dias(ate: hoje))
        #expect(r.total == 6)
        #expect(r.porDia.map(\.valor) == [2, 0, 0, 0, 0, 0, 4])
    }

    @Test(arguments: [1, 10])
    func anoTem12Meses(inicio: Int) {
        let lista = [
            transacao(5, "mercado", em: dia(2026, 3, 20)),
            transacao(7, "mercado", em: dia(2026, 12, 15)),
            transacao(9, "mercado", em: dia(2025, 12, 31)),
        ]
        let r = resumo(lista, .ano(contendo: hoje), inicio: inicio)
        #expect(r.porMes.count == 12)
        #expect(r.porMes[2].valor == 5 && r.porMes[11].valor == 7)
        #expect(r.total == 12)
    }

    @Test func semDados() {
        let r = resumo([])
        #expect(r.total == 0 && r.porCategoria.isEmpty && r.porDestinatario.isEmpty)
        #expect(r.porDia.count == 31)
    }

    @Test func agrupaPorDestinatario() {
        let grupos = CalculadoraResumo.agruparPorDestinatario([
            // Mesma chave, descrições diferentes
            transacao(10, "moradia", loja: "PIX 1", chave: "doc_1", nome: "Imobiliária Lar"),
            transacao(20, "moradia", loja: "PIX 2", chave: "doc_1", nome: "Imobiliária Lar"),
            // Sem chave: junta pelo nome limpo
            transacao(40, "mercado", loja: "COMPRA CARTAO VISA - SUPERLAR LJ 08 - DOCTO: 500139"),
            transacao(5, "mercado", loja: "COMPRA CARTAO VISA - SUPERLAR LJ 02 - DOCTO: 777123"),
        ])
        #expect(grupos.map(\.nome) == ["Superlar", "Imobiliária Lar"])
        #expect(grupos.map(\.valor) == [45, 30])
        #expect(grupos.map(\.transacoes.count) == [2, 2])
    }

    @Test func mesmaPessoaPorFormasDiferentesViraUmGrupo() {
        let grupos = CalculadoraResumo.agruparPorDestinatario([
            transacao(10, "mercado", loja: "PIX ENVIADO - DES  ANA SOUZA 12/05", chave: "desc_PIX_ENVIADO_DES_ANA_SOUZA"),
            transacao(20, "mercado", loja: "PIX QR CODE ESTATICO - DES  Ana Souza 13/05", chave: "desc_PIX_QR_CODE"),
            transacao(30, "mercado", loja: "PIX", chave: "doc_1", nome: "Ana Souza"),
        ])
        #expect(grupos.map(\.valor) == [60])
    }

    @Test func homonimosComDocumentosDiferentesNaoSeMisturam() {
        let grupos = CalculadoraResumo.agruparPorDestinatario([
            transacao(10, "mercado", chave: "doc_1", nome: "Ana Souza"),
            transacao(20, "mercado", chave: "doc_2", nome: "Ana Souza"),
        ])
        #expect(grupos.map(\.valor) == [20, 10])
    }
}
