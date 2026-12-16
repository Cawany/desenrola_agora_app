import SwiftUI

// MARK: - Contêiner das telas de entrada

/// Estrutura comum: fundo `brand700`, margens da especificação, rolagem quando
/// o conteúdo não cabe (aparelho pequeno, fonte grande ou teclado aberto)
/// e base fixa no fim da tela.
struct TelaEntrada<Topo: View, Base: View>: View {
    var margemSuperior: CGFloat = MedidasEntrada.margemSuperior
    var aoVoltar: (() -> Void)?
    var cabecalho: AnyView?
    @ViewBuilder let topo: () -> Topo
    @ViewBuilder let base: () -> Base

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if aoVoltar != nil || cabecalho != nil {
                        HStack(spacing: 12) {
                            if let aoVoltar { BotaoVoltar(acao: aoVoltar) }
                            if let cabecalho { cabecalho }
                        }
                        .padding(.top, 6)
                        .padding(.leading, aoVoltar == nil ? 0 : -10) // alinha o chevron à margem
                        .padding(.bottom, max(0, margemSuperior - 50))
                    }

                    topo()
                    Spacer(minLength: 32)
                    base()
                }
                .padding(.horizontal, MedidasEntrada.margemLateral)
                .padding(.top, aoVoltar == nil && cabecalho == nil ? margemSuperior : 0)
                .padding(.bottom, MedidasEntrada.margemInferior)
                .frame(minHeight: proxy.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Marca.brand700.ignoresSafeArea())
        .foregroundStyle(Marca.branco)
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// Título (h1) e subtítulo de cada tela.
struct TituloEntrada: View {
    let titulo: String
    let subtitulo: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(titulo)
                .font(TipoEntrada.titulo)
                .tracking(-0.5)
                .lineSpacing(TipoEntrada.entrelinha(30, alturaDeLinha: 1.15))
                .foregroundStyle(Marca.branco)
                .accessibilityAddTraits(.isHeader)
            Text(subtitulo)
                .font(TipoEntrada.subtitulo)
                .lineSpacing(TipoEntrada.entrelinha(16, alturaDeLinha: 1.5))
                .foregroundStyle(Marca.brand150)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - BackButton

struct BotaoVoltar: View {
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: "chevron.left")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Marca.branco)
                .frame(width: 24, height: 24)
                .frame(width: MedidasEntrada.areaToqueMinima, height: MedidasEntrada.areaToqueMinima)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Voltar")
    }
}

// MARK: - Divider com texto

struct DivisorComTexto: View {
    var texto = "ou"

    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(Marca.divisor).frame(height: 1)
            Text(texto).font(TipoEntrada.mensagem).foregroundStyle(Marca.textoApoio)
            Rectangle().fill(Marca.divisor).frame(height: 1)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - StepProgress

struct ProgressoEtapas: View {
    let etapa: Int
    var total = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Etapa \(etapa) de \(total)")
                .font(TipoEntrada.etapa)
                .foregroundStyle(Marca.textoApoio)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Marca.brand600)
                    Capsule().fill(Marca.branco)
                        .frame(width: proxy.size.width * CGFloat(etapa) / CGFloat(total))
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Etapa \(etapa) de \(total)")
    }
}

// MARK: - Força da senha

/// 4 barras + rótulo. Barras preenchidas = regras atendidas.
struct IndicadorForcaSenha: View {
    let senha: String

    var body: some View {
        let atendidas = ValidacaoEntrada.regrasAtendidas(senha).count
        let forca = ValidacaoEntrada.forca(senha)
        let corCheia: Color = switch forca {
        case .fraca: Marca.erroIcone
        case .media: Marca.brand300
        case .forte: Marca.branco
        case nil: Marca.brand600
        }

        HStack(spacing: 12) {
            HStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { i in
                    Capsule()
                        .fill(i < atendidas ? corCheia : Marca.brand600)
                        .frame(height: 6)
                }
            }
            Text(forca?.rotulo ?? "")
                .font(TipoEntrada.etapa)
                .foregroundStyle(Marca.brand150)
                .frame(minWidth: 44, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(forca.map { "Força da senha: \($0.rotulo)" } ?? "Força da senha")
    }
}

// MARK: - Lista de regras da senha

struct ListaRegrasSenha: View {
    let senha: String
    /// Depois de tentar enviar, as regras pendentes aparecem como erro.
    var mostrarErros = false

    var body: some View {
        let atendidas = ValidacaoEntrada.regrasAtendidas(senha)
        VStack(alignment: .leading, spacing: 10) {
            ForEach(ValidacaoEntrada.RegraSenha.allCases, id: \.self) { regra in
                ItemRegra(
                    texto: regra.texto,
                    estado: atendidas.contains(regra) ? .atendida : (mostrarErros ? .erro : .pendente)
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Marca.brand650))
    }

    private struct ItemRegra: View {
        enum Estado { case atendida, pendente, erro }
        let texto: String
        let estado: Estado

        var body: some View {
            HStack(spacing: 10) {
                ZStack {
                    switch estado {
                    case .atendida:
                        Circle().fill(Marca.brand400)
                        Image(systemName: "checkmark").font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(Marca.brand900)
                    case .pendente:
                        Circle().strokeBorder(Marca.brand400, lineWidth: 1.5)
                    case .erro:
                        Circle().fill(Marca.erroIcone)
                        Image(systemName: "xmark").font(.system(size: 9, weight: .heavy))
                            .foregroundStyle(Marca.erroFaixaTexto)
                    }
                }
                .frame(width: 20, height: 20)

                Text(texto)
                    .font(TipoEntrada.mensagem)
                    .foregroundStyle(corTexto)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(texto), \(estado == .atendida ? "atendido" : "pendente")")
        }

        private var corTexto: Color {
            switch estado {
            case .atendida: Marca.branco
            case .pendente: Marca.textoApoio
            case .erro: Marca.erroTextoSobreMarca
            }
        }
    }
}

// MARK: - Texto legal e rodapé "Já tem conta?"

/// "Ao continuar, você concorda com os Termos de uso e a Política de privacidade."
/// Os dois termos viram links quando as URLs estiverem configuradas em `LinksLegais`.
struct TextoLegal: View {
    let inicio: String // ex.: "Ao continuar, você concorda com os"

    var body: some View {
        Text(textoComLinks)
            .font(TipoEntrada.legal)
            .foregroundStyle(Marca.textoApoio)
            .tint(Marca.branco)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var textoComLinks: AttributedString {
        var texto = AttributedString("\(inicio) ")
        texto += termo("Termos de uso", url: LinksLegais.termosDeUso)
        texto += AttributedString(" e a ")
        texto += termo("Política de privacidade", url: LinksLegais.politicaDePrivacidade)
        texto += AttributedString(".")
        return texto
    }

    private func termo(_ nome: String, url: URL?) -> AttributedString {
        var parte = AttributedString(nome)
        parte.underlineStyle = .single
        parte.foregroundColor = Marca.branco
        parte.link = url
        return parte
    }
}

/// "Já tem conta? Entrar" / "Ainda não tem conta? Criar conta".
struct RodapeConta: View {
    let pergunta: String
    let acaoTitulo: String
    let acao: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            Text(pergunta).font(TipoEntrada.mensagem).foregroundStyle(Marca.textoApoio)
            Button(action: acao) {
                Text(acaoTitulo)
                    .font(TipoEntrada.fonte(14, .bold, relativoA: .subheadline))
                    .underline()
                    .foregroundStyle(Marca.branco)
                    .frame(minHeight: MedidasEntrada.areaToqueMinima)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }
}
