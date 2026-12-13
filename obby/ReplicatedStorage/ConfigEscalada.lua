-- ConfigEscalada (ModuleScript em ReplicatedStorage)
-- Os 10 marcos da Escalada, de 100 em 100 metros até 1 km. O Config.lua usa
-- esta tabela como Config.Escalada. Não usa nada do Roblox, para os testes
-- conseguirem conferir os números (lune run testes/rodar).
--
-- Medidas em studs (1 stud = 28 cm):
--   Plataforma   largura das plataformas comuns
--   VaoMaximo    maior distância entre bordas num salto (o pulo padrão
--                alcança 8,7 no plano; os testes exigem 10% de folga)
--   SubidaMaxima quanto cada pulo sobe, no máximo
--   Checkpoints  quantos no marco; o último fica na linha dos N×100 m
--   Velocidade   multiplica a velocidade das coisas que se mexem
-- Mecânicas aceitas: Escada Zigue Trelica Tronco Bordas Lava Cai Barra Porta
-- Gelo Viga Vento Trampolim Flutua Some Invisivel Esteira

return {
	-- Mudar a semente sorteia outro caminho (mesmas regras, outro desenho).
	Semente = 20261213,
	-- Distância máxima do caminho até o eixo da montanha.
	Raio = 90,
	Marcos = {
		{
			Nome = "Floresta",
			Ambiente = "Floresta",
			Dica = "Floresta: suba com calma, o caminho muda de direção.",
			Mecanicas = { "Escada", "Zigue" },
			Plataforma = 8,
			VaoMaximo = 4,
			SubidaMaxima = 3,
			Checkpoints = 4,
			Velocidade = 1,
		},
		{
			Nome = "Floresta Alta",
			Ambiente = "FlorestaAlta",
			Dica = "Floresta alta: segure para subir pelas treliças.",
			Mecanicas = { "Trelica", "Tronco", "Escada" },
			Plataforma = 7,
			VaoMaximo = 5,
			SubidaMaxima = 3.5,
			Checkpoints = 4,
			Velocidade = 1.1,
		},
		{
			Nome = "Cânion",
			Ambiente = "Canion",
			Dica = "Cânion: pule de uma borda da parede para a outra.",
			Mecanicas = { "Bordas" },
			Plataforma = 6,
			VaoMaximo = 5.5,
			SubidaMaxima = 3.5,
			Checkpoints = 4,
			Velocidade = 1.2,
		},
		{
			Nome = "Vulcão",
			Ambiente = "Vulcao",
			Dica = "Vulcão: a parte laranja mata, e as pedras escuras caem depois de pisar.",
			Mecanicas = { "Lava", "Cai" },
			Plataforma = 6,
			VaoMaximo = 6,
			SubidaMaxima = 4,
			Checkpoints = 3,
			Velocidade = 1.3,
		},
		{
			Nome = "Templo",
			Ambiente = "Templo",
			Dica = "Templo: pule as barras que giram e passe quando a porta abrir.",
			Mecanicas = { "Barra", "Porta" },
			Plataforma = 5,
			VaoMaximo = 6,
			SubidaMaxima = 4,
			Checkpoints = 3,
			Velocidade = 1.4,
		},
		{
			Nome = "Geleira",
			Ambiente = "Geleira",
			Dica = "Geleira: o gelo escorrega e as vigas são finas. Vá devagar.",
			Mecanicas = { "Gelo", "Viga" },
			Plataforma = 5,
			VaoMaximo = 6.5,
			SubidaMaxima = 4,
			Checkpoints = 3,
			Velocidade = 1.5,
		},
		{
			Nome = "Tempestade",
			Ambiente = "Tempestade",
			Dica = "Tempestade: espere a calmaria do vento. Trampolins lançam alto.",
			Mecanicas = { "Vento", "Trampolim" },
			Plataforma = 4.5,
			VaoMaximo = 7,
			SubidaMaxima = 4.5,
			Checkpoints = 3,
			Velocidade = 1.6,
			Vento = 6,
			Trampolim = 14,
		},
		{
			Nome = "Nuvens",
			Ambiente = "Nuvens",
			Dica = "Nuvens: elas sobem, descem e somem. Pule quando a próxima aparecer.",
			Mecanicas = { "Flutua", "Some" },
			Plataforma = 4,
			VaoMaximo = 7,
			SubidaMaxima = 4.5,
			Checkpoints = 2,
			Velocidade = 1.7,
		},
		{
			Nome = "Aurora",
			Ambiente = "Aurora",
			Dica = "Aurora: as plataformas só aparecem de perto. Esteiras puxam você.",
			Mecanicas = { "Invisivel", "Esteira" },
			Plataforma = 4,
			VaoMaximo = 7.2,
			SubidaMaxima = 5,
			Checkpoints = 2,
			Velocidade = 1.8,
			Esteira = 5,
		},
		{
			Nome = "Cume",
			Ambiente = "Cume",
			Dica = "Cume: tudo junto e mais rápido. Falta pouco para 1 km!",
			Mecanicas = { "Lava", "Cai", "Barra", "Porta", "Gelo", "Viga", "Vento", "Trampolim", "Flutua", "Some", "Invisivel", "Esteira" },
			Plataforma = 3.5,
			VaoMaximo = 7.5,
			SubidaMaxima = 5,
			Checkpoints = 2,
			Velocidade = 2,
			Vento = 7,
			Esteira = 6,
			Trampolim = 16,
		},
	},
}
