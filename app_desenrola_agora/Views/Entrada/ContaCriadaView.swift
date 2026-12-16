import SwiftUI

/// "Conta criada". Variante por e-mail ou por Google/Apple.
struct ContaCriadaView: View {
    let tipo: TipoContaCriada
    /// "Começar agora" e "Fazer isso depois" levam à tela inicial do app.
    let aoConcluir: () -> Void

    var body: some View {
        TelaEntrada {
            VStack(alignment: .leading, spacing: 28) {
                Logo(tamanho: 112)
                    .overlay(alignment: .bottomTrailing) { seloCheck.offset(x: 10, y: 10) }
                    .padding(.bottom, 4)

                TituloEntrada(
                    titulo: "Conta criada!",
                    subtitulo: "Tudo pronto para começar a desenrolar as suas finanças."
                )

                aviso

                VStack(alignment: .leading, spacing: 12) {
                    Text("Próximos passos")
                        .font(TipoEntrada.secao)
                        .foregroundStyle(Marca.branco)
                        .accessibilityAddTraits(.isHeader)
                    passo(1, "Informe sua renda do mês")
                    passo(2, "Registre seus primeiros gastos")
                    passo(3, "Veja para onde vai o seu dinheiro")
                }
            }
        } base: {
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: "Começar agora", acao: aoConcluir)
                LinkTexto(titulo: "Fazer isso depois", cor: Marca.brand150, acao: aoConcluir)
            }
        }
    }

    private var seloCheck: some View {
        ZStack {
            Circle().fill(Marca.branco)
            Circle().strokeBorder(Marca.brand700, lineWidth: 4)
            Image(systemName: "checkmark")
                .font(.system(size: 15, weight: .heavy))
                .foregroundStyle(Marca.brand700)
        }
        .frame(width: 40, height: 40)
        .accessibilityHidden(true)
    }

    private var aviso: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "envelope.fill")
                .font(.system(size: 18))
                .foregroundStyle(Marca.brand200)
                .accessibilityHidden(true)
            Text(textoAviso)
                .font(TipoEntrada.mensagem)
                .lineSpacing(TipoEntrada.entrelinha(14, alturaDeLinha: 1.45))
                .foregroundStyle(Marca.brand150)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Marca.brand650))
    }

    private var textoAviso: AttributedString {
        func negrito(_ s: String) -> AttributedString {
            var a = AttributedString(s)
            a.font = TipoEntrada.fonte(14, .bold, relativoA: .subheadline)
            a.foregroundColor = Marca.branco
            return a
        }
        switch tipo {
        case .email(let email):
            return AttributedString("Enviamos um link de confirmação para ") + negrito(email)
                + AttributedString(". Confirme quando puder.")
        case .google, .apple:
            let nome = tipo == .google ? "Google" : "Apple"
            return AttributedString("Conta ligada ao ") + negrito(nome)
                + AttributedString(". Seu e-mail já está confirmado e, nas próximas vezes, é só tocar em \u{201C}Entrar com \(nome)\u{201D}.")
        }
    }

    private func passo(_ numero: Int, _ texto: String) -> some View {
        HStack(spacing: 14) {
            Text("\(numero)")
                .font(TipoEntrada.fonte(14, .bold, relativoA: .subheadline))
                .foregroundStyle(Marca.branco)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Marca.brand600))
                .accessibilityHidden(true)
            Text(texto)
                .font(TipoEntrada.fonte(16, .semibold))
                .foregroundStyle(Marca.brand900)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Marca.brand100))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Passo \(numero): \(texto)")
    }
}
