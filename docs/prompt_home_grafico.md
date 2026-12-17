# Prompt para o Claude Code: gráfico da Home (mesmo estilo da Opção A)

> Cole no Claude Code, aberto na pasta `/Users/cw/Documents/app_desenrola_agora/`, a frase:
> **"Leia `docs/prompt_home_grafico.md` e faça o que ele pede."**

---

## Contexto

Você está no projeto do app iOS **Desenrola Agora** (SwiftUI). A pasta do app é `app_desenrola_agora/` e o projeto é `app_desenrola_agora.xcodeproj`. O alvo é iOS 27, Swift 5, com isolamento padrão `MainActor`. As pastas do Xcode são sincronizadas com o disco: um arquivo `.swift` criado dentro de `app_desenrola_agora/` entra no projeto sozinho.

Eu sou iniciante. Na tela **Home** (`Views/HomeView.swift`), quero trocar **só o gráfico "Gasto por categoria"**: hoje ele é uma pizza dentro de uma caixa com borda cinza. Ele deve ficar no mesmo estilo do Dashboard novo (Opção A, "cartões suaves"). **Nada mais da Home muda.**

> Versão anterior deste prompt: ela mandava parar se a Home ainda fosse a antiga. **Isso não vale mais.** O roteiro da Fase 2 (passo E10) já foi atualizado para chamar o mesmo componente que você vai criar aqui, então a mudança não se perde. Pode fazer agora.

## O que fazer (exatamente)

### 1. Criar `Components/HomeCategoriaChart.swift` (arquivo novo)

O nome e a assinatura precisam ser **exatamente** estes, porque o roteiro da Fase 2 chama o componente assim:

```swift
struct HomeCategoriaChart: View {
    let dados: [(categoria: String, valor: Double)]
    var body: some View { ... }
}
```

- Se existir `CategoriaDonutChart` em `Components/DashboardCharts.swift` (criado pelo prompt do Dashboard), **reaproveite-o por dentro** do `HomeCategoriaChart`. Se precisar de uma versão menor, acrescente parâmetros com valor padrão (por exemplo, `tamanho: CGFloat = 168`), **sem mudar o visual atual do Dashboard**.
- Se não existir, desenhe a rosca dentro do próprio `HomeCategoriaChart` (Swift Charts `SectorMark` ou `Canvas`).

### 2. Em `Views/HomeView.swift`, trocar só este trecho

Hoje está assim:

```swift
VStack {
    CategoryPieChart(dados: gastoPorCategoria)
}
.padding(26)
.overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray, lineWidth: 1))
```

Deve ficar assim:

```swift
// Gráfico novo da Home (rosca + legenda, sem borda): Components/HomeCategoriaChart.swift
HomeCategoriaChart(dados: gastoPorCategoria)
```

O título `Text("Gasto por categoria")` logo acima fica. Nenhuma outra linha do `HomeView.swift` muda.

## O visual do `HomeCategoriaChart`

- O próprio componente desenha o cartão: fundo `AppColors.lightPurple_1` (#F5F3FF), cantos de 20, padding de 16, largura total, **sem borda nenhuma**.
- **Layout horizontal, compacto:**
  - **à esquerda, uma rosca (donut) de 120 pt**, com espessura de cerca de 16 pt e um pequeno espaço entre as fatias. A cor de cada fatia é `CategoryCatalog.resolver(nome).cor`. No centro, a porcentagem da maior categoria (16, negrito) e, embaixo, o nome dela (11, cinza #6B6878, uma linha);
  - **à direita, a legenda:** no máximo 4 linhas, da maior para a menor categoria. Cada linha tem uma bolinha de 8 pt na cor da categoria, o nome (14, uma linha com reticências) e, embaixo, o valor e a porcentagem em cinza (13), por exemplo "R$ 4.800,00 · 68%";
  - se houver mais de 4 categorias, a 4ª linha vira **"Outras"**, somando o resto (cor cinza #9A98A6).
- Os dados chegam prontos (`dados`): **não calcule nada novo** a partir das transações. Assim, os números continuam batendo com o cartão "Gasto do mês". Ordene do maior para o menor dentro do componente.
- Sem dados (lista vazia ou total zero): o texto "Sem gastos ainda." em cinza, dentro do mesmo cartão.
- Acessibilidade: o gráfico inteiro com um `accessibilityLabel` resumido, por exemplo "Moradia 68%, Contas de casa 18%, Celular/Internet 12%, Outros 2%".
- Texto cinza sempre #6B6878; nada menor que 11. Use `formatarMoeda(_:)` para os valores.

## Regras

1. Altere **só** o trecho indicado do `Views/HomeView.swift` e crie o `Components/HomeCategoriaChart.swift`. Pode mexer no `Components/DashboardCharts.swift` **só** para acrescentar parâmetros opcionais ao `CategoriaDonutChart`.
2. **NÃO edite** `Components/CategoryPieChart.swift` (ele só deixa de ser usado na Home) nem os arquivos que a Fase 2 troca: `Models/Transacao.swift`, `Utils/CategoryCatalog.swift`, `ViewModels/TransacaoViewModel.swift`, `Components/TransactionList.swift`, `Views/TransactionsView.swift`, `Pluggy/PluggyAPIClient.swift`.
3. Use só o que existe **antes e depois** da Fase 2: `CategoryCatalog.resolver(_:)` (com `.cor` e `.nomeExibicao`), `formatarMoeda(_:)` e as cores de `Theme/AppColors.swift`.
4. Não mude o cartão "Gasto do mês", a lista "Últimas transações", o botão "Sincronizar Pluggy" nem a engrenagem.
5. Não mexa em `backend/`, nas configurações do projeto, no `FinanceApp.swift` nem no `AppDelegate.swift`. Não adicione pacotes. **Swift Charts** pode ser usado (é da Apple). Não faça commit nem push.

## Como verificar

1. Compile para o simulador iPhone 17:
   `xcodebuild -project app_desenrola_agora.xcodeproj -scheme app_desenrola_agora -destination 'platform=iOS Simulator,name=iPhone 17' build`
   O resultado esperado é **BUILD SUCCEEDED**. Se o nome do scheme for outro, descubra com `xcodebuild -list`.
2. Me diga, no fim:
   - quais arquivos você criou e quais alterou (devem ser o `HomeCategoriaChart.swift` novo, o trecho do `HomeView.swift` e, se precisou, o `DashboardCharts.swift`);
   - o que eu devo ver ao rodar o app com **Cmd+R**: na Home, o gráfico num cartão lilás claro sem borda, com uma rosca pequena à esquerda e a legenda à direita, e o resto da tela igual a antes.
