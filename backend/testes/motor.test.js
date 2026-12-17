// Testes do motor de categorização. Rode dentro de backend/:  node --test testes/
// Não acessa internet nem Firebase: roda no seu Mac em menos de 1 segundo.
const { test } = require("node:test");
const assert = require("node:assert/strict");
const { categorizar, favorecidoDe } = require("../lib/categorias/motor");
const { paraTransacao } = require("../lib/pluggy/mapper");

const CONTA = { id: "conta-1", itemId: "item-1", type: "BANK", name: "Pluggy Bank" };
const CARTAO = { id: "cartao-1", itemId: "item-1", type: "CREDIT", name: "Cartão Pluggy" };

/** Transação de exemplo: saída na conta corrente, sem categoria da Pluggy. */
function compra(campos) {
  return { id: "t1", description: "", amount: -10, type: "DEBIT", category: null, ...campos };
}
const cat = (tx, opcoes = { conta: CONTA }) => categorizar(tx, opcoes).categoriaId;

test("marcas da Fase 2 caem na categoria certa", () => {
  assert.equal(cat(compra({ description: "PAG*IFOOD" })), "delivery");
  assert.equal(cat(compra({ description: "UBER *TRIP HELP.UBER.COM" })), "transporte_app");
  assert.equal(cat(compra({ description: "99APP *99APP" })), "transporte_app");
  assert.equal(cat(compra({ description: "SHEIN.COM" })), "compras_online");
  assert.equal(cat(compra({ description: "SHOPEE *LOJA DA ANA" })), "compras_online");
  assert.equal(cat(compra({ description: "AMAZON MKTPLC" })), "compras_online");
});

test("palavra inteira: acabam os falsos positivos do app", () => {
  assert.equal(cat(compra({ description: "NETFLIX.COM" })), "assinaturas"); // antes: Celular/Internet por causa de "net"
  assert.equal(cat(compra({ description: "PADARIA OITO IRMAOS" })), "restaurantes"); // "OITO" não é a operadora Oi
  assert.equal(cat(compra({ description: "OI FIBRA" })), "celular_internet");
  assert.equal(cat(compra({ description: "COMPRA 99 UNIDADES" })), "outros"); // "99" sozinho não é a 99
});

test("a ordem do dicionário resolve as ambiguidades", () => {
  assert.equal(cat(compra({ description: "AMAZON PRIME BR" })), "assinaturas");
  assert.equal(cat(compra({ description: "MERCADO LIVRE" })), "compras_online");
  assert.equal(cat(compra({ description: "MERCADO PAGO *SUPERMERCADO BOM" })), "mercado");
});

test("pagamento de fatura não é gasto novo", () => {
  assert.equal(cat(compra({ description: "PAGAMENTO FATURA CARTAO" })), "pagamento_fatura");
  assert.equal(
    cat({ id: "t2", description: "Pagamento recebido", amount: -500, type: "CREDIT" }, { conta: CARTAO }),
    "pagamento_fatura",
  );
  assert.equal(cat(compra({ description: "Qualquer coisa", category: "Credit card payment" })), "pagamento_fatura");
});

test("MCC do cartão ajuda quando a descrição não diz nada", () => {
  const tx = compra({ description: "EC *JOAO LTDA", amount: 30, creditCardMetadata: { payeeMCC: 5812 } });
  assert.equal(cat(tx, { conta: CARTAO }), "restaurantes");
});

test("categoria da Pluggy é traduzida quando vem", () => {
  assert.equal(cat(compra({ description: "XPTO", category: "Food delivery" })), "delivery");
  assert.equal(cat(compra({ description: "XPTO", category: "Electricity" })), "contas_de_casa");
});

test("Pix para pessoa sem memória vira Transferências; o resto vira Outros", () => {
  const pix = compra({
    description: "PIX ENVIADO",
    paymentData: { paymentMethod: "PIX", receiver: { name: "Maria Souza", documentNumber: { type: "CPF", value: "123.456.789-09" } } },
  });
  assert.equal(cat(pix), "transferencias");
  assert.equal(cat(compra({ description: "LOJA XYZ" })), "outros");
});

test("memória do favorecido vence o dicionário e nunca guarda o CPF", () => {
  const pix = compra({
    description: "PIX ENVIADO",
    paymentData: { paymentMethod: "PIX", receiver: { name: "Imobiliária Lar", documentNumber: { type: "CPF", value: "12345678909" } } },
  });
  const { chave } = favorecidoDe(pix);
  assert.match(chave, /^doc_[0-9a-f]{24}$/);
  assert.ok(!chave.includes("12345678909"));

  const regras = new Map([[chave, "moradia"]]);
  const r = categorizar(pix, { conta: CONTA, regras });
  assert.equal(r.categoriaId, "moradia");
  assert.equal(r.categoriaFonte, "regra");
  assert.equal(r.favorecidoNome, "Imobiliária Lar");
});

test("descrição genérica não vira memória (senão valeria para todo Pix)", () => {
  assert.equal(favorecidoDe(compra({ description: "PIX ENVIADO 12/03" })).chave, null);
  assert.equal(favorecidoDe(compra({ description: "CONDOMINIO RES 12/03" })).chave, "desc_CONDOMINIO_RES");
});

test("entradas viram Receitas, mesmo com nome de marca", () => {
  assert.equal(cat({ id: "t3", description: "ESTORNO IFOOD", amount: 20, type: "CREDIT" }), "receitas");
});

test("mapper grava os campos novos sem quebrar os antigos", () => {
  const doc = paraTransacao(compra({ description: "PAG*IFOOD", amount: -23.99 }), { uid: "u1", conta: CONTA });
  assert.equal(doc.valor, 23.99);
  assert.equal(doc.tipo, "DESPESA");
  assert.equal(doc.categoria, "Delivery");
  assert.equal(doc.categoriaId, "delivery");
  assert.equal(doc.categoriaFonte, "marca");
  assert.equal(doc.origem, "webhook");
});
