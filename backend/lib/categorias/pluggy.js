/** Traduz a categoria da Pluggy (em inglês) para o nosso catálogo.
 *  Atenção: a categorização da Pluggy é recurso pago depois do período de teste.
 *  Sem ela, `category` vem null e este arquivo simplesmente não ajuda: o resto do motor segue funcionando.
 *  A ORDEM IMPORTA: a primeira regra que casar vence. */
const REGRAS_PLUGGY = [
  [/credit card payment/, "pagamento_fatura"],
  [/same person transfer/, "entre_minhas_contas"],
  [/fees|interests charged|late payment|overdraft|tax/, "tarifas"],
  [/invest|fixed income|mutual funds|variable income|pension|margin|dividends/, "investimentos"],
  [/food delivery/, "delivery"],
  [/eating out|food and drinks/, "restaurantes"],
  [/groceries/, "mercado"],
  [/taxi|ride-hailing/, "transporte_app"],
  [/online shopping/, "compras_online"],
  [/streaming|gaming|digital services/, "assinaturas"],
  [/^rent$|housing|urban land/, "moradia"],
  [/water|electricity|^gas$|utilities/, "contas_de_casa"],
  [/internet|mobile|^tv$|telecommunications/, "celular_internet"],
  [/pharmacy|dentist|optometry|hospital|healthcare|health insurance/, "saude"],
  [/education|courses|university|school|kindergarten/, "educacao"],
  [/transportation|public transport|car rental|bicycle|gas station|parking|tolls|vehicle|traffic|automotive/, "transporte"],
  [/shopping|electronics|clothing|pet supplies|kids|bookstore|sports goods|office supplies|houseware/, "compras"],
  [/leisure|tickets|cinema|stadiums|landmarks|gyms|wellness|sports practice|travel|airport|accommodation|bus tickets/, "lazer"],
  [/income|salary|retirement|government aid/, "receitas"],
  [/transfer|pix|ted|doc|boleto|bank slip/, "transferencias"],
];

/** "Food delivery" → "delivery"; null ou desconhecida → null. */
function categoriaPorPluggy(categoriaPluggy) {
  const texto = String(categoriaPluggy ?? "").trim().toLowerCase();
  if (!texto) return null;
  for (const [regra, categoriaId] of REGRAS_PLUGGY) {
    if (regra.test(texto)) return categoriaId;
  }
  return null;
}

module.exports = { categoriaPorPluggy };
