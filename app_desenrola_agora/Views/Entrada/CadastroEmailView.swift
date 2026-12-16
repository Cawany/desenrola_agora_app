import SwiftUI

/// "Cadastro · 2. E-mail" (Etapa 1 de 2).
struct CadastroEmailView: View {
    @Environment(FluxoEntrada.self) private var fluxo

    @State private var email = ""
    /// Depois do primeiro erro, valida a cada digitação.
    @State private var jaTentou = false
    @FocusState private var focado: Bool

    private var invalido: Bool { jaTentou && !ValidacaoEntrada.emailValido(email) }
    /// O Firebase avisou (na etapa da senha) que este e-mail já tem conta.
    private var jaTemConta: Bool {
        guard let recusado = fluxo.emailJaCadastrado else { return false }
        return recusado.caseInsensitiveCompare(ValidacaoEntrada.emailLimpo(email)) == .orderedSame
    }

    var body: some View {
        TelaEntrada(aoVoltar: { fluxo.voltar() }, cabecalho: AnyView(ProgressoEtapas(etapa: 1))) {
            VStack(alignment: .leading, spacing: 32) {
                TituloEntrada(
                    titulo: "Qual é o seu e-mail?",
                    subtitulo: "Vamos usar para você entrar na conta e receber avisos importantes."
                )

                VStack(alignment: .leading, spacing: 8) {
                    CampoEntrada(
                        rotulo: "E-mail",
                        placeholder: "voce@exemplo.com",
                        texto: $email,
                        erro: invalido,
                        teclado: .emailAddress,
                        conteudo: .emailAddress,
                        botaoTeclado: .continue,
                        aoEnviar: continuar
                    )
                    .focused($focado)

                    if invalido {
                        MensagemCampo(texto: "Digite um e-mail válido, como nome@exemplo.com.", erro: true)
                    } else if jaTemConta {
                        HStack(spacing: 4) {
                            MensagemCampo(texto: "Este e-mail já tem uma conta.")
                            LinkTexto(titulo: "Entrar?") {
                                fluxo.irParaLoginComEmail(ValidacaoEntrada.emailLimpo(email))
                            }
                        }
                    } else {
                        MensagemCampo(texto: "Use um e-mail que você acessa com frequência.")
                    }
                }
            }
        } base: {
            VStack(spacing: 8) {
                BotaoPrincipal(titulo: "Continuar", acao: continuar)
                RodapeConta(pergunta: "Já tem conta?", acaoTitulo: "Entrar") { fluxo.irParaLogin() }
            }
        }
        .onAppear {
            if let recusado = fluxo.emailJaCadastrado, email.isEmpty { email = recusado }
        }
    }

    private func continuar() {
        jaTentou = true
        guard ValidacaoEntrada.emailValido(email) else { return }
        // Já sabemos que este e-mail tem conta: não segue para criar outra.
        guard !jaTemConta else { return }
        focado = false
        fluxo.caminho.append(.cadastroSenha(email: ValidacaoEntrada.emailLimpo(email)))
    }
}
