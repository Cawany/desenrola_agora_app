import SwiftUI
import Charts

// MARK: - Cores do Dashboard (Opção A · Cartões suaves)

/// Cores do Dashboard que ainda não existem em `AppColors`.
/// As demais vêm de `Theme/AppColors.swift`.
enum DashboardCores {
    /// Texto secundário: #6B6878 no claro, #A9A4B8 no escuro.
    static let textoCinza = CoresAdaptaveis.textoSecundario
    /// Texto do item selecionado no seletor de período: #4C1D95 no claro, #E9E3FF no escuro.
    static let roxoTexto = CoresAdaptaveis.textoDestaque
    /// Rótulo do cartão de destaque (#E9E3FF).
    static let rotuloDestaque = AppColors.purpleLight_3
}

// MARK: - Série de gastos (funções puras)

/// Uma coluna do gráfico "Gasto por dia": um dia (Mês e 7 dias) ou um mês (Ano).
struct PontoDeGasto: Identifiable {
    let id: Int
    /// Rótulo curto do eixo (ex.: "08", "S", "J"). `nil` = coluna sem rótulo.
    let rotuloEixo: String?
    /// Rótulo usado em "Maior: …" e na acessibilidade (ex.: "05/12" ou "março").
    let rotuloCompleto: String
    let valor: Double
}

/// Monta TODAS as colunas do período, em ordem, inclusive as de valor zero.
/// - Mês: do dia 1 ao último dia do mês de `hoje`.
/// - 7 dias: os últimos 7 dias, terminando em `hoje`.
/// - Ano: 12 colunas, de janeiro a dezembro.
/// `soma` decide o que conta como gasto (use `viewModel.totalGasto(no:)`).
func serieDeGastos(
    _ transacoes: [Transacao],
    periodo: PeriodoFiltro,
    hoje: Date = Date(),
    calendario: Calendar = .current,
    soma: ([Transacao]) -> Double
) -> [PontoDeGasto] {
    switch periodo {
    case .anoAtual:
        let ano = calendario.component(.year, from: hoje)
        let doAno = transacoes.filter { calendario.component(.year, from: $0.dataComoDate) == ano }
        let porMes = Dictionary(grouping: doAno) { calendario.component(.month, from: $0.dataComoDate) }
        let iniciais = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
        let nomes = formatadorPtBR("LLLL").standaloneMonthSymbols ?? []
        return (1...12).map { mes in
            PontoDeGasto(
                id: mes,
                rotuloEixo: iniciais[mes - 1],
                rotuloCompleto: nomes.indices.contains(mes - 1) ? nomes[mes - 1] : "\(mes)",
                valor: soma(porMes[mes] ?? [])
            )
        }

    case .ultimos7Dias:
        let inicioDeHoje = calendario.startOfDay(for: hoje)
        let dias = (0..<7).reversed().compactMap {
            calendario.date(byAdding: .day, value: -$0, to: inicioDeHoje)
        }
        let iniciaisSemana = ["D", "S", "T", "Q", "Q", "S", "S"] // domingo = 1
        let formatoDia = formatadorPtBR("dd/MM")
        return dias.enumerated().map { indice, dia in
            let doDia = transacoes.filter { calendario.isDate($0.dataComoDate, inSameDayAs: dia) }
            return PontoDeGasto(
                id: indice,
                rotuloEixo: iniciaisSemana[calendario.component(.weekday, from: dia) - 1],
                rotuloCompleto: formatoDia.string(from: dia),
                valor: soma(doDia)
            )
        }

    default: // .mesAtual (e qualquer outro período cai no mês de `hoje`)
        guard
            let intervalo = calendario.range(of: .day, in: .month, for: hoje),
            let inicioDoMes = calendario.date(from: calendario.dateComponents([.year, .month], from: hoje))
        else { return [] }
        let doMes = transacoes.filter { calendario.isDate($0.dataComoDate, equalTo: hoje, toGranularity: .month) }
        let porDia = Dictionary(grouping: doMes) { calendario.component(.day, from: $0.dataComoDate) }
        let ultimoDia = intervalo.count
        let diasComRotulo: Set<Int> = [1, 8, 15, 22, ultimoDia]
        let formatoDia = formatadorPtBR("dd/MM")
        return (1...ultimoDia).map { dia in
            let data = calendario.date(byAdding: .day, value: dia - 1, to: inicioDoMes) ?? inicioDoMes
            return PontoDeGasto(
                id: dia,
                rotuloEixo: diasComRotulo.contains(dia) ? String(format: "%02d", dia) : nil,
                rotuloCompleto: formatoDia.string(from: data),
                valor: soma(porDia[dia] ?? [])
            )
        }
    }
}

