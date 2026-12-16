import SwiftUI

/// Dashboard · Opção A ("cartões suaves").
/// Os gráficos ficam em `Components/DashboardCharts.swift`.
struct DashboardView: View {
    let viewModel: TransacaoViewModel

    @State private var periodo: PeriodoFiltro = .mesAtual

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                cabecalho

                switch viewModel.viewState {
                case .carregando:
                    ProgressView()
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 40)
                case .erro(let mensagem):
                    Text(mensagem)
                        .foregroundStyle(.red)
                case .sucesso(let transacoes):
                    conteudo(filtrar(transacoes, por: periodo))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(CoresAdaptaveis.fundoTela)
    }

    // MARK: - 1. Cabeçalho

    private var cabecalho: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Dashboard")
                    .font(.largeTitle.bold())
                Text(descricaoDoPeriodo)
                    .font(.subheadline)
                    .foregroundStyle(DashboardCores.textoCinza)
            }
            SeletorDePeriodo(selecionado: $periodo)
        }
    }

    private var descricaoDoPeriodo: String {
        let formatador = DateFormatter()
        formatador.locale = Locale(identifier: "pt_BR")
        switch periodo {
        case .ultimos7Dias:
            return "Últimos 7 dias"
        case .anoAtual:
            formatador.dateFormat = "yyyy"
            return formatador.string(from: Date())
        default:
            formatador.dateFormat = "LLLL 'de' yyyy"
            let texto = formatador.string(from: Date())
            return texto.prefix(1).uppercased() + texto.dropFirst()
        }
    }

    // MARK: - Conteúdo do período

    @ViewBuilder
    private func conteudo(_ filtradas: [Transacao]) -> some View {
        let total = viewModel.totalGasto(no: filtradas)

        CartaoDestaque(
            titulo: tituloDoDestaque,
            valor: total,
            quantidade: filtradas.count
        )

        if total <= 0 {
            Text("Sem gastos neste período.")
                .font(.subheadline)
                .foregroundStyle(DashboardCores.textoCinza)
        } else {
            let serie = serieDeGastos(filtradas, periodo: periodo) { viewModel.totalGasto(no: $0) }

            // 3. Gasto por dia
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    tituloDeSecao("Gasto por dia")
                    Spacer()
                    if let maior = pontoDeMaiorGasto(serie) {
                        Text("Maior: \(maior.rotuloCompleto)")
                            .font(.footnote)
                            .foregroundStyle(DashboardCores.textoCinza)
                    }
                }
                GastoPorDiaChart(serie: serie)
                    .padding(18)
                    .background(RoundedRectangle(cornerRadius: 20).fill(CoresAdaptaveis.superficie))
            }

            // 4. Por categoria
            VStack(alignment: .leading, spacing: 12) {
                tituloDeSecao("Por categoria")
                CategoriaDonutChart(dados: viewModel.valorPorCategoria(filtradas))
                    .padding(18)
                    .background(RoundedRectangle(cornerRadius: 20).fill(CoresAdaptaveis.superficie))
            }

            // 5. Onde mais gastou
            VStack(alignment: .leading, spacing: 12) {
                tituloDeSecao("Onde mais gastou")
                RankingLojasList(
                    lojas: viewModel.topLojas(filtradas, limite: 5),
                    transacoes: filtradas
                )
            }
        }
    }

    private var tituloDoDestaque: String {
        switch periodo {
        case .ultimos7Dias: return "Gasto nos últimos 7 dias"
        case .anoAtual: return "Gasto no ano"
        default: return "Gasto do mês"
        }
    }

    private func tituloDeSecao(_ texto: String) -> some View {
        Text(texto)
            .font(.headline)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Seletor de período (Mês · 7 dias · Ano)

private struct SeletorDePeriodo: View {
    @Binding var selecionado: PeriodoFiltro

    private let opcoes: [(rotulo: String, periodo: PeriodoFiltro)] = [
        ("Mês", .mesAtual),
        ("7 dias", .ultimos7Dias),
        ("Ano", .anoAtual)
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(opcoes, id: \.rotulo) { opcao in
                let ativo = opcao.periodo == selecionado
                Button {
                    selecionado = opcao.periodo
                } label: {
                    Text(opcao.rotulo)
                        .font(.subheadline.weight(ativo ? .semibold : .regular))
                        .foregroundStyle(ativo ? DashboardCores.roxoTexto : DashboardCores.textoCinza)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(Capsule().fill(ativo ? CoresAdaptaveis.seletorAtivo : Color.clear))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(ativo ? .isSelected : [])
            }
        }
        .padding(4) // 36 + 4 + 4 = 44 pt de alvo de toque
        .frame(minHeight: 44)
        .background(Capsule().fill(CoresAdaptaveis.superficie))
        .animation(.easeInOut(duration: 0.15), value: selecionado)
    }
}

// MARK: - 2. Cartão de destaque

private struct CartaoDestaque: View {
    let titulo: String
    let valor: Double
    let quantidade: Int

    @ScaledMetric(relativeTo: .largeTitle) private var tamanhoDoValor: CGFloat = 36

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(titulo)
                .font(.subheadline)
                .foregroundStyle(DashboardCores.rotuloDestaque)

            Text(formatarMoeda(valor))
                .font(.system(size: tamanhoDoValor, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(quantidade == 1 ? "1 transação" : "\(quantidade) transações")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(0.16)))
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24).fill(AppColors.purpleDark_1))
        .accessibilityElement(children: .combine)
    }
}
