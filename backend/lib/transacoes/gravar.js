const { getFirestore } = require("firebase-admin/firestore");

const CAMPOS_DA_CATEGORIA = ["categoria", "categoriaId", "categoriaFonte"];
const LOTE = 100; // documentos lidos e gravados por vez

function mudou(antigo, novo) {
  return Object.keys(novo).some(
    (campo) => JSON.stringify(antigo[campo] ?? null) !== JSON.stringify(novo[campo] ?? null),
  );
}

/** Grava transações já mapeadas em transacoes/{id}. Usado pelo webhook E pelo botão "Sincronizar".
 *  Regras:
 *  - não existe → cria (conta como "nova"; só as novas geram aviso no Telegram);
 *  - existe e a categoria foi escolhida pela usuária (categoriaFonte "usuario") → atualiza o resto,
 *    mas NUNCA a categoria;
 *  - existe e nada mudou → não grava (economiza a cota gratuita do Firestore);
 *  - existe e é de outro usuário → não toca. */
async function gravarTransacoes(docs) {
  const db = getFirestore();
  const resumo = { novas: [], atualizadas: 0, preservadas: 0, iguais: 0, ignoradas: 0 };
  const unicos = [...new Map(docs.map((doc) => [doc.id, doc])).values()];

  for (let i = 0; i < unicos.length; i += LOTE) {
    const lote = unicos.slice(i, i + LOTE);
    const refs = lote.map((doc) => db.collection("transacoes").doc(doc.id));
    const snaps = await db.getAll(...refs);
    const batch = db.batch();
    let escritas = 0;

    snaps.forEach((snap, j) => {
      const doc = lote[j];
      if (!snap.exists) {
        batch.create(refs[j], doc);
        resumo.novas.push(doc);
        escritas++;
        return;
      }

      const antigo = snap.data();
      if (antigo.userId !== doc.userId) {
        resumo.ignoradas++;
        return;
      }

      const novo = { ...doc };
      delete novo.origem; // a origem é de quando o documento nasceu
      const editadaAMao = antigo.categoriaFonte === "usuario";
      if (editadaAMao) for (const campo of CAMPOS_DA_CATEGORIA) delete novo[campo];

      const alterou = mudou(antigo, novo);
      if (alterou) {
        batch.set(refs[j], novo, { merge: true });
        escritas++;
      }
      if (editadaAMao) resumo.preservadas++;
      else if (alterou) resumo.atualizadas++;
      else resumo.iguais++;
    });

    if (escritas > 0) await batch.commit();
  }
  return resumo;
}

module.exports = { gravarTransacoes };
