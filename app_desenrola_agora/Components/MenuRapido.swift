import SwiftUI

/// As 6 opções do botão "+".
enum OpcaoDoMenu: String, Identifiable {
    case gasto, entrada, transferencia, conta
    case novaCategoria, orcamento

    var id: String { rawValue }

    static let grade: [OpcaoDoMenu] = [.gasto, .entrada, .transferencia, .conta]
    static let lista: [OpcaoDoMenu] = [.novaCategoria, .orcamento]

    var titulo: String {
        switch self {
        case .gasto: return "Gasto"
        case .entrada: return "Entrada"
        case .transferencia: return "Transferência"
        case .conta: return "Conta"
        case .novaCategoria: return "Nova categoria"
        case .orcamento: return "Definir orçamento do mês"
        }
    }

    var legenda: String {
        switch self {
        case .gasto: return "Compra, conta, Pix enviado"
        case .entrada: return "Salário, Pix recebido"
        case .transferencia: return "Entre contas ou pessoas"
        case .conta: return "Conectar banco ou carteira"
        case .novaCategoria: return "Com ícone, cor e limite"
        case .orcamento: return "Limite geral ou por categoria"
        }
    }

    var icone: String {
        switch self {
        case .gasto: return "arrow.up"
        case .entrada: return "arrow.down"
        case .transferencia: return "arrow.left.arrow.right"
        case .conta: return "building.columns"
        case .novaCategoria: return "tag"
        case .orcamento: return "target"
        }
    }

    var cores: CorDeCategoria {
        switch self {
        case .entrada: return CorDeCategoria(icone: CorAbas.entrada, fundo: CorAbas.entradaFundo)
        case .transferencia:
            return CorDeCategoria(icone: CorAbas.transferencia, fundo: CorAbas.transferenciaFundo)
        default: return CorDeCategoria(icone: CorAbas.acao, fundo: CorAbas.brand150)
        }
    }

    /// Rodada 3: remover quando a tela "Nova transação" existir.
    var emBreve: Bool { [.gasto, .entrada, .transferencia].contains(self) }
}

/// Folha do botão "+", sobre a tela escurecida. Tocar fora fecha.
struct MenuRapido: View {
    let aoEscolher: (OpcaoDoMenu) -> Void
    let aoFechar: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.5) // véu: escurece nos dois modos
                .ignoresSafeArea()
                .onTapGesture(perform: aoFechar)
                .accessibilityHidden(true)

            // Só rola se não couber (fonte do sistema grande ou tela deitada).
            ViewThatFits(in: .vertical) {
                conteudo
                ScrollView { conteudo }
            }
            .background(CorAbas.barra, in: .rect(cornerRadius: MedidasAbas.raioBloco))
            .padding(.horizontal, MedidasAbas.margemBarra)
            .padding(.bottom, MedidasAbas.alturaBarra + MedidasAbas.margemInferiorBarra + MedidasAbas.espacoBarra)
        }
        .accessibilityAction(.escape, aoFechar)
    }

    private var conteudo: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Adicionar")
                    .font(TipoAbas.tituloSecao)
                    .foregroundStyle(CorAbas.textoPrimario)
                    .accessibilityAddTraits(.isHeader)
                Text("O que você quer registrar?")
                    .font(TipoAbas.legenda)
                    .foregroundStyle(CorAbas.textoSecundario)
            }

            Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    cartao(OpcaoDoMenu.grade[0])
                    cartao(OpcaoDoMenu.grade[1])
                }
                GridRow {
                    cartao(OpcaoDoMenu.grade[2])
                    cartao(OpcaoDoMenu.grade[3])
                }
            }
            .fixedSize(horizontal: false, vertical: true) // cartões da mesma linha com a mesma altura

            VStack(spacing: 0) {
                ForEach(OpcaoDoMenu.lista) { opcao in
                    linha(opcao)
                    if opcao != OpcaoDoMenu.lista.last {
                        Divider().overlay(CorAbas.brand100)
                    }
                }
            }
        }
        .padding(20)
    }

    private func cartao(_ opcao: OpcaoDoMenu) -> some View {
        Button { aoEscolher(opcao) } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    icone(opcao)
                    Spacer(minLength: 4)
                    if opcao.emBreve {
                        Text("Em breve")
                            .font(TipoAbas.legendaMenor)
                            .foregroundStyle(CorAbas.textoTerciario)
                    }
                }
                textos(opcao)
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(CorAbas.brand50, in: .rect(cornerRadius: MedidasAbas.raioCartao))
            .overlay {
                RoundedRectangle(cornerRadius: MedidasAbas.raioCartao).strokeBorder(CorAbas.brand150)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(opcao.emBreve)
        .accessibilityLabel("\(opcao.titulo), \(opcao.legenda)\(opcao.emBreve ? ", em breve" : "")")
    }

    private func linha(_ opcao: OpcaoDoMenu) -> some View {
        Button { aoEscolher(opcao) } label: {
            HStack(spacing: 12) {
                icone(opcao)
                textos(opcao)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(CorAbas.textoSecundario)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 10)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(opcao.titulo), \(opcao.legenda)")
    }

    private func icone(_ opcao: OpcaoDoMenu) -> some View {
        Image(systemName: opcao.icone)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(opcao.cores.icone)
            .frame(width: MedidasAbas.circuloIcone, height: MedidasAbas.circuloIcone)
            .background(opcao.cores.fundo, in: .circle)
            .accessibilityHidden(true)
    }

    private func textos(_ opcao: OpcaoDoMenu) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(opcao.titulo)
                .font(TipoAbas.textoForte)
                .foregroundStyle(CorAbas.textoPrimario)
            Text(opcao.legenda)
                .font(TipoAbas.legendaMenor)
                .foregroundStyle(CorAbas.textoSecundario)
                .multilineTextAlignment(.leading)
        }
    }
}
