# Power-ups de sabotagem: plano de construção

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Trocar os 8 power-ups de ajuda por 10 power-ups de sabotagem e defesa, com perda de checkpoint só para quem foi sabotado, venda por moedas e Robux, e loja com rotação.

**Architecture:** As regras ficam num módulo puro (`RegrasSabotagem`), testado no Lune, como na Escalada. O servidor decide todo acerto: confere posse, espera, distância, hub e proteção. Ele manda ao cliente do alvo só o efeito a aplicar no próprio personagem, porque o personagem pertence ao aparelho do jogador. As peças de cada mundo ganham o atributo `Trecho`, para a regra da queda marcada.

**Tech Stack:** Luau, Rojo 7.7.1, Lune 0.11.2 (`lune run testes/rodar`), MarketplaceService (Passes de Jogo e Produtos de Desenvolvedor).

**Spec:** `docs/superpowers/specs/2026-12-13-powerups-sabotagem-design.md`

## Global Constraints

- Branch `powerups-sabotagem`. Nada vai para a `main` sem o sim do dono: push na `main` publica o jogo.
- Commits com o e-mail anônimo do repositório e com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Textos do jogo em português do Brasil.
- Preços: Aura 150 R$, Bomba 99 R$, Taco 79 R$, Gancho 49 R$. Rotação: Banana 40, Congelar 60, Controles Invertidos 50, Tomate 30, Peso 40 moedas, ou 5 R$ por 1 uso, ou 10 R$ por 3 usos. Escudo 40 moedas, sempre à venda.
- Esperas: Aura 60 s (dura 15 s, raio 8), Bomba 30 s (alcance 40, raio 10), Taco 8 s (alcance 6), Gancho 20 s (alcance 40).
- Efeitos: Congelar 2 s, Controles Invertidos 5 s, Tomate 4 s, Peso 8 s (pulo × 0,6), Banana fica 30 s, some depois de 1 pisão, 1 s sem controle.
- Marcado = duração do efeito + 6 s. Proteção ao renascer ou ao chegar por teleporte: 3 s. Sem sabotagem no hub.
- Queda marcada numa peça de trecho anterior: o checkpoint vira esse trecho. Queda no vazio ou morte por perigo, marcado: volta 1 (mínimo 0). O checkpoint nunca sobe por queda.
- Recorde de metros (`marcos`) e `concluidos` nunca diminuem.
- Até 9 usos de cada item. Rotação: 3 ofertas a cada 12 horas, só entre os 5 itens de rotação. O desconto sorteado vale só para o preço em moedas.
- Itens antigos viram moedas pelo preço cheio antigo: Velocidade 40, SuperPulo 50, PuloDuplo 60, QuedaLenta 45, PassoFirme 40, Escudo 35, Dobro 80, PularFase 120.
- Ids de Robux vazios (0) no `Config` escondem os botões de Robux. O resto funciona.

## Review Focus

1. Jogador sabotado no hub, ou nos 3 s depois de renascer: nada acontece e ninguém fica marcado.
2. Pedido falso do cliente (alvo longe, item que não tem, espera não acabou, passe que não comprou): o servidor recusa e nada acontece com o alvo.
3. Compra de Robux sem item escolhido (jogador saiu ou a oferta trocou): entrega moedas do valor do item, nunca entrega nada e nunca entrega em dobro (o mesmo recibo chega duas vezes).
4. Queda sem sabotagem na Escalada, depois de uma sabotagem que já passou dos 6 s: o checkpoint não muda.
5. Save antigo com itens e com efeitos ativos: vira moedas uma vez só, mesmo entrando de novo.

---

### Task 1 (Tarefa 1): Regras puras e testes

**Files:**
- Create: `obby/ServerScriptService/RegrasSabotagem.lua`
- Test: `testes/sabotagem.teste.luau`

