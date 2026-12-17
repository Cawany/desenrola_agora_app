import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Fase 2: grava as correções de categoria feitas pela usuária.
/// - `transacoes/{id}`: categoria, categoriaId e categoriaFonte
/// - `usuarios/{uid}/regrasCategoria/{chave}`: memória do favorecido, que o SERVIDOR lê
///   para categorizar as próximas compras (inclusive a mensagem do Telegram).
final class CategorizacaoRepository {
    private let db: Firestore
    private let auth: Auth

    init(db: Firestore = Firestore.firestore(), auth: Auth = Auth.auth()) {
        self.db = db
        self.auth = auth
    }

    /// Escolha da usuária: vira `categoriaFonte = "usuario"` e o servidor nunca mais muda.
    func corrigirCategoria(transacaoId: String, para categoria: CategoriaDefinicao) async throws {
        try await atualizar(transacaoId: transacaoId, categoria: categoria, fonte: .usuario)
    }

    /// Aplicada pela memória a uma transação antiga do mesmo favorecido.
    /// Fica como "regra" (e não "usuario"): se a memória mudar, o servidor pode atualizar.
    func aplicarMemoria(transacaoId: String, categoria: CategoriaDefinicao) async throws {
        try await atualizar(transacaoId: transacaoId, categoria: categoria, fonte: .regra)
    }

    /// Grava (ou troca) a memória do favorecido.
    func lembrar(chave: String, nomeFavorecido: String, categoria: CategoriaDefinicao) async throws {
        guard let uid = auth.currentUser?.uid else {
            throw NSError(domain: "CategorizacaoRepository", code: 0,
                          userInfo: [NSLocalizedDescriptionKey: "Usuário não autenticado"])
        }
        try await db.collection("usuarios").document(uid)
            .collection("regrasCategoria").document(chave)
            .setData([
                "categoriaId": categoria.id,
                "categoria": categoria.nomeExibicao,
                "favorecidoNome": nomeFavorecido,
                "atualizadoEm": FieldValue.serverTimestamp(),
            ])
    }

    private func atualizar(transacaoId: String, categoria: CategoriaDefinicao, fonte: CategoriaFonte) async throws {
        // updateData muda SÓ estes campos; o resto do documento fica como está.
        try await db.collection("transacoes").document(transacaoId).updateData([
            "categoria": categoria.nomeExibicao,
            "categoriaId": categoria.id,
            "categoriaFonte": fonte.rawValue,
        ])
    }
}
