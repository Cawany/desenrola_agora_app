# Prompt para o Claude Code: Dashboard e gráfico da Home no modo escuro

> Cole no Claude Code, aberto na pasta `/Users/cw/Documents/app_desenrola_agora/`, a frase:
> **"Leia `docs/prompt_modo_escuro.md` e faça o que ele pede."**

---

## Contexto

Projeto iOS **Desenrola Agora** (SwiftUI, iOS 27, Swift 5, isolamento padrão `MainActor`, pastas sincronizadas com o disco). Eu sou iniciante.

**O problema:** com o iPhone no modo **escuro**, as outras abas ficam escuras, mas a aba **Dashboard** continua branca. Pior: o título "Dashboard" some, porque o texto fica branco (cor do sistema no escuro) em cima do fundo branco fixo.

**A causa, já identificada:** o Dashboard e o gráfico da Home usam cores **fixas**, pensadas só para o modo claro:

| Arquivo | Linha (aprox.) | Cor fixa |
|---|---|---|
| `Views/DashboardView.swift` | 31 | `.background(Color.white)` na tela inteira |
| `Views/DashboardView.swift` | 97, 105, 165 | cartões e seletor com `AppColors.lightPurple_1` (#F5F3FF) |
| `Views/DashboardView.swift` | 156 | item ativo do seletor com `Color.white` |
| `Components/DashboardCharts.swift` | 10–12 | `DashboardCores.textoCinza` (#6B6878) e `roxoTexto` (#4C1D95) fixos |
| `Components/DashboardCharts.swift` | 310 | quadrado da posição do ranking com `Color.white` |
| `Components/DashboardCharts.swift` | 334, 352 | cartões e trilho da barra com `lightPurple_1` / `purpleLight_3` |
| `Components/HomeCategoriaChart.swift` | 80 | cartão com `lightPurple_1` |

## O que fazer

### 1. Criar cores que se adaptam ao modo claro e escuro

Em `Theme/AppColors.swift`, acrescente (sem mudar nada do que já existe):

- um inicializador `Color(claro: UInt, escuro: UInt)`, feito com `UIColor { traits in traits.userInterfaceStyle == .dark ? … : … }`, reaproveitando o `Color(hex:)` que já existe para converter os números;
- um `enum CoresAdaptaveis` com estes tokens:

| Token | Claro | Escuro | Uso |
|---|---|---|---|
| `fundoTela` | `Color(.systemBackground)` | (o próprio sistema) | fundo da tela |
| `superficie` | #F5F3FF | #221D33 | cartões, seletor de período, cartão do gráfico da Home |
| `trilho` | #E9E3FF | #3A3150 | trilho da barra de progresso, tracinho dos dias sem gasto |
| `textoSecundario` | #6B6878 | #A9A4B8 | textos cinza |
| `seletorAtivo` | #FFFFFF | #3A3150 | fundo do item ativo do seletor e quadrado da posição no ranking |
| `textoDestaque` | #4C1D95 | #E9E3FF | texto do item ativo do seletor |

### 2. Usar essas cores no Dashboard e no gráfico da Home

- `DashboardView.swift`: trocar `.background(Color.white)` por `.background(CoresAdaptaveis.fundoTela)`; trocar os `lightPurple_1` por `superficie`; trocar o `Color.white` do item ativo por `seletorAtivo`.
- `DashboardCharts.swift`: fazer `DashboardCores.textoCinza` apontar para `CoresAdaptaveis.textoSecundario` e `DashboardCores.roxoTexto` para `CoresAdaptaveis.textoDestaque` (assim todos os usos mudam juntos); trocar o `Color.white` do ranking por `seletorAtivo`; os `lightPurple_1` por `superficie`; o `purpleLight_3` do trilho (e do tracinho dos dias sem gasto, se usar a mesma cor) por `trilho`.
- `HomeCategoriaChart.swift`: trocar o `lightPurple_1` do cartão por `superficie`.
- **Não mude:** o cartão roxo de destaque (`purpleDark_1` com texto branco), as cores das categorias, as cores das colunas (#6D28D9 e #A78BFA) e o vermelho/verde dos valores. Eles funcionam nos dois modos.
- Textos que hoje não têm cor definida (por exemplo, o título "Dashboard" e os valores) continuam com a cor padrão do sistema, que já se adapta sozinha. **Não force `.black` nem `.white` neles.**

### 3. Regras

1. Altere só `Theme/AppColors.swift`, `Views/DashboardView.swift`, `Components/DashboardCharts.swift` e `Components/HomeCategoriaChart.swift`.
2. **Não** use `.preferredColorScheme(.light)`: eu quero que o app acompanhe o modo do iPhone.
3. Não mexa em `backend/`, nas configurações do projeto, no `FinanceApp.swift` nem no `AppDelegate.swift`. Não adicione pacotes. Não faça commit nem push.

## Como verificar

1. Compile para o simulador:
   `xcodebuild -project app_desenrola_agora.xcodeproj -scheme app_desenrola_agora -destination 'platform=iOS Simulator,name=iPhone 17' build`
   O resultado esperado é **BUILD SUCCEEDED**.
2. Me diga, no fim, quais arquivos você alterou e como eu testo:
   - no simulador, **Shift+Cmd+A** alterna entre claro e escuro;
   - no **modo escuro**, o Dashboard deve ficar com fundo escuro, cartões roxo-escuros, textos legíveis e o título "Dashboard" visível;
   - no **modo claro**, tudo deve ficar igual a antes;
   - na Home, o cartão do gráfico "Gasto por categoria" também deve escurecer no modo escuro.
