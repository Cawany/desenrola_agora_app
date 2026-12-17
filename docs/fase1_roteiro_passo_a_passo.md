# Fase 1: roteiro passo a passo

## App Desenrola Agora · webhook da Pluggy + aviso no Telegram

> Versão 5.1 · 03/12/2026 · **Fase 1 concluída.** Cada passo agora começa com uma **faixa dizendo onde você trabalha** (Terminal, Xcode, Navegador ou iPhone). Substitui todas as versões anteriores.

---

## Legenda: onde cada passo acontece

Todo passo começa com uma destas faixas. **Olhe a faixa antes de fazer qualquer coisa.**

| Faixa | Onde | O que você faz lá |
|---|---|---|
| 💻 **TERMINAL** | App **Terminal** do Mac | Copia o bloco cinza **inteiro**, cola no Terminal e tecla **Enter**. Nada de Xcode. |
| 🔨 **XCODE** | O projeto do app no **Xcode** | Abre o arquivo indicado, troca o trecho indicado e salva com **Cmd+S**. Nada de Terminal. |
| 🌐 **NAVEGADOR** | Um **site** (Vercel, Firebase Console, Pluggy) | Clica nos menus indicados |
| 📱 **IPHONE** | O seu **celular** | Usa o Telegram |

**Regra que evita confusão:**

- Tudo o que fica na pasta **`backend/`** (o servidor) é feito **só no Terminal**. Esses arquivos **nunca** aparecem no Xcode.
- Tudo o que fica na pasta **`app_desenrola_agora/`** (o app) é feito **só no Xcode**.
- Quando o roteiro trocar de ferramenta, aparece um aviso **"🔁 TROCA DE FERRAMENTA"**.

**Sobre os blocos do Terminal:**

- Blocos que criam arquivos começam com `cd ...` e `cat > ... <<'EOF'` e terminam na linha **`EOF`**. Copie **do `cd` até o `EOF`**, cole e tecle Enter. O Terminal não mostra nenhuma mensagem: isso é normal.
- Se aparecer `heredoc>`, digite `EOF`, tecle Enter e cole o bloco de novo.
- Onde aparecer `SUA_SENHA`, `SEU_ITEM_ID` ou parecido, troque pelo valor real antes de teclar Enter.

---

## Onde você está

> ✅ **FASE 1 CONCLUÍDA em 03/12/2026.** Uma compra do banco de teste chegou sozinha: a Pluggy avisou o servidor, as transações apareceram no app sem clicar em "Sincronizar" e o Telegram apitou. O endereço de teste (`/api/pushTeste`) foi removido e responde 404.

| Etapa | Situação |
|---|---|
| **A** · Servidor no ar | ✅ Concluída · `https://desenrolaagoraapp.vercel.app` |
| **B** · Mensagem no Telegram | ✅ Concluída · bot `@desenrola_cawany_bot` |
| **C** · Firebase e webhook | ✅ Concluída |
| **D** · Conexão com o banco | ✅ Concluída · banco de teste conectado no simulador |
| **E** · Compras automáticas | ✅ Concluída · teste E6 respondeu `200 ok` |
| **F** · Pluggy avisando sozinha | ✅ Concluída · webhook cadastrado no **painel** da Pluggy (a API não é liberada para a conta), com o header `x-webhook-secret` |
| **G** · Limpeza | ✅ Concluída · `api/pushTeste.js` e `PUSH_TEST_SECRET` removidos |

**Opcional:** conectar o seu banco real pelo **MeuPluggy** (primeiro em meu.pluggy.ai, depois no widget do app) e fazer uma compra pequena para ver a notificação chegar.

**Próxima fase:** Fase 2, categorização inteligente.

**Correções feitas fora do roteiro (02/12/2026):**
- `backend/package.json`: `"engines": { "node": "22.x" }` e `"overrides": { "jwks-rsa": { "jose": "^5.10.0" } }`. Sem o `overrides`, os endereços que usam o login do Firebase (`gerarConnectToken`, `buscarContas`, `buscarTransacoes` e o processamento do webhook) davam erro 500 na Vercel (`ERR_REQUIRE_ESM`). **Não remova.**
- `Pluggy/PluggyModels.swift`: removido um `x` digitado por engano no fim do `paraTransacao`, que impedia o build.

### Conferência rápida (sempre que tiver dúvida)

💻 **TERMINAL**

**1. Quais arquivos do servidor já existem?** Mostra **OK** (existe e está completo), **COM ERRO** (colado pela metade: cole de novo) ou **FALTA** (ainda não criado). O primeiro **FALTA** é o próximo a criar.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
for f in lib/push.js api/pushTeste.js lib/firebase.js lib/webhook/roteador.js api/pluggyWebhook.js lib/auth.js lib/pluggy/cliente.js lib/donos.js api/gerarConnectToken.js api/buscarContas.js api/buscarTransacoes.js lib/pluggy/mapper.js lib/webhook/processar.js; do if [ -f "$f" ]; then node --check "$f" 2>/dev/null && echo "OK         $f" || echo "COM ERRO   $f"; else echo "FALTA      $f"; fi; done
```

**2. Quais segredos já estão na Vercel?** Mostra só os nomes, nunca os valores.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
vercel env ls
```

| Nome que deve aparecer | Criado no passo |
|---|---|
| `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`, `PUSH_TEST_SECRET` | B6 |
| `FIREBASE_SERVICE_ACCOUNT_BASE64` | C4 |
| `WEBHOOK_SECRET` | C8 |
| `PLUGGY_CLIENT_ID`, `PLUGGY_CLIENT_SECRET` | D8 |

---

## Mapa completo: cada passo e onde ele é feito

| Etapa | Passo | Onde | O que é |
|---|---|---|---|
| A | A1 a A4 | Navegador e Terminal | ✅ Feito |
| B | B1 a B8 | iPhone e Terminal | ✅ Feito |
| C | C1 | 🌐 Navegador | Gerar a chave do Firebase |
| C | C2 | 🌐 Navegador | Regras do Firestore |
| C | C3 | 💻 Terminal | Criar `lib/firebase.js` |
| C | C4 | 💻 Terminal | Mandar a chave para a Vercel |
| C | C5 e C6 | 💻 Terminal | Criar `roteador.js` e `pluggyWebhook.js` |
| C | C7 e C8 | 💻 Terminal | Conferir, senha do webhook, publicar |
| C | C9 | 💻 Terminal, depois 🌐 Navegador | **Teste da Etapa C** |
| D | D1 | 🌐 Navegador | Credenciais da Pluggy |
| D | D2 a D7 | 💻 Terminal | Criar 6 arquivos do servidor |
| D | D8 | 💻 Terminal | Conferir, guardar credenciais, publicar |
| D | D9 a D12 | 🔨 **Xcode** | Ajustar 3 arquivos do app e compilar |
| D | D13 | 🔨 Xcode (simulador) | **Teste da Etapa D** |
| E | E1 a E4 | 💻 Terminal | Criar 2 arquivos, trocar 1, publicar |
| E | E5 | 🌐 Navegador | Preparar o teste no Firestore |
| E | E6 | 💻 Terminal | **Teste da Etapa E** |
| F | F1 | 💻 Terminal | Senha do webhook |
| F | F2 e F3 | 🌐 Navegador | Cadastrar o webhook no painel da Pluggy |
| F | F4 | 🔨 Xcode (simulador) | **Teste da Etapa F** |
| G | G1 | 💻 Terminal | Limpeza |

**Repare:** o Xcode só aparece em **dois momentos** da Fase 1: do D9 ao D13, e no F4. Todo o resto é Terminal, Navegador ou iPhone.

---

# Parte 1: roteiro

---

## Etapa A: colocar o servidor no ar

**Onde, nesta etapa:** ✅ **Já concluída.** Fica aqui só como registro.

### A1 · Criar a conta na Vercel
> 🌐 **NAVEGADOR**

1. Acesse https://vercel.com/signup.
2. Em **Plan Type**, escolha **Hobby**. Digite o seu nome → **Continue**.
3. Entre com **GitHub** ou **e-mail** (pelo e-mail, chega um código).
4. Se aparecer uma tela para importar repositório, feche ou pule.

**Resultado esperado:** você vê o painel da Vercel. Não é pedido cartão.

