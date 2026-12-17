import SwiftUI

/// "Cadastro · 1. Escolher forma" e "Login · Escolher forma".
/// O formulário de e-mail e senha NÃO aparece aqui: só depois de escolher "e-mail".
struct EscolhaFormaView: View {
    enum Modo { case cadastro, login }
    let modo: Modo

    @Environment(FluxoEntrada.self) private var fluxo
    @Environment(AuthViewModel.self) private var auth

    @State private var conectando: ProvedorSocial?
    @State private var falhou: ProvedorSocial?
    @State private var mensagemContaExistente = false

    private var cadastro: Bool { modo == .cadastro }

    var body: some View {
        TelaEntrada(aoVoltar: { fluxo.voltar() }) {
            VStack(alignment: .leading, spacing: 32) {
                TituloEntrada(
                    titulo: cadastro ? "Crie sua conta" : "Bem-vindo de volta",
                    subtitulo: cadastro
                        ? "Escolha como prefere começar. Leva menos de um minuto."
                        : "Entre para continuar organizando suas finanças."
                )

                VStack(spacing: MedidasEntrada.espacoEntreBotoes) {
                    if mensagemContaExistente {
                        FaixaErro(mensagem: "Este e-mail já tem uma conta com outra forma de entrar. Entre com e-mail e senha.")
                    } else if let falhou {
                        FaixaErro(mensagem: "Não foi possível conectar com \(falhou.nome). Tente de novo ou escolha outra forma.")
                    }

                    botaoSocial(.google, titulo: cadastro ? "Continuar com Google" : "Entrar com Google")
                    botaoSocial(.apple, titulo: cadastro ? "Continuar com Apple" : "Entrar com Apple")

                    Group {
                        DivisorComTexto()
                            .padding(.vertical, 4)
                        BotaoSecundario(
                            titulo: cadastro ? "Continuar com e-mail" : "Entrar com e-mail",
                            icone: "envelope"
                        ) {
                            fluxo.caminho.append(cadastro ? .cadastroEmail : .loginEmail(emailPreenchido: nil))
                        }
                    }
                    .opacity(conectando == nil ? 1 : 0.45)
                    .disabled(conectando != nil)
                }
            }
        } base: {
            VStack(spacing: 8) {
                if cadastro {
                    RodapeConta(pergunta: "Já tem conta?", acaoTitulo: "Entrar") { fluxo.irParaLogin() }
                    TextoLegal(inicio: "Ao criar sua conta, você concorda com os")
                } else {
                    RodapeConta(pergunta: "Ainda não tem conta?", acaoTitulo: "Criar conta") { fluxo.irParaCadastro() }
                }
            }
            .opacity(conectando == nil ? 1 : 0.45)
            .disabled(conectando != nil)
        }
    }

    private func botaoSocial(_ provedor: ProvedorSocial, titulo: String) -> some View {
        let outroCarregando = conectando != nil && conectando != provedor
        return BotaoSocial(provedor: provedor, titulo: titulo, carregando: conectando == provedor) {
            Task { await entrar(com: provedor) }
        }
        .opacity(outroCarregando ? 0.45 : 1)
        .disabled(outroCarregando)
    }

    private func entrar(com provedor: ProvedorSocial) async {
        falhou = nil
        mensagemContaExistente = false
        conectando = provedor
        let resultado = await auth.entrarComProvedor(provedor, paraCadastro: cadastro)
        conectando = nil

        switch resultado {
        case .success(let contaNova):
            // Cadastro com conta nova → "Conta criada". Nos demais casos o app abre sozinho.
            if cadastro && contaNova {
                fluxo.contaCriada = provedor == .google ? .google : .apple
            }
        case .failure(.cancelado):
            break // cancelar não é falha: volta ao estado normal, sem erro
        case .failure(.contaComOutroMetodo):
            mensagemContaExistente = true
        case .failure:
            falhou = provedor
        }
    }
}
