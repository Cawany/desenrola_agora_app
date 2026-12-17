import SwiftUI

/// Boas-vindas. Também é o quadro final da animação de abertura (~2,6 s):
/// a animação começa no fundo roxo do splash nativo e termina idêntica a esta tela.
struct BoasVindasView: View {
    /// `true` só na primeira exibição desde que o app abriu.
    let animar: Bool
    /// Já logado: a abertura termina levando direto à tela inicial.
    let usuarioLogado: Bool
    let aoTerminarAbertura: () -> Void
    let aoCriarConta: () -> Void
    let aoJaTenhoConta: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduzirMovimento
    @State private var inicio: Date?
    @State private var terminou = false
    @State private var centroDaTela: CGPoint = .zero
    @State private var quadroDoLogo: CGRect = .zero

    private var animando: Bool { animar && !terminou && !reduzirMovimento }

    var body: some View {
        TimelineView(.animation(paused: !animando)) { contexto in
            let t = tempo(em: contexto.date)
            conteudo(quadro: QuadroAbertura(t: t))
        }
        .background(Marca.brand700.ignoresSafeArea())
        .background(
            // Centro da tela inteira (o mesmo do splash nativo), para o logo partir dele.
            GeometryReader { proxy in
                Color.clear
                    .onAppear { centroDaTela = CGPoint(x: proxy.frame(in: .global).midX, y: proxy.frame(in: .global).midY) }
                    .onChange(of: proxy.size) { _, _ in
                        centroDaTela = CGPoint(x: proxy.frame(in: .global).midX, y: proxy.frame(in: .global).midY)
                    }
            }
            .ignoresSafeArea()
        )
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: comecar)
        .task(id: animando) { await acompanharFim() }
    }

    // MARK: Conteúdo

    private func conteudo(quadro: QuadroAbertura) -> some View {
        let subida = quadro.subida
        let deslocamento = CGSize(
            width: (centroDaTela.x - quadroDoLogo.midX) * (1 - subida),
            height: (centroDaTela.y - quadroDoLogo.midY) * (1 - subida)
        )
        let escalaLogo = 1.35 - 0.35 * subida

        return GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)

                    VStack(spacing: 28) {
                        // Lugar final do logo (128 pt). O desenho fica num overlay para que
                        // a escala e o deslocamento não mexam na medição do lugar.
                        Color.clear
                            .frame(width: 128, height: 128)
                            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { quadroDoLogo = $0 }
                            .overlay {
                                Logo(tamanho: 128, partes: quadro.partes)
                                    .scaleEffect(escalaLogo)
                                    .offset(deslocamento)
                                    .opacity(quadroDoLogo == .zero && animando ? 0 : 1)
                            }

                        VStack(spacing: 16) {
                            VStack(spacing: 0) {
                                Text("desenrola").foregroundStyle(Marca.branco)
                                Text("agora").foregroundStyle(Marca.brand300)
                            }
                            .font(TipoEntrada.nomeApp)
                            .lineSpacing(TipoEntrada.entrelinha(38, alturaDeLinha: 1.1))
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("Desenrola agora")
                            .accessibilityAddTraits(.isHeader)

                            Text("Entenda para onde vai cada real e organize suas finanças sem complicação.")
                                .font(TipoEntrada.fraseBoasVindas)
                                .foregroundStyle(Marca.brand150)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: 300)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .opacity(quadro.textos)
                        .offset(y: 16 * (1 - quadro.textos))
                    }

                    Spacer(minLength: 40)

                    VStack(spacing: MedidasEntrada.espacoEntreBotoes) {
                        BotaoPrincipal(titulo: "Criar minha conta", acao: aoCriarConta)
                        BotaoSecundario(titulo: "Já tenho conta", acao: aoJaTenhoConta)
                        TextoLegal(inicio: "Ao continuar, você concorda com os")
                            .padding(.top, 4)
                    }
                    .opacity(quadro.textos)
                    .offset(y: 16 * (1 - quadro.textos))
                    .allowsHitTesting(quadro.textos > 0.5)
                }
                .padding(.horizontal, MedidasEntrada.margemLateral)
                .padding(.top, MedidasEntrada.margemSuperiorBoasVindas)
                .padding(.bottom, MedidasEntrada.margemInferior)
                .frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDisabled(animando)
        }
    }

    // MARK: Linha do tempo

    private func tempo(em data: Date) -> Double {
        guard animando else { return QuadroAbertura.duracao }
        guard let inicio else { return 0 }
        return data.timeIntervalSince(inicio)
    }

    private func comecar() {
        guard animar, inicio == nil else { return }
        if reduzirMovimento {
            // "Reduzir movimento": pula a animação e mostra direto as boas-vindas.
            terminou = true
            aoTerminarAbertura()
            return
        }
        inicio = .now
    }

    /// Encerra a abertura no tempo certo. Já logado, sai assim que o logo fica pronto.
    private func acompanharFim() async {
        guard animando, let inicio else { return }
        let limite = usuarioLogado ? QuadroAbertura.logoPronto : QuadroAbertura.duracao
        let restante = limite - Date.now.timeIntervalSince(inicio)
        if restante > 0 { try? await Task.sleep(for: .seconds(restante)) }
        guard !Task.isCancelled else { return }
        terminou = true
        aoTerminarAbertura()
    }
}