### A2 · Instalar a ferramenta da Vercel e entrar na conta
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
npm install -g vercel
```

Se aparecer `EACCES`, rode `sudo npm install -g vercel` e digite a senha do Mac (não aparece na tela). Depois:

```bash
vercel login
```

Confirme no navegador com o mesmo método do A1. Volte ao Terminal:

```bash
vercel whoami
```

**Resultado esperado:** o seu nome de usuário na Vercel.

### A3 · Publicar o servidor
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
vercel --prod
```

Respostas para as perguntas:

| Pergunta | Resposta |
|---|---|
| Set up and deploy? | `Y` |
| Which scope? | Enter (o seu usuário) |
| Link to existing project? | `N` |
| What's your project's name? | `desenrola_agora_app` (o nome que você usou) |
| In which directory is your code located? | Enter (`./`) |
| Want to modify these settings? | `N` |

**Resultado esperado:** no fim aparece uma linha **Aliased** com um endereço curto, como `https://desenrolaagoraapp.vercel.app`. **O seu endereço é `https://desenrolaagoraapp.vercel.app`** (confirmado em 27/11/2026). Ele já está aplicado em todo o roteiro.

### A4 · Marco A: o servidor está no ar?
> 🌐 **NAVEGADOR**

Abra `https://desenrolaagoraapp.vercel.app/api/pushTeste`.

| O que aparece | Significado |
|---|---|
| **unauthorized** | **Deu certo.** O servidor está no ar e recusou porque a senha ainda não existe. |
| Página 404 | O arquivo `api/pushTeste.js` não foi publicado. Confira com `ls api` e rode o A3 de novo. |
| Tela de login da Vercel | Você abriu o endereço longo. Use o da linha **Aliased**. |

- [x] **Marco A concluído** (27/11/2026)

---

## Etapa B: mensagem no Telegram

**Onde, nesta etapa:** ✅ **Já concluída.** Fica aqui só como registro.

### B1 · Preparar o Telegram
> 📱 **IPHONE** · No Telegram do seu celular.

Instale o **Telegram** pela App Store e crie a conta. Em **Ajustes** → **Notificações** → **Telegram**, deixe notificações e sons ativados.

### B2 · Criar o bot
> 📱 **IPHONE** · No Telegram do seu celular.

1. Procure **@BotFather** (o oficial, com selo azul) → **Iniciar**.
2. Envie `/newbot`.
3. Nome: `Desenrola Agora`.
4. Username (precisa terminar em `bot`): por exemplo, `desenrola_cawany_bot`.
5. Ele responde com um **token** parecido com `123456789:AAH...`.

**O token é um segredo:** não mande no chat nem em print.

### B3 · Iniciar a conversa com o seu bot
> 📱 **IPHONE** · No Telegram do seu celular.

Toque no link `t.me/...` que o BotFather mandou → **Iniciar** → mande um "oi".

### B4 · Descobrir o número da sua conversa (`chat_id`)
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Digite o comando abaixo **exatamente como está** (não troque nada por o seu token). Ele mostra a frase "Cole o token do bot" e espera: cole o token e tecle Enter. **O token não aparece na tela enquanto você cola**, é proposital.

```bash
read -rs "TELEGRAM_BOT_TOKEN?Cole o token do bot e tecle Enter: "; echo; echo "Token guardado: ${#TELEGRAM_BOT_TOKEN} caracteres"
```

Deve aparecer um número perto de 46. Se aparecer `0`, rode de novo.

```bash
curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getUpdates" \
  | python3 -c 'import sys, json; d = json.load(sys.stdin); r = d.get("result") or []; print(r[-1]["message"]["chat"]["id"] if r else "Nenhuma mensagem encontrada: mande um oi para o bot e rode de novo")'
```

**Resultado esperado:** um número. Esse é o seu **`chat_id`**. Anote.

### B5 · Teste: o bot fala com você?
> 💻 **TERMINAL** (a **mesma janela** do passo anterior: não feche o Terminal) · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Rode o comando abaixo como está; quando ele pedir, cole o número do B4 e tecle Enter:

```bash
read -r "TELEGRAM_CHAT_ID?Cole o chat_id e tecle Enter: "
```

```bash
curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
  -d chat_id="$TELEGRAM_CHAT_ID" \
  -d text="Teste do Desenrola Agora"
```

**Resultado esperado:** o iPhone apita com "Teste do Desenrola Agora". O Terminal mostra `{"ok":true...`.

| Se aparecer | O que fazer |
|---|---|
| `"error_code":401` | Token errado: copie de novo do BotFather e refaça o B4 |
| `chat not found` | `chat_id` errado, ou faltou tocar em **Iniciar** no B3 |
| `"ok":true`, mas sem apito | Notificações do Telegram desligadas, ou a conversa está silenciada |

### B6 · Guardar os segredos na Vercel
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Cada `vercel env add` pede um valor: cole e tecle Enter.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
vercel env add TELEGRAM_BOT_TOKEN production
```
Cole o token do B2.

```bash
vercel env add TELEGRAM_CHAT_ID production
```
Cole o número do B4.

```bash
openssl rand -hex 24
```
Copie a senha que aparecer (guarde em lugar seguro: ela é usada no B8).

```bash
vercel env add PUSH_TEST_SECRET production
```
Cole essa senha.

### B7 · Publicar de novo
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

As variáveis só valem em publicações novas:

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
vercel --prod
```

### B8 · Marco B: o servidor faz o Telegram apitar?
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Troque `SUA_SENHA` pela senha do B6:

```bash
curl -H "x-test-secret: SUA_SENHA" "https://desenrolaagoraapp.vercel.app/api/pushTeste"
```

**Resultado esperado:**
- O Terminal mostra `{"enviados":1,"falhas":0}`.
- O iPhone apita: **"Compra identificada / Compra de R$ 23,99 identificada em Loja Teste → Categoria: Roupas"**.

| Se aparecer | O que fazer |
|---|---|
| `unauthorized` | Senha diferente da cadastrada, ou faltou o B7 |
| `"erro":"Telegram não configurado"` | Faltou alguma variável do B6, ou o B7 |
| `"erro":"HTTP 401 ..."` | Token do bot errado na Vercel |
| `"erro":"HTTP 400 Bad Request: chat not found"` | `chat_id` errado na Vercel |

- [x] **Marco B concluído** (30/11/2026)

> **Lições da Etapa B (valem para o resto do roteiro):**
> - Valores guardados com `read` (token, senha, `chat_id`) **somem quando a janela do Terminal é fechada**. Guarde as senhas que você gerar em uma nota protegida.
> - O `chat_id` é o número da **sua** conversa, e não o número do bot (o que aparece antes dos dois-pontos no token).
> - Para mandar um valor à Vercel sem erro de cópia: `printf %s "$VARIAVEL" | pbcopy`, e no `Value?` só **Cmd+V**, sem copiar nada no meio. Se a Vercel avisar "Value ends with whitespace", escolha **Re-enter**.
> - Se a variável já existe, primeiro `vercel env rm NOME production`, depois `vercel env add`.
> - Toda mudança de variável só vale depois de `vercel --prod`.

---

## Etapa C: ligar ao Firebase e receber o webhook

**Onde, nesta etapa:** C1 e C2 no 🌐 Navegador · C3 a C8 no 💻 Terminal · C9 no 💻 Terminal e 🌐 Navegador. **Nenhum passo no Xcode.**

### C1 · Gerar a chave de serviço do Firebase
> 🌐 **NAVEGADOR**

Firebase Console → projeto **Desenrola App** → engrenagem → **Configurações do projeto** → aba **Contas de serviço** → **Gerar nova chave privada** → **Gerar chave**. Um arquivo `.json` vai para a pasta Downloads.

**Essa chave dá acesso total ao seu Firebase.** Ela é apagada do Mac no C4.

### C2 · Regras do Firestore
> 🌐 **NAVEGADOR**

Firebase Console → **Firestore Database** → **Regras**. Cole dentro de `match /databases/{database}/documents { ... }`, ao lado das regras que já existem, e clique em **Publicar**:

```
match /webhookEvents/{eventId} {
  allow read, write: if false;
}
match /pluggyItems/{itemId} {
  allow read, write: if false;
}
```

São coleções só do servidor: o app não pode acessar.

### C3 · Criar `lib/firebase.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/firebase.js <<'EOF'
const { initializeApp, getApps, cert } = require("firebase-admin/app");

