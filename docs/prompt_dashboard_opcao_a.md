# Prompt para o Claude Code: Dashboard novo (Opção A, "cartões suaves")

> Cole no Claude Code, aberto na pasta `/Users/cw/Documents/app_desenrola_agora/`, a frase:
> **"Leia `docs/prompt_dashboard_opcao_a.md` e faça o que ele pede."**

---

## Contexto

Você está no projeto do app iOS **Desenrola Agora** (SwiftUI). A pasta do app é `app_desenrola_agora/` e o projeto é `app_desenrola_agora.xcodeproj`. O alvo é iOS 27, Swift 5, com isolamento padrão `MainActor` e "approachable concurrency". As pastas do Xcode são sincronizadas com o disco: um arquivo `.swift` criado dentro de `app_desenrola_agora/` entra no projeto sozinho.

Eu sou iniciante. Quero trocar o visual da tela **Dashboard** (`Views/DashboardView.swift`) pelo design "Opção A · Cartões suaves", aprovado no Claude Design.

## Regras (importantes)

1. **Só mexa em `Views/DashboardView.swift` e em arquivos NOVOS** que você criar (por exemplo, `Components/DashboardCharts.swift`).
2. **NÃO edite estes arquivos.** O roteiro da Fase 2 (`docs/fase2_roteiro_passo_a_passo.md`) vai substituí-los inteiros, e qualquer mudança sua seria apagada: `Models/Transacao.swift`, `Utils/CategoryCatalog.swift`, `ViewModels/TransacaoViewModel.swift`, `Components/TransactionList.swift`, `Components/CategoryPieChart.swift`, `Views/TransactionsView.swift`, `Views/HomeView.swift`, `Pluggy/PluggyAPIClient.swift`.
3. O código novo precisa compilar **antes e depois** da Fase 2. Por isso, use só o que existe nas duas versões:
   - `viewModel.viewState` (`.carregando`, `.sucesso(transacoes:)`, `.erro(mensagem:)`)
   - `viewModel.totalGasto(no:)`, `viewModel.valorPorCategoria(_:)`, `viewModel.topLojas(_:limite:)`
   - `filtrar(_:por:)` e o enum `PeriodoFiltro`
   - `CategoryCatalog.resolver(_:)`, que devolve `nomeExibicao` e `cor`
   - `formatarMoeda(_:)`, `Transacao.dataComoDate`, `Transacao.loja`, `Transacao.categoria`
   - as cores de `Theme/AppColors.swift` (`AppColors.purpleDark_1`, `purpleLight_1`, `purpleLight_3`, `lightPurple_1`)
4. **Não use `viewModel.gastoPorDia`:** ele devolve os dias fora de ordem (esse é o defeito que aparece hoje no gráfico). Monte a série de dias você mesmo, como descrito abaixo.
5. Não mexa na pasta `backend/`, nas configurações do projeto, nas capabilities, no `FinanceApp.swift` nem em `AppDelegate.swift`. Não adicione pacotes (Swift Package Manager). **Swift Charts** pode ser usado: é da própria Apple e já vem no iOS.
6. Não faça commit nem push.

## O que a tela deve ter (de cima para baixo)

