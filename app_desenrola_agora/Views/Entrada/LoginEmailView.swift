import SwiftUI

/// "Login com e-mail".
struct LoginEmailView: View {
    let emailInicial: String

    @Environment(FluxoEntrada.self) private var fluxo
    @Environment(AuthViewModel.self) private var auth

    @State private var email = ""
    @State private var senha = ""
    @State private var jaTentou = false
    @State private var entrando = false
    @State private var credenciaisErradas = false
    @State private var falhaServidor: String?
    @State private var avisoRecuperacao: String?
    @FocusState private var campo: Campo?

    private enum Campo { case email, senha }

    private var emailInvalido: Bool { jaTentou && !ValidacaoEntrada.emailValido(email) }

    var body: some View {
        TelaEntrada(aoVoltar: { fluxo.voltar() }) {
            VStack(alignment: .leading, spacing: 32) {
                TituloEntrada(
                    titulo: "Entrar com e-mail",
                    subtitulo: "Use o e-mail e a senha que você cadastrou."
                )

                VStack(alignment: .leading, spacing: 16) {
                    if credenciaisErradas {
                        FaixaErro(mensagem: "E-mail ou senha incorretos. Confira e tente de novo.")
                    } else if let falhaServidor {
                        FaixaErro(mensagem: falhaServidor)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        CampoEntrada(
                            rotulo: "E-mail",
                            placeholder: "voce@exemplo.com",
                            texto: $email,
                            erro: emailInvalido,
                            desabilitado: entrando,
                            teclado: .emailAddress,
                            conteudo: .username,
                            botaoTeclado: .next,
                            aoEnviar: { campo = .senha }
                        )
                        .focused($campo, equals: .email)

                        if emailInvalido {
                            MensagemCampo(texto: "Digite um e-mail válido, como nome@exemplo.com.", erro: true)
                        }
                    }

                    VStack(alignment: .trailing, spacing: 4) {
                        CampoEntrada(
                            rotulo: "Senha",
                            placeholder: "Sua senha",
                            texto: $senha,
                            seguro: true,
                            erro: credenciaisErradas,
                            desabilitado: entrando,
                            conteudo: .password,
                            botaoTeclado: .done,
                            aoEnviar: { Task { await entrar() } }
                        )
                        .focused($campo, equals: .senha)

                        LinkTexto(titulo: "Esqueci minha senha") { Task { await recuperarSenha() } }
                    }
                }
            }
        } base: {
            VStack(spacing: 8) {
                BotaoPrincipal(titulo: "Entrar", carregando: entrando, tituloCarregando: "Entrando…") {
                    Task { await entrar() }
                }
                RodapeConta(pergunta: "Ainda não tem conta?", acaoTitulo: "Criar conta") { fluxo.irParaCadastro() }
            }
        }
        .onAppear { if email.isEmpty { email = emailInicial } }
        .onChange(of: senha) { _, _ in credenciaisErradas = false }
        .alert("Recuperar senha", isPresented: Binding(
            get: { avisoRecuperacao != nil },
            set: { if !$0 { avisoRecuperacao = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(avisoRecuperacao ?? "")
        }
    }

    private func entrar() async {
        guard !entrando else { return }
        jaTentou = true
        credenciaisErradas = false
        falhaServidor = nil
        // Formato validado no app, antes de chamar o servidor.
        guard ValidacaoEntrada.emailValido(email) else { campo = .email; return }
        guard !senha.isEmpty else { campo = .senha; return }

        campo = nil
        entrando = true
        let resultado = await auth.entrar(email: ValidacaoEntrada.emailLimpo(email), senha: senha)
        entrando = false

        switch resultado {
        case .success:
            break // o app abre a tela inicial sozinho (a pilha de entrada é trocada)
        case .failure(.credenciaisInvalidas), .failure(.emailInvalido):
            // Por segurança, não dizemos se o erro é no e-mail ou na senha.
            credenciaisErradas = true
        case .failure(.semConexao):
            falhaServidor = "Sem conexão com a internet. Confira e tente de novo."
        case .failure:
            falhaServidor = "Não foi possível entrar agora. Tente de novo."
        }
    }

    /// "Esqueci minha senha": envia o link de redefinição do Firebase para o e-mail digitado.
    private func recuperarSenha() async {
        jaTentou = true
        guard ValidacaoEntrada.emailValido(email) else { campo = .email; return }
        let limpo = ValidacaoEntrada.emailLimpo(email)
        switch await auth.enviarRecuperacaoDeSenha(email: limpo) {
        case .success, .failure(.credenciaisInvalidas):
            // Mesma resposta com ou sem conta, para não revelar quais e-mails estão cadastrados.
            avisoRecuperacao = "Se houver uma conta com \(limpo), enviamos um link para criar uma nova senha."
        case .failure(.semConexao):
            avisoRecuperacao = "Sem conexão com a internet. Confira e tente de novo."
        case .failure:
            avisoRecuperacao = "Não foi possível enviar o link agora. Tente de novo."
        }
    }
}
