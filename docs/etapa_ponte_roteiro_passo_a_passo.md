# Etapa ponte: roteiro passo a passo

## App Desenrola Agora · meus bancos reais (Meu Pluggy) e o app no iPhone

> Versão 1.0 · 11/12/2026 · Vem depois da Fase 2 (concluída) e antes da Fase 3. Mesmo formato dos roteiros anteriores: cada passo começa com a **faixa de onde você trabalha**.

---

## Legenda

| Faixa | Onde |
|---|---|
| 💻 **TERMINAL** | App Terminal do Mac |
| 🔨 **XCODE** | Projeto do app no Xcode (simulador ou iPhone) |
| 🌐 **NAVEGADOR** | Firebase Console, painel da Pluggy, Meu Pluggy |
| 📱 **IPHONE** | O seu celular |

**Nesta etapa não há código novo.** O servidor e o app da Fase 2 já fazem tudo; o trabalho é limpar os dados de teste, ligar os seus bancos e instalar o app no celular.

---

## O que esta etapa entrega

1. O Firestore sem os dados do banco de teste (que estão duplicados).
2. Os seus bancos reais conectados pelo **Meu Pluggy**: gratuito, uso pessoal, até 5 conexões.
3. As suas transações reais no app, já categorizadas pelo motor da Fase 2. Nos Pix, a memória usa o nome e o CPF/CNPJ de quem recebeu (o documento fica guardado só como resumo).
4. O aviso no Telegram quando uma compra real chegar.
5. O app instalado no seu iPhone, com a conta Apple gratuita.

### O que saber antes (limites do Meu Pluggy)

| Limite | Efeito no app |
|---|---|
| Uso pessoal, até 5 conexões, sem uso comercial | Até 5 bancos. Só você usa o app. |
| Atualização a cada 24 horas, sem atualização manual | **O aviso no Telegram chega até um dia depois da compra.** |
| Autorização vale 1 ano | Uma vez por ano: repetir a conexão. Ao vencer, o item fica `LOGIN_ERROR`. |
| Depois de reautorizar, o item pode ganhar um id novo | Repetir o passo P5 com o id novo. |
| A categorização da Pluggy não vem | Sem problema: quem categoriza é o motor da Fase 2. |

### O que saber antes (app no iPhone com a conta Apple gratuita)

- O app expira **7 dias** depois de instalado. Para continuar usando, pluga o iPhone no Mac e roda de novo pelo Xcode (**Cmd+R**).
- No máximo 3 apps instalados assim por iPhone.
- Sem notificação própria do app (push): os avisos continuam pelo Telegram.

---

## Onde você está

| Passo | Situação |
|---|---|
| **P0** · Duas decisões | ⏳ Próximo |
| **P1** · Limpar os dados de teste | ⏳ |
| **P2** · Conta no Meu Pluggy e bancos | ⏳ |
| **P3** · Tentar conectar pelo próprio app | ⏳ |
| **P4** · Se o P3 não der: conectar pelo painel da Pluggy | ⏳ |
| **P5** · Se o P4 foi usado: ligar o banco ao seu usuário | ⏳ |
| **P6** · Sincronizar e conferir | ⏳ |
| **P7** · O primeiro aviso real | ⏳ |
| **P8** · Instalar no iPhone | ⏳ (pode ser feito a qualquer momento) |

---

# Parte 1: roteiro

## P0 · Duas decisões

> 🌐 **NAVEGADOR** · Firebase Console → **Authentication** → aba **Usuários**

**Decisão 1: com qual usuário do app você vai usar os seus dados reais?** Hoje existem pelo menos dois: o que começa com `1dZfLm…` e o de testes, que começa com `NOqLqq…`. Escolha o que você vai usar no dia a dia (provavelmente o do seu e-mail principal) e **anote o UID completo** dele. Ele aparece em vários passos como `SEU_UID`.

**Decisão 2: tem alguma transação que você lançou à mão no app e quer guardar?** O passo P1 apaga **todas** as transações do Firestore. Se houver alguma lançada à mão que importe, anote antes (descrição, valor, data) para lançar de novo depois.

**Resultado esperado:** o `SEU_UID` anotado e a resposta da decisão 2.

---

## P1 · Limpar os dados de teste

