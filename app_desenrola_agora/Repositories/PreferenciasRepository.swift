import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Lê e grava `usuarios/{uid}/preferencias/geral`.
///
/// ATENÇÃO: ainda não é usado por nenhuma tela. Só ligar ao app DEPOIS que as regras do
/// Firestore de `preferencias` forem publicadas (seção 4 de docs/prompt_repaginacao_ajustes.md).
final class PreferenciasRepository {
    private let db: Firestore
    private let auth: Auth

    init(db: Firestore = Firestore.firestore(), auth: Auth = Auth.auth()) {
        self.db = db
        self.auth = auth
    }

    /// Documento inexistente devolve os padrões.
    func carregar() async throws -> Preferencias {
        let documento = try await referencia().getDocument()
        guard documento.exists else { return Preferencias() }
        return try documento.data(as: Preferencias.self)
    }

    /// Grava o documento inteiro: um campo `nil` (ex.: orçamento removido) sai do Firestore.
    func salvar(_ preferencias: Preferencias) async throws {
        try await referencia().setDataAsync(from: preferencias)
    }

    private func referencia() throws -> DocumentReference {
        guard let uid = auth.currentUser?.uid else {
            throw NSError(domain: "PreferenciasRepository", code: 0,
                          userInfo: [NSLocalizedDescriptionKey: "Usuário não autenticado"])
        }
        return db.collection("usuarios").document(uid).collection("preferencias").document("geral")
    }
}
