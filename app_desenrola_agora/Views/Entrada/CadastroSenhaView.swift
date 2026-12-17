import SwiftUI

/// "Cadastro · 3. Senha" (Etapa 2 de 2).
struct CadastroSenhaView: View {
    let email: String

    @Environment(FluxoEntrada.self) private var fluxo
    @Environment(AuthViewModel.self) private var auth

    @State private var senha = ""
    @State private var tentouEnviar = false
    @State private var criando = false
    @State private var falhaServidor: String?

    private var comErro: Bool { tentouEnviar && !ValidacaoEntrada.senhaValida(senha) }

    var body: some View {
        TelaEntrada(aoVoltar: { fluxo.voltar() }, cabecalho: AnyView(ProgressoEtapas(etapa: 2))) {
            VStack(alignment: .leading, spacing: 32) {
                TituloEntrada(
                    titulo: "Crie uma senha segura",
                    subtitulo: "Ela protege os seus dados financeiros. Escolha uma que só você saiba."
                )

                VStack(alignment: .leading, spacing: 12) {
                    if let falhaServidor { FaixaErro(mensagem: falhaServidor) }

                    CampoEntrada(
                        rotulo: "Senha",
                        placeholder: "Digite sua senha",
                        texto: $senha,
                        seguro: true,
                        erro: comErro,
                        desabilitado: criando,
                        conteudo: .newPassword,
                        botaoTeclado: .done,
                        aoEnviar: { Task { await criarConta() } }
                    )

                    IndicadorForcaSenha(senha: senha)

                    if comErro {
                        MensagemCampo(texto: "Sua senha ainda não atende a todos os requisitos.", erro: true)
                    }

                    ListaRegrasSenha(senha: senha, mostrarErros: tentouEnviar)
                }
            }
        } base: {
            BotaoPrincipal(titulo: "Criar conta", carregando: criando, tituloCarregando: "Criando sua conta…") {
                Task { await criarConta() }
            }
        }
    }

    private func criarConta() async {
        guard !criando else { return }
        tentouEnviar = true
        falhaServidor = nil
        guard ValidacaoEntrada.senhaValida(senha) else { return }

        criando = true
        let resultado = await auth.cadastrar(email: email, senha: senha)
        criando = false

        switch resultado {
        case .success:
            fluxo.contaCriada = .email(email)
        case .failure(.emailJaCadastrado):
            // Não cria conta duplicada: volta ao e-mail com o atalho para entrar.
            fluxo.emailJaCadastrado = email
            fluxo.voltar()
        case .failure(.emailInvalido):
            fluxo.voltar()
        case .failure(.semConexao):
            falhaServidor = "Sem conexão com a internet. Confira e tente de novo."
        case .failure:
            falhaServidor = "Não foi possível criar sua conta agora. Tente de novo."
        }
    }
}