/// Coluna de maior valor (a primeira, em caso de empate). `nil` se tudo for zero.
func pontoDeMaiorGasto(_ serie: [PontoDeGasto]) -> PontoDeGasto? {
    guard let maior = serie.max(by: { $0.valor < $1.valor }), maior.valor > 0 else { return nil }
    return serie.first { $0.valor == maior.valor }
}

private func formatadorPtBR(_ formato: String) -> DateFormatter {
    let formatador = DateFormatter()
    formatador.locale = Locale(identifier: "pt_BR")
    formatador.dateFormat = formato
    return formatador
}

// MARK: - Gasto por dia

struct GastoPorDiaChart: View {
    let serie: [PontoDeGasto]

    private let alturaMaxima: CGFloat = 124
    private let alturaZero: CGFloat = 3
    private let espaco: CGFloat = 3

    var body: some View {
        let maior = pontoDeMaiorGasto(serie)
        let valorMaximo = maior?.valor ?? 0

        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: espaco) {
                ForEach(serie) { ponto in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(cor(de: ponto, maior: maior))
                        .frame(height: altura(de: ponto, valorMaximo: valorMaximo))
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: alturaMaxima, alignment: .bottom)

            // Rótulos do eixo: mesma grade das colunas; o texto pode passar da largura da coluna.
            HStack(spacing: espaco) {
                ForEach(serie) { ponto in
                    Color.clear
                        .frame(maxWidth: .infinity)
                        .frame(height: 14)
                        .overlay {
                            if let rotulo = ponto.rotuloEixo {
                                Text(rotulo)
                                    .font(.system(size: 11))
                                    .foregroundStyle(DashboardCores.textoCinza)
                                    .fixedSize()
                            }
                        }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(descricaoAcessivel(maior))
    }

    private func altura(de ponto: PontoDeGasto, valorMaximo: Double) -> CGFloat {
        guard ponto.valor > 0, valorMaximo > 0 else { return alturaZero }
        return max(alturaZero, CGFloat(ponto.valor / valorMaximo) * alturaMaxima)
    }

    private func cor(de ponto: PontoDeGasto, maior: PontoDeGasto?) -> Color {
        if ponto.valor <= 0 { return CoresAdaptaveis.trilho }
        return ponto.id == maior?.id ? AppColors.purpleDark_1 : AppColors.purpleLight_1
    }

    private func descricaoAcessivel(_ maior: PontoDeGasto?) -> String {
        guard let maior else { return "Gráfico de gasto por dia: sem gastos no período." }
        return "Maior gasto em \(maior.rotuloCompleto): \(formatarMoeda(maior.valor))"
    }
}

// MARK: - Por categoria (rosca)

struct CategoriaDonutChart: View {
    let dados: [(categoria: String, valor: Double)]
    /// Diâmetro da rosca. Dashboard: 168.
    var tamanho: CGFloat = 168
    /// Espessura do anel. Dashboard: 22.
    var espessura: CGFloat = 22
    /// Legenda abaixo da rosca. A Home desenha a própria legenda e passa `false`.
    var mostrarLegenda: Bool = true
    /// Texto do centro. `nil` = padrão do Dashboard ("Total" + valor sem centavos).
    var centro: (destaque: String, legenda: String)? = nil
    /// Cor fixa para categorias que não vêm do catálogo (ex.: "Outras" na Home).
    var coresFixas: [String: Color] = [:]

    private struct Fatia: Identifiable {
        let id: String
        let valor: Double
        let cor: Color
    }

    private var fatias: [Fatia] {
        dados
            .filter { $0.valor > 0 }
            .sorted { $0.valor > $1.valor }
            .map {
                Fatia(
                    id: $0.categoria,
                    valor: $0.valor,
                    cor: coresFixas[$0.categoria] ?? CategoryCatalog.resolver($0.categoria).cor
                )
            }
    }

    private var total: Double { fatias.reduce(0) { $0 + $1.valor } }

    var body: some View {
        let fatias = self.fatias
        let total = self.total

        VStack(spacing: 20) {
            ZStack {
                Chart(fatias) { fatia in
                    SectorMark(
                        angle: .value("Valor", fatia.valor),
                        innerRadius: .fixed(tamanho / 2 - espessura),
                        angularInset: 1.5
                    )
                    .foregroundStyle(fatia.cor)
                }
                .chartLegend(.hidden)

                if let centro {
                    VStack(spacing: 1) {
                        Text(centro.destaque)
                            .font(.system(size: 16, weight: .bold))
                            .lineLimit(1)
                        Text(centro.legenda)
                            .font(.system(size: 11))
                            .foregroundStyle(DashboardCores.textoCinza)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .frame(maxWidth: (tamanho / 2 - espessura) * 2 - 8)
                } else {
                    VStack(spacing: 2) {
                        Text("Total")
                            .font(.system(size: 12))
                            .foregroundStyle(DashboardCores.textoCinza)
                        Text(moedaSemCentavos(total))
                            .font(.system(size: 18, weight: .bold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .frame(maxWidth: 110)
                    }
                }
            }
            .frame(width: tamanho, height: tamanho)
            .frame(maxWidth: mostrarLegenda ? .infinity : nil)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Gasto por categoria. Total: \(formatarMoeda(total))")

            if mostrarLegenda {
                legenda(fatias: fatias, total: total)
            }
        }
    }

    private func legenda(fatias: [Fatia], total: Double) -> some View {
        VStack(spacing: 12) {
            ForEach(fatias) { fatia in
                HStack(spacing: 10) {
                    Circle()
                        .fill(fatia.cor)
                        .frame(width: 10, height: 10)
                    Text(fatia.id)
                        .font(.subheadline)
                        .lineLimit(1)
                    Text(total > 0 ? fatia.valor / total : 0,
                         format: .percent.precision(.fractionLength(0)))
                        .font(.footnote)
                        .foregroundStyle(DashboardCores.textoCinza)
                    Spacer(minLength: 8)
                    Text(formatarMoeda(fatia.valor))
                        .font(.subheadline.bold())
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func moedaSemCentavos(_ valor: Double) -> String {
        valor.formatted(
            .currency(code: "BRL")
                .locale(Locale(identifier: "pt_BR"))
                .precision(.fractionLength(0))
        )
    }
}

// MARK: - Onde mais gastou

struct RankingLojasList: View {
    /// Saída de `viewModel.topLojas(_:limite:)`, já em ordem decrescente.
    let lojas: [(loja: String, valor: Double)]
    /// Transações do período, usadas para descobrir a categoria de cada loja.
    let transacoes: [Transacao]

    var body: some View {
        let maiorValor = lojas.map(\.valor).max() ?? 0

        VStack(spacing: 10) {
            ForEach(Array(lojas.enumerated()), id: \.offset) { indice, item in
                VStack(spacing: 10) {
                    HStack(spacing: 12) {
                        Text("\(indice + 1)")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppColors.purpleDark_1)
                            .frame(width: 36, height: 36)
                            .background(RoundedRectangle(cornerRadius: 12).fill(CoresAdaptaveis.seletorAtivo))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.loja)
                                .font(.subheadline.bold())
                                .lineLimit(1)
                                .truncationMode(.tail)
                            Text(categoria(daLoja: item.loja))
                                .font(.footnote)
                                .foregroundStyle(DashboardCores.textoCinza)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 8)

                        Text(formatarMoeda(item.valor))
                            .font(.subheadline.bold())
                            .lineLimit(1)
                    }

                    BarraDeProgresso(fracao: maiorValor > 0 ? item.valor / maiorValor : 0)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
                .background(RoundedRectangle(cornerRadius: 16).fill(CoresAdaptaveis.superficie))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func categoria(daLoja loja: String) -> String {
        guard let transacao = transacoes.first(where: { $0.loja == loja }) else { return "" }
        return CategoryCatalog.resolver(transacao.categoria).nomeExibicao
    }
}

private struct BarraDeProgresso: View {
    let fracao: Double

    var body: some View {
        GeometryReader { geometria in
            ZStack(alignment: .leading) {
                Capsule().fill(CoresAdaptaveis.trilho)
                Capsule()
                    .fill(AppColors.purpleLight_1)
                    .frame(width: geometria.size.width * min(max(fracao, 0), 1))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}
