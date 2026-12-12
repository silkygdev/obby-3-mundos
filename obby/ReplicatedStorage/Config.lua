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
Config.Escalada = {
	DegrausPorRegiao = 20,
	DegrausPorCheckpoint = 5,
	Subida = 3, -- altura entre um degrau e o próximo
	Distancia = 13, -- distância entre os centros dos degraus
	RaioBase = 60,
	RaioTopo = 34,
	-- De baixo para cima. Os nomes também escolhem o ambiente, logo abaixo.
	Regioes = {
		{ Ambiente = "Floresta", Dica = "Floresta: suba com calma, há checkpoint a cada 5 pulos." },
		{ Ambiente = "Vulcao", Dica = "Vulcão: a parte laranja mata. Pouse do lado da montanha." },
		{ Ambiente = "Nuvens", Dica = "Nuvens: elas sobem e descem. Pule quando a próxima baixar." },
	},
}

-- AMBIENTES (luz, cor do ar e música opcional) -----------------------------
Config.Ambientes = {
	Hub = { Hora = 15, Brilho = 2.4, Luz = Color3.fromRGB(128, 137, 157), Ar = Color3.fromRGB(184, 221, 255), Densidade = 0.29, Musica = "" },
	Fisica = { Hora = 8, Brilho = 2.3, Luz = Color3.fromRGB(122, 142, 175), Ar = Color3.fromRGB(179, 199, 255), Densidade = 0.28, Musica = "" },
	-- A música do mundo Ritmo é Config.Ritmo.MusicaId, não esta.
	Ritmo = { Hora = 0, Brilho = 1.4, Luz = Color3.fromRGB(132, 107, 178), Ar = Color3.fromRGB(153, 109, 220), Densidade = 0.33, Musica = "" },
	Floresta = { Hora = 10, Brilho = 2.5, Luz = Color3.fromRGB(120, 140, 120), Ar = Color3.fromRGB(190, 225, 200), Densidade = 0.25, Musica = "" },
	Vulcao = { Hora = 17.65, Brilho = 2, Luz = Color3.fromRGB(170, 128, 119), Ar = Color3.fromRGB(245, 141, 93), Densidade = 0.37, Musica = "" },
	Nuvens = { Hora = 13, Brilho = 2.1, Luz = Color3.fromRGB(145, 157, 181), Ar = Color3.fromRGB(213, 232, 255), Densidade = 0.29, Musica = "" },
}

return Config
