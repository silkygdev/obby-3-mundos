-- Config (ModuleScript em ReplicatedStorage)
-- Tudo que você pode ajustar sem mexer na lógica do jogo fica aqui.

local Config = {}

Config.Hub = { Origem = Vector3.new(0, 100, 0) }

-- Se o jogador cair este tanto abaixo do último checkpoint, volta para ele.
Config.QuedaMaxima = 25

Config.Mundos = {
	Fisica = {
		Nome = "Física Maluca",
		Origem = Vector3.new(0, 100, -300),
		Cor = Color3.fromRGB(90, 170, 255),
	},
	Ritmo = {
		Nome = "Ritmo",
		Origem = Vector3.new(-1500, 100, 0),
		Cor = Color3.fromRGB(255, 80, 200),
	},
	Escalada = {
		Nome = "Escalada",
		Origem = Vector3.new(1500, 100, 0),
		Cor = Color3.fromRGB(110, 220, 110),
	},
}

-- MUNDO 1: FÍSICA MALUCA ---------------------------------------------------
Config.Fisica = {
	Gravidade = 0.35, -- 1 = normal, 0.35 = pulo quase 3x mais alto
	Aderencia = 1.6, -- gelo: quanto menor, mais escorrega
	VentoForca = 7, -- studs por segundo que o vento arrasta no ar
	VentoNoChao = 0.4, -- fração do vento que age com o pé no chão
	VentoLigado = 2.5, -- segundos de rajada
	VentoCalmo = 2, -- segundos de calmaria
	GiroVelocidade = 40, -- graus por segundo
}

-- MUNDO 2: RITMO -----------------------------------------------------------
-- Cada letra do padrão é uma batida: 1 = plataforma sólida, 0 = some.
-- Dentro de uma fase, todos os padrões precisam ter o mesmo tamanho.
Config.Ritmo = {
	MusicaId = "", -- exemplo: "rbxassetid://123456789". Vazio = só metrônomo
	BPM = 100, -- precisa ser o BPM da sua música
	AtrasoInicial = 0, -- segundos até a primeira batida da música
	Volume = 0.5,
	Fases = {
		{
			Dica = "As cores se revezam. Pule quando a plataforma piscar!",
			Quantidade = 6,
			Padroes = { "11111100", "11001111" },
		},
		{
			Dica = "Sem folga agora: pule na última batida da sua cor.",
			Quantidade = 8,
			Padroes = { "11110000", "00001111" },
		},
		{
			Dica = "Três cores, um pulo a cada duas batidas.",
			Quantidade = 9,
			Padroes = { "110000", "001100", "000011" },
		},
	},
}

-- MUNDO 3: ESCALADA --------------------------------------------------------
Config.Escalada = require(script.Parent:WaitForChild("ConfigEscalada"))

-- AMBIENTES (luz, cor do ar e música opcional) -----------------------------
Config.Ambientes = {
	Hub = { Hora = 15, Brilho = 2.4, Luz = Color3.fromRGB(128, 137, 157), Ar = Color3.fromRGB(184, 221, 255), Densidade = 0.29, Musica = "" },
	Fisica = { Hora = 8, Brilho = 2.3, Luz = Color3.fromRGB(122, 142, 175), Ar = Color3.fromRGB(179, 199, 255), Densidade = 0.28, Musica = "" },
	-- A música do mundo Ritmo é Config.Ritmo.MusicaId, não esta.
	Ritmo = { Hora = 0, Brilho = 1.4, Luz = Color3.fromRGB(132, 107, 178), Ar = Color3.fromRGB(153, 109, 220), Densidade = 0.33, Musica = "" },
	Floresta = { Hora = 10, Brilho = 2.5, Luz = Color3.fromRGB(120, 140, 120), Ar = Color3.fromRGB(190, 225, 200), Densidade = 0.25, Musica = "" },
	Vulcao = { Hora = 17.65, Brilho = 2, Luz = Color3.fromRGB(170, 128, 119), Ar = Color3.fromRGB(245, 141, 93), Densidade = 0.37, Musica = "" },
	Nuvens = { Hora = 13, Brilho = 2.1, Luz = Color3.fromRGB(145, 157, 181), Ar = Color3.fromRGB(213, 232, 255), Densidade = 0.29, Musica = "" },
	FlorestaAlta = { Hora = 11, Brilho = 2.4, Luz = Color3.fromRGB(116, 146, 118), Ar = Color3.fromRGB(176, 222, 190), Densidade = 0.27, Musica = "" },
	Canion = { Hora = 15.5, Brilho = 2.4, Luz = Color3.fromRGB(168, 138, 112), Ar = Color3.fromRGB(240, 196, 150), Densidade = 0.3, Musica = "" },
	Templo = { Hora = 16.5, Brilho = 2.1, Luz = Color3.fromRGB(150, 132, 108), Ar = Color3.fromRGB(226, 200, 150), Densidade = 0.31, Musica = "" },
	Geleira = { Hora = 9, Brilho = 2.6, Luz = Color3.fromRGB(150, 170, 196), Ar = Color3.fromRGB(205, 232, 255), Densidade = 0.3, Musica = "" },
	Tempestade = { Hora = 14, Brilho = 1.5, Luz = Color3.fromRGB(110, 118, 140), Ar = Color3.fromRGB(140, 150, 175), Densidade = 0.4, Musica = "" },
	Aurora = { Hora = 22, Brilho = 1.3, Luz = Color3.fromRGB(110, 140, 170), Ar = Color3.fromRGB(110, 200, 190), Densidade = 0.3, Musica = "" },
	Cume = { Hora = 18.3, Brilho = 1.8, Luz = Color3.fromRGB(150, 130, 170), Ar = Color3.fromRGB(200, 170, 240), Densidade = 0.22, Musica = "" },
}

-- LOJA DE POWER-UPS --------------------------------------------------------
-- Preços e power-ups ficam no ConfigLoja. Aqui só as cores viram Color3.
Config.Loja = require(script.Parent:WaitForChild("ConfigLoja"))
for _, item in ipairs(Config.Loja.Itens) do
	if type(item.Cor) == "table" then
		item.Cor = Color3.fromRGB(item.Cor[1], item.Cor[2], item.Cor[3])
	end
end

return Config