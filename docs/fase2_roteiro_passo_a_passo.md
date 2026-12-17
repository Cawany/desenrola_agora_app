# Fase 2: roteiro passo a passo

## App Desenrola Agora · categorização inteligente, custo zero

> Versão 1.0 · 04/12/2026 · Continua a Fase 1 (concluída em 03/12/2026). Mesmo formato: cada passo começa com uma **faixa dizendo onde você trabalha**.

---

## Legenda: onde cada passo acontece

Todo passo começa com uma destas faixas. **Olhe a faixa antes de fazer qualquer coisa.**

| Faixa | Onde | O que você faz lá |
|---|---|---|
| 💻 **TERMINAL** | App **Terminal** do Mac | Copia o bloco cinza **inteiro**, cola no Terminal e tecla **Enter**. Nada de Xcode. |
| 🔨 **XCODE** | O projeto do app no **Xcode** | Abre o arquivo indicado, troca o conteúdo indicado e salva com **Cmd+S**. Nada de Terminal. |
| 🌐 **NAVEGADOR** | Um **site** (Firebase Console, Vercel) | Clica nos menus indicados |
| 📱 **IPHONE** | O seu **celular** | Usa o Telegram |

**Regras que continuam valendo:**

- Tudo o que fica em **`backend/`** é feito **só no Terminal**. Tudo o que fica em **`app_desenrola_agora/`** é feito **só no Xcode**.
- Blocos do Terminal que criam arquivos começam com `cd ...` e `cat > ... <<'EOF'` e terminam na linha **`EOF`**. Copie **do `cd` até o `EOF`**. O Terminal não mostra mensagem nenhuma: é normal. Se aparecer `heredoc>`, digite `EOF`, tecle Enter e cole o bloco de novo.
- Toda mudança no servidor só vale depois de `vercel --prod`.
- **No Xcode, nesta fase, a maioria dos passos troca o arquivo inteiro:** clique no arquivo, **Cmd+A** (seleciona tudo), **Delete**, cole o bloco do roteiro e **Cmd+S**. É mais seguro do que caçar linhas.

---

## O que a Fase 2 entrega

Hoje a categoria vem da Pluggy: às vezes "Outros", às vezes em inglês, e depois do período de teste a Pluggy pode nem mandar (a categorização dela é paga). Ao fim desta fase:

1. **O servidor categoriza sozinho, em português**, com regras gratuitas: memória do favorecido, dicionário de marcas, código da loja no cartão (MCC) e, quando vier, a categoria da Pluggy traduzida.
2. **A mensagem do Telegram já chega com a categoria certa:** "Compra de R$ 23,99 identificada em PAG*IFOOD → Categoria: Delivery".
3. **Você corrige uma categoria no app com um toque** e pode marcar **"Lembrar"**: as próximas transações do mesmo favorecido (o aluguel, a conta de luz, a diarista) já chegam certas.
4. **A categoria que você escolheu nunca é desfeita**, nem pelo webhook, nem pelo botão "Sincronizar" (que agora passa pelo servidor).
5. **Pagamento de fatura e transferência entre as suas contas não contam como gasto.** Hoje, pagar a fatura soma de novo compras que já tinham contado.

### Como o motor decide (a primeira regra que responder vence)

| # | Regra | Exemplo | `categoriaFonte` gravada |
|---|---|---|---|
| 0 | **Você escolheu à mão** | Você trocou para "Moradia" | `usuario` (o servidor nunca mexe) |
| 1 | **Memória do favorecido** | Pix para "Imobiliária Lar" → Moradia | `regra` |
| 2 | **Regras estruturais** | "PAGAMENTO FATURA" → Pagamento de fatura | `estrutural` |
| 3 | **Entrada de dinheiro** | Salário, estorno → Receitas | `padrao` |
| 4 | **Dicionário de marcas** | IFOOD → Delivery · UBER → Transporte por app | `marca` |
| 5 | **MCC do cartão** | Código 5812 → Restaurantes | `mcc` |
| 6 | **Categoria da Pluggy** | "Food delivery" → Delivery | `pluggy` |
| 7 | **Transferência genérica** | Pix para pessoa sem memória → Transferências | `padrao` |
| 8 | **Nada casou** | → Outros | `padrao` |

O campo `categoriaFonte == "usuario"` é o `categorySource == .user` do seu documento de arquitetura.

---

## Decisões da Fase 2 (e por quê)

| Decisão | Por quê |
|---|---|
| **Um cérebro só, no servidor.** O motor fica em `backend/lib/categorias/`. | O webhook e o Telegram precisam da categoria antes do app abrir. Com o motor também no app, as duas cópias iam divergir. |
| **O botão "Sincronizar" passa a chamar o servidor** (`/api/sincronizar`). | Hoje o app grava o documento inteiro (`setData` sem merge) e desfaz a categoria editada. O servidor grava campo a campo e protege a sua escolha. |
| **Palavra inteira no dicionário.** | Acaba com os falsos positivos atuais: "net" casando com "Netflix", "oi" dentro de outras palavras, "99" em qualquer número. |
| **CPF/CNPJ do favorecido guardado só como resumo** (`doc_` + 24 letras). | A memória funciona igual, mas o documento da pessoa nunca fica gravado (LGPD: dado pessoal mínimo). |
| **A categoria da Pluggy vira só mais uma pista, e não a principal.** | Depois do teste, a categorização da Pluggy é paga e o campo pode vir vazio. O motor funciona sem ela. |
| **Catálogo com 21 categorias e o mesmo `id` no servidor e no app.** | O app mostra nome, cor e ícone; o servidor decide. O `id` é o contrato entre os dois. |
| **Nada de ferramenta nova.** Os testes usam o `node --test`, que já vem no Node 22. | Restrição de custo e de ferramentas. |

### Catálogo (contrato entre servidor e app)

| `id` | Nome no app | Conta no "Gasto do mês"? |
|---|---|---|
| `mercado` | Mercado | Sim |
| `restaurantes` | Restaurantes | Sim |
| `delivery` | Delivery | Sim |
| `transporte` | Transporte | Sim |
| `transporte_app` | Transporte por app | Sim |
| `compras_online` | Compras online | Sim |
| `compras` | Compras | Sim |
| `assinaturas` | Assinaturas | Sim |
| `lazer` | Lazer | Sim |
| `moradia` | Moradia | Sim |
| `contas_de_casa` | Contas de casa | Sim |
| `celular_internet` | Celular/Internet | Sim |
| `saude` | Saúde | Sim |
| `educacao` | Educação | Sim |
| `tarifas` | Tarifas e juros | Sim |
| `transferencias` | Transferências | Sim |
| `pagamento_fatura` | Pagamento de fatura | **Não** |
| `entre_minhas_contas` | Entre minhas contas | **Não** |
| `investimentos` | Investimentos | **Não** |
| `receitas` | Receitas | (é entrada) |
| `outros` | Outros | Sim |

`delivery`, `transporte_app`, `compras_online`, `assinaturas` e `restaurantes` são os candidatos a "vazamento" da Fase 3. Separá-los agora é o que vai permitir a tela "Vazamentos vs. Sonhos".

---

## Onde você está

| Etapa | Situação |
|---|---|
| **A** · Motor de categorização (servidor, sem publicar) | ⏳ Próxima |
| **B** · Webhook usando o motor | ⏳ |
| **C** · Endereço `/api/sincronizar` | ⏳ |
| **D** · Regras do Firestore | ⏳ |
| **E** · App: catálogo novo, tela de correção e Sincronizar pelo servidor | ⏳ |
| **F** · Corrigir categoria e memória do favorecido | ⏳ |
| **G** · Teste ponta a ponta | ⏳ |

> ⚠️ **Entre a Etapa B e a Etapa E, não aperte "Sincronizar Pluggy" no app.** O botão antigo regrava o documento inteiro e apaga os campos novos que o servidor acabou de gravar. Não estraga nada (o próximo Sincronizar da Etapa E recoloca tudo), mas confunde os testes.

### Conferência rápida (sempre que tiver dúvida)

💻 **TERMINAL** · Mostra **OK**, **COM ERRO** (colado pela metade: cole de novo) ou **FALTA**. O primeiro **FALTA** é o próximo a criar.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
for f in lib/categorias/catalogo.js lib/categorias/texto.js lib/categorias/marcas.js lib/categorias/mcc.js lib/categorias/pluggy.js lib/categorias/motor.js testes/motor.test.js lib/categorias/regras.js lib/transacoes/gravar.js lib/pluggy/mapper.js lib/webhook/processar.js api/sincronizar.js; do if [ -f "$f" ]; then node --check "$f" 2>/dev/null && echo "OK         $f" || echo "COM ERRO   $f"; else echo "FALTA      $f"; fi; done
grep -q "categorizar" lib/pluggy/mapper.js && echo "OK         mapper.js já é a versão da Fase 2" || echo "PENDENTE   mapper.js ainda é a versão da Fase 1 (passo B3)"
```

---

## Mapa completo: cada passo e onde ele é feito

| Etapa | Passo | Onde | O que é |
|---|---|---|---|
| A | A1 a A7 | 💻 Terminal | Criar 6 arquivos do motor e 1 de testes |
| A | A8 | 💻 Terminal | **Teste da Etapa A** (11 testes passando) |
| B | B1 a B4 | 💻 Terminal | Criar 2 arquivos, trocar 2 |
| B | B5 | 💻 Terminal | Conferir e publicar |
| B | B6 | 🌐 Navegador, depois 💻 Terminal e 📱 iPhone | **Teste da Etapa B** |
| C | C1 e C2 | 💻 Terminal | Criar `api/sincronizar.js` e publicar |
| C | C3 | 💻 Terminal | **Teste da Etapa C** |
| D | D1 e D2 | 🌐 Navegador | Regras do Firestore e **teste da Etapa D** |
| E | E1 a E11 | 🔨 **Xcode** | Trocar 8 arquivos, criar 2, compilar |
| E | E12 | 🔨 Xcode (simulador) | **Teste da Etapa E** |
| F | F1 a F3 | 🔨 Xcode (simulador) e 🌐 Navegador | **Teste da Etapa F** |
| G | G1 e G2 | 🌐 Navegador, 💻 Terminal e 📱 iPhone | **Teste final** |

**Repare:** o Xcode aparece num bloco só (Etapas E e F). Até a Etapa D, é tudo Terminal e Navegador.

---

# Parte 1: roteiro

---

## Etapa A: o motor de categorização

**Onde, nesta etapa:** só 💻 Terminal. **Nada é publicado ainda:** você cria os arquivos e testa no seu Mac.

**O que é:** seis arquivos pequenos, cada um com uma responsabilidade, mais um arquivo de testes que confere o motor com exemplos reais (iFood, Uber, Netflix, Pix do aluguel...).

| Arquivo | O que faz |
|---|---|
| `catalogo.js` | A lista das 21 categorias (o contrato com o app) |
| `texto.js` | Padroniza o texto ("Pag*iFood" → "PAG IFOOD") e compara palavras inteiras |
| `marcas.js` | O dicionário de marcas. **É o arquivo que você mais vai editar no futuro.** |
| `mcc.js` | Tabela do código da loja no cartão |
| `pluggy.js` | Tradutor da categoria da Pluggy (inglês → catálogo) |
| `motor.js` | Junta tudo, na ordem da tabela "Como o motor decide" |

### A1 · Criar as pastas e o `lib/categorias/catalogo.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
mkdir -p lib/categorias
cat > lib/categorias/catalogo.js <<'EOF'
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
EOF
```

### A2 · Criar `lib/categorias/texto.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/categorias/texto.js <<'EOF'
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
EOF
```

### A3 · Criar `lib/categorias/marcas.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

