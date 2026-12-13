# Power-ups de sabotagem: projeto

Data: 13/12/2026. Branch: `powerups-sabotagem`. Afeta os três mundos, a loja e o save.

## Por que e para quê

Hoje os power-ups ajudam quem usa: velocidade, pulo, escudo contra lava e outros. O dono do jogo quer o contrário: power-ups que **atrapalham os outros jogadores**, para o obby ficar competitivo entre amigos. A ideia de partida é um taco de beisebol que derruba quem é atingido.

Ao mesmo tempo, o jogo passa a vender por Robux. Os itens mais fortes ficam sempre à venda e são caros. Os outros entram na rotação da loja e são baratos.

O medo é o "pague para ganhar". Por isso:
- os preços seguem o que outros jogos cobram;
- quem não gasta Robux sempre consegue se defender (Escudo por moedas).

## Objetivos

- Tirar os 8 power-ups atuais (Velocidade, Super Pulo, Pulo Duplo, Queda Lenta, Passo Firme, Escudo antigo, Moedas em Dobro, Pular Trecho).
- Criar 10 power-ups de sabotagem e defesa (lista abaixo).
- **Penalidade só para quem é sabotado:** quem cai por causa de um power-up volta ao checkpoint da plataforma onde caiu. Quem cai por erro próprio continua voltando ao checkpoint em que estava.
- Manter a loja com ofertas que trocam a cada 12 horas.
- Itens fixos comprados com Robux, que ficam com o jogador para sempre (Passe de Jogo).
- Itens da rotação comprados por moedas ou por Robux.
- Funcionar no celular: mirar não pode depender de mouse.

## O que não entra agora

- Novos mundos ou mudanças nos percursos.
- Cosméticos sem efeito no jogo.
- Placar de quem mais sabotou.
- Teste de preços automático do Roblox (dá para ligar depois, no Creator Hub).

## O que seria um fracasso, mesmo funcionando

- Um jogador perder o progresso sem ter sido sabotado.
- Alguém conseguir sabotar no hub, ou sabotar sem parar quem acabou de renascer.
- Um exploiter derrubar jogadores de longe, mandando pedidos falsos ao servidor.
- Quem não paga Robux não ter como se defender.
- Perder moedas ou itens já comprados na troca dos power-ups.
- O recorde de metros da Escalada diminuir.

## Os power-ups

### Fixos: Passe de Jogo, comprados uma vez com Robux, com espera entre usos

| Item | Preço | O que faz | Espera |
|---|---|---|---|
| 🌀 Aura | 150 R$ | Anel de energia em volta do personagem por 15 s. Joga para longe quem chegar a 8 studs e bloqueia toda sabotagem contra o dono. | 60 s |
| 💣 Bomba | 99 R$ | Lançada para a frente, até 40 studs. Explode e empurra quem estiver a até 10 studs. | 30 s |
| 🏏 Taco de Beisebol | 79 R$ | Tacada de perto (até 6 studs, à frente) que lança o outro jogador longe. | 8 s |
| 🪝 Gancho | 49 R$ | Puxa para trás de você o jogador mais próximo à sua frente, até 40 studs. | 20 s |

### Rotação: por uso

Comprados com **moedas** ou com **Robux**: 5 R$ por 1 uso, ou 10 R$ por 3 usos.

| Item | Moedas | O que faz no alvo |
|---|---|---|
| 🍌 Casca de Banana | 40 | Fica no chão onde você está por 30 s. Quem pisa escorrega para a frente, sem controle por 1 s. Some depois de 1 pisão. |
| ❄️ Congelar | 60 | Parado por 2 s. |
| 🔀 Controles Invertidos | 50 | Anda ao contrário por 5 s. |
| 🍅 Tomate | 30 | Tela suja por 4 s. |
| 🪨 Peso | 40 | Pula 40% menos por 8 s. |

### Sempre à venda: por moedas

| Item | Moedas | O que faz |
|---|---|---|
| 🛡 Escudo | 40 | Bloqueia a próxima sabotagem. Não protege de quedas por erro próprio. |

O Escudo fica fora da rotação para que quem não gasta Robux sempre possa se defender.

## Regras da sabotagem

- **Alvo:** os itens de distância miram sozinhos o jogador mais próximo à sua frente, dentro do alcance. O Taco acerta quem estiver logo à frente. A Banana fica no chão. Assim funciona no celular, sem mira.
- **Onde vale:** só dentro dos mundos. No hub nada funciona.
- **Proteção ao renascer:** ninguém pode ser sabotado até 3 s depois de renascer ou chegar a um checkpoint por teleporte.
- **Marcado:** quem é atingido fica marcado enquanto o efeito durar e por mais 6 s depois.
- **Queda marcada:**
  - Se o jogador marcado pisar numa peça do percurso de um trecho **anterior** ao seu checkpoint atual, o checkpoint dele passa a ser o daquele trecho. Exemplo: estava no 13, caiu na plataforma do trecho 9, o checkpoint vira 9.
  - Se cair no vazio enquanto está marcado, volta **1 checkpoint** (nunca abaixo de 0). Assim uma sabotagem não manda ninguém da Escalada de volta ao vale.
  - Se morrer na lava ou num espinho enquanto está marcado, vale o mesmo que cair no vazio.
  - O checkpoint só diminui, nunca aumenta, por causa de uma queda.
