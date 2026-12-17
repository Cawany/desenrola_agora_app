require("../lib/firebase");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");
const { ehDonoDoItem } = require("../lib/donos");

module.exports = async (req, res) => {
  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  const itemId = req.query.itemId;
  if (!itemId) return res.status(400).json({ erro: "informe itemId" });

  try {
    const pluggy = clientePluggy();
    if (!(await ehDonoDoItem(pluggy, itemId, uid))) {
      return res.status(403).json({ erro: "este banco não pertence ao usuário" });
    }
    const resposta = await pluggy.listarContas(itemId);
    return res.status(200).json({ results: resposta.results });
  } catch (erro) {
    console.error("[buscarContas]", erro);
    return res.status(erro.status === 404 ? 404 : 502).json({ erro: "falha ao buscar contas" });
  }
};
