const { categoriaPorId } = require("./catalogo");
const { MARCAS } = require("./marcas");
const { categoriaPorMcc } = require("./mcc");
const { categoriaPorPluggy } = require("./pluggy");
const { normalizar, contemTermo, semIntermediarios, resumoDocumento } = require("./texto");

/** De onde veio a categoria. "usuario" só o APP grava (edição à mão) e o servidor nunca sobrescreve.
 *  Equivale ao `categorySource == .user` do documento de arquitetura. */
const FONTE = {
  USUARIO: "usuario",
  REGRA: "regra",           // memória do favorecido (regrasCategoria)
  ESTRUTURAL: "estrutural", // fatura, entre minhas contas, tarifas
  MARCA: "marca",           // dicionário de marcas
  MCC: "mcc",               // código da loja no cartão
  PLUGGY: "pluggy",         // categoria da Pluggy, traduzida
  PADRAO: "padrao",         // transferência genérica, receita ou "Outros"
};

const FATURA = /\b(PAG|PAGTO|PGTO|PGT|PAGAMENTO)\b.*\bFATURA\b|\bFATURA\b.*\bCART(AO|OES)?\b/;
const OPERACOES_TARIFA = new Set([
  "PACOTE_TARIFA_SERVICOS", "TARIFA_SERVICOS_AVULSOS", "ENCARGOS_JUROS_CHEQUE_ESPECIAL", "TARIFA",
]);
const OPERACOES_INVESTIMENTO = new Set(["RENDIMENTO_APLIC_FINANCEIRA", "RESGATE_APLIC_FINANCEIRA"]);
const METODOS_TRANSFERENCIA = new Set(["PIX", "TED", "DOC", "TRANSFERENCIA_MESMA_INSTITUICAO"]);

/** Palavras que sozinhas não identificam ninguém: "PIX ENVIADO" não pode virar uma memória,
 *  senão uma regra valeria para TODOS os Pix. */
const PALAVRAS_GENERICAS = new Set([
  "PIX", "ENVIADO", "ENVIADA", "RECEBIDO", "RECEBIDA", "TRANSF", "TRANSFERENCIA", "TED", "DOC",
  "PAGAMENTO", "PAG", "PGTO", "COMPRA", "DEBITO", "CREDITO", "CARTAO", "QR", "CODE", "QRCODE",
  "DE", "DA", "DO", "PARA", "EM", "E", "A", "O",
]);

function paraChave(prefixo, textoNormalizado) {
  return `${prefixo}_${textoNormalizado.replace(/ /g, "_").slice(0, 120)}`;
}

/** Quem recebeu (numa saída) ou quem pagou (numa entrada). Gera a chave da "memória do favorecido".
 *  Prioridade: CPF/CNPJ (guardado só como resumo) → nome → descrição sem números. */
function favorecidoDe(tx) {
  const pessoa = tx.type === "CREDIT" ? tx.paymentData?.payer : tx.paymentData?.receiver;
  const nome = pessoa?.name || tx.merchant?.businessName || tx.merchant?.name || null;
  const documento = String(pessoa?.documentNumber?.value ?? tx.merchant?.cnpj ?? "").replace(/\D/g, "");

  if (documento.length >= 11) {
    return { chave: `doc_${resumoDocumento(documento)}`, nome: nome || tx.description || "Favorecido" };
  }
  const nomeNormalizado = normalizar(nome);
  if (nomeNormalizado.length >= 3) return { chave: paraChave("nome", nomeNormalizado), nome };

  const descricao = normalizar(tx.description).replace(/\b\d+\b/g, " ").replace(/\s+/g, " ").trim();
  const temPalavraUtil = descricao.split(" ").some((p) => p.length >= 2 && !PALAVRAS_GENERICAS.has(p));
  if (temPalavraUtil) return { chave: paraChave("desc", descricao), nome: tx.description };

  return { chave: null, nome: null };
}

/** Casos que mudam a conta do mês: pagar a fatura não é gasto novo (as compras já contaram). */
function regraEstrutural(tx, { texto, despesa, cartao }) {
  const daPluggy = categoriaPorPluggy(tx.category);
  if (daPluggy === "pagamento_fatura" || daPluggy === "entre_minhas_contas") return daPluggy;

  if (cartao && !despesa) {
    if (tx.operationType === "PAGAMENTO_FATURA" || FATURA.test(texto) || contemTermo(texto, "PAGAMENTO RECEBIDO")) {
      return "pagamento_fatura";
    }
  }
  if (!cartao && despesa && FATURA.test(texto)) return "pagamento_fatura";
  if (despesa && OPERACOES_TARIFA.has(tx.operationType)) return "tarifas";
  if (!despesa && OPERACOES_INVESTIMENTO.has(tx.operationType)) return "investimentos";
  return null;
}

function porMarca(texto) {
  for (const grupo of MARCAS) {
    if (grupo.termos.some((termo) => contemTermo(texto, termo))) return grupo.categoriaId;
  }
  return null;
}

function ehTransferencia(tx, texto) {
  const metodo = tx.paymentData?.paymentMethod ?? tx.operationType ?? "";
  return METODOS_TRANSFERENCIA.has(metodo) || /^(PIX|TED|DOC|TRANSF)\b/.test(texto);
}

function resultado(categoriaId, fonte, favorecido) {
  const categoria = categoriaPorId(categoriaId) ?? categoriaPorId("outros");
  return {
    categoriaId: categoria.id,
    categoria: categoria.nome,
    categoriaFonte: fonte,
    favorecidoChave: favorecido.chave,
    favorecidoNome: favorecido.nome,
  };
}

/** O motor de categorização. Ordem de decisão (a primeira que responder vence):
 *  1. memória do favorecido  2. regras estruturais  3. entradas viram "Receitas"
 *  4. dicionário de marcas   5. MCC do cartão       6. categoria da Pluggy
 *  7. transferência genérica 8. "Outros"
 *  A categoria editada à mão ("usuario") nem passa por aqui: quem protege é o gravar.js. */
function categorizar(tx, { conta = {}, regras = new Map() } = {}) {
  const favorecido = favorecidoDe(tx);
  const despesa = tx.type === "DEBIT";
  const cartao = conta.type === "CREDIT";
  const texto = semIntermediarios(normalizar(`${tx.description ?? ""} ${tx.merchant?.name ?? ""}`));

  const daMemoria = favorecido.chave ? regras.get(favorecido.chave) : null;
  if (daMemoria && categoriaPorId(daMemoria)) return resultado(daMemoria, FONTE.REGRA, favorecido);

  const estrutural = regraEstrutural(tx, { texto, despesa, cartao });
  if (estrutural) return resultado(estrutural, FONTE.ESTRUTURAL, favorecido);

  if (!despesa) return resultado("receitas", FONTE.PADRAO, favorecido);

  const daMarca = porMarca(texto);
  if (daMarca) return resultado(daMarca, FONTE.MARCA, favorecido);

  const doMcc = categoriaPorMcc(tx.creditCardMetadata?.payeeMCC);
  if (doMcc) return resultado(doMcc, FONTE.MCC, favorecido);

  const daPluggy = categoriaPorPluggy(tx.category);
  if (daPluggy && daPluggy !== "receitas") return resultado(daPluggy, FONTE.PLUGGY, favorecido);

  if (ehTransferencia(tx, texto)) return resultado("transferencias", FONTE.PADRAO, favorecido);

  return resultado("outros", FONTE.PADRAO, favorecido);
}

module.exports = { categorizar, favorecidoDe, FONTE };
