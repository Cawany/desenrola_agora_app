import SwiftUI

/// Equivalente à `BarraNavegacaoInferior.kt`.
///
/// Nota de arquitetura: o `TabView` nativo do SwiftUI desenha uma barra no
/// estilo padrão da Apple e NÃO permite o formato de pill flutuante nem o
/// botão "+" destacado do design original (extraído do CSS React). Por isso
/// a navegação principal do app não usa `TabView` — usa um estado simples
/// (`Route` selecionada) com esta barra desenhada por cima do conteúdo via
/// `ZStack`, cumprindo o mesmo papel do `Scaffold(bottomBar = {...})`.
struct BottomNavigationBar: View {
    let rotaAtual: Route
    let aoNavegar: (Route) -> Void
    let aoClicarEmAdicionar: () -> Void
    
    var body: some View {
        if #available(iOS 26.0, *) {
            BarraLiquidGlass(
                rotaAtual: rotaAtual,
                aoNavegar: aoNavegar,
                aoClicarEmAdicionar: aoClicarEmAdicionar
            )
        } else {
            BarraNormal(
                rotaAtual: rotaAtual,
                aoNavegar: aoNavegar,
                aoClicarEmAdicionar: aoClicarEmAdicionar
            )
        }
    }
}

extension View {
    /// Fixa a barra de navegação embaixo e deixa o conteúdo rolar POR BAIXO
    /// dela — é isso que dá ao vidro algo pra desfocar e refratar. Substitui
    /// o antigo `.padding(.bottom, 70)` + `ZStack`, que reservava um espaço
    /// vazio e fazia o conteúdo parar antes da barra.
    @ViewBuilder
    func comBarraNav(
        rotaAtual: Route,
        aoNavegar: @escaping (Route) -> Void,
        aoClicarEmAdicionar: @escaping () -> Void
    ) -> some View {
        let barra = BottomNavigationBar(
            rotaAtual: rotaAtual,
            aoNavegar: aoNavegar,
            aoClicarEmAdicionar: aoClicarEmAdicionar
        )
        
        if #available(iOS 26.0, *) {
            self
            // `.soft` explícito: no iOS 27 o padrão do `safeAreaBar` passou a
            // sair "duro" (borda marcada); pedir `.soft` mantém a transição suave.
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .safeAreaBar(edge: .bottom, spacing: 0) {
                barra
                    .padding(.horizontal, 16)
                    .padding(.bottom, 4)
            }
        } else {
            ZStack(alignment: .bottom) {
                self
                barra
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
        }
    }
}

// MARK: - Abas

private struct AbaDaBarra: Identifiable {
    let rota: Route
    let icone: String
    let descricao: String
    var id: Route { rota }
}

private let abasDaBarra: [AbaDaBarra] = [
    AbaDaBarra(rota: .home, icone: "house", descricao: "Início"),
    AbaDaBarra(rota: .transacoes, icone: "list.bullet", descricao: "Transações"),
    AbaDaBarra(rota: .dashboard, icone: "square.grid.2x2", descricao: "DashBoard"),
    AbaDaBarra(rota: .categoria, icone: "tag", descricao: "Categorias")
]

// MARK: - iOS 26+: Liquid Glass

@available(iOS 26.0, *)
private struct BarraLiquidGlass: View {
    let rotaAtual: Route
    let aoNavegar: (Route) -> Void
    let aoClicarEmAdicionar: () -> Void
    
    @Namespace private var selecao
    
    private let corDaSelecao = AtribuicaoDasCores.abaSelecionada
    private let corFundoBotaoAdicionar = AtribuicaoDasCores.destaque
    private let corIconeAdicionar = Color.white
    
