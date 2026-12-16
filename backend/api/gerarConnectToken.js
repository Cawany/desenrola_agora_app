require("../lib/firebase");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");

module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).json({ erro: "use POST" });

  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  try {
    // O usuário vem do token verificado, NUNCA do corpo da requisição.
    const { accessToken } = await clientePluggy().criarConnectToken(uid);
    return res.status(200).json({ accessToken });
  } catch (erro) {
    console.error("[gerarConnectToken]", erro);
    return res.status(502).json({ erro: "falha ao falar com a Pluggy" });
  }
};
