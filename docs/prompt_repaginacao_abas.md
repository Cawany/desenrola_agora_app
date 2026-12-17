# Tarefa: aplicar a repaginação das abas do app "Desenrola Agora"

Você vai atualizar as abas principais do app (Início, Transações, Gastos, Categorias, botão "+" e Configurações) com um design novo já aprovado. Este documento é a especificação completa: cores, textos, componentes, interações, regras de dados e critérios de aceite. Siga com precisão.

Referências visuais: se eu anexar as imagens da pasta "Desenrola Agora - Abas do app" (14 PNGs, um por tela), use-as para conferir o layout. Este documento é a fonte principal.

---

## 0. Antes de começar (obrigatório)

1. **Entenda o projeto:** a stack (SwiftUI, React Native, Flutter etc.), a navegação por abas, o tema/estilos, os modelos de dados (transação, categoria, conta), a integração bancária (Pluggy) e onde ficam os cálculos dos totais.
2. **Reaproveite a lógica que funciona.** Troque a interface e estenda os modelos só onde este documento pede. Não reescreva a sincronização com o banco.
3. **Mostre um plano curto antes de editar:**
   - arquivos que vai criar ou alterar;
   - mudanças no modelo de dados e se precisam de migração;
   - dependências novas, se houver.

   Espere minha confirmação antes de alterar o esquema de dados, rodar migrações ou instalar pacotes.
4. **Trabalhe numa branch nova** (ex.: `feat/repaginacao-abas`). Não faça commit nem push sem eu pedir. Nunca coloque chaves ou segredos no código.
5. **Se o login novo (tela roxa) ainda não foi aplicado,** não mexa nele nesta tarefa. Ele tem um prompt próprio.

---

## 1. Tokens visuais (tema claro das abas)

Centralize no arquivo de tema e use em todas as telas.

| Token | Hex | Uso |
|---|---|---|
| `brand.700` | `#4C1D95` | Bloco de resumo do Início, chips e abas selecionadas, títulos de grupo |
| `brand.650` | `#5B21B6` | Cartões dentro do bloco roxo, ícone ativo da barra de abas |
| `brand.600` | `#6D28D9` | Botão principal, botão "+", bloco de Gastos, links e ações |
| `brand.500` | `#7C3AED` | Barra de limite "ok" |
| `brand.400` | `#A78BFA` | Barras do gráfico, borda de item selecionado |
| `brand.300` | `#C4B5FD` | Barras de meses não selecionados |
| `brand.200` | `#DDD0FF` | Bordas de chips/filtros, trilho de chave desligada |
| `brand.150` | `#EDE4FF` | Fundo da aba ativa, selos |
| `brand.100` | `#F3EEFF` | Fundos de segmentados, divisórias leves, trilhos de barra |
| `brand.50` | `#FAF7FF` | Fundos de cartões e blocos de gráfico |
| `text.primary` | `#1E1433` | Texto principal, valores de saída |
| `text.secondary` | `#6B5B85` | Legendas, subtítulos |
| `text.tertiary` | `#574A72` | Textos de apoio |
| `entrada` | `#15803D` (fundo `#DCFCE7`) | Valores de entrada (+) |
| `transferencia` | `#475569` (fundo `#E2E8F0`) | Valores de transferência |
| `alerta.perto` | `#D97706` (texto `#B45309`) | Categoria perto do limite (≥ 80%) |
| `alerta.passou` | `#DC2626` (texto `#B91C1C`) | Categoria acima do limite |
| `aviso.fundo` | `#FFF7ED` (borda `#FED7AA`, texto `#7C2D12`) | Faixa "sem categoria" |

Cores das categorias (ícone / fundo do círculo):
- Contas de casa: `#B45309` / `#FEF3C7`
- Mercado: `#2563EB` / `#DBEAFE`
- Restaurantes: `#EA580C` / `#FFEDD5`
- Transporte: `#15803D` / `#DCFCE7`
- Lazer: `#DB2777` / `#FCE7F3`
- Compras: `#7C3AED` / `#EDE4FF`
- Transferências: `#64748B` / `#E2E8F0`

