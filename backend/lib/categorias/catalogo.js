/** Catálogo de categorias do Desenrola Agora.
 *  CONTRATO com o app: os mesmos `id` e `nome` estão no CategoryCatalog.swift.
 *  Se mudar aqui, mude lá também.
 *  contaNoTotal: false = não é gasto de verdade (não entra no "Gasto do mês" nem gera aviso). */
const CATEGORIAS = [
  { id: "mercado",             nome: "Mercado",             contaNoTotal: true },
  { id: "restaurantes",        nome: "Restaurantes",        contaNoTotal: true },
  { id: "delivery",            nome: "Delivery",            contaNoTotal: true },
  { id: "transporte",          nome: "Transporte",          contaNoTotal: true },
  { id: "transporte_app",      nome: "Transporte por app",  contaNoTotal: true },
  { id: "compras_online",      nome: "Compras online",      contaNoTotal: true },
  { id: "compras",             nome: "Compras",             contaNoTotal: true },
  { id: "assinaturas",         nome: "Assinaturas",         contaNoTotal: true },
  { id: "lazer",               nome: "Lazer",               contaNoTotal: true },
  { id: "moradia",             nome: "Moradia",             contaNoTotal: true },
  { id: "contas_de_casa",      nome: "Contas de casa",      contaNoTotal: true },
  { id: "celular_internet",    nome: "Celular/Internet",    contaNoTotal: true },
  { id: "saude",               nome: "Saúde",               contaNoTotal: true },
  { id: "educacao",            nome: "Educação",            contaNoTotal: true },
  { id: "tarifas",             nome: "Tarifas e juros",     contaNoTotal: true },
  { id: "transferencias",      nome: "Transferências",      contaNoTotal: true },
  { id: "pagamento_fatura",    nome: "Pagamento de fatura", contaNoTotal: false },
  { id: "entre_minhas_contas", nome: "Entre minhas contas", contaNoTotal: false },
  { id: "investimentos",       nome: "Investimentos",       contaNoTotal: false },
  { id: "receitas",            nome: "Receitas",            contaNoTotal: true },
  { id: "outros",              nome: "Outros",              contaNoTotal: true },
];

const POR_ID = new Map(CATEGORIAS.map((c) => [c.id, c]));

/** Devolve a categoria pelo id, ou null se o id não existir. */
function categoriaPorId(id) {
  return POR_ID.get(id) ?? null;
}

module.exports = { CATEGORIAS, categoriaPorId };
