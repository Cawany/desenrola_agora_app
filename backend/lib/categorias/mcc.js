/** MCC (Merchant Category Code): código de 4 dígitos que a bandeira do cartão dá a cada loja.
 *  A Pluggy manda em creditCardMetadata.payeeMCC (quando o banco informa).
 *  É padrão internacional e gratuito: ótimo para compras no cartão. */
const GRUPOS_MCC = {
  mercado:          [5411, 5422, 5441, 5451, 5499],
  restaurantes:     [5462, 5812, 5813, 5814],
  transporte_app:   [4121],
  transporte:       [4111, 4112, 4131, 4784, 5541, 5542, 7512, 7523],
  saude:            [5912, 8011, 8021, 8031, 8041, 8042, 8043, 8049, 8050, 8062, 8071, 8099],
  celular_internet: [4814, 4816],
  assinaturas:      [4899, 5815, 5816, 5817, 5818],
  contas_de_casa:   [4900],
  moradia:          [6513],
  lazer:            [7832, 7922, 7941, 7991, 7996],
  educacao:         [8211, 8220, 8241, 8244, 8249, 8299],
  compras_online:   [5964, 5969],
  compras:          [5200, 5311, 5399, 5651, 5691, 5699, 5712, 5722, 5732, 5734, 5941, 5942, 5945, 5995],
};

const POR_MCC = new Map();
for (const [categoriaId, codigos] of Object.entries(GRUPOS_MCC)) {
  for (const codigo of codigos) POR_MCC.set(codigo, categoriaId);
}

/** "5812" ou 5812 → "restaurantes"; desconhecido → null. */
function categoriaPorMcc(mcc) {
  const codigo = Number.parseInt(String(mcc ?? ""), 10);
  return Number.isFinite(codigo) ? POR_MCC.get(codigo) ?? null : null;
}

module.exports = { categoriaPorMcc };
