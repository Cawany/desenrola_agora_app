const { getFirestore, FieldValue } = require("firebase-admin/firestore");

/** uid do dono de um item da Pluggy. Primeiro o cache pluggyItems/{itemId};
 *  depois o clientUserId do item, que o gerarConnectToken grava a partir do token verificado. */
async function uidDoItem(pluggy, itemId) {
  const ref = getFirestore().collection("pluggyItems").doc(itemId);
  const cache = await ref.get();
  if (cache.exists) return cache.get("uid");

  const item = await pluggy.buscarItem(itemId);
  const uid = item.clientUserId || null;
  if (uid) await ref.set({ uid, criadoEm: FieldValue.serverTimestamp() });
  return uid;
}

async function ehDonoDoItem(pluggy, itemId, uid) {
  if (!itemId || !uid) return false;
  return (await uidDoItem(pluggy, itemId)) === uid;
}

module.exports = { uidDoItem, ehDonoDoItem };
