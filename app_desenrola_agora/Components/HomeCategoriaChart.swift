import SwiftUI

/// Gráfico "Gasto por categoria" da Home (Opção A · cartões suaves):
/// rosca pequena à esquerda e legenda à direita, num cartão lilás sem borda.
/// A rosca é o mesmo `CategoriaDonutChart` do Dashboard, em tamanho menor.
/// Os dados chegam prontos de `viewModel.valorPorCategoria(_:)`: aqui só ordenamos.
struct HomeCategoriaChart: View {
    let dados: [(categoria: String, valor: Double)]

    private static let maximoDeLinhas = 4
    private static let nomeOutras = "Outras"
    private static let corOutras = Color(hex: 0x9A98A6)

    @ScaledMetric(relativeTo: .subheadline) private var tamanhoNome: CGFloat = 14
    @ScaledMetric(relativeTo: .footnote) private var tamanhoValor: CGFloat = 13

    private struct Linha: Identifiable {
        let id: String
        let valor: Double
        let cor: Color
    }

    var body: some View {
        let ordenadas = dados.filter { $0.valor > 0 }.sorted { $0.valor > $1.valor }
        let total = ordenadas.reduce(0) { $0 + $1.valor }

        Group {
            if ordenadas.isEmpty || total <= 0 {
                Text("Sem gastos ainda.")
                    .font(.subheadline)
                    .foregroundStyle(DashboardCores.textoCinza)
            } else {
                let linhas = agrupar(ordenadas)
                let maior = ordenadas[0]

                HStack(alignment: .center, spacing: 16) {
                    CategoriaDonutChart(
                        dados: linhas.map { (categoria: $0.id, valor: $0.valor) },
                        tamanho: 120,
                        espessura: 16,
                        mostrarLegenda: false,
                        centro: (
                            destaque: porcentagem(maior.valor, de: total),
                            legenda: CategoryCatalog.resolver(maior.categoria).nomeExibicao
                        ),
                        coresFixas: [Self.nomeOutras: Self.corOutras]
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(linhas) { linha in
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Circle()
                                    .fill(linha.cor)
                                    .frame(width: 8, height: 8)
                                    .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(linha.id)
                                        .font(.system(size: tamanhoNome))
                                        .lineLimit(1)
                                        .truncationMode(.tail)
                                    Text("\(formatarMoeda(linha.valor)) · \(porcentagem(linha.valor, de: total))")
                                        .font(.system(size: tamanhoValor))
                                        .foregroundStyle(DashboardCores.textoCinza)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(
                    linhas.map { "\($0.id) \(porcentagem($0.valor, de: total))" }.joined(separator: ", ")
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20).fill(CoresAdaptaveis.superficie))
    }

    /// Até 4 linhas; com mais de 4 categorias, a 4ª vira "Outras" com a soma do resto.
    private func agrupar(_ ordenadas: [(categoria: String, valor: Double)]) -> [Linha] {
        let linhas = ordenadas.map {
            Linha(id: $0.categoria, valor: $0.valor, cor: CategoryCatalog.resolver($0.categoria).cor)
        }
        guard linhas.count > Self.maximoDeLinhas else { return linhas }
        let visiveis = linhas.prefix(Self.maximoDeLinhas - 1)
        let resto = linhas.dropFirst(Self.maximoDeLinhas - 1).reduce(0) { $0 + $1.valor }
        return Array(visiveis) + [Linha(id: Self.nomeOutras, valor: resto, cor: Self.corOutras)]
    }

    private func porcentagem(_ valor: Double, de total: Double) -> String {
        (total > 0 ? valor / total : 0).formatted(
            .percent.precision(.fractionLength(0)).locale(Locale(identifier: "pt_BR"))
        )
    }
}