Paleta para categorias novas (cor / fundo): roxo `#7C3AED`/`#EDE4FF`, azul `#2563EB`/`#DBEAFE`, verde `#15803D`/`#DCFCE7`, laranja `#EA580C`/`#FFEDD5`, rosa `#DB2777`/`#FCE7F3`, âmbar `#B45309`/`#FEF3C7`, turquesa `#0F766E`/`#CCFBF1`, cinza `#475569`/`#E2E8F0`.

**Tipografia:** Plus Jakarta Sans (pesos 400, 500, 600, 700, 800). Se o login novo ainda não a carregou, carregue do jeito idiomático da stack.
- Título da tela: 26 px, peso 800, letter-spacing −0,4.
- Título de seção: 18 px, peso 800.
- Texto: 15 px. Legendas: 12–13 px. Valores em destaque: 34–36 px, peso 800.

**Formas e espaçamento:**
- Margem lateral: 20 px.
- Cantos: cartões 16–18 px; blocos grandes 22–24 px; chips 99 px (pílula).
- Ícones em círculo: 40–42 px.
- Área de toque mínima: 44 × 44 px.

**Contraste:** nenhum texto clicável em lilás claro sobre branco. Hoje "Fechar", "Cancelar", "Salvar", "Conectar novo banco" e os filtros quase não aparecem. Use `brand.600` ou `brand.700` no texto.

**Ícones:** traço arredondado, espessura 2 (SF Symbols, Lucide ou o que o projeto já usa).

---

## 2. Regra de negócio central: tipos de transação

Isso muda todos os números do app, então faça primeiro.

1. **Toda transação tem um tipo:** `gasto`, `entrada` ou `transferencia`.
   - Transferência tem um subtipo: `para_outra_pessoa` ou `entre_minhas_contas`.
   - Pix enviado e TED/DOC entram inicialmente como `transferencia / para_outra_pessoa`.
   - A pessoa pode reclassificar (seção 6.2).
2. **"Gastos" do mês = soma só dos `gasto`.** Transferências ficam fora, a menos que a chave "Incluir transferências" esteja ligada na aba Gastos.
3. **`entre_minhas_contas` nunca conta** nem como gasto nem como saída.
4. **Reclassificar um destinatário vale para os próximos:** se a pessoa marcar um Pix para "Ana Souza" como "entre minhas contas", os próximos Pix para o mesmo destinatário seguem a mesma regra.
5. **Nome legível:** extraia um nome limpo da descrição do banco (ex.: "COMPRA CARTAO VISA - SUPERLAR LJ 08 - DOCTO: 500139" → "Superlar"; "PIX ENVIADO - DES: ANA S..." → "Ana Souza") e guarde a descrição original para mostrar no detalhe.
6. **Corrija a divergência atual:** a Home mostrava "Gasto do mês" de R$ 67.113,49 e o Dashboard R$ 6.693,63 para o mesmo mês. Todos os totais devem vir de uma única função, com o mesmo período.

---

## 3. Barra de abas e botão "+"

- **Barra flutuante em pílula:** fundo branco, borda `#EDE4FF`, sombra suave, altura 64 px, cantos 32 px.
  - **Quatro abas só com ícones, sem texto visível:** Início (casa), Transações (lista), Gastos (gráfico de pizza), Categorias (etiqueta).
  - Aba ativa: fundo `brand.150`, ícone `brand.650` com traço 2,4. Inativas: ícone `text.secondary`.
  - Cada aba tem rótulo de acessibilidade ("Início", "Transações", "Gastos", "Categorias").
- **A aba antes chamada "Dashboard"/"Painel" agora se chama "Gastos".**
- **Botão "+"** circular, 64 px, `brand.600`, à direita da barra. Ao tocar, o ícone gira 45° e vira "×", e abre o **menu rápido** (folha sobre a tela, com fundo escurecido):
  - título "Adicionar" e subtítulo "O que você quer registrar?";
  - grade 2 × 2:
    - **Gasto** ("Compra, conta, Pix enviado") → Nova transação com tipo Gasto;
    - **Entrada** ("Salário, Pix recebido") → Nova transação com tipo Entrada;
    - **Transferência** ("Entre contas ou pessoas") → Nova transação com tipo Transferência;
    - **Conta** ("Conectar banco ou carteira") → fluxo de conectar banco;
  - lista abaixo:
    - **Nova categoria** ("Com ícone, cor e limite") → Nova categoria;
    - **Definir orçamento do mês** ("Limite geral ou por categoria") → Categorias.
  - Tocar fora ou no "×" fecha o menu.

