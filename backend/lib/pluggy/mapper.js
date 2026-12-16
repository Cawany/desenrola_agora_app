const { categorizar } = require("../categorias/motor");

/** Forma de pagamento legível. Cartão de crédito vem do tipo da CONTA (CREDIT). */
function formaDePagamento(tx, isCartao) {
  if (isCartao) return "CREDITO";
  const metodo = tx.paymentData?.paymentMethod ?? tx.operationType ?? "";
  if (metodo === "CARTAO") return "DEBITO"; // em conta corrente, CARTAO = compra no débito
  return metodo; // PIX, TED, BOLETO...
}

/** Transação da Pluggy → documento no formato da `Transacao` do app.
 *  `regras`: memória do favorecido (Map chave → categoriaId). `origem`: "webhook" ou "sincronizar". */
function paraTransacao(tx, { uid, conta, regras = new Map(), origem = "webhook" }) {
  const isCartao = conta.type === "CREDIT";
  // Em compra parcelada no cartão, a data da compra vem em creditCardMetadata.purchaseDate.
  const dataCompra = tx.creditCardMetadata?.purchaseDate ?? tx.date;
  const cat = categorizar(tx, { conta, regras });

  return {
    // Campos que o app lê (Transacao.swift)
    id: tx.id,
    userId: uid,
    valor: Math.round(Math.abs(tx.amount) * 100) / 100,
    loja: tx.description || "Sem descrição",
    categoria: cat.categoria,
    banco: conta.name || "Open Finance",
    formaPagamento: formaDePagamento(tx, isCartao),
    data: Date.parse(dataCompra) || Date.now(),
    // Sentido pelo `type`, NUNCA pelo sinal: no cartão a Pluggy inverte o sinal.
    tipo: tx.type === "DEBIT" ? "DESPESA" : "RECEITA",

    // Fase 2: categorização
    categoriaId: cat.categoriaId,
    categoriaFonte: cat.categoriaFonte,
    favorecidoChave: cat.favorecidoChave,
    favorecidoNome: cat.favorecidoNome,
    categoriaPluggy: tx.category ?? null,
    mcc: tx.creditCardMetadata?.payeeMCC ?? null,

    // Campos extras: preparam a migração para `Expense`.
    origem,
    accountId: conta.id,
    itemId: conta.itemId ?? null,
    statusPluggy: tx.status ?? null,
    operationType: tx.operationType ?? null,
    providerId: tx.providerId ?? null,
  };
}

module.exports = { paraTransacao };
