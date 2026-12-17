import SwiftUI

/// Lista de transações compartilhada entre a Home e a tela de Transações.
/// Fase 2: mostra o ícone e o nome da categoria do catálogo e, quando `aoTocar`
/// é informado, cada linha vira um botão (para corrigir a categoria).
struct TransactionList: View {
    let transacoes: [Transacao]
    var aoTocar: ((Transacao) -> Void)? = nil

    var body: some View {
        if transacoes.isEmpty {
            Text("Nenhuma transação nesse período").foregroundStyle(.gray)
        } else {
            VStack(spacing: 8) {
                ForEach(transacoes) { transacao in
                    if let aoTocar {
                        Button { aoTocar(transacao) } label: { linha(transacao) }
                            .buttonStyle(.plain)
                    } else {
                        linha(transacao)
                    }
                }
            }
        }
    }

    private func cor(de tipo: TipoTransacao) -> Color {
        switch tipo {
        case .gasto: return CorAbas.textoPrimario
        case .entrada: return CorAbas.entrada
        case .transferencia: return CorAbas.transferencia
        }
    }

    private func linha(_ transacao: Transacao) -> some View {
        let categoria = transacao.categoriaDefinicao
        return HStack(spacing: 12) {
            Image(systemName: categoria.icone)
                .foregroundStyle(categoria.cor)
                .frame(width: 28)
            VStack(alignment: .leading) {
                Text(transacao.loja).fontWeight(.medium)
                HStack(spacing: 4) {
                    Text(categoria.nomeExibicao)
                    if transacao.categoriaEditadaAMao {
                        Image(systemName: "hand.point.up.left.fill")
                            .accessibilityLabel("Categoria escolhida por você")
                    }
                }
                .font(.caption)
                .foregroundStyle(.gray)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(transacao.dinheiroEntrou ? "+" : "−")\(formatarMoeda(transacao.valor))")
                    .foregroundStyle(cor(de: transacao.tipoTransacao))
                    .fontWeight(.semibold)
                if transacao.tipoTransacao != .gasto {
                    Text(transacao.rotuloDoTipo)
                        .font(.caption2)
                        .foregroundStyle(CorAbas.textoSecundario)
                }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .contentShape(Rectangle())
    }
}