// MARK: - Valores de cada parte num instante da abertura

/// Calcula, para o instante `t` (em segundos), o estado de cada parte.
/// Os tempos e curvas seguem a tabela da especificação.
struct QuadroAbertura {
    static let duracao = 2.62
    static let logoPronto = 1.70

    let t: Double

    private static let overshoot = CurvaBezier(0.34, 1.56, 0.64, 1)
    private static let subidaCurva = CurvaBezier(0.65, 0, 0.35, 1)
    private static let easeIn = CurvaBezier(0.42, 0, 1, 1)
    private static let easeOut = CurvaBezier(0, 0, 0.58, 1)
    private static let easeInOut = CurvaBezier(0.42, 0, 0.58, 1)

    private func p(_ inicio: Double, _ fim: Double) -> Double {
        min(1, max(0, (t - inicio) / (fim - inicio)))
    }

    var partes: PartesDoLogo {
        var partes = PartesDoLogo()

        // 0 – 0,41 s: quadrado e corpo aparecem (0,55 → 1, overshoot leve).
        let base = p(0, 0.41)
        partes.fundoEscala = 0.55 + 0.45 * Self.overshoot.valor(base)
        partes.fundoOpacidade = Self.easeOut.valor(base)

        // Cartões caem de −230 pt, passam 5 pt do ponto e voltam (quique).
        (partes.cartaoTrasDeslocamento, partes.cartaoTrasOpacidade) = queda(inicio: 0.37, fim: 0.92)
        (partes.cartaoFrenteDeslocamento, partes.cartaoFrenteOpacidade) = queda(inicio: 0.55, fim: 1.10)

        // 1,06 – 1,38 s: alça desliza da esquerda (−26 → 0) com fade.
        let alca = Self.easeOut.valor(p(1.06, 1.38))
        partes.alcaDeslocamento = -26 * (1 - alca)
        partes.alcaOpacidade = alca

        // 1,10 – 1,43 s: costura aparece (linear).
        partes.costuraOpacidade = p(1.10, 1.43)

        // 1,20 – 1,66 s: "D" surge, 0 → 1,18 → 1.
        if t < 1.50 {
            partes.letraEscala = 1.18 * Self.easeOut.valor(p(1.20, 1.50))
        } else {
            partes.letraEscala = 1.18 - 0.18 * Self.easeInOut.valor(p(1.50, 1.66))
        }
        partes.letraOpacidade = p(1.20, 1.26)
        return partes
    }

    /// 1,56 – 2,53 s: logo sobe do centro (escala 1,35) para o lugar final (escala 1).
    var subida: CGFloat { Self.subidaCurva.valor(p(1.56, 2.53)) }

    /// 2,02 – 2,62 s: nome, frase e botões aparecem subindo 16 pt.
    var textos: Double { Self.easeOut.valor(p(2.02, 2.62)) }

    private func queda(inicio: Double, fim: Double) -> (CGFloat, Double) {
        let pontoQuique = inicio + (fim - inicio) * 0.8
        let opacidade = p(inicio, inicio + 0.08)
        if t < pontoQuique {
            return (-230 + 235 * Self.easeIn.valor(p(inicio, pontoQuique)), opacidade)
        }
        return (5 - 5 * Self.easeOut.valor(p(pontoQuique, fim)), opacidade)
    }
}

/// Curva `cubic-bezier(x1, y1, x2, y2)` como no CSS: dado o progresso no tempo (0–1),
/// devolve o progresso da animação (pode passar de 1 em curvas com overshoot).
struct CurvaBezier {
    let x1, y1, x2, y2: Double

    init(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) {
        (self.x1, self.y1, self.x2, self.y2) = (x1, y1, x2, y2)
    }

    func valor(_ x: Double) -> Double {
        if x <= 0 { return 0 }
        if x >= 1 { return 1 }
        return coordenada(parametro(para: x), y1, y2)
    }

    private func coordenada(_ s: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - s
        return 3 * u * u * s * a + 3 * u * s * s * b + s * s * s
    }

    private func derivada(_ s: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - s
        return 3 * u * u * a + 6 * u * s * (b - a) + 3 * s * s * (1 - b)
    }

    /// Acha o parâmetro da curva cujo x é o pedido (Newton, com bisseção de reserva).
    private func parametro(para x: Double) -> Double {
        var s = x
        for _ in 0..<8 {
            let erro = coordenada(s, x1, x2) - x
            if abs(erro) < 1e-6 { return s }
            let d = derivada(s, x1, x2)
            if abs(d) < 1e-6 { break }
            s -= erro / d
        }
        var (baixo, alto) = (0.0, 1.0)
        s = x
        for _ in 0..<30 {
            let valor = coordenada(s, x1, x2)
            if abs(valor - x) < 1e-6 { break }
            if valor < x { baixo = s } else { alto = s }
            s = (baixo + alto) / 2
        }
        return s
    }
}
