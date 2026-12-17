require("../lib/firebase");
const { getFirestore } = require("firebase-admin/firestore");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");
const { ehDonoDoItem } = require("../lib/donos");
const { paraTransacao } = require("../lib/pluggy/mapper");
const { carregarRegras } = require("../lib/categorias/regras");
const { gravarTransacoes } = require("../lib/transacoes/gravar");

/** POST /api/sincronizar — o novo botão "Sincronizar" do app.
 *  Busca as transações de TODAS as contas conectadas da usuária, categoriza com o mesmo motor
 *  do webhook e grava sem desfazer categoria editada à mão. Não manda Telegram. */
module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).json({ erro: "use POST" });

  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  try {
    const pluggy = clientePluggy();
    const contas = await getFirestore()
      .collection("usuarios").doc(uid)
      .collection("contasConectadas")
      .get();
    const regras = await carregarRegras(uid);

    const total = { contas: 0, falhas: 0, recebidas: 0, novas: 0, atualizadas: 0, preservadas: 0, iguais: 0 };

    for (const docConta of contas.docs) {
      const accountId = docConta.get("accountId") || docConta.id;
      try {
        const conta = await pluggy.buscarConta(accountId);
        // A conta precisa ser de um banco desta usuária (o itemId vem da Pluggy, não do app).
        if (!(await ehDonoDoItem(pluggy, conta.itemId, uid))) {
          total.falhas++;
          continue;
        }
        const recebidas = await pluggy.listarTransacoes(accountId);
        const docs = recebidas.map((tx) => paraTransacao(tx, { uid, conta, regras, origem: "sincronizar" }));
        const resumo = await gravarTransacoes(docs);

        total.contas++;
        total.recebidas += recebidas.length;
        total.novas += resumo.novas.length;
        total.atualizadas += resumo.atualizadas;
        total.preservadas += resumo.preservadas;
        total.iguais += resumo.iguais;
      } catch (erro) {
        console.error(`[sincronizar] conta ${accountId} falhou`, erro);
        total.falhas++;
      }
    }

    return res.status(200).json(total);
  } catch (erro) {
    console.error("[sincronizar]", erro);
    return res.status(502).json({ erro: "falha ao sincronizar" });
  }
};
