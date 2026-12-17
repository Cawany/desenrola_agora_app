import SwiftUI

/// Estado de cada parte do logo. O padrão é o logo pronto e parado;
/// a abertura animada muda estes valores quadro a quadro.
struct PartesDoLogo {
    var fundoEscala: CGFloat = 1
    var fundoOpacidade: Double = 1
    var cartaoTrasDeslocamento: CGFloat = 0   // em pontos, no tamanho final do logo
    var cartaoTrasOpacidade: Double = 1
    var cartaoFrenteDeslocamento: CGFloat = 0
    var cartaoFrenteOpacidade: Double = 1
    var alcaDeslocamento: CGFloat = 0
    var alcaOpacidade: Double = 1
    var costuraOpacidade: Double = 1
    var letraEscala: CGFloat = 1
    var letraOpacidade: Double = 1

    static let pronto = PartesDoLogo()
}

/// Logo do Desenrola Agora: carteira lilás com costura, alça com botão e a letra "D",
/// com dois cartões saindo por cima, sobre um quadrado roxo de cantos arredondados.
/// Desenhado em vetor (viewBox 180 × 180 do SVG oficial); o "D" é um contorno,
/// então não depende da fonte.
struct Logo: View {
    var tamanho: CGFloat = 128
    var partes: PartesDoLogo = .pronto

    private var escala: CGFloat { tamanho / 180 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // O quadrado e o corpo da carteira aparecem juntos (escala 0,55 → 1).
            ZStack(alignment: .topLeading) {
                FormaLogo(.fundo).fill(Marca.brand600)

                // Cartões ficam ATRÁS do corpo, para parecer que se encaixam nele.
                FormaLogo(.cartaoTras).fill(Marca.brand200)
                    .offset(y: partes.cartaoTrasDeslocamento)
                    .opacity(partes.cartaoTrasOpacidade)
                FormaLogo(.cartaoFrente).fill(Marca.brand400)
                    .offset(y: partes.cartaoFrenteDeslocamento)
                    .opacity(partes.cartaoFrenteOpacidade)

                FormaLogo(.corpo).fill(Marca.brand100)

                FormaLogo(.costura)
                    .stroke(Marca.brand400, style: estiloCostura)
                    .opacity(partes.costuraOpacidade)

                ZStack(alignment: .topLeading) {
                    FormaLogo(.alca).fill(Marca.brand450)
                    FormaLogo(.botaoAlca).fill(Marca.brand100)
                }
                .offset(x: partes.alcaDeslocamento)
                .opacity(partes.alcaOpacidade)

                FormaLogo(.letraD).fill(Marca.brand650)
                    .scaleEffect(partes.letraEscala, anchor: UnitPoint(x: 68.0 / 180, y: 116.0 / 180))
                    .opacity(partes.letraOpacidade)
            }
            .scaleEffect(partes.fundoEscala)
            .opacity(partes.fundoOpacidade)
        }
        .frame(width: tamanho, height: tamanho)
        .accessibilityElement()
        .accessibilityLabel("Desenrola Agora")
        .accessibilityAddTraits(.isImage)
    }

    /// Em tamanhos pequenos a costura fica mais grossa e espaçada para continuar visível
    /// (medidas no viewBox de 180).
    private var estiloCostura: StrokeStyle {
        let (largura, traco): (CGFloat, [CGFloat]) =
            tamanho <= 72 ? (4, [9, 7]) : tamanho <= 110 ? (3, [7, 5]) : (2, [5, 4])
        return StrokeStyle(lineWidth: largura * escala, dash: traco.map { $0 * escala })
    }
}

/// Cada parte do logo como uma forma vetorial no sistema de 180 × 180, escalada ao quadro.
struct FormaLogo: Shape {
    enum Parte { case fundo, cartaoTras, cartaoFrente, corpo, costura, alca, botaoAlca, letraD }
    let parte: Parte

    init(_ parte: Parte) { self.parte = parte }

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 180
        func q(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        func ret(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
            Path(roundedRect: CGRect(x: rect.minX + x * s, y: rect.minY + y * s, width: w * s, height: h * s),
                 cornerRadius: r * s, style: .circular)
        }

        switch parte {
        case .fundo: return ret(0, 0, 180, 180, 40)
        case .cartaoTras: return ret(24, 22, 132, 60, 9)
        case .cartaoFrente: return ret(24, 42, 132, 60, 9)
        case .corpo: return ret(16, 64, 148, 104, 18)
        case .costura: return ret(25, 73, 130, 86, 12)
        case .alca:
            var p = Path()
            p.move(to: q(126, 98))
            p.addLine(to: q(170, 98))
            p.addLine(to: q(170, 138))
            p.addLine(to: q(126, 138))
            p.addCurve(to: q(126, 98), control1: q(114, 138), control2: q(114, 98))
            p.closeSubpath()
            return p
        case .botaoAlca:
            return Path(ellipseIn: CGRect(x: rect.minX + 130 * s, y: rect.minY + 112 * s, width: 12 * s, height: 12 * s))
        case .letraD:
            // Contorno do "D" da Plus Jakarta Sans ExtraBold, 48 px, centrado em x = 68, base em y = 134.
            var p = Path()
            p.move(to: q(53.432, 134.000))
            p.addLine(to: q(53.432, 98.240))
            p.addLine(to: q(65.096, 98.240))
            p.addQuadCurve(to: q(75.176, 100.544), control: q(70.904, 98.240))
            p.addQuadCurve(to: q(81.800, 106.880), control: q(79.448, 102.848))
            p.addQuadCurve(to: q(84.152, 116.096), control: q(84.152, 110.912))
            p.addQuadCurve(to: q(81.800, 125.336), control: q(84.152, 121.280))
            p.addQuadCurve(to: q(75.176, 131.696), control: q(79.448, 129.392))
            p.addQuadCurve(to: q(65.096, 134.000), control: q(70.904, 134.000))
            p.closeSubpath()
            p.move(to: q(60.872, 127.520))
            p.addLine(to: q(65.288, 127.520))
            p.addQuadCurve(to: q(71.336, 126.104), control: q(68.792, 127.520))
            p.addQuadCurve(to: q(75.296, 122.120), control: q(73.880, 124.688))
            p.addQuadCurve(to: q(76.712, 116.096), control: q(76.712, 119.552))
            p.addQuadCurve(to: q(75.296, 110.048), control: q(76.712, 112.592))
            p.addQuadCurve(to: q(71.336, 106.112), control: q(73.880, 107.504))
            p.addQuadCurve(to: q(65.288, 104.720), control: q(68.792, 104.720))
            p.addLine(to: q(60.872, 104.720))
            p.closeSubpath()
            return p
        }
    }
}

#Preview {
    HStack(spacing: 24) {
        Logo(tamanho: 128)
        Logo(tamanho: 90)
        Logo(tamanho: 60)
    }
    .padding()
    .background(Marca.brand700)
}
