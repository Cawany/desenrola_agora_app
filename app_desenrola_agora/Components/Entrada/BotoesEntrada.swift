import SwiftUI

// MARK: - Spinner

/// Anel com um arco girando. Cores configuráveis para cada fundo.
struct SpinnerEntrada: View {
    var anel: Color = Marca.brand300
    var arco: Color = Marca.brand700
    var tamanho: CGFloat = 20

    @State private var girando = false

    var body: some View {
        ZStack {
            Circle().stroke(anel, lineWidth: 3)
            Circle()
                .trim(from: 0, to: 0.28)
                .stroke(arco, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(girando ? 360 : 0))
        }
        .frame(width: tamanho, height: tamanho)
        .onAppear {
            withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) { girando = true }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - PrimaryButton

/// Botão principal: fundo branco, texto roxo. No carregamento, fundo `brand150`,
/// spinner à esquerda, texto trocado e botão desabilitado.
struct BotaoPrincipal: View {
    let titulo: String
    var carregando = false
    var tituloCarregando: String?
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 10) {
                if carregando { SpinnerEntrada() }
                Text(carregando ? (tituloCarregando ?? titulo) : titulo)
                    .font(TipoEntrada.botaoPrincipal)
            }
            .foregroundStyle(Marca.brand700)
            .frame(maxWidth: .infinity, minHeight: MedidasEntrada.alturaBotao)
            .background(
                RoundedRectangle(cornerRadius: MedidasEntrada.raioBotao)
                    .fill(carregando ? Marca.brand150 : Marca.branco)
            )
            .contentShape(RoundedRectangle(cornerRadius: MedidasEntrada.raioBotao))
        }
        .buttonStyle(EstiloPressionado())
        .disabled(carregando)
    }
}

// MARK: - SecondaryButton (contorno)

struct BotaoSecundario: View {
    let titulo: String
    var icone: String?
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 10) {
                if let icone {
                    Image(systemName: icone).font(.system(size: 18, weight: .semibold))
                        .accessibilityHidden(true)
                }
                Text(titulo).font(TipoEntrada.botaoSecundario)
            }
            .foregroundStyle(Marca.branco)
            .frame(maxWidth: .infinity, minHeight: MedidasEntrada.alturaBotao)
            .overlay(
                RoundedRectangle(cornerRadius: MedidasEntrada.raioBotao)
                    .strokeBorder(Marca.brand400, lineWidth: 1.5)
            )
            .contentShape(RoundedRectangle(cornerRadius: MedidasEntrada.raioBotao))
        }
        .buttonStyle(EstiloPressionado())
    }
}

// MARK: - SocialButton

enum ProvedorSocial: Equatable {
    case google, apple

    var nome: String { self == .google ? "o Google" : "a Apple" }
}

/// Botão de login social. Google: fundo branco com o "G" oficial.
/// Apple: fundo preto (`apple.bg`) com o logo da Apple (símbolo do sistema).
struct BotaoSocial: View {
    let provedor: ProvedorSocial
    let titulo: String
    var carregando = false
    let acao: () -> Void

    private var corTexto: Color { provedor == .google ? Marca.brand900 : Marca.branco }
    private var corFundo: Color { provedor == .google ? Marca.branco : Marca.fundoApple }

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 12) {
                if carregando {
                    if provedor == .google {
                        SpinnerEntrada(anel: Marca.brand150, arco: Marca.brand700)
                    } else {
                        SpinnerEntrada(anel: Marca.branco.opacity(0.3), arco: Marca.branco)
                    }
                } else if provedor == .google {
                    LogoGoogle().frame(width: 20, height: 20)
                } else {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 19, weight: .medium))
                        .accessibilityHidden(true)
                }
                Text(carregando ? "Conectando com \(provedor.nome)…" : titulo)
                    .font(TipoEntrada.botaoSecundario)
            }
            .foregroundStyle(corTexto)
            .frame(maxWidth: .infinity, minHeight: MedidasEntrada.alturaBotao)
            .background(RoundedRectangle(cornerRadius: MedidasEntrada.raioBotao).fill(corFundo))
            .contentShape(RoundedRectangle(cornerRadius: MedidasEntrada.raioBotao))
        }
        .buttonStyle(EstiloPressionado())
        .disabled(carregando)
    }
}

