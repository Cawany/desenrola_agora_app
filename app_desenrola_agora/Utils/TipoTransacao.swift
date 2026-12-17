import Foundation

/// O que uma transação é para as contas do app. CALCULADO a partir de `categoriaId` e `tipo`:
/// não existe campo novo no Firestore.
enum TipoTransacao: Equatable {
    enum Subtipo: Equatable {
        case paraOutraPessoa
        case entreMinhasContas
    }

    case gasto
    case entrada
    case transferencia(Subtipo)

    /// Única função que decide o tipo. A ordem importa: a primeira condição que bater vence.
    static func de(_ transacao: Transacao) -> TipoTransacao {
        let id = transacao.categoriaIdEfetivo
        switch id {
        case "entre_minhas_contas", "pagamento_fatura", "investimentos":
            return .transferencia(.entreMinhasContas)
        case "transferencias":
            return .transferencia(.paraOutraPessoa)
        default:
            return transacao.dinheiroEntrou || id == "receitas" ? .entrada : .gasto
        }
    }
}

extension Transacao {
    /// `categoriaId` gravado pelo servidor ou, nos documentos anteriores à Fase 2,
    /// o id encontrado pelo texto da categoria (senão uma fatura antiga contaria como gasto).
    ///
    /// Exceção: compra no cartão (crédito ou débito) nunca é transferência. Quando o servidor a
    /// marca como `transferencias`, ela conta como gasto em "outros".
    /// PALIATIVO: a correção definitiva é no servidor (motor de categorias), na Rodada 5.
    var categoriaIdEfetivo: String {
        let id: String
        if let categoriaId, !categoriaId.isEmpty {
            id = categoriaId
        } else {
            id = CategoryCatalog.resolver(categoria).id
        }
        if id == "transferencias", pagoComCartao, !dinheiroEntrou { return "outros" }
        return id
    }

    /// Paga com cartão de crédito ou de débito, pelo campo `formaPagamento`
    /// (o servidor grava "CREDITO" ou "DEBITO"; os outros formatos cobrem documentos antigos).
    var pagoComCartao: Bool {
        let forma = formaPagamento
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "pt_BR"))
            .uppercased()
        return ["CREDITO", "DEBITO", "CREDIT", "DEBIT", "CREDIT_CARD", "DEBIT_CARD"].contains(forma)
            || forma.contains("CARTAO")
    }

    /// Sentido do dinheiro, só pelo campo `tipo` (nunca por palavras da descrição).
    var dinheiroEntrou: Bool {
        tipo.caseInsensitiveCompare("RECEITA") == .orderedSame
            || tipo.caseInsensitiveCompare("ENTRADA") == .orderedSame
    }

    var tipoTransacao: TipoTransacao { TipoTransacao.de(self) }

    /// Nome do tipo para mostrar na tela.
    var rotuloDoTipo: String {
        switch tipoTransacao {
        case .gasto: return "Gasto"
        case .entrada: return "Entrada"
        case .transferencia:
            switch categoriaIdEfetivo {
            case "pagamento_fatura": return "Pagamento de fatura"
            case "investimentos": return "Investimento"
            default: return "Transferência"
            }
        }
    }
}