**A ordem dos grupos importa:** o primeiro que casar vence. Por isso "Assinaturas" vem antes de "Compras online" ("AMAZON PRIME" é assinatura, "AMAZON" sozinho é compra) e "Compras online" vem antes de "Mercado" ("MERCADO LIVRE" não é supermercado).

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/categorias/marcas.js <<'EOF'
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
EOF
```

### A4 · Criar `lib/categorias/mcc.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/categorias/mcc.js <<'EOF'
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
EOF
```

### A5 · Criar `lib/categorias/pluggy.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/categorias/pluggy.js <<'EOF'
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
EOF
```

### A6 · Criar `lib/categorias/motor.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/categorias/motor.js <<'EOF'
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
EOF
```

### A7 · Criar `testes/motor.test.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

A pasta `testes/` não vira endereço público: a Vercel só publica o que está em `api/`.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
mkdir -p testes
cat > testes/motor.test.js <<'EOF'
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
EOF
```

> O teste "mapper grava os campos novos" usa o `mapper.js` da Fase 2, que você só cria no passo B3. **Até lá, esse teste falha. É esperado.**

### A8 · Marco A: o motor acerta os exemplos?
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
node --test testes/motor.test.js
```

**Resultado esperado:** no fim aparece `# pass 10` e `# fail 1`. O único que falha é **"mapper grava os campos novos sem quebrar os antigos"** (ele passa depois do B3).

| Se aparecer | O que fazer |
|---|---|
| `Cannot find module '../lib/categorias/...'` | Algum arquivo do A1 ao A6 não foi criado. Rode a "Conferência rápida". |
| `SyntaxError` | Um bloco foi colado pela metade. Cole de novo o arquivo indicado na mensagem. |
| Outro teste com `not ok` | Me mande o nome do teste e as linhas `expected` e `actual`. |

- [ ] **Marco A concluído**

---

## Etapa B: o webhook usando o motor

**Onde, nesta etapa:** B1 a B5 no 💻 Terminal · B6 no 🌐 Navegador, 💻 Terminal e 📱 iPhone.

**O que muda:** o webhook passa a (1) ler a memória do favorecido, (2) categorizar com o motor, (3) gravar sem desfazer a sua escolha e (4) não avisar no Telegram quando for pagamento de fatura, transferência entre as suas contas ou investimento.

### B1 · Criar `lib/categorias/regras.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Lê a memória do favorecido que o app grava em `usuarios/{uid}/regrasCategoria`.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/categorias/regras.js <<'EOF'
const { getFirestore } = require("firebase-admin/firestore");

/** Memória do favorecido: usuarios/{uid}/regrasCategoria/{chave} = { categoriaId, ... }.
 *  O app grava quando a usuária corrige uma categoria e marca "Lembrar".
 *  Lida UMA vez por evento ou sincronização, e devolvida como Map chave → categoriaId. */
async function carregarRegras(uid) {
  const snap = await getFirestore()
    .collection("usuarios").doc(uid)
    .collection("regrasCategoria")
    .get();
  return new Map(snap.docs.map((doc) => [doc.id, doc.get("categoriaId")]));
}

module.exports = { carregarRegras };
EOF
```

### B2 · Criar `lib/transacoes/gravar.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

É **o guardião da sua escolha**. O webhook e o novo "Sincronizar" gravam por aqui, e ele nunca troca uma categoria com `categoriaFonte: "usuario"`. De quebra, só grava o que mudou, para poupar a cota gratuita do Firestore.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
mkdir -p lib/transacoes
cat > lib/transacoes/gravar.js <<'EOF'
const { getFirestore } = require("firebase-admin/firestore");

const CAMPOS_DA_CATEGORIA = ["categoria", "categoriaId", "categoriaFonte"];
const LOTE = 100; // documentos lidos e gravados por vez

function mudou(antigo, novo) {
  return Object.keys(novo).some(
    (campo) => JSON.stringify(antigo[campo] ?? null) !== JSON.stringify(novo[campo] ?? null),
  );
}

/** Grava transações já mapeadas em transacoes/{id}. Usado pelo webhook E pelo botão "Sincronizar".
 *  Regras:
 *  - não existe → cria (conta como "nova"; só as novas geram aviso no Telegram);
 *  - existe e a categoria foi escolhida pela usuária (categoriaFonte "usuario") → atualiza o resto,
 *    mas NUNCA a categoria;
 *  - existe e nada mudou → não grava (economiza a cota gratuita do Firestore);
 *  - existe e é de outro usuário → não toca. */
async function gravarTransacoes(docs) {
  const db = getFirestore();
  const resumo = { novas: [], atualizadas: 0, preservadas: 0, iguais: 0, ignoradas: 0 };
  const unicos = [...new Map(docs.map((doc) => [doc.id, doc])).values()];

  for (let i = 0; i < unicos.length; i += LOTE) {
    const lote = unicos.slice(i, i + LOTE);
    const refs = lote.map((doc) => db.collection("transacoes").doc(doc.id));
    const snaps = await db.getAll(...refs);
    const batch = db.batch();
    let escritas = 0;

    snaps.forEach((snap, j) => {
      const doc = lote[j];
      if (!snap.exists) {
        batch.create(refs[j], doc);
        resumo.novas.push(doc);
        escritas++;
        return;
      }

      const antigo = snap.data();
      if (antigo.userId !== doc.userId) {
        resumo.ignoradas++;
        return;
      }

      const novo = { ...doc };
      delete novo.origem; // a origem é de quando o documento nasceu
      const editadaAMao = antigo.categoriaFonte === "usuario";
      if (editadaAMao) for (const campo of CAMPOS_DA_CATEGORIA) delete novo[campo];

      const alterou = mudou(antigo, novo);
      if (alterou) {
        batch.set(refs[j], novo, { merge: true });
        escritas++;
      }
      if (editadaAMao) resumo.preservadas++;
      else if (alterou) resumo.atualizadas++;
      else resumo.iguais++;
    });

    if (escritas > 0) await batch.commit();
  }
  return resumo;
}

module.exports = { gravarTransacoes };
EOF
```

### B3 · Substituir `lib/pluggy/mapper.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Este bloco **substitui** o arquivo da Fase 1 (passo E1). Os campos que o app lê continuam iguais; entram 6 campos novos.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/pluggy/mapper.js <<'EOF'
const { categorizar } = require("../categorias/motor");

/** Forma de pagamento legível. Cartão de crédito vem do tipo da CONTA (CREDIT). */
function formaDePagamento(tx, isCartao) {
  if (isCartao) return "CREDITO";
  const metodo = tx.paymentData?.paymentMethod ?? tx.operationType ?? "";
  if (metodo === "CARTAO") return "DEBITO"; // em conta corrente, CARTAO = compra no débito
  return metodo; // PIX, TED, BOLETO...
}

/** Transação da Pluggy → documento no formato da `Transacao` do app.
 *  `regras`: memória do favorecido (Map chave → categoriaId). `origem`: "webhook" ou "sincronizar". */