---

## 4. Início

De cima para baixo, com rolagem e espaço no fim para a barra flutuante:

1. **Cabeçalho:** "Bom dia, {nome}" (14 px, `text.secondary`) e "Suas finanças" (26 px, 800).
   - À direita, dois botões circulares de 44 px:
     - **olho**, que oculta/mostra todos os valores da tela como "R$ ••••";
     - **engrenagem**, que abre Configurações.
2. **Bloco de resumo** (`brand.700`, cantos 24, padding 20). **Enxuto, de propósito: não adicione mais nada aqui.**
   - "Gastos de dezembro" (14 px, `#E9DFFF`);
   - valor (36 px, 800, branco);
   - "71% do orçamento de R$ 3.000" (13 px, `#D8C8FF`);
   - dois cartões lado a lado (fundo `brand.650`): **Entrou** {total de entradas} e **Transferiu** {total de transferências}.
3. **"Para onde foi"** + link "Ver gastos" → aba Gastos.
   - As 4 categorias com maior gasto, cada uma em cartão com ícone em círculo colorido, nome, valor e barra fina proporcional ao % do total.
   - **Ao tocar num cartão**, ele se expande e mostra "{x}% dos gastos · {n} transações" e o link "Ver transações", que abre Transações já filtrada pela categoria.
4. **Aviso de transferências** (fundo `brand.100`), mostrado só se houver transferências no mês:
   - texto: "**R$ X** saíram como transferência este mês. Alguma foi entre contas suas? Se sim, ela não deveria contar como gasto.";
   - link "Revisar transferências".
5. **"Últimas transações"** + link "Ver todas": 3 itens no padrão de linha da seção 6.
6. **Remova** o botão grande "Sincronizar Pluggy" e o gráfico de pizza com legenda longa. A sincronização fica nas Configurações e pode ganhar "puxar para atualizar".

---

## 5. Gastos (antigo Dashboard)

Mantenha a estrutura e acrescente controle:

1. **Título "Gastos".** Navegação de mês "‹ Dezembro de 2026 ›" e segmentado **Mês / 7 dias / Ano**.
2. **Bloco** (`brand.600`, cantos 22). **Enxuto:**
   - "Gastos de dezembro";
   - valor (34 px, 800);
   - "↓ 12% em relação a novembro".
   - Com transferências incluídas, o rótulo vira "Saídas de dezembro (com transferências)".
3. **Logo abaixo do bloco, fora dele:** a linha "Incluir transferências" (com a legenda "Pix e envios entre contas") e uma chave. A chave recalcula o total, as barras, a rosca e "Onde mais gastou".
4. **Gasto por dia:** barras dos dias do mês, com dias futuros em cinza claro.
   - **Ao tocar numa barra**, ela fica `brand.700` e um cartão acima do gráfico mostra a data, o valor e "{n} transações ›", que abre Transações filtrada por aquele dia.
   - Permita também arrastar o dedo sobre as barras para percorrer os dias.
5. **Por categoria:** rosca com o total no centro e a legenda em lista abaixo (cor, nome, %, valor).
   - **Ao tocar numa fatia ou num item da legenda**, a fatia se destaca, as outras ficam com opacidade 0,35, o item da legenda ganha fundo `brand.150` e o centro mostra o nome, o valor e "{x}% do total".
   - Tocar de novo desfaz.
