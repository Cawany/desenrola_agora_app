require("../lib/firebase");
const { waitUntil } = require("@vercel/functions");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { autenticado, normalizarEvento } = require("../lib/webhook/roteador");
const { processarEvento } = require("../lib/webhook/processar");
const { clientePluggy } = require("../lib/pluggy/cliente");

const JA_EXISTE = 6; // código gRPC ALREADY_EXISTS do Firestore

/** Roda DEPOIS da resposta à Pluggy. Qualquer falha fica registrada no próprio evento. */
async function processarComSeguranca(eventoRef, evento) {
  try {
    await processarEvento(eventoRef, evento, clientePluggy());
  } catch (erro) {
    console.error(`[webhook] evento ${eventoRef.id} falhou`, erro);
    await eventoRef
      .update({
        status: "erro",
        erro: String(erro?.message ?? erro),
        processadoEm: FieldValue.serverTimestamp(),
      })
      .catch(() => {});
  }
}

module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).send("method not allowed");
  if (!autenticado(req.headers, process.env.WEBHOOK_SECRET)) return res.status(401).send("unauthorized");

  const payload = req.body ?? {};
  const eventId = payload.eventId;
  if (typeof eventId !== "string" || eventId.length === 0 || eventId.includes("/")) {
    return res.status(400).send("eventId ausente ou inválido");
  }

  const evento = { evento: normalizarEvento(payload.event), payload };
  const eventoRef = getFirestore().collection("webhookEvents").doc(eventId);

  try {
    // create() falha se o documento já existe: uma reentrega do mesmo evento não é processada de novo.
    await eventoRef.create({ ...evento, status: "recebido", recebidoEm: FieldValue.serverTimestamp() });
  } catch (erro) {
    if (erro.code === JA_EXISTE) return res.status(200).send("duplicado");
    console.error("[webhook] falha ao gravar evento", erro);
    return res.status(500).send("erro temporário"); // 5xx: a Pluggy tenta de novo
  }

  // Agenda o processamento para DEPOIS da resposta e responde já (prazo da Pluggy: 10 s).
  waitUntil(processarComSeguranca(eventoRef, evento));
  return res.status(200).send("ok");
};
