# Obby 3 Mundos

Um hub com três portais: **Física Maluca**, **Ritmo** e **Escalada**. O mapa inteiro é construído pelos scripts quando o jogo começa, então você não precisa montar nada à mão.

## Instalar (uma colagem só)

1. Instale o [Roblox Studio](https://create.roblox.com/) e crie um jogo novo com o modelo **Baseplate**.
2. Abra a **Barra de Comandos** (Command Bar). Se ela não estiver visível, vá na aba **Script** e clique em **Comando**.
3. Abra `INSTALAR.lua`, copie tudo, cole na Barra de Comandos (a barra na parte de baixo da tela) e aperte **Ctrl+Enter**, ou clique em **Correr**.
4. A janela **Output** deve mostrar `12 scripts instalados`.
5. Aperte **Play**. O mapa só aparece durante o jogo.

Você pode apagar o `Baseplate` e o `SpawnLocation` que vieram no modelo.

### Se a Barra de Comandos não aceitar

Crie cada script à mão, com o nome abaixo (sem `.server.lua` e `.client.lua`), e cole o conteúdo do arquivo.

| Onde criar | Tipo | Nomes |
|---|---|---|
| ReplicatedStorage | ModuleScript | `Config` |
| ServerScriptService | ModuleScript | `Progresso`, `Construtor` |
| ServerScriptService | Script | `Checkpoints`, `Hazards`, `Portais`, `Fase_FisicaMaluca`, `Fase_Ritmo`, `Fase_Escalada` |
| StarterPlayer > StarterPlayerScripts | LocalScript | `FisicaCliente`, `RitmoCliente`, `AmbienteCliente` |

## Colocar música no mundo Ritmo

Sem música, o jogo usa um som de metrônomo e já dá para jogar. Para trocar, abra `Config` e edite:

- `MusicaId`: o ID do áudio, como `"rbxassetid://123456789"`. Use um áudio seu ou da Creator Store, com permissão para o seu jogo.
- `BPM`: as batidas por minuto dessa música. Se estiver errado, as plataformas saem do ritmo.
- `AtrasoInicial`: segundos até a primeira batida, se a música tiver introdução.

Prefira uma música que repita sem emenda. Senão, o ritmo dá um salto a cada volta.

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
| Mais checkpoints na montanha | `Escalada.DegrausPorCheckpoint` menor |
| Outro clima | cores e hora em `Ambientes` |

Para criar uma fase nova de ritmo, copie um bloco de `Ritmo.Fases` e mude os padrões. Peças que você fizer à mão também funcionam: coloque a tag `Kill` em uma e ela mata quem encostar.

## O que testar

- [ ] O Output não mostra erros em vermelho.
- [ ] Cair devolve você ao último checkpoint, e morrer também.
- [ ] Gravidade baixa: o pulo sobe muito mais.
- [ ] Gelo: você escorrega, mas consegue controlar.
- [ ] Vento: empurra só durante a rajada.
- [ ] Giro: a barra leva você junto.
- [ ] Ritmo: as plataformas piscam e somem na batida. Com dois jogadores de teste, somem juntas.
- [ ] Escalada: luz e cores mudam ao entrar no vulcão e nas nuvens.
