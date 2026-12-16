const { getAuth } = require("firebase-admin/auth");

/** Devolve o uid do usuário logado no app, a partir do header "Authorization: Bearer <token>".
 *  Devolve null se o token faltar ou for inválido. */
async function uidDaRequisicao(req) {
  const header = req.headers.authorization ?? "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) return null;
  try {
    const decodificado = await getAuth().verifyIdToken(token);
    return decodificado.uid;
  } catch {
    return null;
  }
}

module.exports = { uidDaRequisicao };