6. **"Onde mais gastou"**, com a legenda "Agrupado por quem recebeu. Toque para ver os detalhes."
   - Agrupe por destinatário ou estabelecimento, não por transação.
   - Mostre os 5 maiores, cada um com posição, nome, "{categoria ou forma} · {n} transações", valor, selo do tipo ("Gasto" lilás ou "Transferência" cinza) e barra proporcional ao primeiro.
   - Tocar abre o **detalhe do gasto**:
     - ícone, nome, valor total e selo do tipo;
     - lista com "Saiu da conta" (banco + final), "Forma" (Pix, cartão etc.), "Categoria" e "Peso no mês" (% das saídas);
     - caixa **"O que é isso?"** com explicação em linguagem simples, por exemplo: "Dinheiro que você mandou por Pix para Ana Souza. Saiu da sua conta, mas não é uma compra. Se a conta de destino é sua, marque abaixo e esse valor deixa de contar como gasto.";
     - escolha **"Isso foi:"** (radio) entre **Um gasto** ("Paguei por um produto ou serviço"), **Transferência para outra pessoa** ("Empréstimo, presente, divisão de conta") e **Entre minhas contas** ("A conta de destino também é minha"). Uma linha abaixo explica o efeito de cada escolha. A escolha aplica a regra 2.4;
     - **"Transações que fazem parte ({n})"**, com data, hora, conta e valor de cada uma, e toque para abrir o detalhe da transação.

---

## 6. Transações

### 6.1 Lista
1. Título "Transações".
2. **Busca sempre visível** (48 px, ícone de lupa, placeholder "Buscar por nome, valor ou categoria"). Filtra enquanto a pessoa digita.
3. **Tipos em abas-pílula:** Tudo / Entradas / Saídas / Transferências. Cada uma com um ponto da cor do tipo; a selecionada tem fundo `brand.700` e texto branco.
4. **Filtros em pílulas:**
   - Período ("Dezembro ▾");
   - Conta ("Todas as contas ▾");
   - Categoria ("Categoria ▾", escolha múltipla).
   - Filtro ativo: fundo `brand.700` com "×" para remover.
   - Com algum filtro ativo, aparece **"Limpar filtros"**.
5. **Totais do que está filtrado:** dois cartões, "Entradas +R$ X" (verde) e "Saídas −R$ Y".
6. **Faixa de aviso** quando houver transações sem categoria: "**{n} transações** sem categoria certa · Revisar ›". Ela abre a primeira transação pendente.
7. **Lista agrupada por dia.**
   - Cabeçalho do grupo: "Hoje · 16 dez", "Ontem · 15 dez", "Sáb · 14 dez", em `brand.700`, 14 px, 800, com o saldo do dia à direita.
   - Cabeçalhos fixos ao rolar.
8. **Linha de transação:**
   - círculo de 42 px com o ícone da categoria na cor dela;
   - **nome limpo** (15 px, 600) e embaixo "{forma} · {categoria}" (12 px);
   - valor à direita:
     - **Entrada:** "+R$ 31,60" verde, com "Entrada" pequeno embaixo e ícone de seta para baixo;
     - **Saída:** "−R$ 63,20" em `text.primary`;
     - **Transferência:** "−R$ 53,43" cinza `#475569`, com "Transferência" embaixo e ícone de setas.
   - Nunca use só a cor: mantenha sempre o sinal e o rótulo.
9. **Estado vazio:** "Nenhuma transação com esses filtros."

### 6.2 Detalhe da transação
- **Cabeçalho:** voltar e "Editar"; ícone da categoria, nome limpo, valor grande (34 px) e data com hora.
- **Categoria:** chips para trocar com um toque.
  - Abaixo, a chave **"Aplicar a compras parecidas"** ("Tudo com "SUPERLAR" vai para {categoria}"), que cria uma regra automática.
- **Lista:**
  - Tipo (editável: Gasto / Entrada / Transferência e subtipo);
  - Conta;
  - Forma;
  - **"Como aparece no extrato"**, com a descrição original em fonte monoespaçada.
- **Campo "Observação".**
- **Ações:** "Dividir valor" e "Ocultar dos relatórios".

---

## 7. Categorias

