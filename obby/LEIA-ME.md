# Obby 3 Mundos

Um hub com três portais: **Física Maluca**, **Ritmo** e **Escalada**. O mapa inteiro é construído pelos scripts quando o jogo começa, então você não precisa montar nada à mão.

## Instalar (uma colagem só)

1. Instale o [Roblox Studio](https://create.roblox.com/) e crie um jogo novo com o modelo **Baseplate**.
2. Abra a **Barra de Comandos** (Command Bar). Se ela não estiver visível, vá na aba **Script** e clique em **Comando**.
3. Abra `INSTALAR.lua`, copie tudo, cole na Barra de Comandos (a barra na parte de baixo da tela) e aperte **Ctrl+Enter**, ou clique em **Correr**.
4. Confira se os 27 scripts da tabela abaixo estão instalados.
5. Aperte **Play**. O mapa só aparece durante o jogo.

Você pode apagar o `Baseplate` e o `SpawnLocation` que vieram no modelo.

### Se a Barra de Comandos não aceitar

Crie cada script à mão, com o nome abaixo (sem `.server.lua` e `.client.lua`), e cole o conteúdo do arquivo.

| Onde criar | Tipo | Nomes |
|---|---|---|
| ReplicatedStorage | ModuleScript | `Config`, `ConfigEscalada`, `ConfigLoja`, `MetasEscalada`, `Catalogo`, `Interface` |
| ServerScriptService | ModuleScript | `Progresso`, `Construtor`, `Poderes`, `TrechosEscalada`, `RegrasSave`, `RegrasSabotagem` |
| ServerScriptService | Script | `Checkpoints`, `Hazards`, `Portais`, `Fase_FisicaMaluca`, `Fase_Ritmo`, `Fase_Escalada`, `Loja` |
| StarterPlayer > StarterPlayerScripts | LocalScript | `FisicaCliente`, `RitmoCliente`, `AmbienteCliente`, `Paisagem`, `HudCliente`, `LojaCliente`, `PoderesCliente`, `EscaladaCliente` |

## Colocar música no mundo Ritmo

Sem música, o jogo usa um som de metrônomo e já dá para jogar. Para trocar, abra `Config` e edite:

- `MusicaId`: o ID do áudio, como `"rbxassetid://123456789"`. Use um áudio seu ou da Creator Store, com permissão para o seu jogo.
- `BPM`: as batidas por minuto dessa música. Se estiver errado, as plataformas saem do ritmo.
- `AtrasoInicial`: segundos até a primeira batida, se a música tiver introdução.

Prefira uma música que repita sem emenda. Senão, o ritmo dá um salto a cada volta.

## Loja de power-ups de sabotagem

A barraca fica no hub, atrás da praça, do lado oposto aos portais. Clique nela (ou aperte **E** de perto) para abrir o menu. Os power-ups atrapalham os outros jogadores e só funcionam dentro dos mundos.

| Power-up | Como compra | O que faz |
|---|---|---|
| 🌀 Aura | 150 R$, para sempre, espera 60 s | Anel por 15 s: joga longe quem chega perto e bloqueia sabotagens |
| 💣 Bomba | 99 R$, para sempre, espera 30 s | Explode no jogador à frente e empurra quem estiver em volta |
| 🏏 Taco de Beisebol | 79 R$, para sempre, espera 8 s | Tacada de perto que lança o outro longe |
| 🪝 Gancho | 49 R$, para sempre, espera 20 s | Puxa o jogador da frente para trás de você |
| 🍌 Casca de Banana | 40 moedas, ou 5 R$ / 10 R$ (3 usos) | Fica no chão 30 s; quem pisa escorrega |
| ❄️ Congelar | 60 moedas, ou Robux | Parado por 2 s |
| 🔀 Controles Invertidos | 50 moedas, ou Robux | Anda ao contrário por 5 s |
| 🍅 Tomate | 30 moedas, ou Robux | Tela suja por 4 s |
| 🪨 Peso | 40 moedas, ou Robux | Pula menos por 8 s |
| 🛡 Escudo | 40 moedas, sempre à venda | Bloqueia a próxima sabotagem |

- **Ofertas da vez:** 3 dos 5 itens de banana a peso aparecem, com desconto em moedas, e trocam a cada 12 horas.
- **Mira:** cada item acerta sozinho o jogador mais próximo à sua frente. Funciona no celular.
- **Usar:** pela barra no pé da tela ou pelas teclas **1** a **9**.

**Regras da sabotagem:**
- Quem é atingido fica marcado enquanto o efeito dura e mais 6 s.
- Se cair numa plataforma de um trecho anterior nesse tempo, o checkpoint vira o daquele trecho.
- Se cair no vazio ou morrer na lava marcado, volta 1 checkpoint.
- Quem cai sozinho volta ao checkpoint de sempre.
- O recorde de metros e os mundos concluídos nunca diminuem.
- No hub ninguém sabota ninguém, e quem acabou de renascer ou chegar a um checkpoint tem 3 s de proteção.

**Quem tinha os power-ups antigos** (Velocidade, Super Pulo etc.) recebeu o preço cheio deles em moedas, uma vez só.

Preços, esperas, alcances e durações ficam em `ConfigLoja`.

### Vender por Robux

Os números de compra vêm da página do jogo no [Creator Hub](https://create.roblox.com/dashboard/creations), em **Monetização**:

1. Em **Passes**, crie 4 passes: Aura (150 R$), Bomba (99), Taco de Beisebol (79) e Gancho (49).
2. Em **Produtos de desenvolvedor**, crie 2: "1 uso" (5 R$) e "3 usos" (10 R$). Eles servem para qualquer item da rotação.
3. Copie o número de cada um para `ConfigLoja`, em `Robux.Passes` e `Robux.Produtos`.

Enquanto um número estiver `0`, o botão de Robux dele não aparece e o resto da loja funciona. No Studio as compras são de teste e não cobram nada.

## Salvar o progresso

O progresso só fica salvo entre sessões com o jogo **publicado**. Para testar isso no Studio, ative o acesso do Studio aos serviços de API, na parte de segurança das configurações do jogo. Sem isso aparece um aviso no Output e o resto funciona normalmente.

## Ajustar a dificuldade

Tudo fica em `Config`:

| Quero | Mude |
|---|---|
| Pulo mais alto na gravidade baixa | `Fisica.Gravidade` menor |
| Gelo menos escorregadio | `Fisica.Aderencia` maior |
| Vento mais fraco | `Fisica.VentoForca` menor |
| Barras mais lentas | `Fisica.GiroVelocidade` menor |
| Ritmo mais fácil | `Ritmo.BPM` menor, ou mais `1` nos padrões |
| Outro clima | cores e hora em `Ambientes` |

O script `Paisagem` desenha a vegetação, as ilhas e os efeitos do mundo que o jogador está visitando. As peças decorativas ficam na pasta local `Workspace.Paisagem` durante a partida e são recriadas ao trocar de mundo.

Para criar uma fase nova de ritmo, copie um bloco de `Ritmo.Fases` e mude os padrões. Peças que você fizer à mão também funcionam: coloque a tag `Kill` em uma e ela mata quem encostar.

## Escalada de 1 km

A Escalada sobe 1 km em 10 marcos, um a cada 100 m. Cada marco tem um clima e uma mecânica: escada, treliças, bordas, lava, barras que giram, gelo, vento, nuvens, plataformas invisíveis e, no cume, tudo junto.

- **Marcos:** ao chegar a 100, 200... 1.000 m aparece "Chegou a N metros!". O recorde fica salvo para sempre, e cada marco dá `Loja.PorMarco` moedas só na primeira vez.
- **Ajustar:** os números de cada marco ficam em `ConfigEscalada`: largura das plataformas, maior vão, subida por pulo, checkpoints, velocidade das peças, vento, esteira e trampolim. Mudar a `Semente` sorteia outro desenho com as mesmas regras.
- **Carregamento por partes:** cada marco é um bloco (`Workspace.Escalada_Marcos.Marco_N`) que só carrega perto do jogador. O servidor carrega a área antes de teleportar.
- **Testes:** as contas (alcance do pulo, todo salto possível, salvamento) rodam sem o Studio. Com o [Lune](https://github.com/lune-org/lune) instalado, rode na pasta do repositório:

```
lune run testes/rodar
```

Os testes também rodam sozinhos no GitHub (aba Actions, "Testar") em toda branch que não é a `main`.

## Mudar o visual da interface

Cores, fontes e tamanhos de texto ficam na tabela `Tema`, no começo do `HudCliente`. A cor de cada mundo vem de `Config.Mundos`. Para ver as peças da interface, aperte **Play** e abra `Players > (seu nome) > PlayerGui > ObbyHud` no Explorer.

## O que testar

- [ ] O Output não mostra erros em vermelho.
- [ ] Cair devolve você ao último checkpoint, e morrer também.
- [ ] Gravidade baixa: o pulo sobe muito mais.
- [ ] Gelo: você escorrega, mas consegue controlar.
- [ ] Vento: empurra só durante a rajada.
- [ ] Giro: a barra leva você junto.
- [ ] Ritmo: as plataformas piscam e somem na batida. Com dois jogadores de teste, somem juntas.
- [ ] Com dois jogadores de teste, um atravessa o outro e ninguém empurra ninguém.
- [ ] Escalada: a luz muda a cada 100 m e a tela mostra a altura e o recorde.
- [ ] Escalada: ao chegar a 100 m aparece "Chegou a 100 metros!", com moedas na primeira vez.
- [ ] Escalada: sair e voltar leva ao último checkpoint, e o recorde continua.
- [ ] Escalada: encostar na barra que gira mata.
- [ ] Escalada (Device Simulator de celular): voltar a um checkpoint alto não deixa você cair no vazio.
- [ ] HUD no hub: os três mundos aparecem com "Novo", "x de y" ou "Concluído".
- [ ] HUD num mundo: a barra enche a cada checkpoint e o aviso "Checkpoint!" aparece e some.
- [ ] Voltar ao hub: funciona pelo botão, pela tecla **H** e pelo **Y** do controle.
- [ ] Loja: clicar na barraca abre o menu, comprar desconta as moedas e o botão fechar funciona.
- [ ] Sabotagem (Test > Clients and Servers, 2 jogadores): Taco, Bomba, Gancho e Aura empurram o outro jogador; Congelar, Invertidos, Tomate e Peso fazem efeito e acabam na hora.
- [ ] Sabotagem: no hub, nada funciona; logo depois de renascer, também não.
- [ ] Sabotagem: derrubado na Escalada sobre uma plataforma mais baixa, o checkpoint vira o dela e aparece "Voltou ao checkpoint N".
- [ ] Sabotagem: derrubado no vazio, volta só 1 checkpoint; cair sozinho não muda o checkpoint.
- [ ] Escudo: bloqueia uma sabotagem e os dois jogadores veem o aviso.
- [ ] Banana: quem pisa escorrega e ela some.
- [ ] Loja: os fixos mostram o preço em Robux (ou "Em breve" sem número), a rotação mostra só as 3 ofertas e o Escudo fica sempre.
- [ ] Robux (com números no `ConfigLoja`): comprar um passe mostra "Seu"; comprar 1 ou 3 usos entrega o item escolhido.
- [ ] Celular (no Device Simulator): nada fica embaixo do analógico, do botão de pulo ou da barra do Roblox.

## Programação em Lua no Roblox

O Obby 3 Mundos usa **Luau**, a linguagem de scripts do Roblox, derivada de Lua. Quando a partida começa, os scripts montam o hub e as três fases. Durante o jogo, eles controlam os portais, os checkpoints e as mecânicas de cada mundo.

| Onde fica o código | O que ele faz |
|---|---|
| [`ReplicatedStorage/Config.lua`](ReplicatedStorage/Config.lua) | `ModuleScript` compartilhado entre servidor e cliente. Reúne ajustes como gravidade, BPM e distância de queda antes de voltar ao checkpoint. |
| [`ServerScriptService/`](ServerScriptService/) | Os arquivos `.server.lua` executam no servidor e cuidam da construção das fases, dos portais e dos checkpoints. O módulo `Progresso.lua` acompanha o progresso de cada jogador e usa o `DataStoreService` para salvar entre sessões quando disponível. |
| [`StarterPlayerScripts/`](StarterPlayerScripts/) | Os arquivos `.client.lua` executam para cada jogador. Cuidam de efeitos de ambiente, ajustes de movimento e da música e das plataformas do mundo Ritmo, sincronizadas pelo relógio do servidor. |

### Exemplo do projeto

No arquivo [`Checkpoints.server.lua`](ServerScriptService/Checkpoints.server.lua), o servidor conecta uma função ao evento que o Roblox dispara quando o personagem aparece ou renasce:

```lua
player.CharacterAdded:Connect(function(personagem)
    renasceu(player, personagem)
end)
```

A função `renasceu` aguarda o carregamento da `HumanoidRootPart` (a peça central do personagem) e chama `Progresso.voltarAoCheckpoint(player)` para posicionar o jogador no checkpoint.

Para praticar, altere `Config.QuedaMaxima` de `25` para `15` no módulo `Config`. No Roblox Studio, aperte **Play**, chegue a um checkpoint e deixe o personagem cair para observar o retorno mais cedo.
