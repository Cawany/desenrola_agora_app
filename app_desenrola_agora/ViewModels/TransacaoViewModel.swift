import Foundation
import Observation

enum PeriodoFiltro {
    case mesAtual, mesPassado, ultimos7Dias, anoAtual, tudo

    func periodoResumo(hoje: Date = Date(), calendario: Calendar = .current) -> PeriodoResumo {
        switch self {
        case .mesAtual: return .mes(contendo: hoje)
        case .mesPassado:
            return .mes(contendo: calendario.date(byAdding: .month, value: -1, to: hoje) ?? hoje)
        case .ultimos7Dias: return .ultimos7Dias(ate: hoje)
        case .anoAtual: return .ano(contendo: hoje)
        case .tudo: return .tudo
        }
    }
}

@Observable
final class TransacaoViewModel {
    private let repository: TransacaoRepository
    private let categorizacao = CategorizacaoRepository()

    private(set) var viewState: TransacaoViewState = .carregando
    /// Padrões até as regras do Firestore serem publicadas e o `PreferenciasRepository` ser ligado.
    private(set) var preferencias = Preferencias()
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

    // MARK: - Totais

    /// Todos os números das telas saem daqui (e, por baixo, da `CalculadoraResumo`).
    func resumo(_ transacoes: [Transacao], periodo: PeriodoFiltro) -> ResumoFinanceiro {
        CalculadoraResumo.calcular(
            transacoes,
            periodo: periodo.periodoResumo(),
            diaInicioMes: preferencias.diaInicioMesEfetivo,
            contarEntreContasComoGasto: preferencias.contarEntreContasComoGasto ?? false
        )
    }

    /// Transações do período, inclusive as que não somam (para as listas).
    func transacoes(_ transacoes: [Transacao], no periodo: PeriodoFiltro) -> [Transacao] {
        CalculadoraResumo.filtrar(
            transacoes,
            periodo: periodo.periodoResumo(),
            diaInicioMes: preferencias.diaInicioMesEfetivo
        )
    }
}
