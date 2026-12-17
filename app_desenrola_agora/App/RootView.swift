import SwiftUI
import GoogleSignIn

/// Grafo de navegação principal do aplicativo.
struct RootView: View {
    @State private var authViewModel: AuthViewModel
    @State private var transacaoViewModel: TransacaoViewModel
    @State private var categoriaViewModel: CategoriaViewModel
    @State private var contaConectadaViewModel: ContaConectadaViewModel

    private let contaConectadaRepository: ContaConectadaRepository

    /// A animação de abertura toca uma vez por abertura do app.
    @State private var aberturaJaTocou = false
    @State private var rotaAtual: Route = .home
    @State private var mostrandoConectarBanco = false
    @State private var mostrandoConfiguracoes = false
    @State private var menuAberto = false
    @State private var pedirNovaCategoria = false

    init(
        authRepository: AuthRepository,
        transacaoRepository: TransacaoRepository,
        categoriaRepository: CategoriaRepository,
        contaConectadaRepository: ContaConectadaRepository
    ) {
        Fontes.registrar() // Plus Jakarta Sans da nova identidade
        _authViewModel = State(initialValue: AuthViewModel(repository: authRepository))
        _transacaoViewModel = State(initialValue: TransacaoViewModel(repository: transacaoRepository))
        _categoriaViewModel = State(initialValue: CategoriaViewModel(repository: categoriaRepository))
        _contaConectadaViewModel = State(initialValue: ContaConectadaViewModel(repository: contaConectadaRepository))
        self.contaConectadaRepository = contaConectadaRepository
    }

    var body: some View {
        Group {
            // Fluxo de entrada (abertura, boas-vindas, cadastro e login). Fica na tela
            // enquanto não há usuário, durante a abertura animada e, depois de um
            // cadastro, até a pessoa sair da tela "Conta criada".
            if authViewModel.usuario == nil || authViewModel.segurarFluxoDeEntrada || !aberturaJaTocou {
                FluxoEntradaView(authViewModel: authViewModel, aberturaJaTocou: $aberturaJaTocou)
                    .transition(.opacity)
            } else {
                // O conteúdo agora rola POR BAIXO da barra (o vidro precisa de algo
                // atrás pra desfocar), em vez de parar num espaço fixo reservado.
                telaPrincipal
                    .comBarraNav(
                        rotaAtual: rotaAtual,
                        menuAberto: $menuAberto,
                        aoNavegar: { novaRota in rotaAtual = novaRota },
                        aoEscolher: executar
                    )
                    .tint(CorAbas.acao)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authViewModel.usuario == nil || authViewModel.segurarFluxoDeEntrada || !aberturaJaTocou)
        // Retorno da janela de login do Google.
        .onOpenURL { url in _ = GIDSignIn.sharedInstance.handle(url) }
        .fullScreenCover(isPresented: $mostrandoConectarBanco) {
            ConnectBankView(
                aoConectarComSucesso: { itemId in
                    Task {
                        do {
                            let contas = try await PluggyBackendClient.shared.buscarContas(
                                itemId: itemId
                            )
                            contas.forEach { print("PluggyConnect: conta \($0.name) / \($0.type)") }

                            // Fechando o TODO que vinha desde a Aula 9:
                            // agora a conta escolhida é persistida de
                            // verdade, igual à Aula 10 do Android.
                            for conta in contas {
                                try await contaConectadaRepository.salvar(
                                    ContaConectada(
                                        accountId: conta.id,
                                        itemId: itemId,
                                        tipo: conta.type,
                                        nomeInstituicao: conta.name
                                    )
                                )
                            }
                        } catch {
                            print("PluggyConnect: falha ao salvar conta conectada — \(error.localizedDescription)")
                        }
                        mostrandoConectarBanco = false
                    }
                },
                aoFechar: { mostrandoConectarBanco = false }
            )
        }
        .sheet(isPresented: $mostrandoConfiguracoes) {
            SettingsView(
                authViewModel: authViewModel,
                contaConectadaViewModel: contaConectadaViewModel,
                aoConectarNovoBanco: {
                    mostrandoConfiguracoes = false
                    mostrandoConectarBanco = true
                }
            )
            .tint(CorAbas.acao)
        }
    }

    /// Leva cada opção do menu "+" ao seu destino.
    private func executar(_ opcao: OpcaoDoMenu) {
        menuAberto = false
        switch opcao {
        case .gasto, .entrada, .transferencia:
            break // Rodada 3: abre "Nova transação" com o tipo já marcado
        case .conta:
            mostrandoConectarBanco = true
        case .novaCategoria:
            rotaAtual = .categoria
            pedirNovaCategoria = true
        case .orcamento:
            rotaAtual = .categoria // Rodada 4: bloco "Orçamento do mês"
        }
    }

    @ViewBuilder
    private var telaPrincipal: some View {
        switch rotaAtual {
        case .home:
            HomeView(
                viewModel: transacaoViewModel,
                authViewModel: authViewModel,
                contaConectadaViewModel: contaConectadaViewModel,
                aoAbrirConfiguracoes: { mostrandoConfiguracoes = true }
            )
        case .transacoes:
            TransactionsView(viewModel: transacaoViewModel)
        case .gastos:
            DashboardView(viewModel: transacaoViewModel)
        case .categoria:
            CategoriesView(viewModel: categoriaViewModel, pedirNovaCategoria: $pedirNovaCategoria)
        case .conectarBanco:
            EmptyView() // não faz parte da barra — acessado via fullScreenCover
        }
    }
}
