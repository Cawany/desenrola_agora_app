"use strict";
const crypto = require("node:crypto");

/** A documentação da Pluggy grafa "transactions/…" (plural) nos payloads e "transaction/…"
 *  (singular) na página de parcelas. Normalize ANTES de rotear. */
function normalizarEvento(evento) {
  return String(evento ?? "").replace(/^transaction\//, "transactions/");
}

/** Compara em tempo constante o segredo enviado no header — o mesmo que você cadastra em
 *  POST /webhooks → "headers". Sem isso, qualquer um que descubra a URL forja eventos. */
function autenticado(headers, segredoEsperado) {
  const recebido = Buffer.from(String(headers?.["x-webhook-secret"] ?? ""));
  const esperado = Buffer.from(String(segredoEsperado ?? ""));
  return esperado.length > 0 && recebido.length === esperado.length && crypto.timingSafeEqual(recebido, esperado);
}

/** Decide O QUE fazer com o evento. Função pura: não chama rede nem banco, então é trivial de testar. */
function planejar(payload) {
  switch (normalizarEvento(payload?.event)) {
    case "item/created":
    case "item/updated":
      // `clientUserId` só vem nos eventos item/* — nos transactions/* NÃO vem.
      return { acao: "sincronizarItem", itemId: payload.itemId, uid: payload.clientUserId ?? null };
    case "transactions/created":
      return { acao: "buscarNovas", accountId: payload.accountId, createdAtFrom: payload.transactionsCreatedAtFrom };
    case "transactions/updated":
      return { acao: "buscarPorIds", accountId: payload.accountId, ids: payload.transactionIds ?? [] };
    case "transactions/deleted":
      return { acao: "marcarRemovidas", ids: payload.transactionIds ?? [] };   // só IDs: sem valor, data ou descrição
    case "item/deleted":
      return { acao: "removerConta", itemId: payload.itemId };
    case "item/error":
      return { acao: "avisarUsuario", itemId: payload.itemId };
    default:
      return { acao: "ignorar" };
  }
}

module.exports = { normalizarEvento, autenticado, planejar };
