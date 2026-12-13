# Escalada de 1 km com marcos: plano de construção

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Objetivo:** trocar a espiral de 50 m da Escalada por uma subida de 1 km gerada por código, com 10 marcos (tema, mecânica e dificuldade próprios), recorde de marco salvo para sempre e carregamento por partes no celular.

**Arquitetura:**
- Um módulo puro (`MetasEscalada`, sem API do Roblox) concentra unidades, física do pulo, validação de saltos e o sorteador.
- Um gerador puro (`TrechosEscalada`) transforma a configuração dos marcos numa lista de peças em números (descritores). Assim, layout e saltos são testados fora do Roblox, com o Lune.
- `Fase_Escalada` só transforma descritores em `Part`, cada marco num `Model` Atomic.
- Os comportamentos locais (cair, sumir, girar, trampolim) ficam num LocalScript novo. Perigos móveis são confirmados no servidor.

**Tecnologia:** Luau, Rojo 7.7.1, Lune (testes dos módulos puros), GitHub Actions.

**Projeto (spec):** `docs/superpowers/specs/2026-12-13-escalada-1km-design.md`. Ler antes de cada tarefa.

## Restrições globais

- Branch `escalada-1km`. Nunca `push` sem o sim do usuário. Nunca `push --force`. Nunca mexer na `main`: push na `main` publica o jogo.
- Commits com o e-mail anônimo já configurado no repositório. A mensagem termina com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Textos e nomes no código em português, no estilo dos arquivos existentes: tabs e comentários curtos explicando o porquê.
- **Unidades:** 1 stud = 0,28 m. `ALTURA_MARCO = 100 / 0.28` (≈ 357,14 studs). 10 marcos. Topo em 10 × `ALTURA_MARCO` acima de `Config.Mundos.Escalada.Origem` (Y = 100).
- **Pulo padrão:** `JumpHeight` 7,2, `WalkSpeed` 16, gravidade 196,2. Todo salto do caminho cabe em **90% do alcance**, no pior caso do trecho (vento contra, esteira contra, saída do gelo).
- **Checkpoints por marco:** 4, 4, 4, 3, 3, 3, 3, 2, 2, 2 (total 30, mais o 0 no vale). O último checkpoint de cada marco fica exatamente na altura `m × ALTURA_MARCO` e tem o atributo `Marco = m`.
- **Tamanho da plataforma / maior vão por marco (studs):**
  - plataforma: 8, 7, 6, 6, 5, 5, 4,5, 4, 4, 3,5;
  - maior vão: 4, 5, 5,5, 6, 6, 6,5, 7, 7, 7,2, 7,5.
- **Prêmio por marco:** `Config.Loja.PorMarco = 50`, só na primeira vez. Dobra com "Moedas em Dobro".
- **Saves antigos** (decisão do dono): sem `versaoEscalada` → `melhor.Escalada` e `concluidos.Escalada` apagados; marca `versaoEscalada = 2`. Moedas e itens intactos.
- Peças do caminho a no máximo 90 studs na horizontal do eixo da Escalada.
- Módulos puros (`MetasEscalada`, `ConfigEscalada`, `TrechosEscalada`, `RegrasSave`) não usam `require`, `script`, `game`, `Vector3`, `CFrame`, `Color3`, `Enum` nem `Random`. Dependências chegam por parâmetro.

## Foco da revisão

1. **Jogador renasce ou cai enquanto o destino ainda está carregando.** Ele deve ir uma vez só ao checkpoint, sem cair no vazio e sem teleportes repetidos. Proteção na Tarefa 5 e conferência no Studio na Tarefa 9.
2. **Save antigo com `melhor.Escalada` maior que 30, ou já concluído.** Deve virar começo do vale, sem erro. Coberto por teste na Tarefa 5.
3. **"Pular Trecho" caindo num checkpoint de marco.** Deve dar aviso, recorde e prêmio, como chegar a pé. Coberto por teste de `RegrasSave` na Tarefa 5 e conferido no Studio.
4. **Chegar de novo a um marco já alcançado, ou recomeçar depois de concluir.** Não pode dar prêmio de novo nem baixar o recorde. Coberto por teste na Tarefa 5.
5. **Barra giratória vista com atraso de rede.** Toque real mata. Aviso falso, longe da barra, é ignorado. Coberto por teste na Tarefa 7.

---

