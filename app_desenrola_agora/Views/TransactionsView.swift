import SwiftUI

struct TransactionsView: View {
    let viewModel: TransacaoViewModel

    @State private var periodoSelecionado: PeriodoFiltro = .mesAtual
    @State private var categoriaSelecionada: String?
    @State private var transacaoEditando: Transacao?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Transações").font(.title2)
                Text("Toque numa transação para corrigir a categoria").foregroundStyle(.gray)

                switch viewModel.viewState {
                case .carregando:
                    ProgressView()
                case .erro(let mensagem):
                    Text(mensagem)
                case .sucesso(let todas):
                    let categorias = Array(Set(todas.map { $0.categoriaDefinicao.nomeExibicao })).sorted()

                    HStack {
                        Picker("Período", selection: $periodoSelecionado) {
                            Text("Este mês").tag(PeriodoFiltro.mesAtual)
                            Text("Mês passado").tag(PeriodoFiltro.mesPassado)
                            Text("Últimos 7 dias").tag(PeriodoFiltro.ultimos7Dias)
                            Text("Este ano").tag(PeriodoFiltro.anoAtual)
                            Text("Todas").tag(PeriodoFiltro.tudo)
                        }
                        .pickerStyle(.menu)

                        Picker("Categoria", selection: $categoriaSelecionada) {
                            Text("Todas as categorias").tag(String?.none)
                            ForEach(categorias, id: \.self) { cat in
                                Text(cat).tag(String?.some(cat))
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    let porPeriodo = viewModel.transacoes(todas, no: periodoSelecionado)
                    let filtradas = (categoriaSelecionada.map { cat in
                        porPeriodo.filter { $0.categoriaDefinicao.nomeExibicao == cat }
                    } ?? porPeriodo)
                        .sorted { $0.data > $1.data }

                    TransactionList(transacoes: filtradas, aoTocar: { transacaoEditando = $0 })
                }
            }
            .padding(16)
        }
        .sheet(item: $transacaoEditando) { transacao in
            EditarCategoriaSheet(transacao: transacao, viewModel: viewModel)
        }
    }
}
