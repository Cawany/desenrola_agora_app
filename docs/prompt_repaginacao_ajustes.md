# Ajustes à repaginação das abas: leia ANTES de `prompt_repaginacao_abas.md`

Este documento **corrige e complementa** `docs/prompt_repaginacao_abas.md` (a especificação visual).
**Quando os dois discordarem, vale este aqui.** Ele foi escrito depois de comparar a especificação com o código real do app e do servidor.

A tarefa é feita em **rodadas** (seção 9). Faça **só a rodada que eu pedir** ("Faça a Rodada 1"), pare no fim dela e me entregue o que a seção 10 pede.

---

## 1. Contexto que a especificação não conhecia

- **Stack:** SwiftUI, iOS 27, Swift 5. `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`. Os grupos de pastas são sincronizados, então um arquivo `.swift` novo entra no projeto sozinho.
- **Login novo já aplicado:** está na branch `feat/nova-identidade-login` (commit `009af90`). A Plus Jakarta Sans já é registrada em `Theme/Fontes.swift`, com os pesos Regular, SemiBold, Bold e ExtraBold.
  - **Não existe o peso 500 (Medium).** Onde a especificação pedir 500, use Regular ou SemiBold. Não adicione arquivos de fonte.
- **Branch:** crie `feat/repaginacao-abas` **a partir de `feat/nova-identidade-login`**. Não parta da `main`, senão o login novo some. Não faça commit nem push sem eu pedir.
- **Navegação:** já é própria, sem `TabView` (`Components/BottomNavigationBar.swift`, `Navigation/Route.swift`). Evolua essa estrutura.
- **Modo escuro já foi corrigido** com `CoresAdaptaveis` e `Color(claro:escuro:)` em `Theme/AppColors.swift`. Veja a seção 3.
- **Categorização (Fase 2):**
  - o servidor (`backend/lib/categorias/`) categoriza as transações que chegam do banco;
  - o app tem o catálogo fixo de 21 categorias em `Utils/CategoryCatalog.swift`, com o campo `contaNoTotal`. Esse catálogo é **contrato com o servidor**: não renomeie ids;
  - a memória do favorecido fica em `usuarios/{uid}/regrasCategoria/{chave}` e é gravada por `Repositories/CategorizacaoRepository.swift`.
- **Já existem e devem ser reaproveitados:**
  - `FirebaseTransacaoRepository`: o app já cria e edita transações, e as regras do Firestore já permitem isso;
  - `FirebaseCategoriaRepository`: coleção `categorias`, com `userId`, `nome`, `icone` e `cor`;
  - `PluggyAPIClient.sincronizar()`.
- **Não reescreva** a sincronização, a conexão com o banco (`Pluggy/`) nem o servidor. O servidor só muda na Rodada 5.

---

## 2. Tipos de transação: derivados da categoria (substitui a seção 2 da especificação)

**Não crie um campo `tipo` novo no Firestore e não faça migração.** O tipo é **calculado** a partir de `categoriaId` e do campo `tipo` que já existe (`DESPESA`/`RECEITA`), por uma única função pura, por exemplo `TipoTransacao.de(_ t: Transacao)`, nesta ordem:

| Condição | Tipo | Subtipo |
|---|---|---|
| `categoriaId == "entre_minhas_contas"` | transferência | entre minhas contas |
| `categoriaId == "pagamento_fatura"` | transferência | entre minhas contas (mostrar "Pagamento de fatura") |
| `categoriaId == "investimentos"` | transferência | entre minhas contas (mostrar "Investimento") |
| `categoriaId == "transferencias"` | transferência | para outra pessoa |
| `tipo == "RECEITA"` ou `categoriaId == "receitas"` | entrada | — |
| qualquer outro caso | gasto | — |

**Regras obrigatórias:**

1. **Pix enviado NÃO vira transferência automaticamente.** Ele segue a categoria que o servidor deu. Um Pix para o condomínio é "Moradia", logo é gasto. Só vira transferência se a categoria for `transferencias` ou `entre_minhas_contas`.
2. **`pagamento_fatura`, `investimentos` e `entre_minhas_contas` nunca somam** em gastos nem em saídas.
   - A fatura do cartão somaria cada compra **duas vezes**: uma na compra, outra no pagamento.
   - A chave "Incluir transferências" da aba Gastos inclui **só** `transferencias` (para outra pessoa).
   - A chave das Configurações "Contar transferências entre minhas contas como gasto" vale só para `entre_minhas_contas`, nunca para fatura ou investimento.
