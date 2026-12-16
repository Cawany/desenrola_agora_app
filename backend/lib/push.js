const brl = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });
const API_TELEGRAM = "https://api.telegram.org";

/** Manda uma mensagem para o seu chat no Telegram.
 *  Uso pessoal: toda mensagem vai para o TELEGRAM_CHAT_ID, seja qual for o uid.
 *  Nunca lança erro: devolve { enviados, falhas } para não derrubar o processamento. */
async function enviarParaUsuario(uid, { titulo, texto }) {
  const token = process.env.TELEGRAM_BOT_TOKEN;
  const chatId = process.env.TELEGRAM_CHAT_ID;
  if (!token || !chatId) {
    console.error("[push] TELEGRAM_BOT_TOKEN ou TELEGRAM_CHAT_ID não configurados na Vercel");
    return { enviados: 0, falhas: 1, erro: "Telegram não configurado" };
  }

  try {
    const resp = await fetch(`${API_TELEGRAM}/bot${token}/sendMessage`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ chat_id: chatId, text: `${titulo}\n${texto}` }),
    });
    const corpo = await resp.json().catch(() => ({}));

    if (!resp.ok || corpo.ok === false) {
      // Nunca logar a URL: ela contém o token do bot.
      const erro = `HTTP ${resp.status} ${corpo.description ?? ""}`.trim();
      console.error(`[push] Telegram recusou a mensagem: ${erro}`);
      return { enviados: 0, falhas: 1, erro };
    }

    console.log(`[push] mensagem enviada ao Telegram (uid ${uid})`);
    return { enviados: 1, falhas: 0 };
  } catch (erro) {
    console.error("[push] falha de rede ao chamar o Telegram:", erro.message);
    return { enviados: 0, falhas: 1, erro: "falha de rede" };
  }
}

/** "Compra de R$ 23,99 identificada em [Loja] → Categoria: [X]" */
function enviarPushCompra(uid, { valor, loja, categoria }) {
  return enviarParaUsuario(uid, {
    titulo: "Compra identificada",
    texto: `Compra de ${brl.format(valor)} identificada em ${loja} → Categoria: ${categoria}`,
  });
}

/** Uma mensagem só, quando chegam muitas compras de uma vez (ex.: banco recém-conectado). */
function enviarPushResumo(uid, quantidade) {
  return enviarParaUsuario(uid, {
    titulo: "Novas compras identificadas",
    texto: `${quantidade} novas compras chegaram do seu banco. Abra o app para ver.`,
  });
}

module.exports = { enviarPushCompra, enviarPushResumo };