### Task 1 (Tarefa 1): Ferramenta de testes (Lune) e conferência automática

**Arquivos:**
- Criar: `testes/rodar.luau`, `testes/exemplo.teste.luau` (apagar no fim da tarefa), `.github/scripts/conferir-jogo.sh`, `.github/workflows/testar.yml`
- Modificar: `.github/workflows/publicar.yml` (só o passo "Conferir o arquivo" passa a chamar o script)

**Interfaces:**
- Produz: cada `testes/*.teste.luau` devolve `{ [nome: string]: (t) -> () }`, onde `t.igual(a, b, msg?)`, `t.perto(a, b, tolerancia, msg?)` e `t.verdade(cond, msg?)` registram a falha sem parar os outros testes.
- Produz: `lune run testes/rodar` sai com código 0 se tudo passou, ou 1 com a lista de falhas.
- Produz: `bash .github/scripts/conferir-jogo.sh <arquivo.rbxlx>` sai com 1 se faltar algum script da lista de nomes.

- [ ] **Passo 1:** Pedir ao usuário o sim para baixar o Lune: versão mais recente estável, de `github.com/lune-org/lune/releases`, arquivo `lune-<versão>-windows-x86_64.zip`, informando o tamanho. Com o sim, extrair para `%USERPROFILE%\.lune\` (fora do projeto) e conferir com `lune --version`.
- [ ] **Passo 2:** Escrever `testes/exemplo.teste.luau` com um teste que falha (`t.igual(1, 2)`) e o runner `testes/rodar.luau`:
  - usa `@lune/fs` para listar `testes/*.teste.luau`;
  - roda cada função com `pcall`;
  - imprime `ok`/`FALHOU` por teste;
  - termina com `process.exit(1)` se algo falhou.
- [ ] **Passo 3:** Rodar `lune run testes/rodar`. Esperado: `FALHOU` e código de saída 1. Trocar para `t.igual(1, 1)`, rodar de novo e esperar código 0. Apagar o exemplo.
- [ ] **Passo 4:** Criar o script de conferência com a lista de nomes que hoje está em `publicar.yml`, mais `ConfigEscalada MetasEscalada TrechosEscalada RegrasSave EscaladaCliente`. Fazer `publicar.yml` chamá-lo, sem mudar mais nada nele.
- [ ] **Passo 5:** Criar `testar.yml`:
  - dispara em `pull_request` e em `push` para qualquer branch menos a `main`, com `paths` `obby/**`, `testes/**` e `.github/**`;
  - instala o Lune Linux x86_64 com versão e SHA256 fixos, no mesmo estilo do passo do Rojo;
  - roda `lune run testes/rodar`;
  - instala o Rojo 7.7.1 igual ao `publicar.yml`, roda `rojo build` e o script de conferência.
  - Não publica nada.
- [ ] **Passo 6:** Commit: `Adiciona testes com Lune e conferência do jogo montado`.

### Task 2 (Tarefa 2): `MetasEscalada`: unidades, pulo e validação de saltos

**Arquivos:**
- Criar: `obby/ReplicatedStorage/MetasEscalada.lua`, `testes/metas.teste.luau`

**Interfaces (produz, todas puras):**
- `Metas.METROS_POR_STUD = 0.28`
- `Metas.ALTURA_MARCO = 100 / 0.28`
- `Metas.TOTAL_MARCOS = 10`
- `Metas.metros(alturaStuds: number) -> number`: inteiro, arredondado para baixo, nunca negativo.
- `Metas.faixaDaAltura(alturaStuds: number) -> number`: marco em que a altura está, de 1 a 10 (abaixo de 0 → 1, acima do topo → 10).
- `Metas.alcance(subida: number, velocidade: number?, alturaPulo: number?) -> number`: distância horizontal de borda a borda. Usa `t = (v0 + sqrt(v0² − 2·g·subida)) / g`, com `v0 = sqrt(2·g·alturaPulo)`, e devolve `velocidade · t`. Padrões: 16 e 7,2. Devolve 0 se a subida for maior que a altura do pulo.
- `Metas.vaoEntre(a: Peca, b: Peca) -> number`: distância entre as bordas na horizontal, ao longo da linha entre os centros. Com `u` = direção de `a` para `b`, a meia-extensão de cada peça é `sx/2·|u·eixoX| + sz/2·|u·eixoZ|`, com os eixos girados por `giro`.
- `Metas.saltoValido(a: Peca, b: Peca) -> (boolean, string?)`: aplica as regras abaixo e devolve o motivo quando falha.
- `Metas.sorteador(semente: number) -> (min: number, max: number) -> number`: gerador determinístico próprio (por exemplo, LCG de 32 bits), igual no Lune e no Roblox.
- Tipo `Peca`: `{ tipo: string, x, y, z, sx, sy, sz, giro: number, caminho: boolean?, tags: {string}?, atributos: {[string]: any}? }`. `y` é o centro; o topo é `y + sy/2`.

**Regras de `saltoValido(a, b)`:**
- `subida = topo(b) − topo(a)`.
- `velocidade = 16 − |atributos.Vento|` da origem `a` (o gerador copia o vento da zona para cada peça do caminho dentro dela). Se a origem tem a tag `Esteira`, subtrai também `|atributos.Velocidade|`.
- `alturaPulo = atributos.Altura` se a origem tem a tag `Trampolim`; senão 7,2.
- Válido se `vaoEntre ≤ 0.9 · alcance(subida, velocidade, alturaPulo)`.
- Treliça (`tipo == "Trelica"`) em `a` ou `b`: válido se `vaoEntre ≤ 0.5`. Sobe-se escalando, não pulando.
- Origem com tag `Gelo`: exige comprimento ≥ 12 na direção do salto, para dar para pegar velocidade.

- [ ] **Passo 1:** Escrever os testes que falham:
  - `metros(357.15) == 100`, `metros(-5) == 0`;
  - `faixaDaAltura(0) == 1`, `faixaDaAltura(Metas.ALTURA_MARCO * 3 + 1) == 4`, `faixaDaAltura(99999) == 10`;
  - `perto(alcance(0), 8.67, 0.05)`, `perto(alcance(5), 6.73, 0.05)`, `alcance(8) == 0`;
  - `perto(alcance(0, 9), 4.88, 0.05)`;
  - duas peças 4×1×4 com centros a 10 studs em X dão `vaoEntre == 6`; com `giro = math.pi/4`, cada meia-extensão vira `2·√2`;
  - salto plano de vão 7,8 é válido e de 7,9 não é;
  - com `atributos.Vento = 7` na origem, vão de 4,5 não é válido;
  - origem com tag `Trampolim` e `Altura = 16` alcança um vão de 9 subindo 5;
  - `sorteador(42)` dá a mesma sequência duas vezes, sempre dentro de `[min, max]`.
- [ ] **Passo 2:** Rodar `lune run testes/rodar`. Esperado: FALHOU, porque o módulo não existe.
- [ ] **Passo 3:** Implementar `MetasEscalada.lua` com as interfaces acima.
- [ ] **Passo 4:** Rodar de novo. Esperado: todos ok.
- [ ] **Passo 5:** Commit: `Cria as contas de altura e pulo da Escalada`.

### Task 3 (Tarefa 3): `ConfigEscalada` com os 10 marcos

**Arquivos:**
- Criar: `obby/ReplicatedStorage/ConfigEscalada.lua`, `testes/config.teste.luau`
- Modificar: `obby/ReplicatedStorage/Config.lua`
  - `Config.Escalada = require(script.Parent:WaitForChild("ConfigEscalada"))`, no lugar da tabela atual;
  - `Config.Loja.PorMarco = 50`;
  - entradas novas em `Config.Ambientes`: `FlorestaAlta`, `Canion`, `Templo`, `Geleira`, `Tempestade`, `Aurora` e `Cume`, com os mesmos campos dos existentes e valores à escolha. `Floresta`, `Vulcao` e `Nuvens` continuam.

**Interfaces (produz):**
- `ConfigEscalada = { Semente: number, Raio = 90, Marcos: {Marco} }`.
- `Marco = { Nome, Ambiente, Dica: string, Mecanicas: {string}, Plataforma: number, VaoMaximo: number, SubidaMaxima: number, Checkpoints: number, Velocidade: number, Vento: number?, Esteira: number?, Trampolim: number? }`.
- Nomes de mecânica aceitos: `Escada Zigue Trelica Tronco Bordas Lava Cai Barra Porta Gelo Viga Vento Trampolim Flutua Some Invisivel Esteira`.

**Valores fixados pelo projeto:** `Plataforma`, `VaoMaximo` e `Checkpoints` seguem as restrições globais. `Ambiente` e `Mecanicas` por marco:

| Marco | Ambiente | Mecânicas |
|---|---|---|
| 1 | Floresta | Escada, Zigue |
| 2 | FlorestaAlta | Trelica, Tronco, Escada |
| 3 | Canion | Bordas |
| 4 | Vulcao | Lava, Cai |
| 5 | Templo | Barra, Porta |
| 6 | Geleira | Gelo, Viga |
| 7 | Tempestade | Vento, Trampolim |
| 8 | Nuvens | Flutua, Some |
| 9 | Aurora | Invisivel, Esteira |
| 10 | Cume | todas de 4 a 9 |

Os outros valores ficam à escolha, dentro destes limites:
- `SubidaMaxima` de 3 a 5;
- `Velocidade` de 1 (marco 1) a cerca de 2 (marco 10);
- `Vento` ≤ 7;
- `Esteira` ≤ 6;
- `Trampolim` de 12 a 20.

As dicas são curtas, no tom das atuais, e descrevem o perigo do marco.

- [ ] **Passo 1:** Testes que falham:
  - 10 marcos;
  - soma de `Checkpoints == 30`;
  - `VaoMaximo` de cada marco ≤ `0.9 · Metas.alcance(0)`;
  - `VaoMaximo` e `Checkpoints` iguais às listas das restrições globais;
  - todo nome em `Mecanicas` está na lista aceita;
  - `Plataforma` nunca cresce de um marco para o seguinte.
- [ ] **Passo 2:** Rodar. Esperado: FALHOU.
- [ ] **Passo 3:** Escrever `ConfigEscalada.lua` e ligar no `Config.lua`. Procurar com `grep -rn "Escalada\.\(Regioes\|DegrausPor\|Subida\|Distancia\|RaioBase\|RaioTopo\)" obby` os usos antigos e listá-los. Eles serão trocados nas Tarefas 6 e 8; até lá, o jogo neste commit pode não montar a Escalada.
- [ ] **Passo 4:** Rodar. Esperado: ok.
- [ ] **Passo 5:** Commit: `Descreve os 10 marcos da Escalada na configuração`.

### Task 4 (Tarefa 4): Gerador `TrechosEscalada`

**Arquivos:**
- Criar: `obby/ServerScriptService/TrechosEscalada.lua`, `testes/trechos.teste.luau`

**Interfaces:**
- Consome: `MetasEscalada` (Tarefa 2) e `ConfigEscalada` (Tarefa 3), recebidos por parâmetro.
- Produz: `Trechos.gerar(cfg: ConfigEscalada, Metas, semente: number?) -> Subida`, sendo:
  - `Subida = { base: {Peca}, marcos: { { pecas: {Peca}, checkpoints: {Peca} } }, topo: Peca }`;
  - coordenadas relativas à origem da Escalada, com o checkpoint 0 em `base` e topo em y = 0;
  - `checkpoints` de cada marco em ordem, com `tipo = "Checkpoint"`;
  - o último checkpoint de cada marco tem `atributos.Marco = m`, tamanho 16×1,5×16 e topo exatamente em `m · ALTURA_MARCO`. Os outros checkpoints são 10×1,5×10;
  - em cada marco, as peças com `caminho = true` vêm em ordem de percurso e incluem os checkpoints;
  - os descritores levam `tags` e `atributos` com os nomes que o jogo já usa ou que a Tarefa 7 lê:
    - `Kill` (lava);
    - `Gelo`;
    - `Flutua`, com `Altura`, `Periodo` e `Fase`;
    - `ZonaFisica`, com `Vento` (peça `tipo = "Zona"`, não caminho);
    - `Cai`, com `Atraso` e `Volta`;
    - `Ciclo`, com `Periodo`, `Ligada` e `Fase` (porta ou plataforma que some);
    - `Invisivel`, com `Distancia`;
    - `Trampolim`, com `Altura`;
    - `Esteira`, com `Velocidade`;
    - `PerigoMovel`, com `Velocidade` (graus/s), `Fase` e `Comprimento`.

**Algoritmo** (as decisões que o teste não determina):
- O cursor guarda `x, z, y` (topo) e o `rumo` (ângulo horizontal).
- Cada marco é dividido em `Checkpoints` segmentos de altura igual.
- Em cada segmento, as mecânicas do marco se alternam em trechos. Cada trecho decide como muda o rumo:
  - **Escada:** giro constante;
  - **Zigue:** ±90° a cada 3 peças;
  - **Bordas:** duas paredes paralelas com bordas alternadas;
  - **Treliça:** sobe até 24 studs e sai para o lado.
- O número de pulos do segmento é `ceil(Δh / SubidaMaxima)`, com subida igual por pulo, para o último pouso cair exatamente na altura do checkpoint.
- O vão de cada pulo é sorteado entre 50% e 100% do `VaoMaximo` do marco e reduzido até `Metas.saltoValido` aceitar.
- Se o próximo ponto passar de `cfg.Raio`, o rumo vira para o centro.
- Perigos (barra, lava, porta) ficam sobre ou ao lado das plataformas do caminho, nunca no lugar delas.
- A semente padrão é `cfg.Semente`.

- [ ] **Passo 1:** Testes que falham, com a configuração real e as sementes 1, 2 e `cfg.Semente`:
  - quantidade de checkpoints por marco igual à configuração, total 30;
  - topo do último checkpoint do marco `m` perto de `m · ALTURA_MARCO`, com 0,01 de tolerância, e `atributos.Marco == m`;
  - todo par consecutivo de `caminho` passa em `Metas.saltoValido`; na falha, a mensagem mostra marco, índice e motivo;
  - toda peça de caminho fica a ≤ `cfg.Raio + 8` do eixo;
  - topo do caminho nunca desce mais que 2 studs entre peças seguidas;
  - mesma semente dá o mesmo resultado (comparar as 20 primeiras peças);
  - cada mecânica listada no marco gera pelo menos uma peça com a tag ou o tipo correspondente;
  - largura de plataforma comum (`min(sx, sz)`) ≥ `Plataforma` do marco, exceto `Viga` (≥ 1,5) e `Trelica`.
- [ ] **Passo 2:** Rodar. Esperado: FALHOU.
- [ ] **Passo 3:** Implementar só os marcos de 1 a 3 (Escada, Zigue, Trelica, Tronco, Bordas). Os testes de 4 a 10 continuam falhando.
- [ ] **Passo 4:** Rodar e ver passar tudo o que é dos marcos 1 a 3.
- [ ] **Passo 5:** Commit: `Gera os três primeiros marcos da Escalada`.
- [ ] **Passo 6:** Implementar as mecânicas de 4 a 10. O marco 10 sorteia entre todas as do 4 ao 9.
- [ ] **Passo 7:** Rodar. Esperado: todos ok. Imprimir uma vez a quantidade de peças por marco e anotar no commit. A meta é menos de 600 peças com colisão por marco.
- [ ] **Passo 8:** Commit: `Gera os marcos 4 a 10 da Escalada`.

### Task 5 (Tarefa 5): Salvamento, marcos e teleporte com carregamento

**Arquivos:**
- Criar: `obby/ServerScriptService/RegrasSave.lua`, `testes/save.teste.luau`
- Modificar: `obby/ServerScriptService/Progresso.lua`

**Interfaces:**
- Produz (puro):
  - `RegrasSave.converter(salvo: table) -> table`: devolve uma cópia. Sem `versaoEscalada`: apaga `melhor.Escalada` e `concluidos.Escalada` e grava `versaoEscalada = 2`. Com `versaoEscalada = 2`, não muda nada. Funciona com `{}`.
  - `RegrasSave.premioDeMarco(recorde: number, marco: number?, porMarco: number, dobro: boolean) -> (novoRecorde: number, ganho: number)`: dá prêmio só se `marco > recorde`; o ganho é `porMarco`, vezes 2 com `dobro`.
- Produz (em `Progresso`):
  - campo `d.marcos` (`{[mundo]: number}`), salvo junto com `versaoEscalada = 2`;
  - atributo `Recorde_Escalada` no jogador (metros: `marcos.Escalada × 100`);
  - aviso `aviso:FireClient(player, "Marco", mundo, marco, ganho)`.
- Consome: o atributo `Marco` nas peças de checkpoint (Tarefa 6).

- [ ] **Passo 1:** Testes que falham:
  - save antigo `{melhor={Escalada=12, Fisica=3}, concluidos={Escalada=true, Fisica=true}, moedas=500, itens={SuperPulo=2}}` vira `melhor.Escalada == nil`, `concluidos.Escalada == nil`, `melhor.Fisica == 3`, `concluidos.Fisica == true`, `moedas == 500`, `itens.SuperPulo == 2`, `versaoEscalada == 2`;
  - `converter` aplicado duas vezes dá o mesmo resultado;
  - save com `versaoEscalada = 2` e `melhor.Escalada = 7` mantém o 7;
  - `converter({})` funciona;
  - `converter` não altera a tabela de entrada;
  - `premioDeMarco(3, 3, 50, false) == 3, 0`;
  - `premioDeMarco(3, 4, 50, true) == 4, 100`;
  - `premioDeMarco(5, nil, 50, false) == 5, 0`;
  - `premioDeMarco(5, 2, 50, false) == 5, 0` (recomeçou depois de concluir: não ganha de novo nem baixa o recorde).
- [ ] **Passo 2:** Rodar. Esperado: FALHOU.
- [ ] **Passo 3:** Implementar `RegrasSave.lua`. Rodar. Esperado: ok.
- [ ] **Passo 4:** Ligar no `Progresso.lua`:
  - `Progresso.entrou`: aplica `converter` no que foi carregado e cria `d.marcos`;
  - `salvar`: grava `marcos` e `versaoEscalada`;
  - `atualizarHud`: publica `Recorde_Escalada`;
  - função local `alcancouMarco(player, mundo, indice) -> (marco?, ganho)`, que lê `checkpoints[mundo][indice]:GetAttribute("Marco")` e usa `premioDeMarco`;
  - `tocouCheckpoint`: soma o ganho; envia "Marco" quando não é o final (no final o aviso continua "Concluido", com o ganho somado); salva com `task.spawn` quando houver marco novo ou final;
  - `pularTrecho`: chama `alcancouMarco`, soma o ganho, envia "Marco" e salva se houver marco novo.
- [ ] **Passo 5:** Teleporte com carregamento, em `teleportar`/`voltarAoCheckpoint`:
  - guarda por jogador (`teleportando[player]`): chamadas durante um teleporte em andamento retornam na hora;
  - `pcall(player.RequestStreamAroundAsync, player, destino.Position, 5)` antes de `PivotTo`;
  - depois da espera, procurar o personagem e a raiz de novo e desistir se não existirem;
  - sempre limpar a guarda, inclusive em erro;
  - o laço de queda em `Checkpoints.server.lua` e o `CharacterAdded` chamam `voltarAoCheckpoint` com `task.spawn`;
  - toda chegada por `voltarAoCheckpoint` incrementa o atributo `Chegada` do jogador (usado na Tarefa 8).
- [ ] **Passo 6:** Rodar os testes (ok) e reler o diff do `Progresso.lua` conferindo os itens 1, 3 e 4 do Foco da revisão.
- [ ] **Passo 7:** Commit: `Salva os marcos da Escalada e carrega a área antes do teleporte`.

### Task 6 (Tarefa 6): Montar a subida no jogo

**Arquivos:**
- Modificar: `obby/ServerScriptService/Construtor.lua` (nova `Construtor.criarBloco(nome: string) -> Model`, com `ModelStreamingMode.Atomic`, dentro de uma `Folder` `workspace.Escalada_Marcos`)
- Reescrever: `obby/ServerScriptService/Fase_Escalada.server.lua`

**Interfaces:**
- Consome:
  - `Trechos.gerar` (Tarefa 4);
  - `Construtor.criarCheckpoint(pai, cframe, tamanho, mundo, indice, dica)`, `criarPeca` e `criarPortal`;
  - o atributo `Marco` que o `Progresso` lê (Tarefa 5).
- Produz:
  - `workspace.Mundo_Escalada`: o modelo Persistent de hoje, só com a base (vale, checkpoint 0, enfeites da base);
  - `workspace.Escalada_Marcos.Marco_1` a `Marco_10`: modelos Atomic com as peças, checkpoints e portal do topo (no `Marco_10`);
  - peças do caminho com `Name` igual ao `tipo` do descritor, para a `Paisagem`.

- [ ] **Passo 1:** Reescrever `Fase_Escalada`:
  - para cada descritor, `CFrame.new(origem + Vector3.new(x, y, z)) * CFrame.Angles(0, giro, 0)`;
  - tags com `CollectionService` e atributos com `SetAttribute`;
  - treliça vira `TrussPart`;
  - zona vira peça invisível, sem colisão, `CanQuery = false`;
  - esteira recebe `AssemblyLinearVelocity = LookVector · Velocidade`;
  - checkpoints numerados de 1 a 30, em ordem, com a dica do marco seguinte;
  - checkpoint de marco recebe `SetAttribute("Marco", m)` e uma placa `"<m×100> m"` com `Construtor.criarPlaca`;
  - portal "Hub" ao lado do checkpoint 30;
  - materiais e cores por ambiente ficam à escolha.
- [ ] **Passo 2:** Rodar `lune run testes/rodar` (ok). Conferir com `grep` que nada no projeto ainda usa os campos antigos (`Regioes`, `DegrausPor...`) fora dos arquivos da Tarefa 8.
- [ ] **Passo 3:** Commit: `Monta a subida de 1 km a partir do gerador`.

### Task 7 (Tarefa 7): Mecânicas no cliente e perigos móveis

**Arquivos:**
- Criar: `obby/StarterPlayerScripts/EscaladaCliente.client.lua`
- Modificar:
  - `obby/ServerScriptService/Hazards.server.lua`: extrair `matar(humanoide, player)`, que respeita `Poderes.protege`; criar o RemoteEvent `TocouPerigo`;
  - `obby/ReplicatedStorage/MetasEscalada.lua` e `testes/metas.teste.luau`, com as funções puras da barra.

**Interfaces:**
- Produz (puro):
  - `Metas.anguloBarra(tempo: number, velocidade: number, fase: number) -> number` (radianos);
  - `Metas.pertoDaBarra(dx: number, dz: number, angulo: number, comprimento: number, tolerancia: number) -> boolean`: o ponto relativo ao centro da barra está a ≤ `tolerancia` do segmento.
- Produz: `ReplicatedStorage.TocouPerigo`, um RemoteEvent que o cliente chama com `(barra: BasePart)`.
- Consome: as tags e atributos da Tarefa 4, e `workspace:GetServerTimeNow()` para tudo o que segue ciclo.

- [ ] **Passo 1:** Testes que falham:
  - `pertoDaBarra(5, 0, 0, 12, 2) == true`;
  - `pertoDaBarra(0, 5, 0, 12, 2) == false`;
  - `pertoDaBarra(0, 5, math.pi/2, 12, 2) == true`;
  - `pertoDaBarra(9, 0, 0, 12, 2) == false` (passou da ponta);
  - `anguloBarra(1, 90, 0)` perto de `math.pi/2`.
- [ ] **Passo 2:** Rodar (FALHOU), implementar e rodar de novo (ok).
- [ ] **Passo 3:** `EscaladaCliente` cuida de cada mecânica no aparelho do jogador:
  - **cada tag:** acompanhar `GetInstanceAddedSignal`/`GetInstanceRemovedSignal`, porque as peças entram e saem com o streaming;
  - **`Cai`:** ao pisar, depois de `Atraso` a peça fica transparente e sem colisão só neste cliente; volta depois de `Volta`;
  - **`Ciclo`:** sólida e visível quando `((GetServerTimeNow()/Periodo + Fase) % 1) < Ligada`; senão, transparente e sem colisão;
  - **`Invisivel`:** `LocalTransparencyModifier` de 1 (longe) a 0 (dentro de `Distancia`), com a colisão sempre ligada;
  - **`Trampolim`:** ao pisar, a velocidade vertical da raiz vira `sqrt(2 · 196,2 · Altura)`;
  - **`PerigoMovel`:** gira pelo `anguloBarra` do relógio do servidor; no `Touched` com o próprio personagem, `FireServer(barra)` no máximo a cada 0,5 s.
- [ ] **Passo 4:** No servidor (`Hazards`), ao receber `TocouPerigo`:
  - ignorar se a peça não tiver a tag `PerigoMovel`;
  - ignorar se o jogador não estiver na Escalada;
  - ignorar se a raiz estiver a mais de `Comprimento/2 + 4` do centro ou a mais de 4 studs de altura da barra;
  - ignorar se `pertoDaBarra` for falso para todos os ângulos em `agora − 0,3 s … agora`, em passos de 0,05 s, com tolerância de 3;
  - nos outros casos, `matar(humanoide, player)`;
  - limite de 1 aviso a cada 0,5 s por jogador.
- [ ] **Passo 5:** Conferir que `FisicaCliente` (`Gira`, `Flutua`, `ZonaFisica`, `Gelo`) usa `GetTagged` a cada quadro e aceita peças que somem. Em `mover`, limpar `bases[peca]` quando a peça sair, para não guardar peça destruída.
- [ ] **Passo 6:** Commit: `Adiciona as mecânicas dos marcos e confirma perigos móveis no servidor`.

### Task 8 (Tarefa 8): Clima, tela, câmera e paisagem com carregamento por partes

**Arquivos:**
- Modificar: `obby/StarterPlayerScripts/AmbienteCliente.client.lua`, `HudCliente.client.lua` e `Paisagem.client.lua`

**Interfaces:**
- Consome:
  - `Metas.faixaDaAltura`, `Metas.metros` e `Config.Escalada.Marcos[m].Ambiente`;
  - os atributos `Recorde_Escalada` e `Chegada`;
  - o aviso `"Marco"` (Tarefa 5);
  - a pasta `workspace.Escalada_Marcos` (Tarefa 6).

- [ ] **Passo 1:** `AmbienteCliente`:
  - `ambienteAtual()` usa `Marcos[faixaDaAltura(raiz.Y − Origem.Y)].Ambiente`;
  - câmera: em vez de esperar `Checkpoint_N` dentro de `Mundo_Escalada`, ao mudar `Chegada` depois de uma troca de `Mundo`, orientar pela `LookVector` da raiz (uma vez por viagem, como hoje).
- [ ] **Passo 2:** `HudCliente`:
  - com `Mundo == "Escalada"`, uma linha no cartão `"<metros> m  ·  Recorde <Recorde_Escalada> m"`, atualizada até 4 vezes por segundo, com `metros(raiz.Y − Origem.Y − 3)`;
  - aviso `"Marco"`: `mostrarAviso("Chegou a " .. marco*100 .. " metros!", "+N moedas" ou "Recorde salvo", info.Cor, 2.4)`.
- [ ] **Passo 3:** `Paisagem`:
  - a base da Escalada (lago, árvores do vale, picos) continua no início;
  - a paisagem de cada marco (apoio visual no lugar do miolo de cilindros, enfeites por ambiente, sustentação dos degraus) é montada quando o `Marco_N` chega em `Escalada_Marcos` (`ChildAdded`) e destruída quando ele sai (`ChildRemoved`);
  - nada lê `cfg.Regioes`, `DegrausPorRegiao` nem `Subida`.
- [ ] **Passo 4:** `grep -rn "Regioes\|DegrausPor\|RaioBase\|RaioTopo" obby --include=*.lua`. Esperado: nada fora do `INSTALAR.lua`. Rodar `lune run testes/rodar` (ok).
- [ ] **Passo 5:** Commit: `Ajusta clima, tela e paisagem para os marcos da Escalada`.

### Task 9 (Tarefa 9): Documentação e teste no Studio

**Arquivos:**
- Modificar: `obby/LEIA-ME.md` (seção da Escalada: marcos, como ajustar `ConfigEscalada`, como rodar `lune run testes/rodar`)

- [ ] **Passo 1:** Atualizar o LEIA-ME e fazer o commit: `Documenta a Escalada de 1 km`.
- [ ] **Passo 2:** Pedir ao usuário o sim para enviar a branch `escalada-1km` ao GitHub. Ela não publica no Roblox, porque não é a `main`. Com o sim:
  - `git fetch`;
  - `git push -u origin escalada-1km`;
  - conferir que o `testar.yml` passou (testes e `rojo build`).
- [ ] **Passo 3:** Passar ao usuário a lista de testes no Studio. No Studio, abrir o jogo pelo Rojo (`rojo serve`) e dar Play:
  - subir os marcos 1 e 2;
  - ver o aviso "Chegou a 100 metros!", +50 moedas e "Recorde 100 m";
  - parar, dar Play de novo e voltar ao mesmo checkpoint, com o recorde mantido;
  - com o emulador de celular, entrar com um save no checkpoint 20, sem cair no vazio;
  - usar "Pular Trecho" logo antes de um marco e receber o marco;
  - encostar na barra giratória morre, e com Escudo não morre;
  - a janela Output não mostra erros.
- [ ] **Passo 4:** Juntar na `main` só depois que o usuário relatar os testes do Studio e der o sim. Isso publica o jogo, e o Studio precisa estar fechado em todos os computadores.