// Inicializa o Firebase Admin uma única vez por instância do servidor.
if (getApps().length === 0) {
  const base64 = process.env.FIREBASE_SERVICE_ACCOUNT_BASE64;
  if (!base64) {
    throw new Error("Variável FIREBASE_SERVICE_ACCOUNT_BASE64 não configurada na Vercel");
  }
  const contaDeServico = JSON.parse(Buffer.from(base64, "base64").toString("utf8"));
  initializeApp({ credential: cert(contaDeServico) });
}

module.exports = {};
EOF
```

### C4 · Mandar a chave de serviço para a Vercel
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Troque o nome do arquivo pelo nome real (digite `~/Downloads/desenrola` e tecle **Tab** para completar):

```bash
base64 -i ~/Downloads/desenrola-app-758da-firebase-adminsdk-XXXXX.json | tr -d '\n' | pbcopy
```

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
vercel env add FIREBASE_SERVICE_ACCOUNT_BASE64 production
```
Cole com **Cmd+V** e tecle Enter.

Depois, **apague o arquivo `.json` da pasta Downloads** (arraste para o Lixo e esvazie o Lixo).

### C5 · Criar `lib/webhook/roteador.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Este arquivo é o **"porteiro" do webhook**: ele lê cada aviso que a Pluggy manda e decide o que fazer com ele. O código foi copiado, sem mudanças, do seu documento de arquitetura `registro_gastos_meios_pagamento.md` (seção 1.4). Ele tem três funções:

| Função | O que faz |
|---|---|
| `normalizarEvento` | Padroniza o nome do evento (a Pluggy às vezes escreve `transaction/...` e às vezes `transactions/...`) |
| `autenticado` | Confere se a senha que veio no aviso é a mesma do `WEBHOOK_SECRET`. Sem isso, qualquer pessoa que descobrisse o endereço poderia mandar avisos falsos. |
| `planejar` | Olha o tipo do aviso e decide a ação. Exemplo: `transactions/created` (compras novas) vira "buscar as compras novas". |

Ele não acessa a internet nem o banco de dados: só toma decisões. Quem executa as ações são os arquivos das etapas C6 e E2.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/webhook/roteador.js <<'EOF'
"use strict";
const crypto = require("node:crypto");

/** A documentação da Pluggy grafa "transactions/…" (plural) nos payloads e "transaction/…"
 *  (singular) na página de parcelas. Normalize ANTES de rotear. */
function normalizarEvento(evento) {
  return String(evento ?? "").replace(/^transaction\//, "transactions/");
}

/** Compara em tempo constante o segredo enviado no header — o mesmo que você cadastra em
 *  POST /webhooks → "headers". Sem isso, qualquer um que descubra a URL forja eventos. */
function autenticado(headers, segredoEsperado) {
  const recebido = Buffer.from(String(headers?.["x-webhook-secret"] ?? ""));
  const esperado = Buffer.from(String(segredoEsperado ?? ""));
  return esperado.length > 0 && recebido.length === esperado.length && crypto.timingSafeEqual(recebido, esperado);
}

/** Decide O QUE fazer com o evento. Função pura: não chama rede nem banco, então é trivial de testar. */
function planejar(payload) {
  switch (normalizarEvento(payload?.event)) {
    case "item/created":
    case "item/updated":
      // `clientUserId` só vem nos eventos item/* — nos transactions/* NÃO vem.
      return { acao: "sincronizarItem", itemId: payload.itemId, uid: payload.clientUserId ?? null };
    case "transactions/created":
      return { acao: "buscarNovas", accountId: payload.accountId, createdAtFrom: payload.transactionsCreatedAtFrom };
    case "transactions/updated":
      return { acao: "buscarPorIds", accountId: payload.accountId, ids: payload.transactionIds ?? [] };
    case "transactions/deleted":
      return { acao: "marcarRemovidas", ids: payload.transactionIds ?? [] };   // só IDs: sem valor, data ou descrição
    case "item/deleted":
      return { acao: "removerConta", itemId: payload.itemId };
    case "item/error":
      return { acao: "avisarUsuario", itemId: payload.itemId };
    default:
      return { acao: "ignorar" };
  }
}

module.exports = { normalizarEvento, autenticado, planejar };
EOF
```

### C6 · Criar `api/pluggyWebhook.js` (versão 1: só recebe)
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Na etapa E, este arquivo é substituído pela versão final.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > api/pluggyWebhook.js <<'EOF'
require("../lib/firebase");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { autenticado, normalizarEvento } = require("../lib/webhook/roteador");

const JA_EXISTE = 6; // código gRPC ALREADY_EXISTS do Firestore

module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).send("method not allowed");
  if (!autenticado(req.headers, process.env.WEBHOOK_SECRET)) return res.status(401).send("unauthorized");

  const payload = req.body ?? {};
  const eventId = payload.eventId;
  if (typeof eventId !== "string" || eventId.length === 0 || eventId.includes("/")) {
    return res.status(400).send("eventId ausente ou inválido");
  }

  try {
    // create() falha se o documento já existe: uma reentrega do mesmo evento não é processada de novo.
    await getFirestore().collection("webhookEvents").doc(eventId).create({
      evento: normalizarEvento(payload.event),
      payload,
      status: "recebido",
      recebidoEm: FieldValue.serverTimestamp(),
    });
  } catch (erro) {
    if (erro.code === JA_EXISTE) return res.status(200).send("duplicado");
    console.error("[webhook] falha ao gravar evento", erro);
    return res.status(500).send("erro temporário"); // 5xx: a Pluggy tenta de novo
  }

  return res.status(200).send("ok");
};
EOF
```

### C7 · Conferir os arquivos
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
node --check lib/firebase.js && node --check lib/webhook/roteador.js && node --check api/pluggyWebhook.js && echo "Arquivos OK"
```

**Resultado esperado:** `Arquivos OK`.

### C8 · Senha do webhook e publicação
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
openssl rand -hex 32
```
Copie e guarde: é a senha que a Pluggy vai usar (de novo no F2).

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
vercel env add WEBHOOK_SECRET production
```
Cole a senha.

```bash
vercel --prod
```

### C9 · Marco C: o evento é gravado?
> 💻 **TERMINAL**, depois 🌐 **NAVEGADOR** · Primeiro rode o comando no Terminal; depois confira o resultado no Firebase Console.

Troque `SEU_WEBHOOK_SECRET` pela senha do C8:

```bash
curl -i -X POST "https://desenrolaagoraapp.vercel.app/api/pluggyWebhook" \
  -H "Content-Type: application/json" \
  -H "x-webhook-secret: SEU_WEBHOOK_SECRET" \
  -d '{"event":"item/updated","eventId":"teste-c9-001","itemId":"x"}'
```

**Resultado esperado:**
1. O Terminal mostra `200` e `ok`.
2. No Firebase Console → **Firestore Database**, existe `webhookEvents/teste-c9-001` com `status: "recebido"`.
3. Rode o mesmo comando de novo: aparece `duplicado`, e continua existindo **um** documento só.
4. Troque a senha por uma errada e rode: aparece `401`.

Se aparecer erro `500`, a causa mais comum é a chave do C4 colada incompleta: refaça o C4 (gere uma chave nova no C1) e publique de novo.

- [x] **Marco C concluído** (03/12/2026)

---

## Etapa D: conexão com o banco funcionando

**Onde, nesta etapa:** D1 no 🌐 Navegador · D2 a D8 no 💻 Terminal · **D9 a D13 no 🔨 Xcode**.

**Por que esta etapa existe:** o app chama três endereços para conectar o banco e para o botão "Sincronizar", mas eles apontavam para um projeto que não está na sua conta. Aqui eles são recriados no seu servidor, com segurança.

### D1 · Pegar as credenciais da Pluggy
> 🌐 **NAVEGADOR**

No painel da Pluggy, abra a sua aplicação e localize o **Client ID** e o **Client Secret**. Confira também se a conta está ativa (o seu guia de arquitetura comentava que o teste tinha expirado). **Não cole essas credenciais no chat.**

### D2 · Criar `lib/auth.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/auth.js <<'EOF'
const { getAuth } = require("firebase-admin/auth");

/** Devolve o uid do usuário logado no app, a partir do header "Authorization: Bearer <token>".
 *  Devolve null se o token faltar ou for inválido. */
async function uidDaRequisicao(req) {
  const header = req.headers.authorization ?? "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) return null;
  try {
    const decodificado = await getAuth().verifyIdToken(token);
    return decodificado.uid;
  } catch {
    return null;
  }
}

module.exports = { uidDaRequisicao };
EOF
```

### D3 · Criar `lib/pluggy/cliente.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/pluggy/cliente.js <<'EOF'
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
EOF
```

### D4 · Criar `lib/donos.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/donos.js <<'EOF'
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

/** uid do dono de um item da Pluggy. Primeiro o cache pluggyItems/{itemId};
 *  depois o clientUserId do item, que o gerarConnectToken grava a partir do token verificado. */
async function uidDoItem(pluggy, itemId) {
  const ref = getFirestore().collection("pluggyItems").doc(itemId);
  const cache = await ref.get();
  if (cache.exists) return cache.get("uid");

  const item = await pluggy.buscarItem(itemId);
  const uid = item.clientUserId || null;
  if (uid) await ref.set({ uid, criadoEm: FieldValue.serverTimestamp() });
  return uid;
}

async function ehDonoDoItem(pluggy, itemId, uid) {
  if (!itemId || !uid) return false;
  return (await uidDoItem(pluggy, itemId)) === uid;
}

module.exports = { uidDoItem, ehDonoDoItem };
EOF
```

### D5 · Criar `api/gerarConnectToken.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > api/gerarConnectToken.js <<'EOF'
require("../lib/firebase");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");

module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).json({ erro: "use POST" });

  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  try {
    // O usuário vem do token verificado, NUNCA do corpo da requisição.
    const { accessToken } = await clientePluggy().criarConnectToken(uid);
    return res.status(200).json({ accessToken });
  } catch (erro) {
    console.error("[gerarConnectToken]", erro);
    return res.status(502).json({ erro: "falha ao falar com a Pluggy" });
  }
};
EOF
```

### D6 · Criar `api/buscarContas.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > api/buscarContas.js <<'EOF'
require("../lib/firebase");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");
const { ehDonoDoItem } = require("../lib/donos");