Sem nenhuma borda (`stroke`) em nenhum lugar. Os cartões usam fundo `AppColors.lightPurple_1` (#F5F3FF), sem contorno. Fundo da tela branco, padding lateral de 20, espaço de 28 entre as seções.

### 1. Cabeçalho
- "Dashboard" (fonte grande, negrito) e, abaixo, o período por extenso em cinza: mês atual ("Dezembro de 2026"), "Últimos 7 dias" ou o ano ("2026").
- **Seletor de período** com 3 opções, **Mês**, **7 dias** e **Ano**, ligadas a `PeriodoFiltro.mesAtual`, `.ultimos7Dias` e `.anoAtual`. Visual: uma pílula de fundo #F5F3FF com 4 pt de respiro; o item selecionado tem fundo branco e texto roxo escuro (#4C1D95); os outros, texto cinza. Altura mínima de 36 pt e alvo de toque de pelo menos 44 pt.
- **Todos os números da tela usam só as transações do período escolhido** (`filtrar(transacoes, por: periodo)`). Hoje a tela soma tudo, de todos os meses.

### 2. Cartão de destaque (total)
- Fundo `AppColors.purpleDark_1` (#6D28D9), cantos de 24, padding de 22.
- "Gasto do mês" (ou "Gasto nos últimos 7 dias" / "Gasto no ano") em #E9E3FF, tamanho 14.
- O valor de `viewModel.totalGasto(no: filtradas)` em branco, tamanho 36, negrito.
- Uma "pílula" com "N transações" (branco a 16% de opacidade, cantos arredondados), contando só as transações do período.

### 3. Gasto por dia
- Título "Gasto por dia" à esquerda e, à direita, em cinza, "Maior: dd/MM" (no Ano, "Maior: mês").
- Cartão #F5F3FF, cantos de 20, **sem borda**.
- Gráfico de colunas com **todos** os dias do período, **em ordem**:
  - **Mês:** do dia 1 ao último dia do mês atual.
  - **7 dias:** os últimos 7 dias, até hoje.
  - **Ano:** 12 colunas, de janeiro a dezembro.
- O valor de cada coluna é `viewModel.totalGasto(no: transacoesDaqueleDia)`. Assim a regra de "o que conta como gasto" fica sempre igual à do resto do app (depois da Fase 2, o pagamento de fatura sai sozinho).
- Cores: a coluna de **maior** valor em #6D28D9; as outras com valor em #A78BFA; os dias com zero aparecem como um tracinho de 3 pt em #E9E3FF (para mostrar que o dia existe). Cantos de 3, espaço de 3 entre as colunas, altura máxima de 124 pt.
- Eixo de baixo: só alguns rótulos (no Mês: 01, 08, 15, 22 e o último dia; nos 7 dias: as iniciais dos dias da semana; no Ano: J F M A M J J A S O N D), tamanho 11, em cinza.
- Pode usar Swift Charts (`BarMark`) ou `HStack` com retângulos, o que ficar mais simples e fiel.
- `accessibilityLabel` resumindo o gráfico (por exemplo, "Maior gasto em 05/12: R$ 4.800,00").

### 4. Por categoria
- Título "Por categoria". Cartão #F5F3FF, cantos de 20.
- Uma **rosca** (donut) centralizada de 168 pt, com espessura de cerca de 22 pt e um pequeno espaço entre as fatias, usando os dados de `viewModel.valorPorCategoria(filtradas)`. A cor de cada fatia é `CategoryCatalog.resolver(nome).cor`. No centro, "Total" (12, cinza) e o valor sem centavos (18, negrito).
- Pode usar Swift Charts (`SectorMark` com `innerRadius` e `angularInset`).
- Abaixo da rosca, uma legenda com uma linha por categoria, da maior para a menor: bolinha de 10 pt na cor da categoria, nome, porcentagem em cinza (13) e o valor alinhado à direita (negrito).

### 5. Onde mais gastou
- Título "Onde mais gastou". Use `viewModel.topLojas(filtradas, limite: 5)`.
- Cada loja é um cartão #F5F3FF de cantos 16, com padding de 12 × 14 e espaço de 10 entre os cartões:
  - à esquerda, um quadrado branco de 36 pt com cantos de 12 e o número da posição em roxo #6D28D9;
  - o nome da loja (15, negrito, uma linha com reticências) e, embaixo, a categoria em cinza: pegue a primeira transação do período com aquela `loja` e use `CategoryCatalog.resolver(transacao.categoria).nomeExibicao`;
  - o valor à direita (15, negrito);
  - embaixo de tudo, uma barra de progresso de 6 pt: trilho #E9E3FF e preenchimento #A78BFA, proporcional à maior loja (a primeira fica cheia).

### Estados
- `.carregando`: `ProgressView` centralizado.
- `.erro`: a mensagem em vermelho.
- Período sem gastos: o cartão de destaque com R$ 0,00 e, no lugar dos gráficos, o texto "Sem gastos neste período." em cinza.

### Acessibilidade e cores
- Texto cinza = #6B6878 (passa no contraste em fundo branco e em #F5F3FF).
- Nada de texto menor que 11.
- Respeite o Dynamic Type nos textos (use `.font(.system(size:))` só onde o tamanho fixo for necessário para o gráfico).

## Organização sugerida do código
- `Views/DashboardView.swift`: a tela, o seletor de período e o cartão de destaque.
- `Components/DashboardCharts.swift` (novo): `GastoPorDiaChart`, `CategoriaDonutChart` e `RankingLojasList`, mais as funções que montam a série de dias (puras, recebendo as transações e uma closure de soma, por exemplo `soma: ([Transacao]) -> Double`, para não depender de detalhes do view model).
- Remova do `DashboardView.swift` os componentes antigos (`DailyBarChart`, `StoreRanking`) e as bordas `.overlay(RoundedRectangle…stroke…)`. O `MetricCard` pode sair, já que o cartão de destaque o substitui.

## Como verificar
1. Compile para o simulador iPhone 17:
   `xcodebuild -project app_desenrola_agora.xcodeproj -scheme app_desenrola_agora -destination 'platform=iOS Simulator,name=iPhone 17' build`
   O resultado esperado é **BUILD SUCCEEDED**. Se o nome do scheme for outro, descubra com `xcodebuild -list`.
2. Me diga, no fim:
   - quais arquivos você criou e quais alterou (devem ser só `DashboardView.swift` e os novos);
   - o que eu devo ver ao rodar o app com **Cmd+R** e abrir a aba Dashboard: o seletor de período, o cartão roxo com o total, as colunas em ordem com o maior dia destacado, a rosca com o total no centro e o ranking com as barras, tudo sem bordas.
