import Foundation

/// Período de um resumo. O "mês" vai do `diaInicioMes` até a véspera do mesmo dia no mês seguinte,
/// e leva o nome do mês em que começa.
enum PeriodoResumo: Equatable {
    case mes(contendo: Date)
    /// 7 dias de calendário, terminando no dia informado.
    case ultimos7Dias(ate: Date)
    /// Os 12 meses que começam no mesmo ano.
    case ano(contendo: Date)
    case tudo

    /// Fim exclusivo. `nil` = sem limite de datas.
    func intervalo(diaInicioMes: Int = 1, calendario: Calendar = .current) -> Range<Date>? {
        switch self {
        case .mes(let data):
            let inicio = Self.inicioDoMes(de: data, diaInicioMes: diaInicioMes, calendario: calendario)
            return inicio..<Self.somar(.month, 1, a: inicio, calendario)
        case .ultimos7Dias(let data):
            let hoje = calendario.startOfDay(for: data)
            return Self.somar(.day, -6, a: hoje, calendario)..<Self.somar(.day, 1, a: hoje, calendario)
        case .ano(let data):
            let mes = Self.inicioDoMes(de: data, diaInicioMes: diaInicioMes, calendario: calendario)
            var partes = calendario.dateComponents([.year, .day], from: mes)
            partes.month = 1
            let inicio = calendario.date(from: partes) ?? mes
            return inicio..<Self.somar(.year, 1, a: inicio, calendario)
        case .tudo:
            return nil
        }
    }

    static func inicioDoMes(de data: Date, diaInicioMes: Int, calendario: Calendar) -> Date {
        let dia = min(max(diaInicioMes, 1), 28)
        var partes = calendario.dateComponents([.year, .month], from: data)
        partes.day = dia
        let inicio = calendario.date(from: partes) ?? calendario.startOfDay(for: data)
        return data >= inicio ? inicio : somar(.month, -1, a: inicio, calendario)
    }

    static func somar(_ unidade: Calendar.Component, _ n: Int, a data: Date, _ calendario: Calendar) -> Date {
        calendario.date(byAdding: unidade, value: n, to: data) ?? data
    }
}

struct TotalPorCategoria: Identifiable {
    let categoria: CategoriaDefinicao
    let valor: Double
    let quantidade: Int
    var id: String { categoria.id }
}

/// Total de um dia ou de um mês (`data` é o início dele).
struct TotalPorData: Identifiable, Equatable {
    let data: Date
    let valor: Double
    let quantidade: Int
    var id: Date { data }
}

struct TotalPorDestinatario: Identifiable {
    /// `doc_…` (CPF/CNPJ resumido) ou, se não houver, o nome limpo normalizado.
    let id: String
    let nome: String
    let valor: Double
    /// Da maior para a menor. Nunca vazia.
    let transacoes: [Transacao]
    var categoria: CategoriaDefinicao { transacoes[0].categoriaDefinicao }
    var tipo: TipoTransacao { transacoes[0].tipoTransacao }
}

struct ResumoFinanceiro {
    /// Transações de gasto (e entre minhas contas, se a pessoa pediu para contar).
    let gastos: Double
    let entradas: Double
    /// Só o que SAIU para outra pessoa. Fatura, investimento e entre minhas contas ficam fora.
    let transferencias: Double
    /// O número em destaque: `gastos`, mais `transferencias` quando a chave está ligada.
    /// `porCategoria`, `porDia`, `porMes` e `porDestinatario` somam exatamente este valor.
    let total: Double
    let quantidade: Int

    let porCategoria: [TotalPorCategoria]
    /// Todos os dias do período, inclusive os zerados (em `.tudo`, só os que têm valor).
    let porDia: [TotalPorData]
    /// Todos os meses do período, inclusive os zerados (em `.tudo`, só os que têm valor).
    let porMes: [TotalPorData]
    let porDestinatario: [TotalPorDestinatario]

    /// Cartão "Saídas" de Transações: gastos + transferências para outra pessoa.
    var saidas: Double { gastos + transferencias }
}