**Interfaces:**
- Produces:
  - `RegrasSabotagem.checkpointDepoisDaQueda(atual: number, trechoPisado: number?) -> number`: com trecho, `math.min(atual, trechoPisado)`; sem trecho (vazio ou perigo), `math.max(atual - 1, 0)`.
  - `RegrasSabotagem.marcadoAte(agora: number, duracaoEfeito: number) -> number`: `agora + duracaoEfeito + 6`.
  - `RegrasSabotagem.podeSabotar(alvo: {noHub: boolean, protegidoAte: number, escudo: boolean, auraAte: number}, agora: number) -> (boolean, string?)`: motivo é `"hub"`, `"protegido"`, `"aura"` ou `"escudo"`. O escudo vem por último: só ele é gasto.
  - `RegrasSabotagem.esperaAcabou(ultimoUso: number?, espera: number, agora: number) -> boolean`
  - `RegrasSabotagem.itensAntigosEmMoedas(itens: {[string]: number}) -> (moedas: number, restantes: {[string]: number})`: os 8 ids antigos viram moedas; ids novos ficam.
  - `RegrasSabotagem.entregaDeCompra(pedido: string?, usos: number, itensRotacao: {[string]: {Preco: number}}) -> ("item", id, usos) | ("moedas", valor)`: sem pedido válido, entrega `40 * usos` moedas (preço médio da rotação, arredondado para 40).
  - `RegrasSabotagem.alvoMaisProximo(origem: Vector3, frente: Vector3, candidatos: {{id: any, pos: Vector3}}, alcance: number, angulo: number) -> any?`: mais perto, dentro do alcance e do cone à frente (graus). Funciona no Lune com uma tabela `{X, Y, Z}` no lugar de `Vector3`: use só `.X/.Y/.Z`.

- [ ] **Step 1: Write the failing tests** em `testes/sabotagem.teste.luau`, com estes casos:
  - `checkpointDepoisDaQueda(13, 9) == 9`; `(13, 15) == 13`; `(13, nil) == 12`; `(0, nil) == 0`.
  - `marcadoAte(100, 5) == 111`.
  - `podeSabotar` recusa: com `noHub` (motivo `"hub"`); com `protegidoAte > agora` (`"protegido"`); com `auraAte > agora` (`"aura"`); com `escudo` (`"escudo"`); aceita o caso comum.
  - `esperaAcabou(nil, 8, 0) == true`; `(10, 8, 17) == false`; `(10, 8, 18) == true`.
  - `itensAntigosEmMoedas({SuperPulo = 2, Dobro = 1, Taco = 3})` → `180`, `{Taco = 3}`.
  - `entregaDeCompra("Tomate", 3, rot)` → `"item", "Tomate", 3`; `entregaDeCompra(nil, 3, rot)` → `"moedas", 120`; `entregaDeCompra("Aura", 1, rot)` → `"moedas", 40` (fixo não sai por produto).
  - `alvoMaisProximo`: o mais perto à frente; ignora quem está atrás (ângulo 60); ignora quem passa do alcance; devolve nil sem candidatos.
- [ ] **Step 2: Run** `lune run testes/rodar`. Expected: FAIL nos testes novos (módulo não existe).
- [ ] **Step 3: Implement** `RegrasSabotagem.lua` sem APIs do Roblox.
- [ ] **Step 4: Run** `lune run testes/rodar`. Expected: todos passam.
- [ ] **Step 5: Commit** `git commit -m "Regras puras da sabotagem"`.

### Task 2 (Tarefa 2): Catálogo novo, save e loja por moedas

**Files:**
- Modify: `obby/ReplicatedStorage/Config.lua`, `obby/ReplicatedStorage/Catalogo.lua`, `obby/ServerScriptService/RegrasSave.lua`, `obby/ServerScriptService/Progresso.lua`, `obby/ServerScriptService/Loja.server.lua`
- Test: `testes/config.teste.luau`, `testes/save.teste.luau`

