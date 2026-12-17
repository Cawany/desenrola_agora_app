const BASE = "https://api.pluggy.ai";
const MAX_PAGINAS = 6; // até ~3.000 transações por chamada; trava contra laço infinito

let cacheChave = { apiKey: null, expiraEm: 0 };

/** Troca clientId + clientSecret por uma API Key (POST /auth). Reaproveita a chave entre chamadas. */
async function obterApiKey(clientId, clientSecret) {
  if (cacheChave.apiKey && Date.now() < cacheChave.expiraEm) return cacheChave.apiKey;

  const resp = await fetch(`${BASE}/auth`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ clientId, clientSecret }),
  });
  if (!resp.ok) throw new Error(`Pluggy POST /auth falhou: HTTP ${resp.status}`);

  const { apiKey } = await resp.json();
  // Renovamos a cada 90 minutos, com folga em relação à validade da chave.
  cacheChave = { apiKey, expiraEm: Date.now() + 90 * 60 * 1000 };
  return apiKey;
}

function criarCliente({ clientId, clientSecret }) {
  if (!clientId || !clientSecret) {
    throw new Error("PLUGGY_CLIENT_ID ou PLUGGY_CLIENT_SECRET não configurados na Vercel");
  }

  async function chamar(metodo, caminho, corpo) {
    const apiKey = await obterApiKey(clientId, clientSecret);
    const resp = await fetch(`${BASE}${caminho}`, {
      method: metodo,
      headers: { "X-API-KEY": apiKey, "Content-Type": "application/json" },
      body: corpo ? JSON.stringify(corpo) : undefined,
    });
    if (!resp.ok) {
      const erro = new Error(`Pluggy ${metodo} ${caminho.split("?")[0]} falhou: HTTP ${resp.status}`);
      erro.status = resp.status;
      throw erro;
    }
    return resp.json();
  }

  /** GET /v2/transactions seguindo o cursor `next` (que já vem como "?accountId=...&after=..."). */
  async function paginarTransacoes(filtros) {
    let pagina = await chamar("GET", `/v2/transactions?${new URLSearchParams(filtros)}`);
    const todas = [...pagina.results];
    for (let i = 1; pagina.next && i < MAX_PAGINAS; i++) {
      pagina = await chamar("GET", `/v2/transactions${pagina.next}`);
      todas.push(...pagina.results);
    }
    return todas;
  }

  return {
    // clientUserId DENTRO de `options`: fora dele, a Pluggy descarta o campo sem avisar.
    criarConnectToken: (clientUserId) => chamar("POST", "/connect_token", { options: { clientUserId } }),
    buscarItem: (itemId) => chamar("GET", `/items/${encodeURIComponent(itemId)}`),
    buscarConta: (accountId) => chamar("GET", `/accounts/${encodeURIComponent(accountId)}`),
    listarContas: (itemId) => chamar("GET", `/accounts?${new URLSearchParams({ itemId })}`),
    listarTransacoes: (accountId) => paginarTransacoes({ accountId }),
    buscarTransacoesNovas: (accountId, createdAtFrom) => paginarTransacoes({ accountId, createdAtFrom }),
  };
}

/** Cliente com as credenciais das variáveis de ambiente da Vercel. */
function clientePluggy() {
  return criarCliente({
    clientId: process.env.PLUGGY_CLIENT_ID,
    clientSecret: process.env.PLUGGY_CLIENT_SECRET,
  });
}

module.exports = { criarCliente, clientePluggy };