3. **Use o campo `tipo`, não a heurística de texto de `Transacao.isReceita`,** para decidir se algo é entrada. Hoje SPOTIFY e NETFLIX aparecem como entrada (verde). Verifique se a causa é essa heurística e conte o que achou.
4. **"Isso foi:" e reclassificação (seção 5, item 6 da especificação).** Reaproveite a memória que já existe, sem mecanismo novo:
   - **Entre minhas contas:** grava `categoriaId = "entre_minhas_contas"` e `categoriaFonte = "usuario"`.
   - **Transferência para outra pessoa:** grava `"transferencias"` e `categoriaFonte = "usuario"`.
   - **Um gasto:** abre a escolha de categoria de gasto.
   - Quando a transação tem `favorecidoChave`, salve também a regra em `regrasCategoria` com `CategorizacaoRepository`, exatamente como a tela "Corrigir categoria" já faz. Assim o servidor aplica a escolha nos próximos Pix para o mesmo destinatário.
   - Ao agrupar em "Onde mais gastou", **aplique a escolha a todas as transações do grupo**.
5. **Nome limpo (regra 2.5).** No app, use primeiro `favorecidoNome`, que o servidor já grava. Se não houver, extraia da descrição (`loja`) com uma função pura e testável. A descrição original continua salva e aparece em "Como aparece no extrato".
6. **Compra no cartão nunca é transferência** (decidido na entrega da Rodada 1). O servidor marca muitas compras no cartão como `transferencias`. Por isso o app trata como gasto em "outros" toda saída de dinheiro em que as duas condições valem:
   - `formaPagamento` é cartão (`CREDITO` ou `DEBITO`);
   - a categoria é `transferencias`.

   A exceção fica em `Transacao.categoriaIdEfetivo`, que `TipoTransacao.de` usa, e tem teste em `TipoTransacaoTests`. **Isso é um paliativo: a correção definitiva é no servidor, na Rodada 5.**

---

## 3. Modo escuro (complementa a seção 1 da especificação)

O app **tem modo escuro e precisa continuar tendo.** A especificação só traz o tema claro.

- Crie todos os tokens novos com `Color(claro:escuro:)`. Reaproveite o que já existe em `CoresAdaptaveis` (fundoTela, superficie, trilho, textoSecundario, seletorAtivo, textoDestaque).
- **No plano da Rodada 1, mostre uma tabela com o par claro/escuro de cada token** e espere minha aprovação. Ponto de partida para o escuro:
  - fundo da tela: o padrão do sistema;
  - cartões (`brand.50`): `#221D33`;
  - trilhos e bordas (`brand.100`/`brand.150`/`brand.200`): `#3A3150`;
  - `text.primary`: `#F4F1FA`;
  - `text.secondary`: `#A9A4B8`;
  - os blocos roxos (`brand.700`/`brand.600`) podem ficar iguais.
- **Não use `.preferredColorScheme`,** `Color.white` fixo nem `Color.black` fixo em fundos. O texto branco sobre os blocos roxos pode ser fixo.
- Critério de aceite extra: **toda tela funciona e fica legível no claro e no escuro.** Mande capturas dos dois.

---

## 4. Categorias: cores, criadas por mim e limites

- **Cores:** aplique as cores da especificação às 7 categorias que ela cita. Contas de casa usa o id `contas_de_casa`, e o mesmo vale para as outras. As demais das 21 mantêm a cor atual do `CategoryCatalog`.
- **Categoria criada por mim** fica na coleção `categorias`, que já existe. Acrescente os campos opcionais `tipo` ("gasto"/"receita"), `limiteMensal` (Double), `criadaEm` (Int64, ms) e `palavrasChave` ([String]). Documentos antigos não têm esses campos, então eles precisam ser opcionais.
  - O `categoriaId` gravado na transação é `"u_" + documentID`.
  - A busca de categoria (nome, cor, ícone) consulta o catálogo e as minhas categorias.
  - Selo "Nova": criada há menos de 7 dias.
