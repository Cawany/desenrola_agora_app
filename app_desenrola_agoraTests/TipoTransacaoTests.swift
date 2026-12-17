import Testing
@testable import app_desenrola_agora

@MainActor
struct TipoTransacaoTests {
    @Test(arguments: [
        ("entre_minhas_contas", "DESPESA", TipoTransacao.transferencia(.entreMinhasContas), "Transferência"),
        ("pagamento_fatura", "DESPESA", .transferencia(.entreMinhasContas), "Pagamento de fatura"),
        ("investimentos", "DESPESA", .transferencia(.entreMinhasContas), "Investimento"),
        ("transferencias", "DESPESA", .transferencia(.paraOutraPessoa), "Transferência"),
        ("receitas", "RECEITA", .entrada, "Entrada"),
        ("receitas", "DESPESA", .entrada, "Entrada"),
        ("mercado", "RECEITA", .entrada, "Entrada"),
        ("mercado", "DESPESA", .gasto, "Gasto"),
        ("u_abc", "DESPESA", .gasto, "Gasto"),
        // A categoria vem antes do sentido do dinheiro.
        ("pagamento_fatura", "RECEITA", .transferencia(.entreMinhasContas), "Pagamento de fatura"),
        ("investimentos", "RECEITA", .transferencia(.entreMinhasContas), "Investimento"),
    ])
    func tabela(id: String, tipo: String, esperado: TipoTransacao, rotulo: String) {
        let t = transacao(10, id, tipo: tipo)
        #expect(TipoTransacao.de(t) == esperado)
        #expect(t.rotuloDoTipo == rotulo)
    }

    @Test func pixParaMoradiaEhGasto() {
        var pix = transacao(900, "moradia", loja: "PIX ENVIADO CONDOMINIO")
        pix.formaPagamento = "PIX"
        #expect(TipoTransacao.de(pix) == .gasto)
    }

    /// Paliativo até a Rodada 5: o servidor marca compras no cartão como transferência.
    @Test(arguments: ["CREDITO", "DEBITO"])
    func compraNoCartaoNuncaEhTransferencia(forma: String) {
        var compra = transacao(80, "transferencias", loja: "COMPRA CARTAO MERCADINHO")
        compra.formaPagamento = forma
        #expect(TipoTransacao.de(compra) == .gasto)
        #expect(compra.categoriaIdEfetivo == "outros")
        #expect(compra.categoriaDefinicao.id == "outros")
        #expect(compra.rotuloDoTipo == "Gasto")

        let resumo = CalculadoraResumo.calcular([compra], periodo: .tudo)
        #expect(resumo.gastos == 80)
        #expect(resumo.transferencias == 0)
        #expect(resumo.porCategoria.map(\.categoria.id) == ["outros"])
    }

    @Test func pixMarcadoComoTransferenciaContinuaTransferencia() {
        var pix = transacao(80, "transferencias", loja: "PIX ENVIADO")
        pix.formaPagamento = "PIX"
        #expect(TipoTransacao.de(pix) == .transferencia(.paraOutraPessoa))
    }

    @Test func descricaoNaoDecideEntrada() {
        #expect(TipoTransacao.de(transacao(50, "restaurantes", loja: "BAR DO SALARIO")) == .gasto)
    }

    @Test func documentoAntigoUsaOTextoDaCategoria() {
        let fatura = transacao(500, nil, categoria: "Cartão de crédito")
        #expect(TipoTransacao.de(fatura) == .transferencia(.entreMinhasContas))
        #expect(TipoTransacao.de(transacao(500, nil, categoria: "Alimentação")) == .gasto)
    }
}
