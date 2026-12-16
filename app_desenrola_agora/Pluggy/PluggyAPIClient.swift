import Foundation
import FirebaseAuth

/// Erro HTTP do nosso servidor. Fase 2: agora mostra o código na mensagem
/// (antes o app exibia só "PluggyHTTPError error 1").
nonisolated struct PluggyHTTPError: LocalizedError, Sendable {
    let statusCode: Int

    var errorDescription: String? {
        "O servidor respondeu com erro HTTP \(statusCode)."
    }
}

/// Resposta do POST /api/sincronizar (Fase 2).
nonisolated struct ResultadoSincronizacao: Decodable, Sendable {
    let contas: Int
    let falhas: Int
    let recebidas: Int
    let novas: Int
    let atualizadas: Int
    let preservadas: Int
    let iguais: Int
}

/// Cliente do nosso servidor na Vercel para a integração Pluggy.
/// Nenhuma credencial privada (`clientId` ou `clientSecret`) fica no app.
actor PluggyBackendClient {
    static let shared = PluggyBackendClient()

    private let baseURL = URL(string: "https://desenrolaagoraapp.vercel.app/api")!

    /// Pede ao servidor um Connect Token para o widget da Pluggy.
    func gerarConnectToken(clientUserId: String? = nil) async throws -> String {
        var request = URLRequest(url: baseURL.appendingPathComponent("gerarConnectToken"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let body: [String: Any?] = ["clientUserId": clientUserId]
        request.httpBody = try JSONSerialization.data(withJSONObject: body.compactMapValues { $0 })

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        let resposta: PluggyConnectTokenResponse = try Self.decodificar(data)
        return resposta.accessToken
    }

    /// Pede ao servidor as contas de um banco conectado (Item).
    func buscarContas(itemId: String) async throws -> [PluggyContaDto] {
        var componentes = URLComponents(url: baseURL.appendingPathComponent("buscarContas"), resolvingAgainstBaseURL: false)
        componentes?.queryItems = [URLQueryItem(name: "itemId", value: itemId)]

        guard let url = componentes?.url else { return [] }
        var request = URLRequest(url: url)

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        let resposta: PluggyContasResponse = try Self.decodificar(data)
        return resposta.results
    }

    /// Pede ao servidor as transações de uma conta (usado pelo código antigo de sincronização).
    func buscarTransacoes(accountId: String) async throws -> [PluggyTransacaoDto] {
        var componentes = URLComponents(url: baseURL.appendingPathComponent("buscarTransacoes"), resolvingAgainstBaseURL: false)
        componentes?.queryItems = [URLQueryItem(name: "accountId", value: accountId)]

        guard let url = componentes?.url else { return [] }
        var request = URLRequest(url: url)

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        let resposta: PluggyTransacaoResponse = try Self.decodificar(data)
        return resposta.results
    }

    /// Fase 2: o servidor busca, categoriza e grava as transações de TODAS as contas conectadas,
    /// sem desfazer as categorias que você corrigiu à mão.
    func sincronizar() async throws -> ResultadoSincronizacao {
        var request = URLRequest(url: baseURL.appendingPathComponent("sincronizar"))
        request.httpMethod = "POST"
        request.timeoutInterval = 120

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        return try Self.decodificar(data)
    }

    private static nonisolated func decodificar<T: Decodable>(_ data: Data) throws -> T {
        try JSONDecoder().decode(T.self, from: data)
    }

    private func verificarStatus(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200...299).contains(http.statusCode) else {
            throw PluggyHTTPError(statusCode: http.statusCode)
        }
    }
}