**Por que:** cada vez que o banco de teste foi conectado, a Pluggy criou IDs novos, então as mesmas compras estão gravadas duas ou três vezes. Se os bancos reais entrarem por cima disso, os totais do app ficam errados. Como tudo o que existe hoje é de teste, o mais simples é apagar e começar limpo.

> ⚠️ **Não tem volta.** Só faça depois de responder a decisão 2 do P0.

### P1.1 · Tirar as contas de teste do app
> 🔨 **XCODE · simulador** · **Cmd+R**

Para **cada** usuário que você usou nos testes: entre com ele, vá em **Configurações**, arraste cada linha do Pluggy Bank para a esquerda e toque em **Apagar**.

**Resultado esperado:** "Contas conectadas" vazia em todos os usuários.

### P1.2 · Apagar as coleções de teste
> 🔁 **TROCA DE FERRAMENTA: do Xcode para o Navegador**
>
> 🌐 **NAVEGADOR** · Firebase Console → **Firestore Database** → aba **Dados**

Para cada uma das três coleções abaixo: na primeira coluna, passe o mouse sobre o nome → **três pontinhos** → **Excluir coleção** → digite o nome para confirmar → **Excluir**.

1. `transacoes`
2. `webhookEvents`
3. `pluggyItems`

**Não apague** `categorias` nem `usuarios`.

Depois, em `usuarios` → cada uid → subcoleção **`regrasCategoria`**: apague a subcoleção do mesmo jeito (três pontinhos → **Excluir coleção**). A memória do CONDOMINIO EDIFICIO SOLAR era do banco de teste.

**Resultado esperado:** só `categorias` e `usuarios` na primeira coluna. No app, as listas de transações ficam vazias.

> Se o console disser que a coleção é grande demais para excluir de uma vez, repita a exclusão até ela sumir, ou me avise.

---

## P2 · Conta no Meu Pluggy e os seus bancos

> 🌐 **NAVEGADOR** (ou 📱 **IPHONE**, se preferir pelo celular)

1. Acesse **meu.pluggy.ai** e crie a conta **com o mesmo e-mail da sua conta no painel da Pluggy** (dashboard.pluggy.ai).
2. Conecte cada banco (até 5). Para cada um, o Meu Pluggy pede o seu CPF e manda você aprovar no app do banco (Open Finance). Cada banco é autorizado separadamente.

**Resultado esperado:** os seus bancos aparecem como conectados no Meu Pluggy.

> Nunca mande para o chat a sua senha do banco nem prints com saldo, CPF ou número de conta.

---

## P3 · Tentar conectar pelo próprio app (o caminho mais simples)

> 🔁 **TROCA DE FERRAMENTA: do Navegador para o Xcode**
>
> 🔨 **XCODE · simulador** · **Cmd+R** e entre com o usuário escolhido no P0.

1. Configurações → **Conectar novo banco**.
2. No widget da Pluggy, procure **"MeuPluggy"** (pode estar num grupo "Personal").

| O que acontece | O que fazer |
|---|---|
| **"MeuPluggy" aparece:** escolha, entre com a conta do Meu Pluggy e autorize | Voltando para Configurações, as contas reais aparecem em "Contas conectadas". **Pule para o P6.** |
| **"MeuPluggy" não aparece** | Feche o widget e siga para o P4. |

> Por que tentar primeiro pelo app: quando a conexão sai do app, o servidor já sabe que o banco é seu (o login vai junto). Pelo painel (P4), é preciso fazer essa ligação à mão (P5).

---

## P4 · Conectar pelo painel da Pluggy (só se o P3 não deu)

> 🌐 **NAVEGADOR** · dashboard.pluggy.ai, com a mesma conta do Meu Pluggy

1. **Se o seu painel usa seleção de conectores:** **Customization** → **Connectors** → procure `MeuPluggy` e ative (aba **Direct Connectors**, grupo *Personal*).
   > Se você fizer este item, **tente o P3 de novo antes de continuar**: com o conector ativo, ele pode passar a aparecer no app.
2. **Applications** → a sua aplicação ("Pluggy Demo App") → **Demo** → **Connect Account**.
3. No widget, escolha **MeuPluggy** (não o banco direto nem o Sandbox) e entre com a sua conta do Meu Pluggy.
4. Cada banco vira um **item**. Em **Connected Items**, clique em cada um e **anote o id** de cada item. A Pluggy não deixa listar esses ids depois pela API, então guarde-os (não são segredo).