- **Limite de uma categoria do catálogo** (ex.: Mercado), que não existe no Firestore: grave em `usuarios/{uid}/limitesCategoria/{categoriaId}` = `{ limiteMensal, avisoEm80 }`.
- **Preferências** ficam num documento só, `usuarios/{uid}/preferencias/geral`, com:
  - `orcamentoMensal`;
  - `diaInicioMes` (1 a 28, padrão 1);
  - `ocultarValoresAoAbrir`;
  - `entrarComFaceID`;
  - `contarEntreContasComoGasto`.
- **Regras do Firestore:** antes de gravar nessas duas coleções novas, **pare e me avise.** Eu publico este bloco no navegador:
  ```
  match /usuarios/{uid}/limitesCategoria/{categoriaId} {
    allow read, write: if request.auth != null && request.auth.uid == uid;
  }
  match /usuarios/{uid}/preferencias/{doc} {
    allow read, write: if request.auth != null && request.auth.uid == uid;
  }
  ```
- **Limitação conhecida, até a Rodada 5:**
  - o servidor ignora categorias fora do catálogo de 21, então compras do banco **não caem sozinhas** numa categoria criada por mim;
  - `palavrasChave` é só gravada, ainda não é aplicada;
  - na tela "Nova categoria", o campo "Classificar sozinho quando o extrato tiver" mostra a ajuda "Começa a funcionar numa próxima atualização". Não esconda o campo.

---

## 5. Totais: uma função só (reforça a regra 2.6)

- Crie uma função pura, por exemplo `CalculadoraResumo`, que recebe as transações, o período, `diaInicioMes`, `incluirTransferencias` e `contarEntreContasComoGasto`. Ela devolve gastos, entradas, transferências, totais por categoria, por dia e por destinatário.
- **Início, Gastos, Transações e Categorias usam só ela.**
- O período padrão é o **mês atual**, a partir do `diaInicioMes`. Hoje a Home soma todos os meses (R$ 67 mil contra R$ 6 mil).
- "↓ 12% em relação a novembro": se o mês anterior não tiver dados, **esconda a linha**.
- "% do orçamento": se não houver orçamento definido, mostre "Definir orçamento ›" no lugar.
- Segmentado Mês / 7 dias / Ano: em "Ano", o gráfico "Gasto por dia" vira "Gasto por mês" (12 barras).
- Em Transações:
  - a aba "Saídas" mostra só gastos;
  - o cartão de totais "Saídas" soma gastos e transferências para outra pessoa;
  - entre minhas contas, fatura e investimento ficam fora dos dois.
- Filtre no app, em memória, em vez de criar consultas compostas no Firestore. Assim não precisamos criar índices.

---

## 6. O que fica de fora por enquanto (não implemente, nem como botão sem função)

| Item da especificação | Motivo | Quando |
|---|---|---|
| "Avisos de limite de categoria" (Configurações) e "Aviso quando chegar a 80%" | O app usa assinatura grátis da Apple, sem push. O aviso virá pelo Telegram. | Fase 3. Por ora, grave só `avisoEm80`, sem mostrar a chave. |
| "Repetir todo mês" (Nova transação) | Precisa de algo que crie a transação todo mês. | Depois |
| "Dividir valor" (Detalhe da transação) | Muda o modelo de dados. | Depois |
| "Sincronizado há X min" e "Sincronizar" **por banco** | O Meu Pluggy atualiza a cada 24 h, e o servidor sincroniza tudo junto. | Mostre "Atualizado em {data}" por banco, se houver data, e **um** botão "Sincronizar agora" com `PluggyAPIClient.sincronizar()` e o estado "Sincronizando…". |
| "Saiu da conta (banco + final)" | Não guardamos o final da conta. | Mostre só o nome do banco. |

"Ocultar dos relatórios" e "Observação" **entram**: são os campos opcionais `ocultoRelatorios` (Bool) e `observacao` (String) na transação, e a `CalculadoraResumo` ignora as transações ocultas.

**Face ID entra**, com `LocalAuthentication`. Adicione `INFOPLIST_KEY_NSFaceIDUsageDescription` = "Usamos o Face ID para proteger seus dados financeiros." nas build settings. Se falhar ou for cancelado, ofereça "Tentar de novo"; não saia da conta.