/// A ÚNICA conta de totais do app. Função pura: mesmos dados, mesmo resultado.
enum CalculadoraResumo {
    static func calcular(
        _ transacoes: [Transacao],
        periodo: PeriodoResumo,
        diaInicioMes: Int = 1,
        incluirTransferencias: Bool = false,
        contarEntreContasComoGasto: Bool = false,
        calendario: Calendar = .current
    ) -> ResumoFinanceiro {
        let visiveis = filtrar(transacoes, periodo: periodo, diaInicioMes: diaInicioMes, calendario: calendario)
            .filter { $0.ocultoRelatorios != true }

        var gastos: [Transacao] = []
        var transferencias: [Transacao] = []
        var entradas = 0.0

        for transacao in visiveis {
            switch transacao.tipoTransacao {
            case .gasto:
                gastos.append(transacao)
            case .entrada:
                entradas += transacao.valor
            case .transferencia(.paraOutraPessoa):
                if !transacao.dinheiroEntrou { transferencias.append(transacao) }
            case .transferencia(.entreMinhasContas):
                // A chave das Configurações nunca vale para fatura nem investimento.
                if contarEntreContasComoGasto,
                   transacao.categoriaIdEfetivo == "entre_minhas_contas",
                   !transacao.dinheiroEntrou {
                    gastos.append(transacao)
                }
            }
        }

        let contadas = incluirTransferencias ? gastos + transferencias : gastos
        let intervalo = periodo.intervalo(diaInicioMes: diaInicioMes, calendario: calendario)

        return ResumoFinanceiro(
            gastos: soma(gastos),
            entradas: entradas,
            transferencias: soma(transferencias),
            total: soma(contadas),
            quantidade: contadas.count,
            porCategoria: agruparPorCategoria(contadas),
            porDia: agruparPorData(contadas, intervalo: intervalo, passo: .day, calendario: calendario) {
                calendario.startOfDay(for: $0)
            },
            porMes: agruparPorData(contadas, intervalo: intervalo, passo: .month, calendario: calendario) {
                PeriodoResumo.inicioDoMes(de: $0, diaInicioMes: diaInicioMes, calendario: calendario)
            },
            porDestinatario: agruparPorDestinatario(contadas)
        )
    }

    /// Só o recorte de datas (inclui as ocultas, que continuam aparecendo na lista).
    static func filtrar(
        _ transacoes: [Transacao],
        periodo: PeriodoResumo,
        diaInicioMes: Int = 1,
        calendario: Calendar = .current
    ) -> [Transacao] {
        guard let intervalo = periodo.intervalo(diaInicioMes: diaInicioMes, calendario: calendario) else {
            return transacoes
        }
        return transacoes.filter { intervalo.contains($0.dataComoDate) }
    }

    /// Junta por quem recebeu, e não pela descrição, que muda a cada compra.
    static func agruparPorDestinatario(_ transacoes: [Transacao]) -> [TotalPorDestinatario] {
        // Só a chave `doc_` (CPF/CNPJ) identifica a pessoa com certeza. As chaves por descrição mudam
        // conforme a forma ("PIX ENVIADO", "PIX QR CODE"), então nesses casos vale o nome limpo.
        func documento(_ t: Transacao) -> String? {
            t.favorecidoChave.flatMap { $0.hasPrefix("doc_") ? $0 : nil }
        }
        func nome(_ t: Transacao) -> String {
            NomeLimpo.de(t).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        }
        var documentosPorNome: [String: Set<String>] = [:]
        for transacao in transacoes {
            if let doc = documento(transacao) { documentosPorNome[nome(transacao), default: []].insert(doc) }
        }
        let grupos = Dictionary(grouping: transacoes) { transacao -> String in
            if let doc = documento(transacao) { return doc }
            let nome = nome(transacao)
            // Um único documento com esse nome: é a mesma pessoa. Homônimos ficam separados.
            if let docs = documentosPorNome[nome], docs.count == 1, let doc = docs.first { return doc }
            return "nome:" + nome
        }
        return grupos
            .map { chave, lista in
                let ordenadas = lista.sorted { ($0.valor, $0.data, $0.id) > ($1.valor, $1.data, $1.id) }
                return TotalPorDestinatario(
                    id: chave, nome: NomeLimpo.de(ordenadas[0]), valor: soma(lista), transacoes: ordenadas
                )
            }
            .sorted { $0.valor != $1.valor ? $0.valor > $1.valor : $0.id < $1.id }
    }

    private static func agruparPorCategoria(_ transacoes: [Transacao]) -> [TotalPorCategoria] {
        Dictionary(grouping: transacoes) { $0.categoriaDefinicao.id }
            .map { _, lista in
                TotalPorCategoria(categoria: lista[0].categoriaDefinicao, valor: soma(lista), quantidade: lista.count)
            }
            .sorted { $0.valor != $1.valor ? $0.valor > $1.valor : $0.id < $1.id }
    }

    private static func agruparPorData(
        _ transacoes: [Transacao],
        intervalo: Range<Date>?,
        passo: Calendar.Component,
        calendario: Calendar,
        inicio: (Date) -> Date
    ) -> [TotalPorData] {
        let grupos = Dictionary(grouping: transacoes) { inicio($0.dataComoDate) }
        var datas = Set(grupos.keys)
        if let intervalo {
            let primeira = inicio(intervalo.lowerBound)
            var n = 0
            var data = primeira
            while data < intervalo.upperBound {
                datas.insert(data)
                n += 1
                // Sempre a partir da primeira, para o horário de verão não acumular diferença.
                data = inicio(PeriodoResumo.somar(passo, n, a: primeira, calendario))
            }
        }
        return datas.sorted().map { data in
            let lista = grupos[data] ?? []
            return TotalPorData(data: data, valor: soma(lista), quantidade: lista.count)
        }
    }

    private static func soma(_ transacoes: [Transacao]) -> Double {
        transacoes.reduce(0) { $0 + $1.valor }
    }
}