**Resultado esperado:** um `itemId` anotado para cada banco.

---

## P5 · Ligar cada banco ao seu usuário (só se você usou o P4)

**Por que:** a conexão feita pelo painel não diz de quem é o banco. Sem essa ligação, o servidor recusa os avisos com o erro "Nenhum usuário encontrado para o item".

### P5.1 · Dizer ao servidor de quem é o banco
> 🌐 **NAVEGADOR** · Firestore → aba **Dados**

Para **cada** `itemId` do P4:

1. Na primeira coluna, **Iniciar coleção** → ID da coleção: `pluggyItems` → **Próximo**. (Se a coleção já existir, entre nela e use **Adicionar documento**.)
2. **ID do documento:** o `itemId` (cole sem espaços).
3. Campo: nome `uid`, tipo **string**, valor: `SEU_UID` (do P0).
4. **Salvar.**

**Resultado esperado:** `pluggyItems/{itemId}` com `uid: "SEU_UID"`.

### P5.2 · Descobrir as contas de cada banco
Assim que o banco é conectado, a Pluggy manda avisos (`transactions/created`) para o servidor, e cada aviso traz o **`accountId`**.

> 🌐 **NAVEGADOR** · Firestore → coleção `webhookEvents`

1. Clique no ícone de **filtro** e filtre por `payload.itemId` **==** o `itemId` do banco.
2. Abra os documentos com `evento: "transactions/created"` e anote o **`payload.accountId`** de cada um. Um banco costuma ter uma conta corrente e um cartão.
3. Se algum estiver com `status: "erro"` e `erro: "Nenhum usuário encontrado…"`, é normal: ele chegou antes do P5.1. O P6 recupera tudo.

| Se aparecer | O que fazer |
|---|---|
| Nenhum documento em `webhookEvents` para esse item | Os avisos ainda não chegaram. Espere alguns minutos. Se em 1 hora nada aparecer, me avise. |

### P5.3 · Mostrar as contas no app
> 🌐 **NAVEGADOR** · Firestore → `usuarios` → `SEU_UID`

Para **cada** `accountId`:

1. Entre na subcoleção **`contasConectadas`** (se não existir: **Iniciar coleção** → `contasConectadas`).
2. **Adicionar documento** → **ID do documento:** o `accountId`.
3. Campos (respeite o tipo de cada um; **os cinco são obrigatórios**, senão o app ignora a conta):

| Campo | Tipo | Valor |
|---|---|---|
| `accountId` | string | o `accountId` |
| `itemId` | string | o `itemId` do banco |
| `tipo` | string | `BANK` (conta corrente) ou `CREDIT` (cartão). Se não souber, ponha `BANK`; o servidor confere com a Pluggy. |
| `nomeInstituicao` | string | o nome do banco, como você quiser ver no app |
| `conectadoEm` | number | `1796000000000` |

4. **Salvar.**

**Resultado esperado:** no app (Configurações), as contas aparecem em "Contas conectadas".

---

## P6 · Sincronizar e conferir

> 🔁 **TROCA DE FERRAMENTA: do Navegador para o Xcode**
>
> 🔨 **XCODE · simulador** · com o usuário do P0

1. Na Home, toque em **Sincronizar Pluggy**.

**Resultado esperado:** "Sincronizado: N transações conferidas, N novas, 0 atualizadas." O "Sincronizar" **não manda Telegram**, de propósito: senão chegaria um aviso para cada compra antiga.

2. Confira na aba **Transações**:
   - as categorias estão em português;
   - as compras do **cartão** aparecem em **vermelho** (despesa). Se aparecerem em verde (receita), **me avise**: é a pendência da SPOTIFY/NETFLIX, e aí o `mapper.js` precisa de um ajuste;
   - o pagamento da fatura aparece como "Pagamento de fatura" e não entra no "Gasto do mês".
3. Corrija com **Lembrar** ligado os favorecidos recorrentes que vierem errados ou como "Transferências": aluguel, condomínio, diarista, escola etc. Nos Pix reais, o nome de quem recebeu deve aparecer no "Lembrar para …".

