const { getFirestore } = require("firebase-admin/firestore");

/** Memória do favorecido: usuarios/{uid}/regrasCategoria/{chave} = { categoriaId, ... }.
 *  O app grava quando a usuária corrige uma categoria e marca "Lembrar".
 *  Lida UMA vez por evento ou sincronização, e devolvida como Map chave → categoriaId. */
async function carregarRegras(uid) {
  const snap = await getFirestore()
    .collection("usuarios").doc(uid)
    .collection("regrasCategoria")
    .get();
  return new Map(snap.docs.map((doc) => [doc.id, doc.get("categoriaId")]));
}

module.exports = { carregarRegras };