function paraTransacao(tx, { uid, conta, regras = new Map(), origem = "webhook" }) {
  const isCartao = conta.type === "CREDIT";
  // Em compra parcelada no cartão, a data da compra vem em creditCardMetadata.purchaseDate.
  const dataCompra = tx.creditCardMetadata?.purchaseDate ?? tx.date;
  const cat = categorizar(tx, { conta, regras });

  return {
    // Campos que o app lê (Transacao.swift)
    id: tx.id,
    userId: uid,
    valor: Math.round(Math.abs(tx.amount) * 100) / 100,
    loja: tx.description || "Sem descrição",
    categoria: cat.categoria,
    banco: conta.name || "Open Finance",
    formaPagamento: formaDePagamento(tx, isCartao),
    data: Date.parse(dataCompra) || Date.now(),
    // Sentido pelo `type`, NUNCA pelo sinal: no cartão a Pluggy inverte o sinal.
    tipo: tx.type === "DEBIT" ? "DESPESA" : "RECEITA",

    // Fase 2: categorização
    categoriaId: cat.categoriaId,
    categoriaFonte: cat.categoriaFonte,
    favorecidoChave: cat.favorecidoChave,
    favorecidoNome: cat.favorecidoNome,
    categoriaPluggy: tx.category ?? null,
    mcc: tx.creditCardMetadata?.payeeMCC ?? null,

    // Campos extras: preparam a migração para `Expense`.
    origem,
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

### B4 · Substituir `lib/webhook/processar.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

Este bloco **substitui** o arquivo da Fase 1 (passo E2). O `api/pluggyWebhook.js` **não muda**.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > lib/webhook/processar.js <<'EOF'
const { FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");
const { planejar } = require("./roteador");
const { paraTransacao } = require("../pluggy/mapper");
const { uidDoItem } = require("../donos");
const { carregarRegras } = require("../categorias/regras");
const { categoriaPorId } = require("../categorias/catalogo");
const { gravarTransacoes } = require("../transacoes/gravar");
const { enviarPushCompra, enviarPushResumo } = require("../push");

const LIMITE_PUSH_INDIVIDUAL = 3;                      // acima disso, uma notificação de resumo
const JANELA_NOTIFICACAO_MS = 3 * 24 * 60 * 60 * 1000; // só compras dos últimos 3 dias

function deveNotificar(doc, { modoTeste }) {
  if (doc.tipo !== "DESPESA") return false;                            // só saídas de dinheiro
  if (categoriaPorId(doc.categoriaId)?.contaNoTotal === false) return false; // fatura, entre contas, investimento
  if (modoTeste) return true;                                          // teste manual: ignora a data
  return Date.now() - doc.data <= JANELA_NOTIFICACAO_MS;
}

/** Processa um evento já gravado em webhookEvents/{eventId}. */
async function processarEvento(eventoRef, evento, pluggy) {
  const payload = evento.payload ?? {};
  const plano = planejar(payload);

  if (plano.acao !== "buscarNovas") {
    await eventoRef.update({
      status: "ignorado",
      motivo: `Só tratamos transactions/created (recebido: ${evento.evento})`,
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
  const regras = await carregarRegras(uid);

  const docs = recebidas.map((tx) => paraTransacao(tx, { uid, conta, regras, origem: "webhook" }));
  const resumo = await gravarTransacoes(docs);

  const modoTeste = payload._teste === true;
  const paraNotificar = resumo.novas.filter((doc) => deveNotificar(doc, { modoTeste }));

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
    novas: resumo.novas.length,
    atualizadas: resumo.atualizadas,
    preservadas: resumo.preservadas,
    notificadas: paraNotificar.length,
    processadoEm: FieldValue.serverTimestamp(),
  });
}

module.exports = { processarEvento };
EOF
```

### B5 · Conferir e publicar
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
for f in lib/categorias/regras.js lib/transacoes/gravar.js lib/pluggy/mapper.js lib/webhook/processar.js; do node --check "$f" || echo "ERRO em $f"; done; echo "Conferência terminada"
node --test testes/motor.test.js
```

**Resultado esperado:** `Conferência terminada` sem nenhuma linha `ERRO`, e agora `# pass 11` e `# fail 0`.

**Só se os dois resultados vierem certos**, publique:

```bash
vercel --prod
```

**Resultado esperado:** a linha `Aliased` com `https://desenrolaagoraapp.vercel.app`.

### B6 · Marco B: o Telegram chega com a categoria em português?
> 🌐 **NAVEGADOR**, depois 💻 **TERMINAL** e 📱 **IPHONE**

É o mesmo teste do E6 da Fase 1, agora conferindo a categoria.

**Parte 1 · Preparar (🌐 Firebase Console → Firestore Database → Dados)**

1. Em `usuarios` → o seu `uid` → `contasConectadas`, abra a conta com `tipo: "BANK"` e anote o **nome do documento** (`accountId`) e o campo **`itemId`**. (Não são segredos.)
2. Em `transacoes`, escolha uma **despesa** sua da conta corrente (vermelha no app) e **anote a `loja`**. Uma conta de consumo, como a da operadora de celular, é a melhor escolha: ela testa o dicionário de marcas. **Evite** "PAGAMENTO FATURA" (não gera aviso, de propósito) e as que aparecem em verde no app (são receitas). Exclua o documento (três pontinhos → **Excluir documento**).

   > **Para achar sem abrir documento por documento:** na aba **Dados**, clique no ícone de **filtro** ao lado do nome da coleção `transacoes` e filtre por `tipo` **==** `DESPESA` (texto, sem aspas, em maiúsculas). Só aparecem as despesas. Para mais de uma condição ao mesmo tempo, use a aba **Query builder** (pode aparecer como "Criador de consultas") → **Add to query** uma vez para cada condição → **Run**. Se aparecer "Não há resultados", confira as maiúsculas: o Firestore diferencia `DESPESA` de `Despesa`.

**Parte 2 · Disparar o webhook (💻 Terminal)**

O primeiro comando pede a senha do webhook **sem mostrá-la na tela** (cole da sua nota protegida). Os dois seguintes pedem o `itemId` e o `accountId` da Parte 1.

```bash
read -rs "WEBHOOK_SECRET?Cole a senha do webhook e tecle Enter: "; echo; echo "Senha guardada: ${#WEBHOOK_SECRET} caracteres"
read -r "ITEM_ID?Cole o itemId e tecle Enter: "
read -r "ACCOUNT_ID?Cole o accountId e tecle Enter: "
```

Deve aparecer `Senha guardada: 64 caracteres`. Agora, **na mesma janela**:

```bash
curl -i -X POST "https://desenrolaagoraapp.vercel.app/api/pluggyWebhook" \
  -H "Content-Type: application/json" \
  -H "x-webhook-secret: $WEBHOOK_SECRET" \
  -d "{\"event\":\"transactions/created\",\"eventId\":\"teste-f2-b6-001\",\"itemId\":\"$ITEM_ID\",\"accountId\":\"$ACCOUNT_ID\",\"transactionsCreatedAtFrom\":\"2020-01-01T00:00:00.000Z\",\"_teste\":true}"
```

**Resultado esperado:**
- 💻 O Terminal mostra `200` e `ok`.
- 📱 O Telegram apita com a categoria **em português**, por exemplo: "Compra de R$ X identificada em [a loja] → Categoria: **Transferências**".
- 🌐 Em `webhookEvents/teste-f2-b6-001`: `status: "processado"`, `novas: 1` e `notificadas: 1`. O campo `atualizadas` mostra quantas transações antigas dessa conta ganharam categoria nova: **o webhook de teste também recategoriza o histórico da conta.**
- 🌐 A transação recriada em `transacoes` tem os campos novos: `categoriaId`, `categoriaFonte`, `favorecidoChave` e `favorecidoNome`.

Para repetir, apague outra despesa e troque o `eventId` (`teste-f2-b6-002`...).

| `webhookEvents/...` mostra | O que fazer |
|---|---|
| `status: "erro"` com `Cannot find module` | Algum arquivo do B1 ao B4 faltou ou foi publicado antes de existir: confira e rode `vercel --prod` de novo |
| `novas: 1` e `notificadas: 0` | A transação apagada era receita, pagamento de fatura ou entre contas (não avisam) |
| `novas: 0` | A transação não foi apagada, ou é de outra conta (use o `accountId` do cartão) |
| O Terminal mostra `401` | Senha diferente da cadastrada na Vercel |

- [ ] **Marco B concluído**

---

## Etapa C: o endereço `/api/sincronizar`

**Onde, nesta etapa:** só 💻 Terminal.

**O que é:** o endereço que o botão "Sincronizar Pluggy" do app vai chamar na Etapa E. Ele faz para **todas** as contas conectadas o que o webhook faz para uma: busca, categoriza e grava protegendo a sua escolha. Ele **não** manda Telegram.

### C1 · Criar `api/sincronizar.js`
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
cat > api/sincronizar.js <<'EOF'
require("../lib/firebase");
const { getFirestore } = require("firebase-admin/firestore");
const { uidDaRequisicao } = require("../lib/auth");
const { clientePluggy } = require("../lib/pluggy/cliente");
const { ehDonoDoItem } = require("../lib/donos");
const { paraTransacao } = require("../lib/pluggy/mapper");
const { carregarRegras } = require("../lib/categorias/regras");
const { gravarTransacoes } = require("../lib/transacoes/gravar");

/** POST /api/sincronizar — o novo botão "Sincronizar" do app.
 *  Busca as transações de TODAS as contas conectadas da usuária, categoriza com o mesmo motor
 *  do webhook e grava sem desfazer categoria editada à mão. Não manda Telegram. */
module.exports = async (req, res) => {
  if (req.method !== "POST") return res.status(405).json({ erro: "use POST" });

  const uid = await uidDaRequisicao(req);
  if (!uid) return res.status(401).json({ erro: "não autenticado" });

  try {
    const pluggy = clientePluggy();
    const contas = await getFirestore()
      .collection("usuarios").doc(uid)
      .collection("contasConectadas")
      .get();
    const regras = await carregarRegras(uid);

    const total = { contas: 0, falhas: 0, recebidas: 0, novas: 0, atualizadas: 0, preservadas: 0, iguais: 0 };

    for (const docConta of contas.docs) {
      const accountId = docConta.get("accountId") || docConta.id;
      try {
        const conta = await pluggy.buscarConta(accountId);
        // A conta precisa ser de um banco desta usuária (o itemId vem da Pluggy, não do app).
        if (!(await ehDonoDoItem(pluggy, conta.itemId, uid))) {
          total.falhas++;
          continue;
        }
        const recebidas = await pluggy.listarTransacoes(accountId);
        const docs = recebidas.map((tx) => paraTransacao(tx, { uid, conta, regras, origem: "sincronizar" }));
        const resumo = await gravarTransacoes(docs);

        total.contas++;
        total.recebidas += recebidas.length;
        total.novas += resumo.novas.length;
        total.atualizadas += resumo.atualizadas;
        total.preservadas += resumo.preservadas;
        total.iguais += resumo.iguais;
      } catch (erro) {
        console.error(`[sincronizar] conta ${accountId} falhou`, erro);
        total.falhas++;
      }
    }

    return res.status(200).json(total);
  } catch (erro) {
    console.error("[sincronizar]", erro);
    return res.status(502).json({ erro: "falha ao sincronizar" });
  }
};
EOF
```

### C2 · Conferir e publicar
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
cd /Users/cw/Documents/app_desenrola_agora/backend
node --check api/sincronizar.js && echo "Arquivo OK"
```

**Resultado esperado:** `Arquivo OK`. Então publique:

```bash
vercel --prod
```

### C3 · Marco C: o endereço está no ar e protegido?
> 💻 **TERMINAL** · Copie o bloco inteiro, cole no Terminal e tecle **Enter**. Nada de Xcode neste passo.

```bash
curl -s -o /dev/null -w "POST sem login: %{http_code}\n" -X POST "https://desenrolaagoraapp.vercel.app/api/sincronizar"
curl -s -o /dev/null -w "GET: %{http_code}\n" "https://desenrolaagoraapp.vercel.app/api/sincronizar"
```

**Resultado esperado:**

```
POST sem login: 401
GET: 405
```

`401` = está no ar e recusou porque não tem login (certo). `404` = o arquivo não foi publicado (refaça o C2). `500` = o servidor quebrou (veja `vercel logs desenrolaagoraapp.vercel.app`).

- [ ] **Marco C concluído**

---

## Etapa D: regras do Firestore

**Onde, nesta etapa:** só 🌐 Navegador.

**Por que esta etapa existe:** na Etapa F o **app** passa a gravar duas coisas novas: a categoria corrigida em `transacoes/{id}` e a memória em `usuarios/{uid}/regrasCategoria`. As regras precisam permitir isso **só para a dona dos dados**.

### D1 · Ajustar as regras
> 🌐 **NAVEGADOR** · Firebase Console → projeto **Desenrola App** → **Firestore Database** → aba **Regras**

1. **Antes de mexer, copie o texto inteiro das regras atuais para a sua nota protegida** (é o seu backup).
2. Dentro de `match /databases/{database}/documents { ... }`, **ao lado** das regras que já existem, cole este bloco novo:

```
match /usuarios/{uid}/regrasCategoria/{chave} {
  allow read, write: if request.auth != null && request.auth.uid == uid;
}
```

3. Procure o bloco que começa com `match /transacoes/`. **Substitua esse bloco inteiro** (do `match` até a `}` dele) por:

```
match /transacoes/{transacaoId} {
  allow read, delete: if request.auth != null && resource.data.userId == request.auth.uid;
  allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
  allow update: if request.auth != null
    && resource.data.userId == request.auth.uid
    && request.resource.data.userId == resource.data.userId;
}
```

A diferença em relação a uma regra simples é a última linha: você pode mudar a categoria das suas transações, mas ninguém consegue "passar" uma transação para outra conta.

4. **Não mexa** nos blocos de `webhookEvents`, `pluggyItems`, `categorias` e `contasConectadas`.
5. Clique em **Publicar**.

> Se o bloco de `transacoes` estiver muito diferente ou você não o encontrar, **pare** e me mande o texto das regras (regras não são segredo).

### D2 · Marco D: as regras foram aceitas?
> 🌐 **NAVEGADOR**

**Resultado esperado:** o Firebase mostra que as regras foram publicadas, sem nenhum aviso vermelho no editor. O teste de verdade (gravar pelo app) acontece na Etapa F.

- [ ] **Marco D concluído**

---

## Etapa E: o app com o catálogo novo e o Sincronizar pelo servidor

**Onde, nesta etapa:** só 🔨 **Xcode**.

> 🔁 **TROCA DE FERRAMENTA: do Navegador e do Terminal para o Xcode**
> Daqui até o fim da Etapa F, tudo é no Xcode e no simulador.

**Como trocar um arquivo inteiro (passos E1, E2 e E5 a E10):** na barra lateral, clique no arquivo → **Cmd+A** → **Delete** → cole o bloco → **Cmd+S**.

**Como criar um arquivo novo (passos E3 e E4):** na barra lateral, clique com o botão direito na **pasta** indicada → **New File from Template...** (em algumas versões, **New File...**) → **Swift File** → **Next** → digite o nome **exatamente** como no roteiro → confira que o alvo **app_desenrola_agora** está marcado → **Create**. Apague o que o Xcode colocou no arquivo e cole o bloco.

> **Não compile no meio:** os arquivos dependem uns dos outros. O Xcode pode mostrar erros vermelhos entre o E1 e o E10; é normal. Compile só no E11.

### E1 · Trocar `Models/Transacao.swift`
> 🔨 **XCODE** · Arquivo: `Models/Transacao.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** 4 campos novos e **opcionais** (`String?`). Opcionais de propósito: se fossem obrigatórios, o app descartaria as transações antigas, que não têm esses campos.

```swift
import Foundation

/// Equivalente ao `data class Transacao` do Android — reescrito a partir do
/// arquivo real `Transacao.kt`. `data` é um `Int64` (milissegundos desde epoch).
///
/// Fase 2: quatro campos novos de categorização. São OPCIONAIS de propósito:
/// documentos antigos não têm esses campos e, se eles fossem obrigatórios,
/// o app descartaria essas transações ao ler o Firestore.
struct Transacao: Codable, Identifiable, Equatable {
    var id: String = ""
    var userId: String = ""
    var valor: Double = 0.0
    var loja: String = ""
    var categoria: String = ""
    var banco: String = ""
    var formaPagamento: String = ""
    var data: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var tipo: String = "DESPESA"

    // Fase 2: categorização (gravados pelo servidor e pela tela "Corrigir categoria")
    var categoriaId: String? = nil       // id do CategoryCatalog, ex.: "delivery"
    var categoriaFonte: String? = nil    // "usuario", "regra", "marca"... (veja CategoriaFonte)
    var favorecidoChave: String? = nil   // chave da memória do favorecido
    var favorecidoNome: String? = nil    // nome para mostrar ("Imobiliária Lar")

    /// Conveniência que não existe no Kotlin original.
    var dataComoDate: Date {
        Date(timeIntervalSince1970: Double(data) / 1000)
    }

    /// Equivalente exato ao `fun isReceita(): Boolean` do Kotlin.
    var isReceita: Bool {
        if tipo.caseInsensitiveCompare("RECEITA") == .orderedSame
            || tipo.caseInsensitiveCompare("ENTRADA") == .orderedSame {
            return true
        }
        let c = categoria.lowercased()
        let l = loja.lowercased()
        return c.contains("salary") || c.contains("salário") || c.contains("salario") || c.contains("renda")
            || l.contains("salario") || l.contains("salário")
    }
}
```

### E2 · Trocar `Utils/CategoryCatalog.swift`
> 🔨 **XCODE** · Arquivo: `Utils/CategoryCatalog.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** o catálogo passa a ter as 21 categorias do contrato. As palavras-chave saem do app (quem decide agora é o servidor), e com elas vão embora os falsos positivos. De quebra, três correções: o ícone de "Outros" (`questiomark` → `questionmark`), o nome "Cartao de crédito" (agora "Pagamento de fatura") e a cor de reserva, que mudava a cada abertura do app.

```swift
import SwiftUI

/// De onde veio a categoria de uma transação (campo `categoriaFonte` no Firestore).
/// Equivale ao `categorySource` do documento de arquitetura:
/// `.usuario` = editada à mão, e o servidor NUNCA muda.
enum CategoriaFonte: String {
    case usuario, regra, estrutural, marca, mcc, pluggy, padrao
}

struct CategoriaDefinicao: Identifiable {
    let id: String
    let nomeExibicao: String
    let aliasesAntigos: [String]
    let cor: Color
    let icone: String
    /// false = não é gasto novo (pagamento de fatura, entre minhas contas, investimento):
    /// fica fora do "Gasto do mês" e do gráfico.
    let contaNoTotal: Bool
}

/// Catálogo único de categorias do app (nomes, cores e ícones).
/// CONTRATO com o servidor: os mesmos `id` e nomes de backend/lib/categorias/catalogo.js.
/// Quem DECIDE a categoria agora é o servidor; o app só exibe e deixa corrigir.
enum CategoryCatalog {
    static let todas: [CategoriaDefinicao] = [
        item("mercado", "Mercado", 0x4A90D9, "cart.fill", aliases: ["Alimentação"]),
        item("restaurantes", "Restaurantes", 0xE67E22, "fork.knife"),
        item("delivery", "Delivery", 0xFF6B6B, "takeoutbag.and.cup.and.straw.fill"),
        item("transporte", "Transporte", 0x2E8B57, "car.fill"),
        item("transporte_app", "Transporte por app", 0x27AE60, "car.circle.fill"),
        item("compras_online", "Compras online", 0xF39C12, "shippingbox.fill"),
        item("compras", "Compras", 0xD35400, "bag.fill"),
        item("assinaturas", "Assinaturas", 0xC0392B, "play.rectangle.fill"),
        item("lazer", "Lazer", 0xE74C3C, "gamecontroller.fill"),
        item("moradia", "Moradia", 0xD9A441, "house.fill"),
        item("contas_de_casa", "Contas de casa", 0xF0C05A, "bolt.fill"),
        item("celular_internet", "Celular/Internet", 0x8E44AD, "wifi", aliases: ["Telecomunicações"]),
        item("saude", "Saúde", 0x16A085, "heart.fill"),
        item("educacao", "Educação", 0x2980B9, "book.fill"),
        item("tarifas", "Tarifas e juros", 0x95A5A6, "building.columns.fill"),
        item("transferencias", "Transferências", 0x34495E, "arrow.left.arrow.right"),
        item("pagamento_fatura", "Pagamento de fatura", 0x7F8C8D, "creditcard.fill",
             total: false, aliases: ["Cartao de crédito", "Cartão de crédito"]),
        item("entre_minhas_contas", "Entre minhas contas", 0xBDC3C7, "arrow.triangle.2.circlepath",
             total: false),
        item("investimentos", "Investimentos", 0x1ABC9C, "chart.line.uptrend.xyaxis", total: false),
        item("receitas", "Receitas", 0x2E7D32, "arrow.down.circle.fill"),
        item("outros", "Outros", 0xB0AFAF, "questionmark.circle.fill"),
    ]

    private static func item(
        _ id: String, _ nome: String, _ cor: UInt, _ icone: String,
        total: Bool = true, aliases: [String] = []
    ) -> CategoriaDefinicao {
        CategoriaDefinicao(id: id, nomeExibicao: nome, aliasesAntigos: aliases,
                           cor: Color(hex: cor), icone: icone, contaNoTotal: total)
    }

    static var outros: CategoriaDefinicao {
        todas.first(where: { $0.id == "outros" })!
    }

    static func porId(_ id: String) -> CategoriaDefinicao? {
        todas.first(where: { $0.id == id })
    }

    /// Resolve qualquer texto salvo no Firestore (nome atual, id ou nome antigo).
    /// Texto desconhecido aparece como ele mesmo, com uma cor de reserva.
    static func resolver(_ textoSalvo: String) -> CategoriaDefinicao {
        if let atual = todas.first(where: {
            $0.id == textoSalvo || $0.nomeExibicao.caseInsensitiveCompare(textoSalvo) == .orderedSame
        }) {
            return atual
        }
        if let antiga = todas.first(where: { $0.aliasesAntigos.contains(textoSalvo) }) {
            return antiga
        }
        if textoSalvo.trimmingCharacters(in: .whitespaces).isEmpty {
            return outros
        }
        return CategoriaDefinicao(
            id: textoSalvo, nomeExibicao: textoSalvo, aliasesAntigos: [],
            cor: corReserva(paraTexto: textoSalvo), icone: "tag.fill", contaNoTotal: true
        )
    }

    /// Cor estável (a mesma em toda abertura do app) para categorias fora do catálogo.
    private static func corReserva(paraTexto texto: String) -> Color {
        let paleta: [Color] = [
            Color(hex: 0xCCCCFF), Color(hex: 0xB3B3E6), Color(hex: 0x9999CC),
            Color(hex: 0x8080B3), Color(hex: 0x666699)
        ]
        let soma = texto.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
        return paleta[abs(soma) % paleta.count]
    }
}

extension Transacao {
    /// A categoria para exibir: pelo `categoriaId` (Fase 2) ou, nos documentos antigos, pelo texto.
    var categoriaDefinicao: CategoriaDefinicao {
        if let id = categoriaId, let definicao = CategoryCatalog.porId(id) {
            return definicao
        }
        return CategoryCatalog.resolver(categoria)
    }

    /// false para pagamento de fatura, entre minhas contas e investimentos.
    var contaNoTotal: Bool { categoriaDefinicao.contaNoTotal }

    /// true quando a usuária escolheu a categoria à mão.
    var categoriaEditadaAMao: Bool { categoriaFonte == CategoriaFonte.usuario.rawValue }
}
```

### E3 · Criar `Repositories/CategorizacaoRepository.swift`
> 🔨 **XCODE** · Arquivo **novo** na pasta `Repositories` · Crie, cole e salve com **Cmd+S**.

Grava a correção de categoria e a memória do favorecido no Firestore.

```swift
import Foundation
import FirebaseAuth
import FirebaseFirestore

/// Fase 2: grava as correções de categoria feitas pela usuária.
/// - `transacoes/{id}`: categoria, categoriaId e categoriaFonte
/// - `usuarios/{uid}/regrasCategoria/{chave}`: memória do favorecido, que o SERVIDOR lê
///   para categorizar as próximas compras (inclusive a mensagem do Telegram).
final class CategorizacaoRepository {
    private let db: Firestore
    private let auth: Auth

    init(db: Firestore = Firestore.firestore(), auth: Auth = Auth.auth()) {
        self.db = db
        self.auth = auth
    }

    /// Escolha da usuária: vira `categoriaFonte = "usuario"` e o servidor nunca mais muda.
    func corrigirCategoria(transacaoId: String, para categoria: CategoriaDefinicao) async throws {
        try await atualizar(transacaoId: transacaoId, categoria: categoria, fonte: .usuario)
    }

    /// Aplicada pela memória a uma transação antiga do mesmo favorecido.
    /// Fica como "regra" (e não "usuario"): se a memória mudar, o servidor pode atualizar.
    func aplicarMemoria(transacaoId: String, categoria: CategoriaDefinicao) async throws {
        try await atualizar(transacaoId: transacaoId, categoria: categoria, fonte: .regra)
    }

    /// Grava (ou troca) a memória do favorecido.
    func lembrar(chave: String, nomeFavorecido: String, categoria: CategoriaDefinicao) async throws {
        guard let uid = auth.currentUser?.uid else {
            throw NSError(domain: "CategorizacaoRepository", code: 0,
                          userInfo: [NSLocalizedDescriptionKey: "Usuário não autenticado"])
        }
        try await db.collection("usuarios").document(uid)
            .collection("regrasCategoria").document(chave)
            .setData([
                "categoriaId": categoria.id,
                "categoria": categoria.nomeExibicao,
                "favorecidoNome": nomeFavorecido,
                "atualizadoEm": FieldValue.serverTimestamp(),
            ])
    }

    private func atualizar(transacaoId: String, categoria: CategoriaDefinicao, fonte: CategoriaFonte) async throws {
        // updateData muda SÓ estes campos; o resto do documento fica como está.
        try await db.collection("transacoes").document(transacaoId).updateData([
            "categoria": categoria.nomeExibicao,
            "categoriaId": categoria.id,
            "categoriaFonte": fonte.rawValue,
        ])
    }
}
```

### E4 · Criar `Views/EditarCategoriaSheet.swift`
> 🔨 **XCODE** · Arquivo **novo** na pasta `Views` · Crie, cole e salve com **Cmd+S**.

A folha que abre quando você toca numa transação.

```swift
import SwiftUI

/// Fase 2: folha para corrigir a categoria de uma transação e, se quiser,
/// lembrar a escolha para as próximas transações do mesmo favorecido.
struct EditarCategoriaSheet: View {
    let transacao: Transacao
    let viewModel: TransacaoViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var escolhida: String
    @State private var lembrar = true
    @State private var salvando = false
    @State private var erro: String?

    init(transacao: Transacao, viewModel: TransacaoViewModel) {
        self.transacao = transacao
        self.viewModel = viewModel
        let atual = transacao.categoriaDefinicao.id
        _escolhida = State(initialValue: CategoryCatalog.porId(atual) != nil ? atual : "outros")
    }

    private var podeLembrar: Bool { transacao.favorecidoChave != nil }
    private var nomeFavorecido: String { transacao.favorecidoNome ?? transacao.loja }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Descrição", value: transacao.loja)
                    LabeledContent("Valor", value: formatarMoeda(transacao.valor))
                }

                Section("Categoria") {
                    Picker("Categoria", selection: $escolhida) {
                        ForEach(CategoryCatalog.todas) { definicao in
                            Label(definicao.nomeExibicao, systemImage: definicao.icone)
                                .tag(definicao.id)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                if podeLembrar {
                    Section {
                        Toggle("Lembrar para \(nomeFavorecido)", isOn: $lembrar)
                    } footer: {
                        Text("As próximas transações de \(nomeFavorecido) já chegam nesta categoria, inclusive no aviso do Telegram.")
                    }
                }

                if let erro {
                    Section { Text(erro).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Corrigir categoria")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", action: salvar).disabled(salvando)
                }
            }
        }
    }

    private func salvar() {
        guard let nova = CategoryCatalog.porId(escolhida) else { return }
        salvando = true
        Task {
            do {
                try await viewModel.corrigirCategoria(transacao, para: nova, lembrar: podeLembrar && lembrar)
                dismiss()
            } catch {
                erro = "Não foi possível salvar: \(error.localizedDescription)"
                salvando = false
            }
        }
    }
}
```

### E5 · Trocar `ViewModels/TransacaoViewModel.swift`
> 🔨 **XCODE** · Arquivo: `ViewModels/TransacaoViewModel.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** (1) a função `corrigirCategoria`, que também aplica a memória às transações antigas do mesmo favorecido; (2) as métricas ("Gasto do mês", gráfico, gasto por dia e maiores lojas) passam a **ignorar pagamento de fatura, entre minhas contas e investimentos**.

```swift
import Foundation
import Observation

enum PeriodoFiltro {
    case mesAtual, mesPassado, ultimos7Dias, anoAtual, tudo
}

@Observable
final class TransacaoViewModel {
    private let repository: TransacaoRepository
    private let categorizacao = CategorizacaoRepository()

    private(set) var viewState: TransacaoViewState = .carregando
    private(set) var categorias: [Categoria] = [
        Categoria(id: "1", nome: "Alimentação"),
        Categoria(id: "2", nome: "Transporte"),
        Categoria(id: "3", nome: "Lazer"),
        Categoria(id: "4", nome: "Saúde"),
        Categoria(id: "5", nome: "Moradia")
    ]

    private var tarefaObservacao: Task<Void, Never>?

    init(repository: TransacaoRepository) {
        self.repository = repository
        observarTransacoes()
    }

    deinit { tarefaObservacao?.cancel() }

    private func observarTransacoes() {
        tarefaObservacao = Task {
            do {
                for try await lista in repository.observarTransacoes() {
                    viewState = .sucesso(transacoes: lista)
                }
            } catch {
                viewState = .erro(mensagem: error.localizedDescription)
            }
        }
    }

    func adicionarTransacao(_ transacao: Transacao) {
        Task {
            do {
                try await repository.salvarTransacao(transacao)
            } catch {
                viewState = .erro(mensagem: error.localizedDescription)
            }
        }
    }

    func adicionarCategoria(nome: String) {
        categorias.append(Categoria(id: UUID().uuidString, nome: nome))
    }

    func atualizarCategoria(id: String, novoNome: String) {
        if let index = categorias.firstIndex(where: { $0.id == id }) {
            categorias[index].nome = novoNome
        }
    }

    func excluirCategoria(id: String) {
        categorias.removeAll { $0.id == id }
    }

    // MARK: - Fase 2: corrigir categoria

    /// Corrige a categoria de uma transação. Ela passa a ser "editada à mão" e o servidor nunca mais muda.
    /// Com `lembrar`, grava a memória do favorecido e aplica a nova categoria às OUTRAS transações
    /// do mesmo favorecido que não foram editadas à mão. Devolve quantas outras foram atualizadas.
    @discardableResult
    func corrigirCategoria(_ transacao: Transacao, para nova: CategoriaDefinicao, lembrar: Bool) async throws -> Int {
        try await categorizacao.corrigirCategoria(transacaoId: transacao.id, para: nova)

        guard lembrar, let chave = transacao.favorecidoChave else { return 0 }
        try await categorizacao.lembrar(
            chave: chave,
            nomeFavorecido: transacao.favorecidoNome ?? transacao.loja,
            categoria: nova
        )

        guard case .sucesso(let todas) = viewState else { return 0 }
        let parecidas = todas.filter {
            $0.id != transacao.id
                && $0.favorecidoChave == chave
                && !$0.categoriaEditadaAMao
                && $0.categoriaId != nova.id
        }
        for outra in parecidas {
            try await categorizacao.aplicarMemoria(transacaoId: outra.id, categoria: nova)
        }
        return parecidas.count
    }

    // MARK: - Métricas

    /// Só o que é gasto de verdade: tira receitas, pagamento de fatura,
    /// transferências entre as próprias contas e investimentos (Fase 2).
    private func gastos(_ transacoes: [Transacao]) -> [Transacao] {
        transacoes.filter { !$0.isReceita && $0.contaNoTotal }
    }

    func totalGasto(no transacoes: [Transacao]) -> Double {
        gastos(transacoes).reduce(0) { $0 + $1.valor }
    }

    /// Agrupa pelo id da categoria (e não pelo texto cru), do maior para o menor.
    func valorPorCategoria(_ transacoes: [Transacao]) -> [(categoria: String, valor: Double)] {
        let agrupadoPorId = Dictionary(grouping: gastos(transacoes)) { $0.categoriaDefinicao.id }
        return agrupadoPorId
            .map { _, lista in
                (categoria: lista[0].categoriaDefinicao.nomeExibicao,
                 valor: lista.reduce(0) { $0 + $1.valor })
            }
            .sorted { $0.valor > $1.valor }
    }

    func gastoPorDia(_ transacoes: [Transacao]) -> [(dia: String, valor: Double)] {
        let formato = DateFormatter()
        formato.dateFormat = "dd/MM"
        formato.locale = Locale(identifier: "pt_BR")

        let agrupado = Dictionary(grouping: gastos(transacoes)) {
            formato.string(from: $0.dataComoDate)
        }
        return agrupado.map { (dia: $0.key, valor: $0.value.reduce(0) { $0 + $1.valor }) }
    }

    func topLojas(_ transacoes: [Transacao], limite: Int = 5) -> [(loja: String, valor: Double)] {
        let agrupado = Dictionary(grouping: gastos(transacoes)) { $0.loja }
        return agrupado
            .map { (loja: $0.key, valor: $0.value.reduce(0) { $0 + $1.valor }) }
            .sorted { $0.valor > $1.valor }
            .prefix(limite)
            .map { $0 }
    }
}

/// Equivalente à função solta `filtrarPorPeriodo` do Kotlin.
func filtrar(_ transacoes: [Transacao], por periodo: PeriodoFiltro) -> [Transacao] {
    let calendario = Calendar.current
    let agora = Date()

    switch periodo {
    case .mesAtual:
        return transacoes.filter {
            calendario.isDate($0.dataComoDate, equalTo: agora, toGranularity: .month)
        }
    case .mesPassado:
        guard let mesPassado = calendario.date(byAdding: .month, value: -1, to: agora) else { return [] }
        return transacoes.filter {
            calendario.isDate($0.dataComoDate, equalTo: mesPassado, toGranularity: .month)
        }
    case .ultimos7Dias:
        guard let seteDiasAtras = calendario.date(byAdding: .day, value: -7, to: agora) else { return [] }
        return transacoes.filter { $0.dataComoDate >= seteDiasAtras }
    case .anoAtual:
        return transacoes.filter {
            calendario.isDate($0.dataComoDate, equalTo: agora, toGranularity: .year)
        }
    case .tudo:
        return transacoes
    }
}
```

### E6 · Trocar `Components/TransactionList.swift`
> 🔨 **XCODE** · Arquivo: `Components/TransactionList.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** cada linha ganha o ícone e a cor da categoria. Um ícone de mãozinha aparece quando a categoria foi escolhida por você. A linha vira botão quando a tela pede.

```swift
import SwiftUI

/// Lista de transações compartilhada entre a Home e a tela de Transações.
/// Fase 2: mostra o ícone e o nome da categoria do catálogo e, quando `aoTocar`
/// é informado, cada linha vira um botão (para corrigir a categoria).
struct TransactionList: View {
    let transacoes: [Transacao]
    var aoTocar: ((Transacao) -> Void)? = nil

    var body: some View {
        if transacoes.isEmpty {
            Text("Nenhuma transação nesse período").foregroundStyle(.gray)
        } else {
            VStack(spacing: 8) {
                ForEach(transacoes) { transacao in
                    if let aoTocar {
                        Button { aoTocar(transacao) } label: { linha(transacao) }
                            .buttonStyle(.plain)
                    } else {
                        linha(transacao)
                    }
                }
            }
        }
    }

    private func linha(_ transacao: Transacao) -> some View {
        let categoria = transacao.categoriaDefinicao
        return HStack(spacing: 12) {
            Image(systemName: categoria.icone)
                .foregroundStyle(categoria.cor)
                .frame(width: 28)
            VStack(alignment: .leading) {
                Text(transacao.loja).fontWeight(.medium)
                HStack(spacing: 4) {
                    Text(categoria.nomeExibicao)
                    if transacao.categoriaEditadaAMao {
                        Image(systemName: "hand.point.up.left.fill")
                            .accessibilityLabel("Categoria escolhida por você")
                    }
                }
                .font(.caption)
                .foregroundStyle(.gray)
            }
            Spacer()
            Text("\(transacao.isReceita ? "+" : "-")\(formatarMoeda(transacao.valor))")
                .foregroundStyle(transacao.isReceita ? Color(hex: 0x2E7D32) : .red)
                .fontWeight(.semibold)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .contentShape(Rectangle())
    }
}
```

### E7 · Trocar `Views/TransactionsView.swift`
> 🔨 **XCODE** · Arquivo: `Views/TransactionsView.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** tocar numa transação abre a folha de correção. O filtro de categoria passa a usar os nomes do catálogo. A lista vem da mais nova para a mais antiga.

```swift
import SwiftUI

struct TransactionsView: View {
    let viewModel: TransacaoViewModel

    @State private var periodoSelecionado: PeriodoFiltro = .mesAtual
    @State private var categoriaSelecionada: String?
    @State private var transacaoEditando: Transacao?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Transações").font(.title2)
                Text("Toque numa transação para corrigir a categoria").foregroundStyle(.gray)

                switch viewModel.viewState {
                case .carregando:
                    ProgressView()
                case .erro(let mensagem):
                    Text(mensagem)
                case .sucesso(let todas):
                    let categorias = Array(Set(todas.map { $0.categoriaDefinicao.nomeExibicao })).sorted()

                    HStack {
                        Picker("Período", selection: $periodoSelecionado) {
                            Text("Este mês").tag(PeriodoFiltro.mesAtual)
                            Text("Mês passado").tag(PeriodoFiltro.mesPassado)
                            Text("Últimos 7 dias").tag(PeriodoFiltro.ultimos7Dias)
                            Text("Este ano").tag(PeriodoFiltro.anoAtual)
                            Text("Todas").tag(PeriodoFiltro.tudo)
                        }
                        .pickerStyle(.menu)

                        Picker("Categoria", selection: $categoriaSelecionada) {
                            Text("Todas as categorias").tag(String?.none)
                            ForEach(categorias, id: \.self) { cat in
                                Text(cat).tag(String?.some(cat))
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    let porPeriodo = filtrar(todas, por: periodoSelecionado)
                    let filtradas = (categoriaSelecionada.map { cat in
                        porPeriodo.filter { $0.categoriaDefinicao.nomeExibicao == cat }
                    } ?? porPeriodo)
                        .sorted { $0.data > $1.data }

                    TransactionList(transacoes: filtradas, aoTocar: { transacaoEditando = $0 })
                }
            }
            .padding(16)
        }
        .sheet(item: $transacaoEditando) { transacao in
            EditarCategoriaSheet(transacao: transacao, viewModel: viewModel)
        }
    }
}
```

### E8 · Trocar `Components/CategoryPieChart.swift`
> 🔨 **XCODE** · Arquivo: `Components/CategoryPieChart.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** as cores vêm do catálogo. Antes o gráfico tinha uma tabela própria, que já estava diferente do catálogo ("Cartão" com acento num lugar e sem acento no outro).

```swift
import SwiftUI

/// Gráfico de pizza por categoria.
/// Fase 2: as cores vêm do CategoryCatalog (um lugar só), e não mais de uma tabela própria.
struct CategoryPieChart: View {
    let dados: [(categoria: String, valor: Double)]

    private func cor(paraCategoria categoria: String) -> Color {
        CategoryCatalog.resolver(categoria).cor
    }

    var body: some View {
        let total = dados.reduce(0) { $0 + $1.valor }

        if dados.isEmpty || total <= 0 {
            Text("Sem dados no período")
                .foregroundStyle(.gray)
        } else {
            HStack(alignment: .center, spacing: 16) {
                Canvas { context, size in
                    var anguloInicial = Angle.degrees(-90)
                    let raio = min(size.width, size.height) / 2
                    let centro = CGPoint(x: size.width / 2, y: size.height / 2)

                    for item in dados {
                        let angulo = Angle.degrees(item.valor / total * 360)
                        var path = Path()
                        path.move(to: centro)
                        path.addArc(
                            center: centro,
                            radius: raio,
                            startAngle: anguloInicial,
                            endAngle: anguloInicial + angulo,
                            clockwise: false
                        )
                        path.closeSubpath()
                        context.fill(path, with: .color(cor(paraCategoria: item.categoria)))
                        anguloInicial += angulo
                    }
                }
                .frame(width: 120, height: 120)

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(dados.enumerated()), id: \.offset) { _, item in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(cor(paraCategoria: item.categoria))
                                .frame(width: 10, height: 10)
                            Text("\(item.categoria): \(formatarMoeda(item.valor))")
                                .font(.caption)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
```

### E9 · Trocar `Pluggy/PluggyAPIClient.swift`
> 🔨 **XCODE** · Arquivo: `Pluggy/PluggyAPIClient.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** (1) a função `sincronizar()`, que chama o `/api/sincronizar`; (2) os erros passam a mostrar o código HTTP. Acaba o "PluggyHTTPError error 1" (pendência 6 da Fase 1). O endereço do servidor (`baseURL`) continua o mesmo.

```swift
import Foundation
import FirebaseAuth

/// Erro HTTP do nosso servidor. Fase 2: agora mostra o código na mensagem
/// (antes o app exibia só "PluggyHTTPError error 1").
nonisolated struct PluggyHTTPError: LocalizedError, Sendable {
    let statusCode: Int

    var errorDescription: String? {
        "O servidor respondeu com erro HTTP \(statusCode)."
    }
}

/// Resposta do POST /api/sincronizar (Fase 2).
nonisolated struct ResultadoSincronizacao: Decodable, Sendable {
    let contas: Int
    let falhas: Int
    let recebidas: Int
    let novas: Int
    let atualizadas: Int
    let preservadas: Int
    let iguais: Int
}

/// Cliente do nosso servidor na Vercel para a integração Pluggy.
/// Nenhuma credencial privada (`clientId` ou `clientSecret`) fica no app.
actor PluggyBackendClient {
    static let shared = PluggyBackendClient()

    private let baseURL = URL(string: "https://desenrolaagoraapp.vercel.app/api")!

    /// Pede ao servidor um Connect Token para o widget da Pluggy.
    func gerarConnectToken(clientUserId: String? = nil) async throws -> String {
        var request = URLRequest(url: baseURL.appendingPathComponent("gerarConnectToken"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let body: [String: Any?] = ["clientUserId": clientUserId]
        request.httpBody = try JSONSerialization.data(withJSONObject: body.compactMapValues { $0 })

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        let resposta: PluggyConnectTokenResponse = try Self.decodificar(data)
        return resposta.accessToken
    }

    /// Pede ao servidor as contas de um banco conectado (Item).
    func buscarContas(itemId: String) async throws -> [PluggyContaDto] {
        var componentes = URLComponents(url: baseURL.appendingPathComponent("buscarContas"), resolvingAgainstBaseURL: false)
        componentes?.queryItems = [URLQueryItem(name: "itemId", value: itemId)]

        guard let url = componentes?.url else { return [] }
        var request = URLRequest(url: url)

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        let resposta: PluggyContasResponse = try Self.decodificar(data)
        return resposta.results
    }

    /// Pede ao servidor as transações de uma conta (usado pelo código antigo de sincronização).
    func buscarTransacoes(accountId: String) async throws -> [PluggyTransacaoDto] {
        var componentes = URLComponents(url: baseURL.appendingPathComponent("buscarTransacoes"), resolvingAgainstBaseURL: false)
        componentes?.queryItems = [URLQueryItem(name: "accountId", value: accountId)]

        guard let url = componentes?.url else { return [] }
        var request = URLRequest(url: url)

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        let resposta: PluggyTransacaoResponse = try Self.decodificar(data)
        return resposta.results
    }

    /// Fase 2: o servidor busca, categoriza e grava as transações de TODAS as contas conectadas,
    /// sem desfazer as categorias que você corrigiu à mão.
    func sincronizar() async throws -> ResultadoSincronizacao {
        var request = URLRequest(url: baseURL.appendingPathComponent("sincronizar"))
        request.httpMethod = "POST"
        request.timeoutInterval = 120

        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        try verificarStatus(response)

        return try Self.decodificar(data)
    }

    private static nonisolated func decodificar<T: Decodable>(_ data: Data) throws -> T {
        try JSONDecoder().decode(T.self, from: data)
    }

    private func verificarStatus(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200...299).contains(http.statusCode) else {
            throw PluggyHTTPError(statusCode: http.statusCode)
        }
    }
}
```

### E10 · Trocar `Views/HomeView.swift`
> 🔨 **XCODE** · Arquivo: `Views/HomeView.swift` · Substitua o conteúdo inteiro e salve com **Cmd+S**.

**O que muda:** o botão "Sincronizar Pluggy" chama o servidor (e não grava mais o documento inteiro pelo app), e as "Últimas transações" também abrem a folha de correção. O gráfico "Gasto por categoria" já vem com o visual novo (rosca sem borda), que usa o `Components/HomeCategoriaChart.swift` criado pelo prompt `docs/prompt_home_grafico.md`.

> **Antes deste passo**, confira na barra lateral do Xcode se existe `Components/HomeCategoriaChart.swift`. Se não existir, rode primeiro o prompt `docs/prompt_home_grafico.md` no Claude Code; sem esse arquivo, o E11 dá o erro `Cannot find 'HomeCategoriaChart' in scope`.

```swift
import SwiftUI

/// Tela principal do aplicativo com resumo de gastos, gráficos por categoria,
/// últimas transações e botão para disparar sincronização com o Pluggy.
struct HomeView: View {
    let viewModel: TransacaoViewModel
    let authViewModel: AuthViewModel
    let contaConectadaViewModel: ContaConectadaViewModel
    let aoAbrirConfiguracoes: () -> Void

    @State private var sincronizando = false
    @State private var mensagemSincronizacao: String?
    @State private var transacaoEditando: Transacao?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Bom dia").font(.subheadline).foregroundStyle(.gray)
                        Text("Suas finanças").font(.headline)
                    }
                    Spacer()
                    botaoConfiguracoes
                }

                switch viewModel.viewState {
                case .carregando:
                    ProgressView()
                case .erro(let mensagem):
                    Text(mensagem)
                case .sucesso(let transacoes):
                    let totalGasto = viewModel.totalGasto(no: transacoes)
                    let gastoPorCategoria = viewModel.valorPorCategoria(transacoes)
                    let recentes = Array(
                        transacoes.sorted { $0.dataComoDate > $1.dataComoDate }.prefix(5)
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Gasto do mês").font(.caption).foregroundStyle(.black.opacity(0.7))
                        Text(formatarMoeda(totalGasto)).font(.system(size: 32, weight: .bold)).foregroundStyle(.black)
                        Text("Veja onde seu dinheiro está indo").font(.caption).foregroundStyle(.black.opacity(0.7))
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20).fill(AtribuicaoDasCores.gastoDoMes))

                    VStack(alignment: .leading) {
                        Text("Gasto por categoria").fontWeight(.semibold)

                        // Gráfico novo da Home (rosca + legenda, sem borda): Components/HomeCategoriaChart.swift
                        HomeCategoriaChart(dados: gastoPorCategoria)
                    }

                    VStack(alignment: .leading) {
                        Text("Últimas transações").fontWeight(.semibold)
                        TransactionList(transacoes: recentes, aoTocar: { transacaoEditando = $0 })
                    }
                }

                Button(action: sincronizarPluggy) {
                    if sincronizando {
                        HStack {
                            ProgressView().tint(.white)
                            Text("Sincronizando...")
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        Text("Sincronizar Pluggy").frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(sincronizando)

                if let mensagemSincronizacao {
                    Text(mensagemSincronizacao)
                        .font(.caption)
                        .foregroundStyle(mensagemSincronizacao.hasPrefix("Erro") ? .red : Color.accentColor)
                }
            }
            .padding(16)
        }
        .sheet(item: $transacaoEditando) { transacao in
            EditarCategoriaSheet(transacao: transacao, viewModel: viewModel)
        }
    }

    private var botaoConfiguracoes: some View {
        Button(action: aoAbrirConfiguracoes) {
            if #available(iOS 26.0, *) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 52, height: 52)
                    .glassEffect(.regular.tint(AtribuicaoDasCores.destaque).interactive(), in: .circle)
            } else {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 52, height: 52)
                    .background(AtribuicaoDasCores.destaque)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Configurações")
    }

    /// Fase 2: quem sincroniza e categoriza é o SERVIDOR (POST /api/sincronizar).
    /// O app não grava mais o documento inteiro, então a categoria corrigida à mão não se perde.
    private func sincronizarPluggy() {
        Task {
            sincronizando = true
            mensagemSincronizacao = nil
            defer { sincronizando = false }

            if contaConectadaViewModel.contas.isEmpty {
                mensagemSincronizacao = "Nenhum banco conectado ainda."
                return
            }

            do {
                let r = try await PluggyBackendClient.shared.sincronizar()
                var partes = [
                    "\(r.recebidas) transações conferidas",
                    "\(r.novas) novas",
                    "\(r.atualizadas) atualizadas",
                ]
                if r.preservadas > 0 { partes.append("\(r.preservadas) mantidas com a sua categoria") }
                if r.falhas > 0 { partes.append("\(r.falhas) conta(s) com erro") }
                mensagemSincronizacao = "Sincronizado: " + partes.joined(separator: ", ") + "."
            } catch {
                mensagemSincronizacao = "Erro ao sincronizar: \(error.localizedDescription)"
            }
        }
    }
}
```

> Os arquivos `Repositories/SicronizadorPluggy.swift` e `Repositories/PluggyTransacaoRepository.swift` ficam no projeto, mas **ninguém mais os chama**. Não apague agora; a limpeza fica para depois.

### E11 · Compilar
> 🔨 **XCODE** · Nada de Terminal neste passo.

1. No topo do Xcode, confira que o destino é o simulador **iPhone 17**.
2. Tecle **Cmd+B**.

**Resultado esperado:** **Build Succeeded**.

| Se aparecer | O que fazer |
|---|---|
| `Cannot find 'CategorizacaoRepository' in scope` ou `Cannot find 'EditarCategoriaSheet'` | O arquivo do E3 ou do E4 não foi criado, ou está sem o alvo marcado. Clique nele → painel da direita (**Cmd+Option+1**) → **Target Membership** → marque `app_desenrola_agora`. |
| `Invalid redeclaration of ...` | Você criou um arquivo novo em vez de trocar um existente (ou vice-versa): procure dois arquivos com o mesmo nome. |
| Qualquer outro erro | Me mande o print da mensagem vermelha **e o nome do arquivo**. |

### E12 · Marco E: o Sincronizar categoriza em português?
> 🔨 **XCODE · simulador iPhone 17** · Rode o app com **Cmd+R**. Nada de Terminal neste passo.

1. **Cmd+R** e faça login com a sua conta principal.
2. Na Home, toque em **Sincronizar Pluggy** e espere.
3. Toque **de novo** em **Sincronizar Pluggy**.

**Resultado esperado:**
- 1º toque: "Sincronizado: N transações conferidas, 0 novas, **X atualizadas**." (X costuma ser maior que zero: as transações antigas ganham categoria. Pode ser menor do que você espera porque o teste B6 já atualizou as da conta corrente.)
- 2º toque: "... 0 novas, **0 atualizadas**." (nada mudou, então nada foi regravado).
- As linhas mostram ícone e categoria em português (Delivery, Transferências, Mercado...), sem nomes em inglês.
- Se houver pagamento de fatura, ele aparece como "Pagamento de fatura" e **não entra** no "Gasto do mês" nem no gráfico.

| Se aparecer | O que fazer |
|---|---|
| "Erro ao sincronizar: O servidor respondeu com erro HTTP 401" | Saia da conta no app e entre de novo |
| "... HTTP 404" | O `/api/sincronizar` não foi publicado (Etapa C) |
| "... HTTP 502" ou "conta(s) com erro" | Veja `vercel logs desenrolaagoraapp.vercel.app` e me mande as linhas com `[sincronizar]` |

- [ ] **Marco E concluído**

---

## Etapa F: corrigir a categoria e a memória do favorecido

**Onde, nesta etapa:** 🔨 Xcode (simulador) e 🌐 Navegador. **Nenhum código novo:** é só teste.

### F1 · Corrigir uma categoria com memória
> 🔨 **XCODE · simulador iPhone 17**

1. Vá para a aba **Transações** e escolha o período **Todas**.
2. Toque numa transação de Pix (por exemplo, uma que ficou como "Transferências").
3. Escolha **Moradia** (ou a categoria que fizer sentido). Deixe **"Lembrar para [nome]"** ligado → **Salvar**.

**Resultado esperado:**
- A folha fecha e a linha mostra **Moradia** com o ícone da mãozinha.
- As **outras** transações do mesmo favorecido também passam para Moradia (sem a mãozinha: foram mudadas pela memória).

> Se a transação não tiver favorecido identificável (por exemplo, a descrição é só "PIX ENVIADO"), o interruptor "Lembrar" não aparece. É proposital: uma memória para "PIX ENVIADO" valeria para todo Pix.

### F2 · Conferir no Firestore
> 🌐 **NAVEGADOR** · Firebase Console → Firestore Database → Dados

**Resultado esperado:**
- Em `transacoes/{a transação do F1}`: `categoria: "Moradia"`, `categoriaId: "moradia"`, `categoriaFonte: "usuario"`.
- Em `usuarios/{seu uid}/regrasCategoria` existe um documento cujo nome começa com `doc_`, `nome_` ou `desc_`, com `categoriaId: "moradia"`. **Não aparece CPF nenhum**, só o resumo.

| Se aparecer no app | O que fazer |
|---|---|
| "Não foi possível salvar: Missing or insufficient permissions" | As regras do D1 não foram publicadas ou o bloco de `transacoes` ficou diferente: refaça o D1 |

### F3 · Marco F: o Sincronizar respeita a sua escolha?
> 🔨 **XCODE · simulador iPhone 17**

1. Volte para a Home e toque em **Sincronizar Pluggy**.

**Resultado esperado:**
- A mensagem inclui "**1 mantidas com a sua categoria**" (ou mais, se você corrigiu mais de uma).
- A transação do F1 **continua** em Moradia, com a mãozinha.

- [ ] **Marco F concluído**

---

## Etapa G: teste ponta a ponta

**Onde, nesta etapa:** 🌐 Navegador, 💻 Terminal e 📱 iPhone.

> 🔁 **TROCA DE FERRAMENTA: do Xcode para o Navegador e o Terminal**

**O que vamos provar:** uma compra nova de um favorecido que o app "lembrou" chega pelo webhook **já** na categoria certa, e o Telegram avisa com ela.

### G1 · Preparar
> 🌐 **NAVEGADOR** · Firestore Database → `transacoes`

Escolha uma transação do **mesmo favorecido do F1** que **não** seja a que você editou (ela tem `categoriaFonte: "regra"`). Confira que é uma despesa da conta `BANK` e exclua o documento.

### G2 · Marco G: o webhook usa a memória?
> 💻 **TERMINAL**, depois 📱 **IPHONE**

Se a janela do Terminal do B6 foi fechada, rode de novo os três `read` do B6. Depois:

```bash
curl -i -X POST "https://desenrolaagoraapp.vercel.app/api/pluggyWebhook" \
  -H "Content-Type: application/json" \
  -H "x-webhook-secret: $WEBHOOK_SECRET" \
  -d "{\"event\":\"transactions/created\",\"eventId\":\"teste-f2-g2-001\",\"itemId\":\"$ITEM_ID\",\"accountId\":\"$ACCOUNT_ID\",\"transactionsCreatedAtFrom\":\"2020-01-01T00:00:00.000Z\",\"_teste\":true}"
```

**Resultado esperado:**
- 📱 O Telegram apita: "Compra de R$ X identificada em [a loja] → Categoria: **Moradia**".
- 🌐 A transação recriada tem `categoriaFonte: "regra"`.
- 🌐 A transação que você editou no F1 continua com `categoriaFonte: "usuario"`.

Opcional: apague os documentos `teste-f2-*` de `webhookEvents`.

- [ ] **Marco G concluído. Fase 2 terminada.**

Depois disso, me peça para atualizar o `prompt_contexto_desenrola_agora.md` com "Fase 2 concluída".

---

# Parte 2: referência

Consulta, não execução.

## Mapa mental da Fase 2

```mermaid
mindmap
  root((Fase 2: categorização custo zero))
    Servidor
      Motor
        Memória do favorecido
        Regras estruturais
        Dicionário de marcas
        MCC do cartão
        Categoria da Pluggy
      Webhook
        Telegram com categoria
        Não avisa fatura nem entre contas
      api/sincronizar
        Todas as contas
        Protege a sua escolha
    App
      Catálogo com 21 categorias
      Corrigir categoria
        Lembrar favorecido
        Aplica ao histórico
      Métricas sem fatura
      Erro com código HTTP
    Firestore
      categoriaId e categoriaFonte
      regrasCategoria
      CPF só como resumo
    Prepara a Fase 3
      Delivery
      Transporte por app
      Compras online
      Assinaturas
```

## Como ensinar o app daqui para frente

| Situação | O que fazer | Precisa de código? |
|---|---|---|
| Uma transação veio na categoria errada | Toque nela no app → escolha a certa → **Lembrar** ligado | **Não** |
| Um favorecido sempre vem errado (aluguel, diarista, condomínio) | Igual acima: a memória resolve para sempre | **Não** |
| Uma **marca** nova deveria valer para todo mundo (ex.: um app de delivery novo) | Me peça o bloco novo do `marcas.js`, rode `node --test testes/motor.test.js` e `vercel --prod` | Sim, um bloco |
| Mudar o nome ou criar uma categoria | Mudar **nos dois** catálogos (`catalogo.js` e `CategoryCatalog.swift`) com o mesmo `id` | Sim |

## Campos novos em `transacoes/{id}`

| Campo | Quem grava | Exemplo |
|---|---|---|
| `categoriaId` | Servidor ou app | `"delivery"` |
| `categoriaFonte` | Servidor (`regra`, `estrutural`, `marca`, `mcc`, `pluggy`, `padrao`) ou app (`usuario`, `regra`) | `"marca"` |
| `favorecidoChave` | Servidor | `"doc_3f9a..."`, `"nome_IMOBILIARIA_LAR"`, `"desc_CONDOMINIO_RES"` |
| `favorecidoNome` | Servidor | `"Imobiliária Lar"` |
| `categoriaPluggy` | Servidor | `"Food delivery"` ou `null` |
| `mcc` | Servidor | `5812` ou `null` |

E uma subcoleção nova: `usuarios/{uid}/regrasCategoria/{chave}` = `{ categoriaId, categoria, favorecidoNome, atualizadoEm }`.

## Diagnóstico rápido

- **Logs do servidor:** `vercel logs desenrolaagoraapp.vercel.app` ou painel da Vercel → **Logs**. Procure `[webhook]`, `[sincronizar]` e `[push]`.
- **Por que esta transação caiu nesta categoria?** Olhe o campo `categoriaFonte` no Firestore: ele diz qual regra decidiu (tabela "Como o motor decide").
- **Testar o motor sem publicar nada:** `node --test testes/motor.test.js` dentro de `backend/`.
- **O que me mandar quando travar:** o passo, a mensagem exata (ou as linhas do log) e o documento de `webhookEvents` do teste, **sem** dados pessoais. Nunca mande senhas nem tokens.

## Custo

Continua **zero**. Cada "Sincronizar" lê uma vez cada transação das suas contas e **só grava o que mudou**. A primeira sincronização depois da Etapa E grava quase todas (elas ganham categoria); as seguintes, quase nenhuma. Para uma pessoa só, isso fica longe das cotas diárias do plano Spark.

## Estrutura de arquivos ao final da Fase 2

```
backend/
├── api/
│   ├── pluggyWebhook.js         não muda
│   ├── sincronizar.js           NOVO · Etapa C
│   └── gerarConnectToken.js, buscarContas.js, buscarTransacoes.js   não mudam
├── lib/
│   ├── categorias/              NOVA PASTA · Etapas A e B
│   │   ├── catalogo.js, texto.js, marcas.js, mcc.js, pluggy.js, motor.js, regras.js
│   ├── transacoes/
│   │   └── gravar.js            NOVO · Etapa B
│   ├── pluggy/mapper.js         TROCADO · Etapa B
│   └── webhook/processar.js     TROCADO · Etapa B
└── testes/
    └── motor.test.js            NOVO · Etapa A

app_desenrola_agora/
├── Models/Transacao.swift                    TROCADO · E1
├── Utils/CategoryCatalog.swift               TROCADO · E2
├── Repositories/CategorizacaoRepository.swift NOVO · E3
├── Views/EditarCategoriaSheet.swift          NOVO · E4
├── ViewModels/TransacaoViewModel.swift       TROCADO · E5
├── Components/TransactionList.swift          TROCADO · E6
├── Views/TransactionsView.swift              TROCADO · E7
├── Components/CategoryPieChart.swift         TROCADO · E8
├── Pluggy/PluggyAPIClient.swift              TROCADO · E9
└── Views/HomeView.swift                      TROCADO · E10
```

## Pendências (o que a Fase 2 resolve e o que continua)

| # | Pendência | Situação |
|---|---|---|
| 3 | Categoria chega como "Outros" ou em inglês | ✅ Resolvida (motor + catálogo) |
| 4 | "Sincronizar" desfaz categoria editada à mão | ✅ Resolvida (`/api/sincronizar` + `gravar.js`) |
| 5 | Pagamento de fatura notifica e conta como compra | ✅ Resolvida (regra estrutural + `contaNoTotal`) |
| 6 | O app mostra "error 1" em vez do código HTTP | ✅ Resolvida (E9) |
| 1 | Eventos `transactions/updated` e `deleted` não tratados | Continua. O `gravar.js` já sabe atualizar sem perder a sua categoria, o que adianta essa parte. |
| 2 | Reconectar um banco duplica transações | Continua |
| 8 | Evento com `status: "erro"` não é reprocessado sozinho | Continua (o "Sincronizar" cobre) |
| 9 | Toda mensagem do Telegram vai para o seu chat | Continua |
| novo | O card "Gasto do mês" da Home soma **todas** as transações, não só as do mês | Encontrada ao ler o código. Bom candidato para a Fase 3, junto com as telas novas. |
| novo | `SicronizadorPluggy.swift` e `PluggyTransacaoRepository.swift` ficaram sem uso | Limpeza futura |

## Fontes

Documentação oficial, consultada em 04/12/2026:

- Pluggy, objeto Transaction (`merchant`, `paymentData.payer/receiver`, `operationType`, `creditCardMetadata.payeeMCC`): <https://docs.pluggy.ai/docs/transactions>
- Pluggy, árvore de categorias e aviso de que a categorização é recurso pago depois do teste: <https://docs.pluggy.ai/docs/transaction-categories>
- Pluggy, `GET /categories` (`descriptionTranslated`): <https://docs.pluggy.ai/reference/categories-list>
- Vercel, duração máxima das funções no Hobby (300 s): <https://vercel.com/docs/functions/limitations>
- Node.js, executor de testes embutido (`node --test`): <https://nodejs.org/api/test.html>
