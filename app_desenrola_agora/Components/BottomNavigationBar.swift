import SwiftUI

/// Barra de abas flutuante: uma pílula só com ícones e, à direita, o botão "+".
///
/// Não usa `TabView` porque a barra nativa não permite este formato. A navegação é um estado
/// simples (`Route` selecionada), com a barra desenhada por cima do conteúdo.
struct BottomNavigationBar: View {
    let rotaAtual: Route
    let aoNavegar: (Route) -> Void

    @Namespace private var selecao

    private struct Aba: Identifiable {
        let rota: Route
        let icone: String
        let descricao: String
        var id: Route { rota }
    }

    private static let abas: [Aba] = [
        Aba(rota: .home, icone: "house", descricao: "Início"),
        Aba(rota: .transacoes, icone: "list.bullet", descricao: "Transações"),
        Aba(rota: .gastos, icone: "chart.pie", descricao: "Gastos"),
        Aba(rota: .categoria, icone: "tag", descricao: "Categorias")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Self.abas) { botao(da: $0) }
        }
        .padding(.horizontal, 8)
        .frame(height: MedidasAbas.alturaBarra)
        .background {
            Capsule()
                .fill(CorAbas.barra)
                .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
        }
        .overlay { Capsule().strokeBorder(CorAbas.brand150, lineWidth: 1) }
        // Escopo só da barra: anima a pílula de seleção sem animar a troca de tela.
        .animation(.smooth(duration: 0.3), value: rotaAtual)
    }

    private func botao(da aba: Aba) -> some View {
        let ativa = rotaAtual == aba.rota

        return Button {
            aoNavegar(aba.rota)
        } label: {
            Image(systemName: aba.icone)
                .font(.system(size: 20, weight: ativa ? .semibold : .medium))
                .foregroundStyle(ativa ? CorAbas.iconeAtivo : CorAbas.textoSecundario)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background {
                    if ativa {
                        Capsule()
                            .fill(CorAbas.brand150)
                            .matchedGeometryEffect(id: "selecao", in: selecao)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(aba.descricao)
        .accessibilityAddTraits(ativa ? .isSelected : [])
    }
}

/// Botão "+". Com o menu aberto, gira 45° e vira "×".
private struct BotaoAdicionar: View {
    @Binding var menuAberto: Bool

    var body: some View {
        Button {
            menuAberto.toggle()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(CorAbas.textoSobreRoxo)
                .rotationEffect(.degrees(menuAberto ? 45 : 0))
                .frame(width: MedidasAbas.alturaBarra, height: MedidasAbas.alturaBarra)
                .background {
                    Circle()
                        .fill(CorAbas.brand600)
                        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(menuAberto ? "Fechar menu" : "Adicionar")
    }
}

extension View {
    /// Fixa a barra embaixo, deixa o conteúdo rolar por baixo dela e cuida do menu do "+".
    func comBarraNav(
        rotaAtual: Route,
        menuAberto: Binding<Bool>,
        aoNavegar: @escaping (Route) -> Void,
        aoEscolher: @escaping (OpcaoDoMenu) -> Void
    ) -> some View {
        modifier(BarraComMenu(
            rotaAtual: rotaAtual, menuAberto: menuAberto, aoNavegar: aoNavegar, aoEscolher: aoEscolher
        ))
    }
}

private struct BarraComMenu: ViewModifier {
    let rotaAtual: Route
    @Binding var menuAberto: Bool
    let aoNavegar: (Route) -> Void
    let aoEscolher: (OpcaoDoMenu) -> Void

    func body(content: Content) -> some View {
        ZStack(alignment: .bottomTrailing) {
            content
                .scrollEdgeEffectStyle(.soft, for: .bottom)
                .safeAreaBar(edge: .bottom, spacing: 0) {
                    BottomNavigationBar(rotaAtual: rotaAtual, aoNavegar: aoNavegar)
                        // Lugar do "+", que é desenhado acima do fundo escurecido do menu.
                        .padding(.trailing, MedidasAbas.alturaBarra + MedidasAbas.espacoBarra)
                        .padding(.horizontal, MedidasAbas.margemBarra)
                        .padding(.bottom, MedidasAbas.margemInferiorBarra)
                }
                .accessibilityHidden(menuAberto)

            if menuAberto {
                MenuRapido(aoEscolher: aoEscolher, aoFechar: { menuAberto = false })
                    .transition(.opacity)
            }

            BotaoAdicionar(menuAberto: $menuAberto)
                .padding(.trailing, MedidasAbas.margemBarra)
                .padding(.bottom, MedidasAbas.margemInferiorBarra)
        }
        .animation(.smooth(duration: 0.25), value: menuAberto)
    }
}
