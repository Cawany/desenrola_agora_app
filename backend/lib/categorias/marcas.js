/** Dicionário de marcas e palavras-chave (custo zero).
 *  A ORDEM IMPORTA: o primeiro grupo que casar vence.
 *  Ex.: "AMAZON PRIME" fica em Assinaturas porque Assinaturas vem antes de Compras online.
 *  Cada termo casa como palavra inteira (veja texto.js).
 *  Para ensinar uma marca nova: acrescente o termo no grupo certo e rode `node --test testes/`. */
const MARCAS = [
  { categoriaId: "delivery", termos: [
    "IFOOD", "IFD", "RAPPI", "ZE DELIVERY", "ZEDELIVERY", "99FOOD", "99 FOOD",
    "AIQFOME", "JAMES DELIVERY", "UBER EATS", "DELIVERY MUCH",
  ] },
  { categoriaId: "transporte_app", termos: [
    "UBER", "UBERTRIP", "99APP", "99 APP", "99POP", "99 POP", "99TAXI", "99 TAXI",
    "99 TECNOLOGIA", "CABIFY", "INDRIVE", "INDRIVER",
  ] },
  { categoriaId: "assinaturas", termos: [
    "NETFLIX", "SPOTIFY", "DISNEY", "DISNEYPLUS", "DISNEY PLUS", "HBO", "HBOMAX", "HBO MAX",
    "GLOBOPLAY", "PARAMOUNT", "AMAZON PRIME", "AMAZONPRIME", "PRIME VIDEO", "PRIMEVIDEO",
    "YOUTUBE PREMIUM", "YOUTUBEPREMIUM", "APPLE COM BILL", "ICLOUD", "DEEZER", "CRUNCHYROLL",
    "GOOGLE ONE", "CHATGPT", "OPENAI",
  ] },
  { categoriaId: "compras_online", termos: [
    "SHEIN", "SHOPEE", "AMAZON", "AMZN", "AMAZON MKTPLC", "MERCADO LIVRE", "MERCADOLIVRE", "MELI",
    "ALIEXPRESS", "TEMU", "MAGALU", "MAGAZINE LUIZA", "AMERICANAS", "SUBMARINO", "CASAS BAHIA",
    "NETSHOES", "KABUM", "SHOPTIME", "DAFITI",
  ] },
  { categoriaId: "mercado", termos: [
    "SUPERMERCADO", "SUPERMERCADOS", "MERCADO", "MERCADINHO", "MINIMERCADO", "HIPERMERCADO",
    "HORTIFRUTI", "SACOLAO", "ATACADAO", "ASSAI", "CARREFOUR", "PAO DE ACUCAR", "ATACADISTA", "OXXO",
  ] },
  { categoriaId: "restaurantes", termos: [
    "RESTAURANTE", "LANCHONETE", "PADARIA", "PANIFICADORA", "PIZZARIA", "HAMBURGUERIA",
    "CHURRASCARIA", "SORVETERIA", "CAFETERIA", "MCDONALDS", "MC DONALDS", "BURGER KING",
    "SUBWAY", "STARBUCKS", "OUTBACK", "HABIBS", "GIRAFFAS", "BOBS", "KFC",
  ] },
  { categoriaId: "transporte", termos: [
    "POSTO", "COMBUSTIVEL", "SHELL", "IPIRANGA", "PETROBRAS", "ESTACIONAMENTO", "ESTAPAR",
    "SEM PARAR", "SEMPARAR", "VELOE", "CONECTCAR", "PEDAGIO", "METRO", "BILHETE UNICO",
  ] },
  { categoriaId: "moradia", termos: [
    "ALUGUEL", "CONDOMINIO", "IMOBILIARIA", "QUINTOANDAR", "QUINTO ANDAR", "IPTU",
  ] },
  { categoriaId: "contas_de_casa", termos: [
    "ENEL", "CEMIG", "COPEL", "CPFL", "COELBA", "CELPE", "EQUATORIAL", "NEOENERGIA", "ENERGISA",
    "SABESP", "CEDAE", "COPASA", "SANEPAR", "EMBASA", "COMGAS", "NATURGY",
    "ENERGIA ELETRICA", "CONTA DE LUZ", "CONTA DE AGUA",
  ] },
  { categoriaId: "celular_internet", termos: [
    "VIVO", "CLARO", "TIM", "OI", "NET SERVICOS", "TELEFONICA", "INTERNET",
  ] },
  { categoriaId: "saude", termos: [
    "FARMACIA", "DROGARIA", "DROGASIL", "RAIA", "DROGA RAIA", "PAGUE MENOS", "PACHECO", "PANVEL",
    "HOSPITAL", "CLINICA", "LABORATORIO", "ODONTO", "DENTISTA", "UNIMED", "HAPVIDA",
  ] },
  { categoriaId: "educacao", termos: [
    "ESCOLA", "COLEGIO", "FACULDADE", "UNIVERSIDADE", "CURSO", "ALURA", "UDEMY", "COURSERA",
  ] },
  { categoriaId: "lazer", termos: [
    "CINEMA", "CINEMARK", "INGRESSO", "INGRESSO COM", "SYMPLA", "EVENTIM", "TEATRO",
  ] },
  { categoriaId: "compras", termos: [
    "RENNER", "RIACHUELO", "ZARA", "CENTAURO", "DECATHLON", "LEROY MERLIN",
  ] },
  { categoriaId: "investimentos", termos: [
    "APLICACAO", "APLIC", "CDB", "TESOURO DIRETO",
  ] },
  { categoriaId: "tarifas", termos: [
    "TARIFA", "ANUIDADE", "IOF", "JUROS", "ENCARGOS",
  ] },
];

module.exports = { MARCAS };
