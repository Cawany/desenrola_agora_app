require("../lib/firebase");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");
const { ehDonoDoItem } = require("../lib/donos");

module.exports = async (req, res) => {
  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  const accountId = req.query.accountId;
  if (!accountId) return res.status(400).json({ erro: "informe accountId" });

  try {
    const pluggy = clientePluggy();
    const conta = await pluggy.buscarConta(accountId);
    if (!(await ehDonoDoItem(pluggy, conta.itemId, uid))) {
      return res.status(403).json({ erro: "esta conta não pertence ao usuário" });
    }
    const transacoes = await pluggy.listarTransacoes(accountId);
    return res.status(200).json({ results: transacoes });
  } catch (erro) {
    console.error("[buscarTransacoes]", erro);
    return res.status(erro.status === 404 ? 404 : 502).json({ erro: "falha ao buscar transações" });
  }
};
