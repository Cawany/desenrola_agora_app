import SwiftUI

/// Tela principal do aplicativo com resumo de gastos, gráficos por categoria,
/// últimas transações e botão para disparar sincronização com o Pluggy.
struct HomeView: View {
    let viewModel: TransacaoViewModel
    let authViewModel: AuthViewModel
    let contaConectadaViewModel: ContaConectadaViewModel
    let aoAbrirConfiguracoes: () -> Void

    @State private var sincronizando = false
    @State private var mensagemSincronizacao: String?
    @State private var transacaoEditando: Transacao?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Bom dia").font(.subheadline).foregroundStyle(.gray)
                        Text("Suas finanças").font(.headline)
                    }
                    Spacer()
                    botaoConfiguracoes
                }

                switch viewModel.viewState {
                case .carregando:
                    ProgressView()
                case .erro(let mensagem):
                    Text(mensagem)
                case .sucesso(let transacoes):
                    let resumo = viewModel.resumo(transacoes, periodo: .mesAtual)
                    let gastoPorCategoria = resumo.porCategoria.map {
                        (categoria: $0.categoria.nomeExibicao, valor: $0.valor)
                    }
                    let recentes = Array(
                        transacoes.sorted { $0.dataComoDate > $1.dataComoDate }.prefix(5)
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Gasto do mês").font(.caption).foregroundStyle(.black.opacity(0.7))
                        Text(formatarMoeda(resumo.total)).font(.system(size: 32, weight: .bold)).foregroundStyle(.black)
                        Text("Veja onde seu dinheiro está indo").font(.caption).foregroundStyle(.black.opacity(0.7))
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(AtribuicaoDasCores.gastoDoMes))

                    VStack(alignment: .leading) {
                        Text("Gasto por categoria").fontWeight(.semibold)

                        VStack {
                            CategoryPieChart(dados: gastoPorCategoria)
                        }
                        .padding(26)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray, lineWidth: 1))
                    }

                    VStack(alignment: .leading) {
                        Text("Últimas transações").fontWeight(.semibold)
                        TransactionList(transacoes: recentes, aoTocar: { transacaoEditando = $0 })
                    }
                }

                Button(action: sincronizarPluggy) {
                    if sincronizando {
                        HStack {
                            ProgressView().tint(.white)
                            Text("Sincronizando...")
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        Text("Sincronizar Pluggy").frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(CorAbas.brand600)
                .disabled(sincronizando)

                if let mensagemSincronizacao {
                    Text(mensagemSincronizacao)
                        .font(.caption)
                        .foregroundStyle(mensagemSincronizacao.hasPrefix("Erro") ? CorAbas.passouTexto : CorAbas.acao)
                }
            }
            .padding(16)
        }
        .sheet(item: $transacaoEditando) { transacao in
            EditarCategoriaSheet(transacao: transacao, viewModel: viewModel)
        }
    }

    private var botaoConfiguracoes: some View {
        Button(action: aoAbrirConfiguracoes) {
            if #available(iOS 26.0, *) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 52, height: 52)
                    .glassEffect(.regular.tint(AtribuicaoDasCores.destaque).interactive(), in: .circle)
            } else {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 52, height: 52)
                    .background(AtribuicaoDasCores.destaque)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Configurações")
    }

    /// Fase 2: quem sincroniza e categoriza é o SERVIDOR (POST /api/sincronizar).
    /// O app não grava mais o documento inteiro, então a categoria corrigida à mão não se perde.
    private func sincronizarPluggy() {
        Task {
            sincronizando = true
            mensagemSincronizacao = nil
            defer { sincronizando = false }

            if contaConectadaViewModel.contas.isEmpty {
                mensagemSincronizacao = "Nenhum banco conectado ainda."
                return
            }

            do {
                let r = try await PluggyBackendClient.shared.sincronizar()
                var partes = [
                    "\(r.recebidas) transações conferidas",
                    "\(r.novas) novas",
                    "\(r.atualizadas) atualizadas",
                ]
                if r.preservadas > 0 { partes.append("\(r.preservadas) mantidas com a sua categoria") }
                if r.falhas > 0 { partes.append("\(r.falhas) conta(s) com erro") }
                mensagemSincronizacao = "Sincronizado: " + partes.joined(separator: ", ") + "."
            } catch {
                mensagemSincronizacao = "Erro ao sincronizar: \(error.localizedDescription)"
            }
        }
    }
}