module.exports = async (req, res) => {
  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  const itemId = req.query.itemId;
  if (!itemId) return res.status(400).json({ erro: "informe itemId" });

  try {
    const pluggy = clientePluggy();
    if (!(await ehDonoDoItem(pluggy, itemId, uid))) {
      return res.status(403).json({ erro: "este banco não pertence ao usuário" });
    }
    const resposta = await pluggy.listarContas(itemId);
    return res.status(200).json({ results: resposta.results });
  } catch (erro) {
    console.error("[buscarContas]", erro);
    return res.status(erro.status === 404 ? 404 : 502).json({ erro: "falha ao buscar contas" });
  }
};
EOF
```

### D7 · Criar `api/buscarTransacoes.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > api/buscarTransacoes.js <<'EOF'
require("../lib/firebase");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");
const { ehDonoDoItem } = require("../lib/donos");

module.exports = async (req, res) => {
  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  const accountId = req.query.accountId;
  if (!accountId) return res.status(400).json({ erro: "informe accountId" });

  try {
    const pluggy = clientePluggy();
    const conta = await pluggy.buscarConta(accountId);
    if (!(await ehDonoDoItem(pluggy, conta.itemId, uid))) {
      return res.status(403).json({ erro: "esta conta não pertence ao usuário" });
    }
    const transacoes = await pluggy.listarTransacoes(accountId);
    return res.status(200).json({ results: transacoes });
  } catch (erro) {
    console.error("[buscarTransacoes]", erro);
    return res.status(erro.status === 404 ? 404 : 502).json({ erro: "falha ao buscar transações" });
  }
};
EOF
```

### D8 · Conferir, guardar as credenciais e publicar
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
for f in lib/auth.js lib/pluggy/cliente.js lib/donos.js api/gerarConnectToken.js api/buscarContas.js api/buscarTransacoes.js; do node --check "$f" || echo "ERRO em $f"; done; echo "Conferência terminada"
```

**Resultado esperado:** só aparece `Conferência terminada`, sem nenhuma linha `ERRO`.

```bash
vercel env add PLUGGY_CLIENT_ID production
```
Cole o Client ID.

```bash
vercel env add PLUGGY_CLIENT_SECRET production
```
Cole o Client Secret.

```bash
vercel --prod
```

> 🔁 **TROCA DE FERRAMENTA: do Terminal para o Xcode**
> Os passos D9 a D13 são no **Xcode**. Antes de começar, confira que o D8 terminou (o `vercel --prod` mostrou `Ready`). Pode deixar o Terminal aberto, mas não vai usá-lo até a Etapa E.

### D9 · App: apontar para o seu servidor
> 🔨 **XCODE** · Arquivo: `Pluggy/PluggyAPIClient.swift` · Edite só o trecho indicado e salve com **Cmd+S**. Nada de Terminal neste passo.

**O que é:** o app guarda, nesse arquivo, o endereço do servidor que ele chama para conectar o banco. Hoje esse endereço aponta para um servidor antigo, que não existe na sua conta. Vamos trocar **uma única linha** pelo endereço do seu servidor na Vercel.

1. No Xcode, na barra lateral, abra a pasta **Pluggy** e clique em **PluggyAPIClient.swift**.
2. Tecle **Cmd+F** e procure por `baseURL`. A primeira linha encontrada é esta:

```swift
private let baseURL = URL(string: "https://southamerica-east1-desenrola-agora.cloudfunctions.net")!
```

3. Selecione **essa linha inteira** e substitua por:

```swift
private let baseURL = URL(string: "https://desenrolaagoraapp.vercel.app/api")!
```

4. Salve com **Cmd+S**.

**Confira:** a linha nova termina em `/api")!`. **Não mexa em mais nada no arquivo**: as outras linhas que usam `baseURL` continuam iguais e passam a usar o endereço novo sozinhas.

### D10 · App: salvar a conta corrente e o cartão
> 🔨 **XCODE** · Arquivo: `App/RootView.swift` · Edite só o trecho indicado e salve com **Cmd+S**. Nada de Terminal neste passo.

**O que é:** hoje, quando você conecta um banco, o app salva só a conta corrente e descarta o cartão de crédito. Vamos trocar um bloco para ele salvar as duas.

1. Na barra lateral do Xcode, abra a pasta **App** e clique em **RootView.swift**.
2. Tecle **Cmd+F** e procure por `contaEscolhida`. Você vai achar este bloco (são 10 linhas, do `if let` até a chave `}` sozinha na última linha):

```swift
if let contaEscolhida = contas.first(where: { $0.type == "BANK" }) {
    try await contaConectadaRepository.salvar(
        ContaConectada(
            accountId: contaEscolhida.id,
            itemId: itemId,
            tipo: contaEscolhida.type,
            nomeInstituicao: contaEscolhida.name
        )
    )
}
```

3. Selecione **essas 10 linhas** (clique no começo do `if let` e arraste até a `}` final) e apague.
4. No mesmo lugar, cole:

```swift
// Salva TODAS as contas do banco: conta corrente (BANK) e cartão de crédito (CREDIT).
for conta in contas {
    try await contaConectadaRepository.salvar(
        ContaConectada(
            accountId: conta.id,
            itemId: itemId,
            tipo: conta.type,
            nomeInstituicao: conta.name
        )
    )
}
```

5. Salve com **Cmd+S**.

**Confira:** a linha logo abaixo do bloco novo continua sendo `} catch {`. Se o Xcode mostrar erro vermelho, provavelmente sobrou ou faltou uma chave `}`: tecle **Cmd+Z** até voltar ao original e refaça.

### D11 · App: despesa ou receita pelo campo `type`
> 🔨 **XCODE** · Arquivo: `Pluggy/PluggyModels.swift` · Edite só os dois trechos indicados e salve com **Cmd+S**. Nada de Terminal neste passo.

**O que é:** hoje o app decide se uma transação é despesa ou receita pelo sinal do valor. No cartão de crédito, a Pluggy usa o sinal ao contrário, e toda compra no cartão viraria receita. Vamos usar o campo `type`, que a Pluggy manda certo.

**Mudança 1 de 2: adicionar uma linha**

1. Na barra lateral, abra a pasta **Pluggy** e clique em **PluggyModels.swift**.
2. Logo no começo do arquivo está o `struct PluggyTransacaoDto`. Encontre a linha:

```swift
    let category: String?
```

3. Clique no fim dessa linha, tecle **Enter** e digite (ou cole) a linha nova:

```swift
    let type: String?
```

O bloco fica assim:

```swift
nonisolated struct PluggyTransacaoDto: Decodable, Sendable {
    let id: String
    let description: String
    let amount: Double
    let date: String
    let category: String?
    let type: String?
    let paymentData: PluggyPaymentDataDto?
}
```

