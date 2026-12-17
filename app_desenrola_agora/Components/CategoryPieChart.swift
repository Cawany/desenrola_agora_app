import SwiftUI

/// Gráfico de pizza por categoria.
/// Fase 2: as cores vêm do CategoryCatalog (um lugar só), e não mais de uma tabela própria.
struct CategoryPieChart: View {
    let dados: [(categoria: String, valor: Double)]

    private func cor(paraCategoria categoria: String) -> Color {
        CategoryCatalog.resolver(categoria).cor
    }

    var body: some View {
        let total = dados.reduce(0) { $0 + $1.valor }

        if dados.isEmpty || total <= 0 {
            Text("Sem dados no período")
                .foregroundStyle(.gray)
        } else {
            HStack(alignment: .center, spacing: 16) {
                Canvas { context, size in
                    var anguloInicial = Angle.degrees(-90)
                    let raio = min(size.width, size.height) / 2
                    let centro = CGPoint(x: size.width / 2, y: size.height / 2)

                    for item in dados {
                        let angulo = Angle.degrees(item.valor / total * 360)
                        var path = Path()
                        path.move(to: centro)
                        path.addArc(
                            center: centro,
                            radius: raio,
                            startAngle: anguloInicial,
                            endAngle: anguloInicial + angulo,
                            clockwise: false
                        )
                        path.closeSubpath()
                        context.fill(path, with: .color(cor(paraCategoria: item.categoria)))
                        anguloInicial += angulo
                    }
                }
                .frame(width: 120, height: 120)

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(dados.enumerated()), id: \.offset) { _, item in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(cor(paraCategoria: item.categoria))
                                .frame(width: 10, height: 10)
                            Text("\(item.categoria): \(formatarMoeda(item.valor))")
                                .font(.caption)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