**Interfaces:**
- Consumes: `RegrasSabotagem.itensAntigosEmMoedas` (Task 1).
- Produces:
  - Cada item de `Config.Loja.Itens`: `{ Id, Nome, Icone, Tipo = "Fixo"|"Rotacao"|"Sempre", Preco (moedas, nil nos fixos), Robux (nos fixos), Espera, Duracao, Alcance, Raio, Cor, Descricao }`. Ids: `Aura, Bomba, Taco, Gancho, Banana, Congelar, Inverter, Tomate, Peso, Escudo`.
  - `Config.Loja.Robux = { Passes = { Aura = 0, Bomba = 0, Taco = 0, Gancho = 0 }, Produtos = { Um = 0, Tres = 0 } }`.
  - `Catalogo.ofertas()` sorteia só entre os itens `Tipo == "Rotacao"`. `Catalogo.preco(id)` vale para Rotacao e Sempre.
  - `Catalogo.aVenda(id) -> boolean`: fixo e sempre: sim; rotação: só se estiver nas ofertas.
  - `RegrasSave.converter`: novo campo `versaoPoderes`; abaixo de 2, soma as moedas de `itensAntigosEmMoedas` e troca `itens` pelos restantes. `empacotar` guarda `versaoPoderes` (também dentro de `melhor`, como `_versaoPoderes`, pelo mesmo motivo da versão da Escalada).
  - `Progresso`: some `Dobro`, `podePular` e `pularTrecho`. `Progresso.comprar` aceita a compra só se `Catalogo.aVenda(id)`. Novos: `Progresso.checkpointAtual(player) -> number?`, `Progresso.penalizar(player, novoIndice)` (só baixa `melhor[mundo]`, atualiza o HUD, avisa `"Voltou"` com o índice e salva em segundo plano), `Progresso.darItem(player, id, usos)` (respeita o máximo 9; devolve quantos entraram), `Progresso.darMoedas(player, valor)`.

- [ ] **Step 1: Write the failing tests:**
  - `config.teste`: 10 itens com os ids acima; 4 fixos com Robux 150/99/79/49; 5 de rotação com os preços do Global Constraints; Escudo `Sempre` 40; ids de Robux começam em 0.
  - `save.teste`: save antigo com `itens = {SuperPulo = 2}` e 500 moedas vira 600 moedas, `itens = {}` e `versaoPoderes = 2`; converter de novo não muda nada; servidor antigo que regrava só `melhor` mantém `versaoPoderes` (via `_versaoPoderes`).
- [ ] **Step 2: Run** `lune run testes/rodar`. Expected: FAIL nos novos.
- [ ] **Step 3: Implement** as mudanças. Na Loja, as prateleiras e a vitrine continuam iguais. `ComprarPoder` recusa item fixo ("Este é comprado com Robux.") e item fora da venda.
- [ ] **Step 4: Run** `lune run testes/rodar`. Expected: todos passam. Rodar `grep -rn "Dobro\|PularFase\|PassoFirme\|pularTrecho" obby --include=*.lua` e conferir que só sobra o nome na tabela de conversão de `RegrasSabotagem`.
- [ ] **Step 5: Commit** `git commit -m "Catálogo de sabotagem e troca dos power-ups antigos"`.

### Task 3 (Tarefa 3): Trechos nas peças dos mundos

**Files:**
- Modify: `obby/ServerScriptService/Fase_Escalada.server.lua`, `obby/ServerScriptService/Fase_FisicaMaluca.server.lua`, `obby/ServerScriptService/Fase_Ritmo.server.lua`

**Interfaces:**
- Produces: toda peça do percurso de um mundo, criada depois do checkpoint `k` e antes do `k + 1`, tem o atributo `Trecho = k`. O próprio checkpoint `k` tem `Trecho = k`. Peças sem colisão (zonas, barras) não precisam.

- [ ] **Step 1: Implement.** Em cada `Fase_*`, guarde o último índice de checkpoint criado e marque cada peça logo depois de criada. Na Escalada, o `indice` do laço já existe. A base e o checkpoint 0 ficam com 0.
- [ ] **Step 2: Run** `lune run testes/rodar`. Expected: todos passam (o teste de sintaxe compila os três).
- [ ] **Step 3: Commit** `git commit -m "Marca o trecho de cada peça dos mundos"`.

