import Foundation
import Observation

enum PeriodoFiltro {
    case mesAtual, mesPassado, ultimos7Dias, anoAtual, tudo
}

@Observable
final class TransacaoViewModel {
    private let repository: TransacaoRepository
    private let categorizacao = CategorizacaoRepository()

    private(set) var viewState: TransacaoViewState = .carregando
    private(set) var categorias: [Categoria] = [
        Categoria(id: "1", nome: "Alimentação"),
        Categoria(id: "2", nome: "Transporte"),
        Categoria(id: "3", nome: "Lazer"),
        Categoria(id: "4", nome: "Saúde"),
        Categoria(id: "5", nome: "Moradia")
    ]

    private var tarefaObservacao: Task<Void, Never>?

    init(repository: TransacaoRepository) {
        self.repository = repository
        observarTransacoes()
    }

    deinit { tarefaObservacao?.cancel() }

    private func observarTransacoes() {
        tarefaObservacao = Task {
            do {
                for try await lista in repository.observarTransacoes() {
                    viewState = .sucesso(transacoes: lista)
                }
            } catch {
                viewState = .erro(mensagem: error.localizedDescription)
            }
        }
    }

    func adicionarTransacao(_ transacao: Transacao) {
        Task {
            do {
                try await repository.salvarTransacao(transacao)
            } catch {
                viewState = .erro(mensagem: error.localizedDescription)
            }
        }
    }

    func adicionarCategoria(nome: String) {
        categorias.append(Categoria(id: UUID().uuidString, nome: nome))
    }

    func atualizarCategoria(id: String, novoNome: String) {
        if let index = categorias.firstIndex(where: { $0.id == id }) {
            categorias[index].nome = novoNome
        }
    }

    func excluirCategoria(id: String) {
        categorias.removeAll { $0.id == id }
    }

    // MARK: - Fase 2: corrigir categoria

    /// Corrige a categoria de uma transação. Ela passa a ser "editada à mão" e o servidor nunca mais muda.
    /// Com `lembrar`, grava a memória do favorecido e aplica a nova categoria às OUTRAS transações
    /// do mesmo favorecido que não foram editadas à mão. Devolve quantas outras foram atualizadas.
    @discardableResult
    func corrigirCategoria(_ transacao: Transacao, para nova: CategoriaDefinicao, lembrar: Bool) async throws -> Int {
        try await categorizacao.corrigirCategoria(transacaoId: transacao.id, para: nova)

        guard lembrar, let chave = transacao.favorecidoChave else { return 0 }
        try await categorizacao.lembrar(
            chave: chave,
            nomeFavorecido: transacao.favorecidoNome ?? transacao.loja,
            categoria: nova
        )

        guard case .sucesso(let todas) = viewState else { return 0 }
        let parecidas = todas.filter {
            $0.id != transacao.id
                && $0.favorecidoChave == chave
                && !$0.categoriaEditadaAMao
                && $0.categoriaId != nova.id
        }
        for outra in parecidas {
            try await categorizacao.aplicarMemoria(transacaoId: outra.id, categoria: nova)
        }
        return parecidas.count
    }

    // MARK: - Métricas

    /// Só o que é gasto de verdade: tira receitas, pagamento de fatura,
    /// transferências entre as próprias contas e investimentos (Fase 2).
    private func gastos(_ transacoes: [Transacao]) -> [Transacao] {
        transacoes.filter { !$0.isReceita && $0.contaNoTotal }
    }

    func totalGasto(no transacoes: [Transacao]) -> Double {
        gastos(transacoes).reduce(0) { $0 + $1.valor }
    }

    /// Agrupa pelo id da categoria (e não pelo texto cru), do maior para o menor.
    func valorPorCategoria(_ transacoes: [Transacao]) -> [(categoria: String, valor: Double)] {
        let agrupadoPorId = Dictionary(grouping: gastos(transacoes)) { $0.categoriaDefinicao.id }
        return agrupadoPorId
            .map { _, lista in
                (categoria: lista[0].categoriaDefinicao.nomeExibicao,
                 valor: lista.reduce(0) { $0 + $1.valor })
            }
            .sorted { $0.valor > $1.valor }
    }

    func gastoPorDia(_ transacoes: [Transacao]) -> [(dia: String, valor: Double)] {
        let formato = DateFormatter()
        formato.dateFormat = "dd/MM"
        formato.locale = Locale(identifier: "pt_BR")

        let agrupado = Dictionary(grouping: gastos(transacoes)) {
            formato.string(from: $0.dataComoDate)
        }
        return agrupado.map { (dia: $0.key, valor: $0.value.reduce(0) { $0 + $1.valor }) }
    }

    func topLojas(_ transacoes: [Transacao], limite: Int = 5) -> [(loja: String, valor: Double)] {
        let agrupado = Dictionary(grouping: gastos(transacoes)) { $0.loja }
        return agrupado
            .map { (loja: $0.key, valor: $0.value.reduce(0) { $0 + $1.valor }) }
            .sorted { $0.valor > $1.valor }
            .prefix(limite)
            .map { $0 }
    }
}

/// Equivalente à função solta `filtrarPorPeriodo` do Kotlin.
func filtrar(_ transacoes: [Transacao], por periodo: PeriodoFiltro) -> [Transacao] {
    let calendario = Calendar.current
    let agora = Date()

    switch periodo {
    case .mesAtual:
        return transacoes.filter {
            calendario.isDate($0.dataComoDate, equalTo: agora, toGranularity: .month)
        }
    case .mesPassado:
        guard let mesPassado = calendario.date(byAdding: .month, value: -1, to: agora) else { return [] }
        return transacoes.filter {
            calendario.isDate($0.dataComoDate, equalTo: mesPassado, toGranularity: .month)
        }
    case .ultimos7Dias:
        guard let seteDiasAtras = calendario.date(byAdding: .day, value: -7, to: agora) else { return [] }
        return transacoes.filter { $0.dataComoDate >= seteDiasAtras }
    case .anoAtual:
        return transacoes.filter {
            calendario.isDate($0.dataComoDate, equalTo: agora, toGranularity: .year)
        }
    case .tudo:
        return transacoes
    }
}