### 7.1 Lista
1. **Cabeçalho:** título "Categorias", subtítulo "Dezembro · seus limites e gastos" e o botão discreto **"+ Nova"** à direita (pílula `brand.150`, texto `brand.700`).
2. **Segmentado Gastos / Receitas.**
3. **Bloco "Orçamento do mês"** (só em Gastos; `brand.700`):
   - "R$ 2.140 de R$ 3.000";
   - barra;
   - dias restantes;
   - "2 categorias perto do limite · 1 passou do limite".
4. **Ordenar:** "Perto do limite" (padrão) / "Maior valor" / "A–Z".
5. **Cartão de categoria** (borda `brand.100`, cantos 18):
   - ícone em quadrado arredondado colorido (42 px), nome, "{n} transações", valor do mês e "de R$ {limite}";
   - **com limite:** barra de 8 px e status em texto colorido:
     - abaixo de 80%: "{x}% usado · restam R$ Y" em roxo;
     - de 80% a 100%: "Perto do limite · {x}% usado" em âmbar;
     - acima de 100%: "Passou R$ Y do limite" em vermelho;
   - **sem limite:** link "Definir limite mensal ›";
   - categoria criada há pouco ganha o selo **"Nova"**.
   - Tocar no cartão abre o detalhe.
6. **No fim da lista de Gastos:** cartão tracejado "Transferências · R$ X", com a legenda "Ficam fora do orçamento. Marque as que forem gastos de verdade."

### 7.2 Detalhe da categoria
- Cabeçalho com voltar e "Editar"; ícone, nome e descrição curta.
- **Bloco do mês:** valor, "de R$ {limite}", barra e status (mesmas regras de cor).
- **"Últimos 6 meses":** barras tocáveis, com o mês selecionado em `brand.700` e o valor acima do gráfico. Mostre também a média.
- **"Limite mensal":** botões − e + (passos de R$ 50) e "Aviso quando chegar a 80%".
- **"Regras automáticas":** lista ("Quando o extrato tiver SUPERLAR → Mercado") e "+ Nova regra".
- **"Transações ({n})"** do mês, com "Ver todas" levando a Transações filtrada.

### 7.3 Nova categoria (pelo "+ Nova" da aba ou pelo menu do "+")
- **Cabeçalho:** "Cancelar", título "Nova categoria" e o botão "Salvar". O botão fica desabilitado (lilás claro) até haver um nome.
- **Prévia ao vivo** no topo: o cartão como ficará na lista, que atualiza enquanto a pessoa preenche.
- **Campos:**
  - **Nome** (placeholder "Ex.: Pets, Academia, Presentes");
  - **Tipo:** segmentado Gasto / Receita;
  - **Ícone:** grade de 12 opções (pata, carrinho, casa, carro, talheres, coração, sacola, livro, haltere, presente, avião, celular);
  - **Cor:** 8 bolinhas (paleta da seção 1), com anel escuro na escolhida;
  - **Limite mensal (opcional)**, com a ajuda "Você recebe um aviso quando chegar a 80% do limite.";
  - **"Classificar sozinho quando o extrato tiver (opcional)"** (ex.: "PETZ, COBASI"), que cria a regra.

### 7.4 Integração obrigatória entre "+" e Categorias
- A categoria criada (por qualquer caminho) **aparece imediatamente** na aba Categorias (com o selo "Nova") e **vira opção** nos chips de Nova transação e no Detalhe da transação.
- Uma transação salva em Nova transação **soma na categoria escolhida**: valor, número de transações e status do limite. Ela também aparece no topo de Transações.
- Use uma **única fonte de dados** compartilhada (store, observable, provider ou o que a stack usa). Assim todas as abas se atualizam sem precisar recarregar.

---

## 8. Nova transação (pelo "+")

- **Cabeçalho:** "Cancelar" e o título "Nova transação". O tipo já vem marcado conforme a opção tocada no menu.
- **Segmentado Gasto / Entrada / Transferência.** A cor do valor muda: escuro, verde ou cinza.
- **Valor grande** (44 px, 800, centralizado), com teclado numérico.
- **Descrição.**
- **Categoria em chips,** cada um com o ponto colorido. A lista muda por tipo:
  - Gasto: as categorias de gasto, incluindo as criadas pela pessoa;
  - Entrada: Salário, Pix recebido, Rendimentos e as receitas criadas;
  - Transferência: Para outra pessoa, Entre minhas contas.
  - No fim, o chip tracejado **"+ Nova"**, que abre Nova categoria e volta com ela selecionada.