**Mudança 2 de 2: trocar uma linha por um bloco**

4. Tecle **Cmd+F** e procure por `let tipo =`. Você vai achar esta linha:

```swift
        let tipo = amount >= 0 ? "RECEITA" : "DESPESA"
```

5. Selecione **essa linha inteira**, apague e, no mesmo lugar, cole:

```swift
        // Sentido pelo `type` da Pluggy, nunca pelo sinal: no cartão a Pluggy inverte o sinal.
        let tipo: String
        switch type {
        case "DEBIT":  tipo = "DESPESA"
        case "CREDIT": tipo = "RECEITA"
        default:       tipo = amount >= 0 ? "RECEITA" : "DESPESA"
        }
```

6. Salve com **Cmd+S**.

### D12 · Compilar
> 🔨 **XCODE** · Nada de Terminal neste passo.

1. No topo do Xcode, confira que o destino é o simulador **iPhone 17**.
2. Tecle **Cmd+B**.

**Resultado esperado:** **Build Succeeded**. Se der erro, me mande o print da mensagem vermelha.

### D13 · Marco D: conectar o banco do Sandbox
> 🔨 **XCODE · simulador iPhone 17** · Rode o app com **Cmd+R** e use-o no simulador. Nada de Terminal neste passo.

1. **Cmd+R** e faça login.
2. Configurações → **Conectar novo banco** → escolha o banco do **Sandbox** (as credenciais de teste aparecem na própria tela).
3. Volte para Configurações.

**Resultado esperado:**
- Em "Contas conectadas", aparecem **duas** linhas do mesmo banco: `BANK` e `CREDIT`.
- No Firestore existe `pluggyItems/{algum id}` com o seu `uid`.
- Na Home, **Sincronizar Pluggy** mostra "Sincronizadas N transações com sucesso!".
- As compras do cartão aparecem com sinal de menos.

| Se aparecer | O que fazer |
|---|---|
| "Erro ao preparar conexão" | Veja o log da Vercel (painel → projeto → **Logs**). `POST /auth falhou` indica credenciais da Pluggy erradas ou conta inativa. |
| O widget abre, mas não aparecem contas | Veja o log da Vercel e me mande as linhas com `[buscarContas]` |
| "Erro ao sincronizar: ... HTTP 401" | Saia da conta no app e entre de novo |

- [x] **Marco D concluído** (03/12/2026)

---

## Etapa E: compras processadas automaticamente

**Onde, nesta etapa:** E1 a E4 no 💻 Terminal · E5 no 🌐 Navegador · E6 no 💻 Terminal. **Nenhum passo no Xcode.**

> 🔁 **TROCA DE FERRAMENTA: do Xcode para o Terminal**
> A Etapa E volta para o **Terminal**. O Xcode pode ficar aberto, mas não é usado até o F4.

### E1 · Criar `lib/pluggy/mapper.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/pluggy/mapper.js <<'EOF'
/** Forma de pagamento legível. Cartão de crédito vem do tipo da CONTA (CREDIT). */
function formaDePagamento(tx, isCartao) {
  if (isCartao) return "CREDITO";
  const metodo = tx.paymentData?.paymentMethod ?? tx.operationType ?? "";
  if (metodo === "CARTAO") return "DEBITO"; // em conta corrente, CARTAO = compra no débito
  return metodo; // PIX, TED, BOLETO...
}

/** Transação da Pluggy → documento no formato da `Transacao` do app. */
function paraTransacao(tx, { uid, conta }) {
  const isCartao = conta.type === "CREDIT";
  // Em compra parcelada no cartão, a data da compra vem em creditCardMetadata.purchaseDate.
  const dataCompra = tx.creditCardMetadata?.purchaseDate ?? tx.date;

  return {
    // Campos que o app lê (Transacao.swift)
    id: tx.id,
    userId: uid,
    valor: Math.round(Math.abs(tx.amount) * 100) / 100,
    loja: tx.description || "Sem descrição", // o mesmo texto que o botão "Sincronizar" grava
    categoria: tx.category || "Outros",      // a categorização de verdade é a Fase 2
    banco: conta.name || "Open Finance",
    formaPagamento: formaDePagamento(tx, isCartao),
    data: Date.parse(dataCompra) || Date.now(),
    // Sentido pelo `type`, NUNCA pelo sinal: no cartão a Pluggy inverte o sinal.
    tipo: tx.type === "DEBIT" ? "DESPESA" : "RECEITA",

    // Campos extras: o app ignora hoje, mas já preparam a migração para `Expense`.
    origem: "webhook",
    accountId: conta.id,
    itemId: conta.itemId ?? null,
    statusPluggy: tx.status ?? null,
    operationType: tx.operationType ?? null,
    providerId: tx.providerId ?? null,
  };
}

module.exports = { paraTransacao };
EOF
```

### E2 · Criar `lib/webhook/processar.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/webhook/processar.js <<'EOF'
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");
const { planejar } = require("./roteador");
const { paraTransacao } = require("../pluggy/mapper");
const { uidDoItem } = require("../donos");
const { enviarPushCompra, enviarPushResumo } = require("../push");

const JA_EXISTE = 6;                                   // código gRPC ALREADY_EXISTS
const LIMITE_PUSH_INDIVIDUAL = 3;                      // acima disso, uma notificação de resumo
const JANELA_NOTIFICACAO_MS = 3 * 24 * 60 * 60 * 1000; // só compras dos últimos 3 dias

function deveNotificar(doc, { modoTeste }) {
  if (doc.tipo !== "DESPESA") return false;      // só saídas de dinheiro
  if (modoTeste) return true;                    // teste manual (Etapa E): ignora a data
  return Date.now() - doc.data <= JANELA_NOTIFICACAO_MS;
}

/** Processa um evento já gravado em webhookEvents/{eventId}. */
async function processarEvento(eventoRef, evento, pluggy) {
  const payload = evento.payload ?? {};
  const plano = planejar(payload);

  if (plano.acao !== "buscarNovas") {
    await eventoRef.update({
      status: "ignorado",
      motivo: `Fase 1 só trata transactions/created (recebido: ${evento.evento})`,
      processadoEm: FieldValue.serverTimestamp(),
    });
    return;
  }

  if (!payload.itemId || !plano.accountId || !plano.createdAtFrom) {
    throw new Error("payload sem itemId, accountId ou transactionsCreatedAtFrom");
  }

  // O webhook de transação NÃO diz de quem é a compra: descobrimos pelo item.
  const uid = await uidDoItem(pluggy, payload.itemId);
  if (!uid) throw new Error(`Nenhum usuário encontrado para o item ${payload.itemId}`);
  await getAuth().getUser(uid); // lança erro se o uid não for um usuário real do app

  const conta = await pluggy.buscarConta(plano.accountId);
  const recebidas = await pluggy.buscarTransacoesNovas(plano.accountId, plano.createdAtFrom);

  const db = getFirestore();
  const novas = [];
  for (const tx of recebidas) {
    const doc = paraTransacao(tx, { uid, conta });
    try {
      // create(): se já existe, não sobrescreve (preserva a edição do usuário) e não notifica de novo.
      await db.collection("transacoes").doc(tx.id).create(doc);
      novas.push(doc);
    } catch (erro) {
      if (erro.code !== JA_EXISTE) throw erro;
    }
  }

  const modoTeste = payload._teste === true;
  const paraNotificar = novas.filter((doc) => deveNotificar(doc, { modoTeste }));

  if (paraNotificar.length > LIMITE_PUSH_INDIVIDUAL) {
    await enviarPushResumo(uid, paraNotificar.length);
  } else {
    for (const doc of paraNotificar) {
      await enviarPushCompra(uid, {
        valor: doc.valor, loja: doc.loja, categoria: doc.categoria, transacaoId: doc.id,
      });
    }
  }

  await eventoRef.update({
    status: "processado",
    uid,
    recebidas: recebidas.length,
    novas: novas.length,
    notificadas: paraNotificar.length,
    processadoEm: FieldValue.serverTimestamp(),
  });
}

