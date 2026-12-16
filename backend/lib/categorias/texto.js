const crypto = require("node:crypto");

/** "Pag*iFood - São Paulo" → "PAG IFOOD SAO PAULO"
 *  Maiúsculas, sem acentos, só letras/números, um espaço entre as palavras. */
function normalizar(texto) {
  return String(texto ?? "")
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .toUpperCase()
    .replace(/[^A-Z0-9]+/g, " ")
    .trim();
}

/** Procura o termo como PALAVRA INTEIRA (ou frase inteira).
 *  Assim "NET" não casa com "NETFLIX" e "OI" não casa com "OITO". */
function contemTermo(textoNormalizado, termo) {
  return ` ${textoNormalizado} `.includes(` ${normalizar(termo)} `);
}

/** Intermediários de pagamento que aparecem antes do nome da loja e confundem o dicionário. */
const INTERMEDIARIOS = ["MERCADO PAGO", "MERCADOPAGO", "PAGSEGURO", "PAG SEGURO", "PICPAY", "SUMUP"];

function semIntermediarios(textoNormalizado) {
  let texto = ` ${textoNormalizado} `;
  for (const nome of INTERMEDIARIOS) texto = texto.split(` ${nome} `).join(" ");
  return texto.replace(/\s+/g, " ").trim();
}

/** Resumo curto e NÃO reversível de um CPF/CNPJ: guardamos a "impressão digital",
 *  nunca o documento (LGPD: dado pessoal mínimo). */
function resumoDocumento(documento) {
  return crypto.createHash("sha256").update(documento).digest("hex").slice(0, 24);
}

module.exports = { normalizar, contemTermo, semIntermediarios, resumoDocumento };
