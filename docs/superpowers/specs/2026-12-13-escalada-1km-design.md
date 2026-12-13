# Escalada de 1 km com marcos: projeto

Data: 13/12/2026. Branch: `escalada-1km`. Mundo afetado: Escalada (os mundos Física Maluca e Ritmo ficam como estão).

## Por que e para quê

Hoje a Escalada é curta e repetitiva: uma espiral de 60 degraus que só gira em volta de uma montanha. Ela sobe 180 studs, cerca de 50 m, com 12 checkpoints e 3 regiões: Floresta, Vulcão e Nuvens.

O dono do jogo quer uma subida longa, que vire um objetivo de várias sessões:
- **Altura:** a subida chega a **1 km**.
- **Marcos:** um a cada 100 m. Cada marco muda o visual e a mecânica, e a dificuldade aumenta bastante.
- **Recorde:** quem passa de um marco guarda isso para sempre.
- **Retomada:** quem sai continua de onde parou.

As ideias vêm de obbies populares do Roblox: torres de andares, treliças para escalar, pulos em parede, plataformas que somem e barras que giram.

## Objetivos

- Subida de 1 km, com topo final e chegada comemorada.
- 10 marcos, um a cada 100 m. Cada marco tem visual, clima e uma mecânica nova.
- A dificuldade cresce de um marco para o outro: vãos maiores, plataformas menores, mais perigos e mais rápidos, checkpoints mais espaçados.
- O caminho deixa de ser só uma espiral: muda de direção, faz zigue-zague, entra e sai.
- Ao passar de um marco: aviso "Chegou a 100 metros!", moedas e recorde salvo para sempre.
- Ao sair e voltar: o jogador continua no último checkpoint, como já acontece hoje.
- Na tela: altura atual em metros e o recorde.
- Funciona bem no celular.

## O que não entra agora

- Os mundos Física Maluca e Ritmo. Ganham marcos depois, em outra etapa.
- Insígnias (badges) oficiais do Roblox. Elas são criadas no site do Roblox e podem ser ligadas aos marcos depois.
- Placar global de recordes.
- Trecho desenhado à mão no Studio. A porta fica aberta para um marco especial no futuro.
- Trocar `SetAsync` por `UpdateAsync` com trava de sessão no salvamento. É uma melhoria separada.

## O que seria um fracasso, mesmo funcionando

- Um salto impossível sem power-up.
- Celular travando ou jogador caindo no vazio porque o trecho ainda não carregou.
- Perder o progresso ou o recorde.
- Um jogador antigo preso num lugar sem sentido por causa do salvamento antigo.

## Limites (conferidos)

**Altura:**
- 1 stud = 28 cm, então 100 m ≈ **357 studs** e 1 km ≈ **3.571 studs**.
- A Escalada começa em Y = 100, então o topo fica perto de Y = 3.700.
- O Roblox só garante peças funcionando direito até 50.000 studs do centro. O topo fica bem abaixo disso.

**Pulo padrão** (o jogo não altera, só os power-ups):
- JumpHeight 7,2 e WalkSpeed 16.
- Alcance no plano: cerca de 8,7 studs de borda a borda. Subida máxima de um pulo: cerca de 7 studs.
- Regra do projeto: todo salto precisa caber **sem power-up, com pelo menos 10% de folga**.

**Celular:** hoje cada mundo é um modelo "Persistent" (`Construtor.criarMundo`) e chega inteiro ao aparelho. Uma subida de 1 km não pode funcionar assim (ver "Carregamento por partes").

**Peças que se mexem:**
- Hoje elas se movem no computador de cada jogador, nos scripts do cliente (`FisicaCliente`, tags `Gira` e `Flutua`).
- Os perigos que matam são verificados no servidor, pelo `Touched` do `Hazards`. Uma peça que mata e se mexe só no cliente não seria detectada pelo servidor.
- Para cada perigo móvel, o construtor escolhe um jeito em que o toque mate sempre (ver "Fica a cargo do construtor").

## Abordagens consideradas

1. **Tudo por código (escolhida).** A subida é gerada pelo script da Escalada a partir de uma lista de marcos no `Config.lua`.
   - **A favor:** segue o jeito atual do projeto e funciona com a publicação automática pelo GitHub. Os 4 colaboradores revisam e ajustam números sem conflito.
   - **Contra:** o visual fica mais geométrico, e cada mecânica precisa ser programada uma vez.
2. **Trechos montados à mão no Studio e exportados como arquivo de modelo.**
   - **A favor:** total liberdade visual.
   - **Contra:** difícil de revisar no GitHub, causa conflitos entre colegas e ajustar a dificuldade dá trabalho.
3. **Construir direto no jogo aberto no Studio.** Descartada: a publicação pelo GitHub substitui o jogo inteiro e apagaria o que foi feito.