    var body: some View {
        // Um único container para os dois pedaços de vidro: a faixa de abas e o
        // botão "+". `spacing` é a distância em que dois vidros começam a se
        // fundir — mantido menor que o vão entre eles, pra continuarem separados.
        
        GlassEffectContainer(spacing: 8) {
            ZStack {
                HStack(spacing: 0) {
                    ForEach(abasDaBarra) { aba in
                        botaoDaAba(aba)
                    }
                }
                .padding(4)
                .glassEffect(.regular, in: .capsule)
                
                HStack {
                    Spacer()
                    botaoAdiconar
                }
            }
        }
        // Escopo só da barra: anima a "pílula" de seleção sem animar a troca de tela.
        .animation(.smooth(duration: 0.35), value: rotaAtual)
    }
    
    private func botaoDaAba(_ aba: AbaDaBarra) -> some View {
        let selecionada = rotaAtual == aba.rota
        
        return Button {
            aoNavegar(aba.rota)
        } label: {
            Image(systemName: aba.icone)
                .symbolVariant(selecionada ? SymbolVariants.fill : SymbolVariants.none)
                .font(.system(size: 18, weight: .medium))
                // `.primary`/`.secondary` se adaptam sozinhos ao modo claro/escuro.
                .foregroundStyle(selecionada ? AtribuicaoDasCores.destaque : AtribuicaoDasCores.inativo)
                .frame(width: 48, height: 44)
                .background {
                    if selecionada {
                        // Pílula lilás que DESLIZA entre as abas. Propositalmente
                        // não é um segundo vidro: empilhar vidro sobre vidro é
                        // desencorajado e embaça o efeito.
                        Capsule()
                            .fill(corDaSelecao.opacity(0.45))
                            .matchedGeometryEffect(id: "selecao", in: selecao)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(aba.descricao)
        .accessibilityAddTraits(selecionada ? .isSelected : [])
    }
    
    private var botaoAdiconar: some View {
        Button(action: aoClicarEmAdicionar) {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(corIconeAdicionar)
                .frame(width: 52, height: 52)
                // Vidro tingido de lilás + reação ao toque.
                .glassEffect(.regular.tint(corFundoBotaoAdicionar).interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Adicionar transação")
    }
}

// MARK: - iOS < 26: Barra Normal

private struct BarraNormal: View {
    let rotaAtual: Route
    let aoNavegar: (Route) -> Void
    let aoClicarEmAdicionar: () -> Void
    
    @Namespace private var selecao
    
    private let corDaSelecao = AtribuicaoDasCores.abaSelecionada
    private let corFundoBotaoAdicionar = AtribuicaoDasCores.destaque
    private let corIconeAdicionar = Color.white
    private let corIconeInativo = AtribuicaoDasCores.inativo
    private let corIconeSelecionado = AtribuicaoDasCores.destaque
    
    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                ForEach(abasDaBarra) { aba in
                    botaoDaAba(aba)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.white).shadow(radius: 8))
            
            HStack {
                Spacer()
                botaoAdicionar
            }
        }
        .animation(.smooth(duration: 0.35), value: rotaAtual)
    }
    
    private func botaoDaAba(_ aba: AbaDaBarra) -> some View {
        let selecionada = rotaAtual == aba.rota
        
        return Button {
            aoNavegar(aba.rota)
        } label: {
            Image(systemName: aba.icone)
                .symbolVariant(selecionada ? SymbolVariants.fill : SymbolVariants.none)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(selecionada ? corIconeSelecionado : corIconeInativo)
                .frame(width: 48, height: 44)
                .background {
                    if selecionada {
                        Capsule()
                            .fill(corDaSelecao.opacity(0.45))
                            .matchedGeometryEffect(id: "selecao", in: selecao)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(aba.descricao)
        .accessibilityAddTraits(selecionada ? .isSelected : [])
    }
    
    private var botaoAdicionar: some View {
        Button(action: aoClicarEmAdicionar) {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(corIconeAdicionar)
                .frame(width: 52, height: 52)
                .background(corFundoBotaoAdicionar)
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Adicionar transação")
    }
}