| Se aparecer | O que fazer |
|---|---|
| "... 1 conta(s) com erro" | Confira o P5 daquela conta (`pluggyItems` com o `uid` certo, `accountId` certo). |
| "Erro ao sincronizar: … HTTP 401" | Saia da conta no app e entre de novo. |

---

## P7 · O primeiro aviso real

> 📱 **IPHONE**

Faça uma compra pequena (por exemplo, um Pix de R$ 1,00 para alguém de confiança) e espere. Como o Meu Pluggy atualiza **a cada 24 horas**, o aviso pode levar até um dia.

**Resultado esperado:** o Telegram apita com "Compra de R$ 1,00 identificada em [nome] → Categoria: Transferências" (ou a categoria que você ensinou com "Lembrar").

> Só avisam despesas dos **últimos 3 dias**, e só as **novas**. As antigas que o P6 já trouxe não geram aviso.

- [ ] **Etapa ponte concluída** (quando o primeiro aviso real chegar)

---

## P8 · Instalar o app no seu iPhone (conta Apple gratuita)

Pode ser feito a qualquer momento, inclusive antes do P1.

### P8.1 · Preparar o iPhone
> 📱 **IPHONE**

1. Ligue o iPhone no Mac com o cabo e toque em **Confiar** se o iPhone perguntar.
2. **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor**: ative. O iPhone reinicia e pede para confirmar.
   > Se a opção não aparecer, faça primeiro o P8.2: ela aparece depois que o Xcode reconhece o iPhone.

### P8.2 · Rodar no iPhone
> 🔨 **XCODE**

1. No topo do Xcode, onde hoje está "iPhone 17", escolha o **seu iPhone** (na lista de aparelhos).
2. Clique no projeto na barra lateral → alvo **app_desenrola_agora** → aba **Signing & Capabilities**: em **Team**, escolha a sua conta (aparece como "**Personal Team**"). Se ainda não tiver, **Add an Account…** e entre com o seu Apple ID.
3. Tecle **Cmd+R**.

| Se aparecer | O que fazer |
|---|---|
| "Failed to register bundle identifier" | **Não troque o Bundle Identifier sozinha**: o Firebase está ligado a ele. Me mande o print. |
| No iPhone: "Desenvolvedor não confiável" | iPhone → **Ajustes → Geral → VPN e Gerenciamento de Dispositivos** → o seu Apple ID → **Confiar**. Depois **Cmd+R** de novo. |
| "Could not launch" com o iPhone bloqueado | Desbloqueie o iPhone e tecle **Cmd+R** de novo. |

**Resultado esperado:** o Desenrola Agora abre no iPhone; você faz login e vê as mesmas transações do simulador.

### P8.3 · Toda semana
O app para de abrir 7 dias depois da instalação. Para renovar: plugue o iPhone, escolha-o no topo do Xcode e tecle **Cmd+R**. Os dados não se perdem: eles estão no Firestore.

---

# Parte 2: referência

## Diagnóstico rápido

| Sintoma | Onde olhar |
|---|---|
| Compra real não apareceu depois de 1 dia | `webhookEvents`: chegou evento do item? `status` e `erro`? |
| `erro: "Nenhum usuário encontrado para o item …"` | Falta `pluggyItems/{itemId}` com o `uid` (P5.1). |
| `erro: "Pluggy GET /items/… falhou: HTTP 404"` | A conexão não existe mais (autorização vencida ou id novo). Refazer o P4 e o P5. |
| Item com `LOGIN_ERROR` | A autorização de 1 ano venceu. Refazer a conexão no Meu Pluggy e o P4. |
| Compra do cartão em verde | Pendência do `mapper.js`: me avise. |

## Fontes

- Pluggy, guia de uso pessoal do Meu Pluggy (passos do painel, limites, 24 h, 1 ano, `GET /v2/items` indisponível): <https://docs.pluggy.ai/en/docs/guides/meu-pluggy-personal-use.md>
- Pluggy, cobertura de conectores (MeuPluggy com contas, cartões, transações e dados de pagamento): <https://docs.pluggy.ai/docs/connectors-coverage>
- Apple, comparação de contas (conta gratuita: 3 apps por aparelho, 7 dias): <https://developer.apple.com/support/compare-memberships/>