O dono escolheu a 1, com 1 km e topo final.

## Os 10 marcos

| Marco | Altura | Tema e clima | Mecânica nova | Plataforma | Maior vão | Checkpoints |
|---|---|---|---|---|---|---|
| 1 | 0–100 m | Floresta | Escada que muda de direção (espiral e zigue-zague) | 8 | 4 | 4 |
| 2 | 100–200 m | Floresta alta | Treliças para escalar e troncos | 7 | 5 | 4 |
| 3 | 200–300 m | Cânion de pedra | Pulos entre paredes e bordas estreitas em volta de pilares | 6 | 5,5 | 4 |
| 4 | 300–400 m | Vulcão | Lava (metade do degrau mata) e plataformas que caem depois de pisar | 6 | 6 | 3 |
| 5 | 400–500 m | Ruínas de templo | Barras girando que derrubam e portas que abrem e fecham | 5 | 6 | 3 |
| 6 | 500–600 m | Geleira | Gelo escorregadio e vigas finas | 5 | 6,5 | 3 |
| 7 | 600–700 m | Tempestade | Vento em rajadas e trampolins | 4,5 | 7 | 3 |
| 8 | 700–800 m | Nuvens | Plataformas que sobem, descem e somem | 4 | 7 | 2 |
| 9 | 800–900 m | Aurora noturna | Plataformas invisíveis que aparecem de perto e esteiras | 4 | 7,2 | 2 |
| 10 | 900–1000 m | Cume e espaço | Mistura de tudo, mais rápido | 3,5 | 7,5 | 2 |

**A regra da folga vale mais que a tabela** (decisão minha):
- Com 10% de folga, o maior vão no plano é cerca de 7,8 studs. Por isso os marcos 9 e 10 ficaram com 7,2 e 7,5.
- Saltos que também sobem alcançam menos (subindo 5 studs, cerca de 6,7). Os vãos maiores da tabela só aparecem em saltos quase planos.
- A folga é conferida no pior caso daquele trecho: contra o vento, saindo do gelo, na esteira.
- Nos marcos altos, a dificuldade vem mais de tempo, plataformas menores e perigos do que de vãos maiores.

**Total: 30 checkpoints**, sem contar o inicial. Os números da tabela (em studs) são o ponto de partida e ficam no `Config.lua` para ajuste.

**Mecânicas repetidas:** a mecânica de um marco pode voltar depois, mais difícil. Nos marcos mais altos, as peças se movem mais rápido e há mais perigos por trecho.

**Ganho de altura:** subindo só 3 studs por pulo, como hoje, cada marco pediria uns 120 pulos. Treliças, trampolins e degraus de até 5 studs de subida aceleram o caminho. Meta de tempo para um jogador médio:
- primeiros marcos: 3 a 5 minutos cada;
- últimos marcos: 8 a 12 minutos cada, contando as quedas.

## Como o jogador vive isso

**Começo e retomada:**
- Entra pelo portal do hub e começa no vale, ou no último checkpoint salvo.
- Ao cair, volta ao último checkpoint, como hoje (`QuedaMaxima`). Nunca volta ao chão.
- Sai do jogo e, ao voltar e entrar na Escalada, reaparece no último checkpoint. Isso já existe em `Progresso.melhor`.

**Ao chegar num marco** (o primeiro checkpoint de cada marco fica na linha dos 100 m, 200 m etc.):
- A plataforma é maior e tem uma placa "100 m".
- Aparece no meio da tela "Chegou a 100 metros!", com o prêmio em moedas.
- Isso acontece de qualquer jeito que o jogador chegue lá, inclusive pelo power-up "Pular Trecho".
- O clima e a música mudam suavemente ao entrar na faixa de altura do marco.

**Na tela, durante a Escalada:**
- Altura atual em metros, ao vivo, calculada pela posição do personagem.
- "Recorde: 300 m".
- A barra de checkpoints continua como hoje (por exemplo, 12/30).

**No topo (1 km):** aviso "Mundo concluído!", bônus de moedas e portal de volta ao hub, como hoje. Quem termina e entra de novo recomeça do vale, como hoje, mas o recorde de 1 km fica.

## Salvamento

O salvamento atual continua. Entra um campo novo:
- `marcos = { Escalada = N }`: o maior marco já alcançado, de 0 a 10. Esse número **nunca diminui**, nem quando o jogador recomeça depois de concluir.
- O recorde mostrado é `N × 100 m`.

**Moedas:**
- Cada marco dá moedas **só na primeira vez** que é alcançado. Valor sugerido: 50.
- Checkpoints e conclusão continuam como estão (`Config.Loja`).
- O "Moedas em Dobro" vale para o prêmio do marco.

