import SwiftUI

// MARK: - TextField

/// Campo com rótulo acima. Variantes: normal, erro (borda vermelha + mensagem com ícone)
/// e desabilitado/carregando (fundo `brand150`, somente leitura).
/// Com `seguro: true`, vira campo de senha com botão de mostrar/ocultar.
struct CampoEntrada: View {
    let rotulo: String
    let placeholder: String
    @Binding var texto: String
    var seguro = false
    var erro: Bool = false
    var desabilitado = false
    var teclado: UIKeyboardType = .default
    var conteudo: UITextContentType?
    var botaoTeclado: SubmitLabel = .done
    var aoEnviar: () -> Void = {}

    @State private var mostrandoSenha = false

    var body: some View {
        VStack(alignment: .leading, spacing: MedidasEntrada.espacoRotuloCampo) {
            Text(rotulo)
                .font(TipoEntrada.rotuloCampo)
                .foregroundStyle(Marca.brand150)

            HStack(spacing: 0) {
                Group {
                    if seguro && !mostrandoSenha {
                        SecureField("", text: $texto, prompt: prompt)
                    } else {
                        TextField("", text: $texto, prompt: prompt)
                    }
                }
                .font(TipoEntrada.textoCampo)
                .foregroundStyle(Marca.brand900)
                .tint(Marca.brand700)
                .keyboardType(teclado)
                .textContentType(conteudo)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(botaoTeclado)
                .onSubmit(aoEnviar)
                .disabled(desabilitado)
                .padding(.leading, 16)
                .padding(.trailing, seguro ? 0 : 16)
                .accessibilityLabel(rotulo)

                if seguro {
                    Button {
                        mostrandoSenha.toggle()
                    } label: {
                        Image(systemName: mostrandoSenha ? "eye.slash" : "eye")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Marca.brand650)
                            .frame(width: MedidasEntrada.areaToqueMinima, height: MedidasEntrada.areaToqueMinima)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 6)
                    .accessibilityLabel(mostrandoSenha ? "Ocultar senha" : "Mostrar senha")
                }
            }
            .frame(minHeight: MedidasEntrada.alturaCampo)
            .background(
                RoundedRectangle(cornerRadius: MedidasEntrada.raioCampo)
                    .fill(desabilitado ? Marca.brand150 : Marca.branco)
            )
            .overlay(
                RoundedRectangle(cornerRadius: MedidasEntrada.raioCampo)
                    .strokeBorder(erro ? Marca.erroBorda : Marca.brand700, lineWidth: MedidasEntrada.bordaCampo)
            )
        }
    }

    private var prompt: Text {
        Text(placeholder).foregroundStyle(Marca.placeholder)
    }
}

// MARK: - Mensagem abaixo do campo

/// Texto de ajuda (cor de apoio) ou de erro (ícone de alerta + `error.textOnBrand`).
/// Erros são anunciados pelo leitor de tela.
struct MensagemCampo: View {
    let texto: String
    var erro = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if erro {
                Image(systemName: "exclamationmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Marca.erroIcone)
                    .accessibilityHidden(true)
            }
            Text(texto)
                .font(TipoEntrada.mensagem)
                .lineSpacing(TipoEntrada.entrelinha(14, alturaDeLinha: 1.45))
                .foregroundStyle(erro ? Marca.erroTextoSobreMarca : Marca.textoApoio)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .onAppear { if erro { anunciar(texto) } }
        .onChange(of: texto) { _, novo in if erro { anunciar(novo) } }
    }
}

// MARK: - ErrorBanner

/// Faixa de erro: fundo claro, texto e ícone vermelhos, papel de alerta.
struct FaixaErro: View {
    let mensagem: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 16))
                .foregroundStyle(Marca.erroFaixaIcone)
                .accessibilityHidden(true)
            Text(mensagem)
                .font(TipoEntrada.mensagem)
                .lineSpacing(TipoEntrada.entrelinha(14, alturaDeLinha: 1.45))
                .foregroundStyle(Marca.erroFaixaTexto)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Marca.erroFaixaFundo))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Erro: \(mensagem)")
        .onAppear { anunciar(mensagem) }
        .onChange(of: mensagem) { _, nova in anunciar(nova) }
    }
}

/// Lê a mensagem em voz alta para quem usa VoiceOver (papel de alerta / live region).
func anunciar(_ mensagem: String) {
    AccessibilityNotification.Announcement(mensagem).post()
}