### Task 4 (Tarefa 4): Servidor da sabotagem

**Files:**
- Modify (reescrever): `obby/ServerScriptService/Poderes.lua`
- Modify: `obby/ServerScriptService/Checkpoints.server.lua`, `obby/ServerScriptService/Hazards.server.lua`, `obby/ServerScriptService/Progresso.lua` (proteção ao chegar)

**Interfaces:**
- Consumes: Tasks 1 a 3.
- Produces:
  - `Poderes.usar(player, id) -> (boolean, string?)`: confere se está num mundo, se tem o item (passe ou uso), a espera, o alvo e as regras de `podeSabotar`. Gasta o uso só se o efeito aconteceu ou se o item não precisa de alvo (Banana, Aura).
  - `Poderes.temPasse(player, id) -> boolean`: `MarketplaceService:UserOwnsGamePassAsync`, em cache por jogador, e atualizado em `PromptGamePassPurchaseFinished`. Ids 0 = ninguém tem.
  - `Poderes.aoCair(player)`: chamado antes de levar ao checkpoint pela queda (Checkpoints) e pela morte (Hazards). Se o jogador está marcado, chama `Progresso.penalizar(player, checkpointDepoisDaQueda(atual, nil))` e tira a marca.
  - `Poderes.proteger(player, segundos)`: chamado por `Progresso` ao teleportar.
  - RemoteEvent `Sabotado` (servidor → cliente do alvo): `(tipo: string, dados: {Impulso: Vector3?, Duracao: number?, De: string})`.
  - Atributos do jogador: `MarcadoAte`, `ProtegidoAte`, `AuraAte`, `Escudo` (boolean), `Espera_<Id>` (hora em que libera), `Passe_<Id>` (boolean, para a loja e a barra).
- Comportamento:
  - Taco: alvo à frente até 6 studs, impulso de 70 para fora + 40 para cima.
  - Bomba: alvo mais próximo até 40 studs; explode nele e empurra quem estiver a 10 studs (cada um passa por `podeSabotar`), impulso 60 a partir do centro + 35 para cima. Cria uma `Explosion` só visual (`BlastPressure = 0`, `DestroyJointRadiusPercent = 0`).
  - Gancho: alvo até 40 studs, impulso na direção de quem usou, forte o bastante para passar 6 studs atrás dele.
  - Aura: liga `AuraAte`; um anel visível (Part de neon sem colisão, presa ao personagem com `WeldConstraint`) por 15 s; a cada 0,2 s, quem estiver a 8 studs (e não estiver protegido) recebe impulso 50 para fora + 25 para cima.
  - Banana: peça amarela sem colisão no chão sob o jogador, `CanTouch`; o primeiro outro jogador que tocar recebe `"Banana"` (impulso 40 para a frente dele, 1 s sem controle). Some em 30 s.
  - Congelar, Inverter, Tomate, Peso: alvo à frente até 30 studs; manda o tipo com a duração.
  - Escudo: liga o atributo `Escudo`; `podeSabotar` gasta e avisa os dois jogadores.
  - Todo acerto marca o alvo com `marcadoAte` e avisa: `"<nome> te acertou com <item>"`.
  - Laço do servidor a cada 0,2 s, só para jogadores marcados: raio de 6 studs para baixo a partir da raiz; se a peça tem `Trecho` menor que o checkpoint atual, `Progresso.penalizar`.
  - Limite de pedidos: 1 uso a cada 0,3 s por jogador.
- [ ] **Step 1: Implement.** Hazards deixa de usar `Poderes.protege` e chama `Poderes.aoCair` antes de matar. Checkpoints chama `Poderes.aoCair` antes de `voltarAoCheckpoint` no laço da queda. `Progresso.teleportar` chama `Poderes.proteger(player, 3)` por uma função injetada (`Progresso.aoTeleportar = fn`), para não criar require circular.
- [ ] **Step 2: Run** `lune run testes/rodar`. Expected: todos passam.
- [ ] **Step 3: Commit** `git commit -m "Servidor dos power-ups de sabotagem"`.