**Salvamentos antigos** (decisão do dono, 13/12/2026: recomeçar do zero):
- Quem tinha progresso na Escalada antiga volta ao começo da subida nova, porque os checkpoints antigos não correspondem mais aos novos.
- O "concluído" da Escalada também é zerado, já que a subida é outra. Assim, quem terminar a nova ganha o bônus de primeira vez. Quem tinha concluído perde esse mundo no placar "Mundos" e no cartão do hub até subir o 1 km.
- Para isso o save guarda `versaoEscalada = 2`. Saves sem esse campo passam por essa conversão uma vez.
- Moedas e power-ups não mudam.

O salvamento continua sendo feito ao sair, ao fechar o servidor e ao concluir o mundo. Passa a ser feito também **ao alcançar um marco novo**, para o recorde não se perder se o servidor cair.

## Carregamento por partes (celular)

- O mundo da Escalada deixa de chegar inteiro ao aparelho. Cada marco vira um bloco que carrega quando o jogador está perto e sai da memória quando fica longe.
- Só a base continua carregada o tempo todo: o vale, o portal de entrada e os enfeites próximos.
- Antes de levar o jogador para um checkpoint (ao entrar, ao renascer ou ao usar "Pular Trecho"), o servidor pede ao Roblox que carregue a área de destino e só então teleporta.
- Os scripts do cliente que hoje assumem o mundo inteiro presente precisam aceitar peças que chegam e saem:
  - `Paisagem`: enfeites montados a partir das peças;
  - `FisicaCliente`: lista de peças que se movem;
  - `AmbienteCliente`: direção da câmera pelo checkpoint.
- A paisagem de cada marco também carrega por partes, junto com o marco.

## Onde mexe

| Parte | Arquivo | Mudança |
|---|---|---|
| Configuração | `ReplicatedStorage/Config.lua` | `Config.Escalada` passa a ter a altura do marco (357 studs) e a lista de 10 marcos: tema, ambiente, mecânicas, tamanhos, vãos, checkpoints, velocidade dos perigos e dica. Entram os ambientes novos em `Config.Ambientes` e o prêmio por marco em `Config.Loja`. |
| Construção | `ServerScriptService/Fase_Escalada.server.lua` | Monta a base e os 10 marcos a partir da configuração. |
| Mecânicas | novo módulo, por exemplo `ServerScriptService/TrechosEscalada.lua` | Uma função por mecânica. Cada uma recebe onde começar e os números do marco, cria as peças e devolve onde termina. |
| Blocos | `Construtor.lua` | Uma forma de criar o modelo de cada marco com carregamento por partes. A base continua inteira. |
| Progresso | `Progresso.lua` | Campo `marcos`, conversão dos saves antigos, aviso e prêmio de marco, salvar ao alcançar marco, carregar a área antes de teleportar. |
| Tela | `HudCliente.client.lua` | Altura em metros, recorde e aviso "Chegou a N metros!". |
| Clima | `AmbienteCliente.client.lua` | Escolher o ambiente pelo marco da altura atual, não mais pelas 3 regiões. |
| Paisagem e movimento | `Paisagem.client.lua`, `FisicaCliente.client.lua` | Funcionar com peças que chegam e saem. |

## Plataformas que caem, somem ou se mexem (decisão minha)

- **Cada jogador tem a própria versão** das plataformas que caem ou somem depois de pisar, como na maioria dos obbies. Um jogador não derruba a plataforma de outro.
- **O que segue um ciclo de tempo é igual para todos:** portas, plataformas que sobem e descem e plataformas que aparecem e somem. Elas são sincronizadas pelo relógio do servidor, como no mundo Ritmo.
- O servidor não depende da posição dessas plataformas para dar checkpoint. Os checkpoints ficam sempre em plataformas fixas.

## Fica a cargo do construtor

- O traçado exato de cada trecho e como o caminho muda de direção. Sem o miolo de cilindros de 3,5 km de altura, que seria pesado: cada marco tem o próprio apoio visual, como rocha, troncos ou ruínas.
- Como fazer perigos móveis matarem de forma confiável, dado que o movimento acontece no cliente e a morte é verificada no servidor.
- Os valores finais de moedas por marco e de velocidade dos perigos, dentro do que está aqui.
- Um verificador (script de conta ou teste) que confirma que nenhum salto passa do limite do pulo padrão com 10% de folga.

## Como verificar

- **Nenhum salto acima do limite:** cálculo automático com os números do `Config.lua`.
- **No Studio, Play:**
  - subir pelo menos os 2 primeiros marcos;
  - ver o aviso, as moedas e o recorde;
  - sair, voltar e conferir que continua no checkpoint e que o recorde ficou.
- **No Studio, emulador de celular:** entrar direto num checkpoint alto sem cair no vazio.
- **Saída do Studio sem erros.**
- **Publicar:** só depois do sim do dono, juntando a branch na `main`.
