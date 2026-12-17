import SwiftUI

/// Fase 2: folha para corrigir a categoria de uma transação e, se quiser,
/// lembrar a escolha para as próximas transações do mesmo favorecido.
struct EditarCategoriaSheet: View {
    let transacao: Transacao
    let viewModel: TransacaoViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var escolhida: String
    @State private var lembrar = true
    @State private var salvando = false
    @State private var erro: String?

    init(transacao: Transacao, viewModel: TransacaoViewModel) {
        self.transacao = transacao
        self.viewModel = viewModel
        let atual = transacao.categoriaDefinicao.id
        _escolhida = State(initialValue: CategoryCatalog.porId(atual) != nil ? atual : "outros")
    }

    private var podeLembrar: Bool { transacao.favorecidoChave != nil }
    private var nomeFavorecido: String { transacao.favorecidoNome ?? transacao.loja }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Descrição", value: transacao.loja)
                    LabeledContent("Valor", value: formatarMoeda(transacao.valor))
                }

                Section("Categoria") {
                    Picker("Categoria", selection: $escolhida) {
                        ForEach(CategoryCatalog.todas) { definicao in
                            Label(definicao.nomeExibicao, systemImage: definicao.icone)
                                .tag(definicao.id)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                if podeLembrar {
                    Section {
                        Toggle("Lembrar para \(nomeFavorecido)", isOn: $lembrar)
                    } footer: {
                        Text("As próximas transações de \(nomeFavorecido) já chegam nesta categoria, inclusive no aviso do Telegram.")
                    }
                }

                if let erro {
                    Section { Text(erro).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Corrigir categoria")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", action: salvar).disabled(salvando)
                }
            }
        }
    }

    private func salvar() {
        guard let nova = CategoryCatalog.porId(escolhida) else { return }
        salvando = true
        Task {
            do {
                try await viewModel.corrigirCategoria(transacao, para: nova, lembrar: podeLembrar && lembrar)
                dismiss()
            } catch {
                erro = "Não foi possível salvar: \(error.localizedDescription)"
                salvando = false
            }
        }
    }
}
