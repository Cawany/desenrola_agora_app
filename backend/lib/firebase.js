const { initializeApp, getApps, cert } = require("firebase-admin/app");

// Inicializa o Firebase Admin uma única vez por instância do servidor.
if (getApps().length === 0) {
  const base64 = process.env.FIREBASE_SERVICE_ACCOUNT_BASE64;
  if (!base64) {
    throw new Error("Variável FIREBASE_SERVICE_ACCOUNT_BASE64 não configurada na Vercel");
  }
  const contaDeServico = JSON.parse(Buffer.from(base64, "base64").toString("utf8"));
  initializeApp({ credential: cert(contaDeServico) });
}

module.exports = {};