- **Lista:** Conta, Data (padrão "Hoje") e "Repetir todo mês" (chave).
- **Botão inteiro "Salvar gasto" / "Salvar entrada" / "Salvar transferência".**

---

## 9. Configurações

- **Cabeçalho:** "Configurações" e o botão "Fechar" (pílula `brand.150`, texto `brand.700`).
- **Cartão de perfil:** iniciais em círculo `brand.600`, nome, e-mail e "Editar".
- **CONTAS CONECTADAS:**
  - cada banco com o status "Sincronizado há X min" (ponto verde) e o botão "Sincronizar" (que mostra "Sincronizando…" enquanto roda);
  - "+ Conectar novo banco".
- **COMO O APP CALCULA:**
  - Orçamento mensal;
  - "Meu mês começa no dia";
  - chave "Contar transferências entre minhas contas como gasto" (desligada por padrão; ajuda: "Desligado: elas aparecem na lista, mas não somam nos gastos.");
  - chave "Abrir o app com valores ocultos";
  - "Categorias e regras automáticas ›".
- **SEGURANÇA E AVISOS:** "Entrar com Face ID" e "Avisos de limite de categoria" (padrão 80%).
- **"Sair da conta"** separado no fim: fundo branco, borda `#FECACA`, texto e ícone `#B91C1C`.

---

## 10. Acessibilidade e qualidade

- Rótulos de acessibilidade em todos os botões só com ícone: abas, olho, engrenagem, "+", voltar.
- Gráficos acessíveis: cada barra e fatia com um rótulo do tipo "Dia 6: R$ 330,00" e "Mercado: R$ 614,33, 29%".
- Estados selecionados anunciados como selected/pressed/checked.
- Contraste mínimo de 4,5:1 nos textos.
- Valores em formato brasileiro (`R$ 1.234,56`), com o sinal "−" (menos) nas saídas.
- Respeite o tamanho de fonte do sistema sem quebrar o layout.
- Listas longas com rolagem fluida e renderização sob demanda.

---

## 11. Critérios de aceite

- [ ] A barra de abas tem só ícones, com rótulos de acessibilidade, e a aba "Dashboard/Painel" virou "Gastos".
- [ ] O botão "+" abre o menu rápido com as 6 opções, e cada uma leva ao lugar certo.
- [ ] Os tipos gasto/entrada/transferência existem no modelo; os totais de gastos excluem transferências e há uma função única de totais (Home e Gastos batem).
- [ ] O bloco roxo do Início e o de Gastos estão enxutos, exatamente como nas seções 4 e 5.
- [ ] Barras, rosca, legenda e "Onde mais gastou" são tocáveis e mostram os detalhes descritos.
- [ ] O detalhe do gasto permite reclassificar, e a reclassificação vale para o mesmo destinatário dali em diante.
- [ ] Transações tem busca, tipos, filtros com "Limpar", totais filtrados, agrupamento por dia, nomes limpos e o detalhe com troca de categoria e regra.
- [ ] Categorias tem limites, status por cor e texto, ordenação, detalhe e Nova categoria com prévia ao vivo.
- [ ] Criar uma categoria ou uma transação pelo "+" atualiza Categorias, Transações e Início na hora (seção 7.4).
- [ ] As Configurações têm "Como o app calcula" e o botão "Sincronizar" por conta.
- [ ] O app compila e roda sem erros nem avisos novos; os testes existentes passam. Crie testes para: cálculo de totais por tipo, agrupamento por destinatário, extração de nome limpo, status de limite (< 80%, 80–100%, > 100%).

## 12. O que me entregar

1. Resumo dos arquivos criados e alterados.
2. Mudanças no modelo de dados e na migração, se houver.
3. Qualquer diferença em relação a este documento, com o motivo.
4. Capturas de tela de cada aba no simulador, para eu comparar com as imagens de referência.