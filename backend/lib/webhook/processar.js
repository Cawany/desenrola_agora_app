const { FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");
const { planejar } = require("./roteador");
const { paraTransacao } = require("../pluggy/mapper");
const { uidDoItem } = require("../donos");
const { carregarRegras } = require("../categorias/regras");
const { categoriaPorId } = require("../categorias/catalogo");
const { gravarTransacoes } = require("../transacoes/gravar");
const { enviarPushCompra, enviarPushResumo } = require("../push");

const LIMITE_PUSH_INDIVIDUAL = 3;                      // acima disso, uma notificação de resumo
const JANELA_NOTIFICACAO_MS = 3 * 24 * 60 * 60 * 1000; // só compras dos últimos 3 dias

function deveNotificar(doc, { modoTeste }) {
  if (doc.tipo !== "DESPESA") return false;                            // só saídas de dinheiro
  if (categoriaPorId(doc.categoriaId)?.contaNoTotal === false) return false; // fatura, entre contas, investimento
  if (modoTeste) return true;                                          // teste manual: ignora a data
  return Date.now() - doc.data <= JANELA_NOTIFICACAO_MS;
}

/** Processa um evento já gravado em webhookEvents/{eventId}. */
async function processarEvento(eventoRef, evento, pluggy) {
  const payload = evento.payload ?? {};
  const plano = planejar(payload);

  if (plano.acao !== "buscarNovas") {
    await eventoRef.update({
      status: "ignorado",
      motivo: `Só tratamos transactions/created (recebido: ${evento.evento})`,
      processadoEm: FieldValue.serverTimestamp(),
    });
    return;
  }

  if (!payload.itemId || !plano.accountId || !plano.createdAtFrom) {
    throw new Error("payload sem itemId, accountId ou transactionsCreatedAtFrom");
  }

  // O webhook de transação NÃO diz de quem é a compra: descobrimos pelo item.
  const uid = await uidDoItem(pluggy, payload.itemId);
  if (!uid) throw new Error(`Nenhum usuário encontrado para o item ${payload.itemId}`);
  await getAuth().getUser(uid); // lança erro se o uid não for um usuário real do app

  const conta = await pluggy.buscarConta(plano.accountId);
  const recebidas = await pluggy.buscarTransacoesNovas(plano.accountId, plano.createdAtFrom);
  const regras = await carregarRegras(uid);

  const docs = recebidas.map((tx) => paraTransacao(tx, { uid, conta, regras, origem: "webhook" }));
  const resumo = await gravarTransacoes(docs);

  const modoTeste = payload._teste === true;
  const paraNotificar = resumo.novas.filter((doc) => deveNotificar(doc, { modoTeste }));

  if (paraNotificar.length > LIMITE_PUSH_INDIVIDUAL) {
    await enviarPushResumo(uid, paraNotificar.length);
  } else {
    for (const doc of paraNotificar) {
      await enviarPushCompra(uid, {
        valor: doc.valor, loja: doc.loja, categoria: doc.categoria, transacaoId: doc.id,
      });
    }
  }

  await eventoRef.update({
    status: "processado",
    uid,
    recebidas: recebidas.length,
    novas: resumo.novas.length,
    atualizadas: resumo.atualizadas,
    preservadas: resumo.preservadas,
    notificadas: paraNotificar.length,
    processadoEm: FieldValue.serverTimestamp(),
  });
}

module.exports = { processarEvento };