module.exports = { processarEvento };
EOF
```

### E3 · Substituir `api/pluggyWebhook.js` pela versão final
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Este bloco **substitui** a versão 1, criada no C6.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > api/pluggyWebhook.js <<'EOF'
require("../lib/firebase");
const { waitUntil } = require("@vercel/functions");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { autenticado, normalizarEvento } = require("../lib/webhook/roteador");
const { processarEvento } = require("../lib/webhook/processar");
const { clientePluggy } = require("../lib/pluggy/cliente");

const JA_EXISTE = 6; // código gRPC ALREADY_EXISTS do Firestore

/** Roda DEPOIS da resposta à Pluggy. Qualquer falha fica registrada no próprio evento. */
async function processarComSeguranca(eventoRef, evento) {
  try {
    await processarEvento(eventoRef, evento, clientePluggy());
  } catch (erro) {
    console.error(`[webhook] evento ${eventoRef.id} falhou`, erro);
    await eventoRef
      .update({
        status: "erro",
        erro: String(erro?.message ?? erro),
        processadoEm: FieldValue.serverTimestamp(),
      })
      .catch(() => {});
  }
}

module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).send("method not allowed");
  if (!autenticado(req.headers, process.env.WEBHOOK_SECRET)) return res.status(401).send("unauthorized");

  const payload = req.body ?? {};
  const eventId = payload.eventId;
  if (typeof eventId !== "string" || eventId.length === 0 || eventId.includes("/")) {
    return res.status(400).send("eventId ausente ou inválido");
  }

  const evento = { evento: normalizarEvento(payload.event), payload };
  const eventoRef = getFirestore().collection("webhookEvents").doc(eventId);

  try {
    // create() falha se o documento já existe: uma reentrega do mesmo evento não é processada de novo.
    await eventoRef.create({ ...evento, status: "recebido", recebidoEm: FieldValue.serverTimestamp() });
  } catch (erro) {
    if (erro.code === JA_EXISTE) return res.status(200).send("duplicado");
    console.error("[webhook] falha ao gravar evento", erro);
    return res.status(500).send("erro temporário"); // 5xx: a Pluggy tenta de novo
  }

  // Agenda o processamento para DEPOIS da resposta e responde já (prazo da Pluggy: 10 s).
  waitUntil(processarComSeguranca(eventoRef, evento));
  return res.status(200).send("ok");
};
EOF
```

### E4 · Conferir e publicar
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
node --check lib/pluggy/mapper.js && node --check lib/webhook/processar.js && node --check api/pluggyWebhook.js && echo "Arquivos OK"
vercel --prod
```

### E5 · Preparar o teste
> 🌐 **NAVEGADOR** · Firebase Console → Firestore Database

**Parte 1: descobrir o seu `uid`**

1. Acesse https://console.firebase.google.com e clique no projeto **Desenrola App**.
2. No menu da esquerda, clique em **Authentication** (pode estar dentro de "Criação" ou "Build").
3. Na aba **Usuários**, encontre o seu e-mail. A coluna **UID do usuário** mostra um código parecido com `aB3xY9...`. Clique no ícone de copiar ao lado dele.

**Parte 2: achar o `accountId` e o `itemId`**

4. No menu da esquerda, clique em **Firestore Database** e depois na aba **Dados**. A tela tem três colunas.
5. Na **1ª coluna**, clique na coleção **`usuarios`**.
6. Na **2ª coluna** aparecem os usuários. Clique no documento cujo nome é o seu `uid` (o da Parte 1).
7. Na **3ª coluna**, clique em **`contasConectadas`** (aparece como subcoleção, com o botão "Iniciar coleção" logo acima ou abaixo).
8. Agora a tela mostra uma conta por linha. Clique na que tem o campo **`tipo: "BANK"`** e anote:
   - o **nome do documento** (o código no topo da coluna): esse é o **`accountId`**;
   - o valor do campo **`itemId`**.

Se `contasConectadas` não aparecer, o banco de teste ainda não foi conectado: volte ao D13.

**Parte 3: apagar uma despesa para o teste**

9. Volte à 1ª coluna e clique em **`transacoes`**.
10. Encontre um documento com `userId` igual ao seu `uid` e `tipo: "DESPESA"`, de preferência com `formaPagamento` igual a `PIX` (é da conta corrente). Anote a `loja`.

    As transações salvas pelo botão "Sincronizar" não dizem de qual conta vieram. Se no E6 aparecer `novas: 0`, a despesa apagada era do cartão: repita o E6 usando o `accountId` da conta `CREDIT` (mesmo caminho do passo 8).
11. Clique nos **três pontinhos** ao lado do nome do documento → **Excluir documento** → confirme. A transação some da lista do app.

### E6 · Marco E: a transação volta e o Telegram apita?
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Troque os três valores (`SEU_WEBHOOK_SECRET`, `SEU_ITEM_ID`, `SEU_ACCOUNT_ID`):

```bash
curl -i -X POST "https://desenrolaagoraapp.vercel.app/api/pluggyWebhook" \
  -H "Content-Type: application/json" \
  -H "x-webhook-secret: SEU_WEBHOOK_SECRET" \
  -d '{
    "event": "transactions/created",
    "eventId": "teste-e6-001",
    "itemId": "SEU_ITEM_ID",
    "accountId": "SEU_ACCOUNT_ID",
    "transactionsCreatedAtFrom": "2020-01-01T00:00:00.000Z",
    "_teste": true
  }'
```

**Resultado esperado:**
- O Terminal mostra `200` e `ok` na hora.
- Segundos depois, o Telegram apita: **"Compra de R$ X identificada em [a loja real] → Categoria: ..."**.
- A transação volta para a lista do app sozinha.
- `webhookEvents/teste-e6-001` mostra `status: "processado"`, `novas: 1` e `notificadas: 1`.

Para repetir, apague outra transação e troque o `eventId` (`teste-e6-002`...).

| `webhookEvents/...` mostra | O que fazer |
|---|---|
| `status: "erro"` com `POST /auth falhou` | Credenciais ou conta da Pluggy (D1) |
| `Nenhum usuário encontrado para o item` | O `itemId` não bate com o da `contasConectadas` |
| `novas: 0` | A transação não foi apagada, ou é de outra conta |
| `novas: 1` e `notificadas: 0` | A transação apagada era uma receita (só despesas avisam) |
| Fica em `recebido` | Veja o log da Vercel |

- [x] **Marco E concluído** (03/12/2026)

---

## Etapa F: a Pluggy avisando sozinha

**Onde, nesta etapa:** F1 no 💻 Terminal · F2 e F3 no 🌐 Navegador (painel da Pluggy) · F4 no 🔨 Xcode (simulador).

### F1 · Gerar (ou trocar) a senha do webhook
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

A Pluggy vai mandar essa senha em todo aviso, e o servidor recusa avisos sem ela. Se a senha atual já apareceu em algum print, troque agora:

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
WEBHOOK_SECRET=$(openssl rand -hex 32); printf %s "$WEBHOOK_SECRET" | pbcopy; echo "Senha gerada e copiada: ${#WEBHOOK_SECRET} caracteres"
vercel env rm WEBHOOK_SECRET production
```

Confirme com `y`. Depois:

```bash
vercel env add WEBHOOK_SECRET production
```

**Secret** → em **Value?**, **Cmd+V** → Enter. Publique:

```bash
vercel --prod
```

**Cole a senha numa nota protegida agora** (ela vai para o painel da Pluggy no F2): `printf %s "$WEBHOOK_SECRET" | pbcopy`.

### F2 · Cadastrar o webhook no painel da Pluggy
> 🌐 **NAVEGADOR** · Painel da Pluggy

A sua conta da Pluggy não permite cadastrar webhooks pela API (erro `WEBHOOKS_API_FEATURE_NOT_ENABLED`). O cadastro é pelo painel.

1. Acesse **https://dashboard.pluggy.ai** → aba **Applications**.
2. Clique no **lápis** da sua aplicação e procure a seção **Webhooks**.
3. Crie um webhook novo com:
   - **Evento:** `transactions/created`
   - **URL:** `https://desenrolaagoraapp.vercel.app/api/pluggyWebhook`
   - **Header** (pode aparecer como "Headers" ou "Cabeçalhos"): nome **`x-webhook-secret`**, valor: **a senha do F1** (cole da nota).
4. Salve.

Se o painel **não tiver campo de header**, pare e me avise antes de salvar: sem a senha, o servidor recusa todos os avisos com `401`.

### F3 · Conferir o cadastro
> 🌐 **NAVEGADOR** · Painel da Pluggy

Na mesma tela, confira que o webhook aparece **ativo**, com o evento `transactions/created` e a URL do `pluggyWebhook`.