/// "G" multicolorido oficial do Google (vetor do guia de marca, viewBox 48 × 48).
struct LogoGoogle: View {
    var body: some View {
        ZStack {
            FormaG(.vermelho).fill(Color(hex: 0xEA4335))
            FormaG(.azul).fill(Color(hex: 0x4285F4))
            FormaG(.amarelo).fill(Color(hex: 0xFBBC05))
            FormaG(.verde).fill(Color(hex: 0x34A853))
        }
        .accessibilityHidden(true)
    }

    private struct FormaG: Shape {
        enum Parte { case vermelho, azul, amarelo, verde }
        let parte: Parte
        init(_ parte: Parte) { self.parte = parte }

        func path(in rect: CGRect) -> Path {
            let s = min(rect.width, rect.height) / 48
            func q(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
            var p = Path()
            switch parte {
            case .vermelho:
                p.move(to: q(24, 9.5))
                p.addCurve(to: q(33.21, 13.1), control1: q(27.54, 9.5), control2: q(30.71, 10.72))
                p.addLine(to: q(40.06, 6.25))
                p.addCurve(to: q(24, 0), control1: q(35.9, 2.38), control2: q(30.47, 0))
                p.addCurve(to: q(2.56, 13.22), control1: q(14.62, 0), control2: q(6.51, 5.38))
                p.addLine(to: q(10.54, 19.41))
                p.addCurve(to: q(24, 9.5), control1: q(12.43, 13.72), control2: q(17.74, 9.5))
            case .azul:
                p.move(to: q(46.98, 24.55))
                p.addCurve(to: q(46.6, 20), control1: q(46.98, 22.98), control2: q(46.83, 21.46))
                p.addLine(to: q(24, 20))
                p.addLine(to: q(24, 29.02))
                p.addLine(to: q(36.94, 29.02))
                p.addCurve(to: q(32.16, 36.2), control1: q(36.36, 31.98), control2: q(34.68, 34.5))
                p.addLine(to: q(39.89, 42.2))
                p.addCurve(to: q(46.98, 24.55), control1: q(44.4, 38.02), control2: q(46.98, 31.84))
            case .amarelo:
                p.move(to: q(10.53, 28.59))
                p.addCurve(to: q(9.77, 24), control1: q(10.05, 27.14), control2: q(9.77, 25.6))
                p.addCurve(to: q(10.53, 19.41), control1: q(9.77, 22.4), control2: q(10.04, 20.86))
                p.addLine(to: q(2.55, 13.22))
                p.addCurve(to: q(0, 24), control1: q(0.92, 16.46), control2: q(0, 20.12))
                p.addCurve(to: q(2.56, 34.78), control1: q(0, 27.88), control2: q(0.92, 31.54))
                p.addLine(to: q(10.53, 28.59))
            case .verde:
                p.move(to: q(24, 48))
                p.addCurve(to: q(39.89, 42.19), control1: q(30.48, 48), control2: q(35.93, 45.87))
                p.addLine(to: q(32.16, 36.19))
                p.addCurve(to: q(24, 38.49), control1: q(30.01, 37.64), control2: q(27.24, 38.49))
                p.addCurve(to: q(10.53, 28.58), control1: q(17.74, 38.49), control2: q(12.43, 34.27))
                p.addLine(to: q(2.55, 34.77))
                p.addCurve(to: q(24, 48), control1: q(6.51, 42.62), control2: q(14.62, 48))
            }
            p.closeSubpath()
            return p
        }
    }
}

// MARK: - Link de texto

/// Link em texto (ex.: "Entrar", "Esqueci minha senha") com área de toque mínima de 44 pt.
struct LinkTexto: View {
    let titulo: String
    var cor: Color = Marca.branco
    var sublinhado = true
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(titulo)
                .font(TipoEntrada.link)
                .underline(sublinhado)
                .foregroundStyle(cor)
                .frame(minHeight: MedidasEntrada.areaToqueMinima)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Leve escurecimento ao pressionar, igual para todos os botões das telas de entrada.
struct EstiloPressionado: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