O atalho "+ → Conta" leva ao fluxo de conectar banco que já existe. A conexão do Meu Pluggy está em investigação à parte: **não mexa em `Pluggy/` nesta tarefa.**

---

## 7. Detalhes de implementação

- **Tamanhos em pt, com Dynamic Type:** use `Font.custom(nome, size:, relativeTo:)`, para acompanhar o tamanho de fonte do sistema.
- **Gráficos com Swift Charts:**
  - arrastar sobre as barras com `chartXSelection`;
  - tocar na rosca com `chartAngleSelection`;
  - rótulos de acessibilidade como na seção 10 da especificação.
- **Fonte única de dados:** um `@Observable` compartilhado (ou a evolução do `TransacaoViewModel`), para que criar uma categoria ou transação pelo "+" atualize todas as abas na hora (seção 7.4 da especificação).
- **Valores de exemplo da especificação** ("Dezembro", "R$ 3.000", "71%", "Ana Souza", "SUPERLAR") são só exemplos. **Nada de valor fixo no código.**
- **Arquivos que deixaram de ser usados** (ex.: `CategoryPieChart.swift`, `SicronizadorPluggy.swift`, `PluggyTransacaoRepository.swift`): **liste, não apague.** Eu decido depois.

---

## 8. Testes

O projeto **não tem alvo de testes.** Na Rodada 1, **pergunte antes** de criar um alvo `app_desenrola_agoraTests` (XCTest ou Swift Testing). Com o meu sim, crie testes para:
- `TipoTransacao.de` (todas as linhas da tabela da seção 2);
- `CalculadoraResumo`: totais por tipo, mês com `diaInicioMes` diferente de 1, fatura fora dos gastos, e a chave de transferências;
- agrupamento por destinatário;
- extração de nome limpo;
- status de limite (< 80%, 80–100%, > 100%).

---

## 9. Rodadas

Cada rodada termina com **build sem erros nem avisos novos** e com capturas no simulador (seção 10).

**Rodada 1 · Fundação**
1. Tokens claro/escuro, com a tabela aprovada por mim antes.
2. `TipoTransacao` e `CalculadoraResumo`, com os testes.
3. Preferências: modelo e repositório. Pare antes de gravar, por causa das regras da seção 4.
4. Barra de abas só com ícones (Dashboard vira "Gastos"), botão "+" e menu rápido.
   - As opções cujas telas ainda não existem abrem a tela antiga equivalente, ou não fazem nada, com um comentário `// Rodada N`.
5. Home e Dashboard antigos passam a usar a `CalculadoraResumo`, para os números baterem já nesta rodada.

**Rodada 2 · Início + Gastos** (seções 4 e 5 da especificação, com os ajustes daqui).

**Rodada 3 · Transações + Detalhe da transação + Nova transação** (seções 6 e 8).
- Na Nova transação, os chips de entrada (Salário, Pix recebido, Rendimentos) gravam `categoriaId = "receitas"`. O chip vira a descrição se ela estiver vazia.
- Os chips de transferência gravam `transferencias` ou `entre_minhas_contas`.

**Rodada 4 · Categorias + Detalhe + Nova categoria + Configurações** (seções 7 e 9).

**Rodada 5 · Servidor (só quando eu pedir; eu rodo `vercel --prod`)**
- O motor passa a aceitar categorias `u_…` do usuário.
- O motor aplica `palavrasChave` como regra.
- "Aplicar a compras parecidas" passa a funcionar.
- O motor deixa de marcar compra no cartão (crédito ou débito) como `transferencias` (regra 2.6). Depois disso, a exceção em `Transacao.categoriaIdEfetivo` pode sair.
- Explique cada arquivo de `backend/` que mudar e rode `node --test testes/motor.test.js`.

---

## 10. Entrega de cada rodada

1. Arquivos criados e alterados (caminho completo).
2. Mudanças no modelo de dados (campos novos, todos opcionais).
3. Diferenças em relação à especificação e a este documento, com o motivo.
4. Capturas no simulador iPhone 17, **no claro e no escuro**, salvas em `docs/capturas_repaginacao/rodadaN/` com `xcrun simctl io booted screenshot`.
5. **Um teste curto para eu fazer**, passo a passo, com o resultado esperado.