> 🔁 **TROCA DE FERRAMENTA: do Terminal para o Xcode**
> O teste final da Etapa F é no **simulador**.

### F4 · Marco F: eventos chegando sozinhos
> 🔨 **XCODE · simulador iPhone 17** · Rode o app com **Cmd+R** e use-o no simulador. Nada de Terminal neste passo.

Use um **usuário de teste**, para não duplicar os dados da sua conta:

1. No app, saia da conta e crie um usuário novo (por exemplo, `teste-webhook@...`).
2. Configurações → **Conectar novo banco** → banco do **Sandbox**.
3. Espere alguns minutos **sem** apertar "Sincronizar".

**Resultado esperado:**
- Aparecem documentos em `webhookEvents` com `status: "processado"`, sem nenhum `curl` seu.
- As transações aparecem sozinhas na lista do usuário de teste.
- Se o Sandbox tiver compras dos últimos 3 dias, o Telegram apita. Se as datas forem antigas, não apita (proposital: evita dezenas de avisos ao conectar um banco).

No fim, entre de novo com a sua conta principal.

- [x] **Marco F concluído** (03/12/2026)

---

## Etapa G: limpeza

**Onde, nesta etapa:** Só 💻 Terminal.

### G1 · Remover o endereço de teste
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
rm api/pushTeste.js
vercel env rm PUSH_TEST_SECRET production
vercel --prod
```

Opcional: apagar os documentos `teste-*` de `webhookEvents` e o usuário de teste (Firebase Console → Authentication).

- [x] **Etapa G concluída. Fase 1 terminada.** (03/12/2026)

---

# Parte 2: referência

Consulta, não execução.


## Diagnóstico rápido (quando travar)

**Logs do servidor:** painel da Vercel (https://vercel.com) → projeto `desenrola_agora_app` → aba **Logs**. Filtre pelo caminho (por exemplo, `/api/pluggyWebhook`) e procure as linhas com `[webhook]`, `[push]`, `[gerarConnectToken]`. As linhas `[push]` mostram se o Telegram aceitou cada mensagem.

**Estado de cada evento:** Firebase Console → `webhookEvents` → o documento do `eventId`. Os campos `status`, `erro`, `novas` e `notificadas` mostram o que aconteceu.

**Variáveis configuradas:** dentro de `backend/`, `vercel env ls` lista os nomes (sem mostrar os valores).

**Lembrete:** toda mudança de código ou de variável só vale depois de `vercel --prod`.

**O que me mandar quando travar:**
1. Em qual passo e teste você está.
2. A mensagem de erro exata, ou as linhas do log da Vercel.
3. O documento de `webhookEvents` do teste, **sem** dados pessoais.

Nunca mande segredos, tokens (inclusive o do bot do Telegram) ou a chave de serviço.

---


## O que mudou desde o plano original

| # | Plano original | Decisão atual | Por quê |
|---|---|---|---|
| 1 | Servidor nas Cloud Functions do Firebase | Servidor na **Vercel**, plano Hobby | Cloud Functions exigem o plano Blaze, com cartão. A Vercel Hobby é gratuita, sem cartão, para uso pessoal. |
| 2 | Notificação pelo push do próprio app (Firebase Cloud Messaging) | Mensagem de um **bot do Telegram** | O push do app exige o Apple Developer Program, pago (US$ 99 por ano). O Telegram é gratuito e apita com o app fechado. |
| 3 | Testes no iPhone físico | App testado no **simulador**. O iPhone só recebe a mensagem do Telegram. | Sem o push do app, o iPhone físico não é necessário para a Fase 1. |
| 4 | Usar as functions que o app já chamava | **Recriar** `gerarConnectToken`, `buscarContas` e `buscarTransacoes` (Etapa D) | Elas apontavam para um projeto (`desenrola-agora`) que não está na sua conta. O seu projeto real é o `desenrola-app-758da`. |
| 5 | Pasta `functions/` | Pasta **`backend/`** na raiz, ao lado do `.xcodeproj` | Nem dentro da pasta do app, nem dentro do `.xcodeproj`. |

O que **não** mudou: o objetivo da Fase 1, a ordem das fases, o roteador do webhook do seu guia de arquitetura, a proteção contra eventos repetidos (`webhookEvents/{eventId}`) e a regra de não sobrescrever transações que já existem.

---


## Arquivos adormecidos do push da Apple

O `App/AppDelegate.swift` e o `App/Notifications/PushTokenStore.swift` ficam no projeto, prontos para o dia em que você assinar o programa da Apple. Enquanto isso:

- **Não adicione** a linha `@UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate` no `FinanceApp.swift`. Sem ela, esses dois arquivos compilam, mas não rodam.
- **Se você já adicionou essa linha**, apague. Com a conta gratuita, o registro de push falharia e só geraria mensagens de erro no console.
- **Não adicione** as capabilities Push Notifications e Background Modes. A conta gratuita não consegue assinar o app com elas.

---


## O que vamos construir

```
 Compra (Pix, débito ou cartão)
        │
        ▼
 Banco ──► Open Finance ──► Pluggy sincroniza a conta
                                   │
                                   ▼  POST com o segredo no header
 ┌──────────────────────────────────────────────────────────────────┐
 │ VERCEL  /api/pluggyWebhook                      ETAPAS C e E     │
 │   1. valida o segredo                                            │
 │   2. grava webhookEvents/{eventId} (não processa evento repetido)│
 │   3. responde 200 na hora                                        │
 │   4. depois da resposta (waitUntil): descobre o usuário,         │
 │      GET /v2/transactions, cria transacoes/{id}                  │
 └──────────────────────────────┬───────────────────────────────────┘
                 ┌──────────────┴───────────────┐
                 ▼                              ▼
 ┌───────────────────────────────┐  ┌───────────────────────────────┐
 │ lib/push.js → API do Telegram │  │ Firestore: transacoes/{id}    │
 │ → app do Telegram no iPhone   │  │ → o app mostra a compra na    │
 │   APITA              ETAPA B  │  │   lista sozinho (simulador)   │
 └───────────────────────────────┘  └───────────────────────────────┘

 Além disso (ETAPA D): /api/gerarConnectToken, /api/buscarContas e
 /api/buscarTransacoes, que o app chama para conectar o banco e para
 o botão "Sincronizar Pluggy". Hoje elas não existem no seu projeto.
```

**A mensagem que vai chegar no Telegram:**

> **Desenrola Agora** (o seu bot)
> Compra identificada
> Compra de R$ 23,99 identificada em [Loja] → Categoria: [X]

### O que esperar do tempo de chegada

O webhook elimina o botão "Sincronizar", mas **não torna o Open Finance instantâneo**. Como o seu `registro_gastos_meios_pagamento.md` explica (seção 1.2), a compra só chega quando o banco a expõe e a Pluggy sincroniza a conta. Isso pode levar de minutos a dias, conforme o banco e o meio de pagamento. A partir do momento em que a Pluggy avisa, o nosso caminho até o Telegram leva poucos segundos.

---


## Estrutura de arquivos ao final da Fase 1

O repositório tem **duas partes separadas**, lado a lado na raiz `/Users/cw/Documents/app_desenrola_agora/`: o app iOS e a pasta `backend/`. Uma não fica dentro da outra, e nenhuma fica dentro do `.xcodeproj`.

```
/Users/cw/Documents/app_desenrola_agora/
│
├── app_desenrola_agora.xcodeproj        projeto do Xcode (não colocar nada aqui dentro)
│
├── app_desenrola_agora/                 PARTE 1: app iOS
│
└── backend/                             PARTE 2: servidor na Vercel
```

#### Parte 1: app iOS (`app_desenrola_agora/`)

```
app_desenrola_agora/
│
├── App/
│   ├── FinanceApp.swift                 NÃO MEXER nesta fase
│   ├── RootView.swift                   EDITAR  · Etapa D (salvar conta e cartão)
│   ├── AppDelegate.swift                já criado · adormecido (push da Apple, futuro)
│   └── Notifications/
│       └── PushTokenStore.swift         já criado · adormecido (push da Apple, futuro)
│
├── Pluggy/
│   ├── PluggyAPIClient.swift            EDITAR  · Etapa D (endereço do servidor)
│   ├── PluggyModels.swift               EDITAR  · Etapa D (despesa ou receita)
│   └── (demais arquivos)                não mudam
│
└── (Components, Config, Models...)      não mudam
```

> **A pasta `backend/` nunca fica dentro de `app_desenrola_agora/` nem do `.xcodeproj`, e não aparece na barra lateral do Xcode.** Se aparecer, clique com o botão direito nela → **Delete** → **Remove Reference** (nunca "Move to Trash").

#### Parte 2: servidor (`backend/`)

- **`api/`**: cada arquivo vira um **endereço público**. Por exemplo, `backend/api/pushTeste.js` responde em `https://desenrolaagoraapp.vercel.app/api/pushTeste`.
- **`lib/`**: código **interno**, usado pelos arquivos da `api/`. Nada aqui vira endereço.