- **Queda sem sabotagem:** igual a hoje. Volta ao checkpoint em que estava.
- **Recordes:** o recorde de metros da Escalada e os mundos concluídos nunca diminuem. Só o checkpoint atual diminui. O progresso salvo é o checkpoint novo.
- **Aviso:** o sabotado vê na tela quem o atingiu e com o quê. Quem perde checkpoint vê "Voltou ao checkpoint N".
- **Escudo e Aura:** bloqueiam a sabotagem antes de qualquer efeito. Nada marca o jogador.

## Loja

- **Rotação:** a cada 12 horas, 3 dos 5 itens de rotação aparecem, como hoje. O desconto sorteado continua valendo para o preço em moedas.
- **Sempre à venda:** os 4 fixos e o Escudo.
- **Botões dos fixos:** "Comprar por N R$". Quem já tem vê "Seu".
- **Botões da rotação:** "N moedas", "5 R$ (1 uso)" e "10 R$ (3 usos)".
- **Limite:** até 9 usos de cada item guardados, como hoje.
- **Barra de power-ups:** os fixos que o jogador tem e os itens com usos aparecem na barra. Cada um mostra a espera que falta ou quantos usos sobram.

## Robux: o que o dono do jogo cria no Creator Hub

- **4 Passes de Jogo:** Aura (150), Bomba (99), Taco (79), Gancho (49).
- **2 Produtos de Desenvolvedor:** "1 uso" (5) e "3 usos" (10).

Os dois produtos servem para qualquer item da rotação. Antes de abrir a compra, o jogo guarda qual item o jogador escolheu. Quando o Roblox confirma o pagamento, o servidor entrega esse item. Se a escolha se perdeu, por exemplo porque o jogador saiu, entrega o mesmo valor em moedas.

Os números dos passes e produtos ficam no `Config`. Enquanto estiverem vazios, os botões de Robux ficam escondidos e o resto da loja funciona.

## Troca dos power-ups antigos

- Quem tem itens antigos guardados recebe moedas no lugar: o preço cheio de cada um vezes a quantidade.
- Isso acontece uma vez, ao entrar, e fica marcado no save.
- Efeitos antigos ativos simplesmente deixam de existir.
- O código que dependia deles sai junto: o escudo contra lava (Hazards), o dobro de moedas (Progresso) e o Pular Trecho.

## Abordagens consideradas

1. **Servidor decide tudo, o cliente só aplica o empurrão no próprio personagem.** O servidor confere distância, espera, posse e lugar seguro. Depois manda ao cliente do alvo "você foi empurrado". O personagem é controlado pelo aparelho de cada jogador, então um empurrão feito pelo servidor costuma ser ignorado ou trava. **Escolhida.**
2. **O cliente de quem ataca detecta o acerto e o servidor só aceita.** É mais simples, mas um exploiter derrubaria qualquer um.
3. **Ferramentas (Tool) do Roblox com animação própria.** Elas ocupam a mochila e não combinam com a barra de power-ups que já existe. Ficam para uma versão futura, se o dono quiser itens visíveis na mão.

## Decisões do dono do jogo

- Sabotagem no lugar de ajuda. Exemplo inicial: taco de beisebol.
- Penalidade de checkpoint só para quem foi atingido por power-up.
- Remover os power-ups atuais e manter a loja com rotação.
- Itens mais fortes fixos e caros; os outros na rotação, mais baratos.
- Aura em volta do personagem, o item mais caro.
- Itens fixos ficam com o jogador para sempre.
- Preços aprovados: Aura 150, Bomba 99, Taco 79, Gancho 49. Rotação por moedas ou 5 R$ / 10 R$. Escudo sempre à venda por moedas.

## Decisões minhas, que o dono pode mudar

- O que a Aura faz, os alcances e as esperas de cada item.
- Queda no vazio enquanto marcado: volta 1 checkpoint.
- Marcado dura o efeito mais 6 s.
- Mira automática no jogador mais próximo à frente.
- Dois produtos de Robux para todos os itens da rotação.
- Itens antigos viram moedas.
- Proteção de 3 s ao renascer; sem sabotagem no hub.

## Fica a cargo de quem constrói

- **Peças do percurso:** cada peça de cada mundo recebe o número do trecho a que pertence (atributo `Trecho`), para a regra da queda marcada.
- **Visual:** aparência da Aura, da Bomba, da Banana e das telas de Tomate e Congelar, usando o tema que a interface já tem.
- **Testes:** as regras ficam num módulo sem Roblox, testado no Lune, como na Escalada:
  - penalidade de checkpoint;
  - esperas;
  - preços e rotação;
  - troca dos itens antigos;
  - entrega da compra de Robux.