### Task 5 (Tarefa 5): Robux

**Files:**
- Modify: `obby/ServerScriptService/Loja.server.lua`

**Interfaces:**
- Consumes: `entregaDeCompra` (Task 1), `Progresso.darItem`, `Progresso.darMoedas` (Task 2), `Poderes.temPasse` (Task 4).
- Produces: RemoteFunction `PedirCompraRobux(player, id, usos: 1|3) -> (boolean, string?)`: guarda o pedido `{id, usos}` e chama `PromptProductPurchase`. Para fixos: `PromptGamePassPurchase`. `MarketplaceService.ProcessReceipt`: confere `PurchaseId` num DataStore `Obby3Mundos_recibos` (já entregue → `PurchaseGranted` sem entregar de novo); entrega por `entregaDeCompra`; salva o jogador; devolve `NotProcessedYet` se o jogador não está no servidor ou se o salvamento falhou.
- [ ] **Step 1: Implement.**
- [ ] **Step 2: Run** `lune run testes/rodar`. Expected: todos passam.
- [ ] **Step 3: Commit** `git commit -m "Compras por Robux"`.

### Task 6 (Tarefa 6): Cliente: barra, efeitos e loja

**Files:**
- Modify (reescrever a parte de efeitos): `obby/StarterPlayerScripts/PoderesCliente.client.lua`
- Modify: `obby/StarterPlayerScripts/LojaCliente.client.lua`, `obby/StarterPlayerScripts/FisicaCliente.client.lua` (tira o Passo Firme), `obby/StarterPlayerScripts/HudCliente.client.lua` (avisos `"Voltou"`, `"Acertado"`, `"Bloqueado"`)

**Interfaces:**
- Consumes: RemoteEvent `Sabotado`, atributos da Task 4, `PedirCompraRobux` (Task 5).
- Produces:
  - Barra: mostra fixos com `Passe_<Id>` e itens com usos. Fixo mostra a espera que falta. Item de uso mostra `xN`. Teclas 1 a 9 pela ordem da barra.
  - Efeitos no próprio personagem: `Impulso` → soma à velocidade da raiz; Congelar → `WalkSpeed` e pulo 0 pela duração; Inverter → depois dos controles, move na direção contrária (`BindToRenderStep` em `Input + 12`); Tomate → imagem/quadro vermelho cobrindo 70% da tela, sumindo aos poucos; Peso → `JumpHeight × 0,6`; Banana → impulso + `PlatformStand` por 1 s.
  - Loja: três seções (Fixos, Ofertas da vez, Sempre à venda). Fixo: botão "N R$" ou "Seu". Rotação: "N moedas", "5 R$ (1 uso)", "10 R$ (3 usos)". Escudo: "40 moedas". Botões de Robux somem se o id for 0.
- [ ] **Step 1: Implement.**
- [ ] **Step 2: Run** `lune run testes/rodar`. Expected: todos passam.
- [ ] **Step 3: Commit** `git commit -m "Barra, efeitos e loja da sabotagem no cliente"`.

### Task 7 (Tarefa 7): Documentação, verificação e teste no Studio

**Files:**
- Modify: `obby/LEIA-ME.md`, `.github/scripts/conferir-jogo.sh` (acrescenta `RegrasSabotagem`)

- [ ] **Step 1:** LEIA-ME: lista de power-ups, regras, como criar os 4 passes e os 2 produtos no Creator Hub e onde pôr os números no `Config`, e o que testar.
- [ ] **Step 2: Run** `lune run testes/rodar` e `rojo build obby/default.project.json -o jogo.rbxlx` e `bash .github/scripts/conferir-jogo.sh jogo.rbxlx`. Expected: testes passam; "Todos os scripts estão no jogo."
- [ ] **Step 3: Commit** `git commit -m "Documenta os power-ups de sabotagem"`.
- [ ] **Step 4:** Com o sim do dono, enviar a branch. Teste no Studio com 2 jogadores (Test > Clients and Servers), seguindo a lista do LEIA-ME. Juntar na `main` só com o sim dele.