```
backend/
│
├── package.json                         já existe
├── package-lock.json                    já existe
├── .gitignore                           já existe
├── node_modules/                        já existe (não mexa)
│
├── api/                                 ENDEREÇOS PÚBLICOS
│   ├── pushTeste.js                     Etapa B · apagado na G
│   ├── pluggyWebhook.js                 Etapa C · substituído na E
│   ├── gerarConnectToken.js             Etapa D
│   ├── buscarContas.js                  Etapa D
│   └── buscarTransacoes.js              Etapa D
│
└── lib/                                 CÓDIGO INTERNO
    ├── push.js                          Etapa B
    ├── firebase.js                      Etapa C
    ├── auth.js                          Etapa D
    ├── donos.js                         Etapa D
    ├── webhook/
    │   ├── roteador.js                  Etapa C (código do seu guia de arquitetura)
    │   └── processar.js                 Etapa E
    └── pluggy/
        ├── cliente.js                   Etapa D
        └── mapper.js                    Etapa E
```

| Caminho completo | Passo | Endereço público |
|---|---|---|
| `backend/api/pushTeste.js` | B (apagado na G) | `/api/pushTeste` |
| `backend/api/pluggyWebhook.js` | C e E | `/api/pluggyWebhook` |
| `backend/api/gerarConnectToken.js` | D | `/api/gerarConnectToken` |
| `backend/api/buscarContas.js` | D | `/api/buscarContas` |
| `backend/api/buscarTransacoes.js` | D | `/api/buscarTransacoes` |
| `backend/lib/push.js` | B | — (interno) |
| `backend/lib/firebase.js` | C | — (interno) |
| `backend/lib/auth.js` | D | — (interno) |
| `backend/lib/donos.js` | D | — (interno) |
| `backend/lib/webhook/roteador.js` | C | — (interno) |
| `backend/lib/webhook/processar.js` | E | — (interno) |
| `backend/lib/pluggy/cliente.js` | D | — (interno) |
| `backend/lib/pluggy/mapper.js` | E | — (interno) |

---


## Segredos: onde ficam e onde nunca podem ficar

Todos os segredos ficam nas **variáveis de ambiente da Vercel**. Nunca no código, nunca no GitHub e nunca no chat.

| Variável | O que é | Criada no |
|---|---|---|
| `TELEGRAM_BOT_TOKEN` | Token do seu bot. Quem tiver o token manda mensagens em nome do bot. | Etapa B |
| `TELEGRAM_CHAT_ID` | Número da sua conversa com o bot (para onde as mensagens vão) | Etapa B |
| `PUSH_TEST_SECRET` | Senha do endpoint de teste | Etapa B |
| `FIREBASE_SERVICE_ACCOUNT_BASE64` | Chave de serviço do Firebase. **Dá acesso total ao seu Firebase.** | Etapa C |
| `WEBHOOK_SECRET` | Senha que a Pluggy manda em todo webhook | Etapa C |
| `PLUGGY_CLIENT_ID` e `PLUGGY_CLIENT_SECRET` | Credenciais da sua aplicação na Pluggy | Etapa D |

> Se algum segredo vazar (colado no chat, em um print ou em um commit), troque-o imediatamente: gere um valor novo, atualize a variável na Vercel e publique de novo. O token do Telegram é trocado no próprio @BotFather, com o comando `/revoke`.

---


## Pendências conhecidas (fora da Fase 1, já anotadas)

| # | Pendência | Quando resolver |
|---|---|---|
| 1 | **Notificação pelo Telegram:** o valor e a loja passam pelos servidores do Telegram. Aceitável para os seus próprios dados; para outras pessoas, o certo é o push do próprio app. | No lançamento (veja "Quando for lançar o app") |
| 2 | **Toda mensagem vai para o seu chat** (`TELEGRAM_CHAT_ID`), mesmo as do usuário de teste do F4. | No lançamento |
| 3 | **Sem nova tentativa automática:** se o processamento de um evento falhar depois da resposta, ele fica com `status: "erro"` e a Pluggy não reenvia (ela já recebeu o 200). Por enquanto, o botão "Sincronizar" cobre a falha. | Quando aparecer o primeiro `erro` real |
| 4 | **Eventos `transactions/updated` e `deleted`** não são tratados (estorno, compra do cartão que muda de `PENDING` para `POSTED`). | Junto com `Dedup` e lápides do seu guia |
| 5 | **Reconectar um banco duplica transações** (item novo, IDs novos). | Junto com `Dedup` (casamento por `providerId`) |
| 6 | **Categoria chega como "Outros"** (ou em inglês, se a Pluggy mandar). | Fase 2: motor de categorização |
| 7 | **O botão "Sincronizar" reescreve o documento inteiro** (`setData` sem `merge`) e desfaz uma categoria editada à mão. | Fase 2 (`categorySource == .user`) |
| 8 | **Pagamento de fatura na conta corrente** notifica como se fosse compra. | Fase 2 (`internalTransfer` do guia) |
| 9 | **App instalado no iPhone pela conta gratuita expira em 7 dias.** Só importa se você instalar no aparelho. | Ao assinar o programa da Apple |

---


## Custo

| Serviço | Plano | Custo |
|---|---|---|
| Vercel | Hobby (uso pessoal e não comercial) | Zero, sem cartão |
| Firebase | Spark (login e Firestore) | Zero, sem cartão. O Firestore tem cotas diárias; a primeira conexão de um banco grava centenas de transações e ainda cabe com folga. |
| Telegram | Bot API | Zero |
| Apple | Conta gratuita (Personal Team) | Zero |
| Pluggy | O seu plano com a Pluggy | Independente deste guia |

---


## Quando for lançar o app

Antes de liberar o app para outras pessoas ou cobrar por ele:

1. **Apple Developer Program** (pago): necessário para o push do próprio app e para publicar na App Store.
2. **Ligar o push do app:** criar a chave APNs, adicionar as capabilities, adicionar a linha `@UIApplicationDelegateAdaptor` no `FinanceApp.swift` (os arquivos adormecidos já estão prontos) e trocar o `lib/push.js` pela versão com Firebase Cloud Messaging (está no guia `fase1_webhook_push_vercel.md`, item 1.7). O resto do servidor não muda, porque as funções têm os mesmos nomes.
3. **Servidor comercial:** a Vercel Hobby não pode ser usada em produto comercial. Migre para o Firebase Blaze (guia `fase1_webhook_push_passo_a_passo.md`) ou para a Vercel Pro.
4. **Privacidade no logout:** ao sair da conta, remover o token de push do aparelho do usuário anterior.
5. **Revisão de segurança geral.**

---


## Fontes

Documentação oficial da Pluggy, consultada em 03/11/2026:

- Webhooks (eventos, payloads, `clientUserId` só em `item/*` e descartado fora de `options`, prazo de 10 s, tentativas e códigos não reenviados, headers só via API): <https://docs.pluggy.ai/pt/docs/developer-tools/webhooks-ref.md>
- `GET /v2/transactions` (parâmetros `accountId`, `createdAtFrom`, cursor `next`): <https://docs.pluggy.ai/pt/reference/transaction/transactions-list-by-cursor>
- Remoção do `GET /transactions` antigo em 31/12/2026: <https://docs.pluggy.ai/pt/reference/transactions-list>

Vercel e Firebase, consultados em 04/11/2026:

- Plano Hobby da Vercel (gratuito, uso pessoal e não comercial): <https://vercel.com/docs/plans/hobby>
- Planos do Firebase (Spark e Blaze): <https://firebase.google.com/docs/projects/billing/firebase-pricing-plans>
- Telegram Bot API (`getUpdates`, `sendMessage`): <https://core.telegram.org/bots/api>

Documentos do projeto:

- `registro_gastos_meios_pagamento.md`: roteador do webhook (seção 1.4), latência do Open Finance (seção 1.2), armadilhas 1, 3 e 7 (seção 0.1).

