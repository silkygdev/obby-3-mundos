-- Fase_Escalada (Script em ServerScriptService)
-- Constrói o mundo 3: uma montanha com degraus em espiral e três regiões.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Construtor = require(script.Parent:WaitForChild("Construtor"))

local MUNDO = "Escalada"
local cfg = Config.Escalada
local origem = Config.Mundos[MUNDO].Origem -- eixo da montanha
local mundo = Construtor.criarMundo("Mundo_" .. MUNDO)
local sorte = Random.new(7) -- semente fixa: a montanha é sempre a mesma

local totalDegraus = cfg.DegrausPorRegiao * #cfg.Regioes
local alturaTotal = totalDegraus * cfg.Subida
local alturaRegiao = cfg.DegrausPorRegiao * cfg.Subida
local deitado = CFrame.Angles(0, 0, math.rad(90)) -- põe o cilindro em pé

local function raioNaAltura(y)
	local fracao = math.clamp(y / alturaTotal, 0, 1)
	return cfg.RaioBase + (cfg.RaioTopo - cfg.RaioBase) * fracao
end

local function regiaoDoDegrau(degrau)
	return math.clamp(math.ceil(degrau / cfg.DegrausPorRegiao), 1, #cfg.Regioes)
end

local VISUAL = {
	Floresta = {
		Degrau = { Enum.Material.Grass, Color3.fromRGB(95, 160, 75) },
		Rocha = { Enum.Material.Ground, Color3.fromRGB(110, 90, 65) },
	},
	Vulcao = {
		Degrau = { Enum.Material.Basalt, Color3.fromRGB(70, 62, 66) },
		Rocha = { Enum.Material.Basalt, Color3.fromRGB(48, 40, 44) },
	},
	Nuvens = {
		Degrau = { Enum.Material.SmoothPlastic, Color3.fromRGB(245, 250, 255) },
		Rocha = { Enum.Material.Snow, Color3.fromRGB(225, 235, 245) },
	},
}

-- MIOLO DA MONTANHA ------------------------------------------------------------
-- Camadas que afinam junto com a espiral, sempre por dentro dos degraus.
local CAMADA = 12
for y = -48, alturaTotal - CAMADA, CAMADA do
	local regiao = math.clamp(math.floor(y / alturaRegiao) + 1, 1, #cfg.Regioes)
	local rocha = VISUAL[cfg.Regioes[regiao].Ambiente].Rocha
	local raio = raioNaAltura(y + CAMADA) - 5
	Construtor.criarPeca(mundo, {
		Name = "Rocha",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(CAMADA, raio * 2, raio * 2),
		CFrame = CFrame.new(origem + Vector3.new(0, y + CAMADA / 2, 0)) * deitado,
		Material = rocha[1],
		Color = rocha[2],
	})
end

-- DEGRAUS EM ESPIRAL -----------------------------------------------------------
-- Em cada lugar: -Z aponta para o próximo degrau e -X para fora da montanha.
local function lugarNaEspiral(angulo, raio, y)
	local fora = Vector3.new(math.cos(angulo), 0, math.sin(angulo))
	local adiante = Vector3.new(-math.sin(angulo), 0, math.cos(angulo))
	local posicao = origem + fora * raio + Vector3.new(0, y, 0)
	return CFrame.lookAt(posicao, posicao + adiante)
end

local function criarDegrau(degrau, lugar)
	local ambiente = cfg.Regioes[regiaoDoDegrau(degrau)].Ambiente
	local visual = VISUAL[ambiente].Degrau
	local peca = Construtor.criarPeca(mundo, {
		Name = "Degrau",
		Size = Vector3.new(8, 1.5, 8),
		CFrame = lugar,
		Material = visual[1],
		Color = visual[2],
	})

	if ambiente == "Vulcao" and degrau % 2 == 0 then
		Construtor.criarPeca(mundo, {
			Name = "Lava",
			Size = Vector3.new(3.5, 0.6, 8),
			CFrame = lugar * CFrame.new(-2.25, 0.8, 0),
			Material = Enum.Material.Neon,
			Color = Color3.fromRGB(255, 95, 20),
		}, "Kill")
	elseif ambiente == "Nuvens" then
		peca:SetAttribute("Altura", 1.2)
		peca:SetAttribute("Periodo", 4)
		peca:SetAttribute("Fase", (degrau % 4) / 4)
		CollectionService:AddTag(peca, "Flutua")
	end
end

local angulo = 0
local inicio = lugarNaEspiral(angulo, cfg.RaioBase, 0)
Construtor.criarCheckpoint(mundo, inicio, Vector3.new(16, 1.5, 16), MUNDO, 0, cfg.Regioes[1].Dica)

local chegada
for degrau = 1, totalDegraus do
	local y = degrau * cfg.Subida
	local raio = raioNaAltura(y)
	angulo += cfg.Distancia / raio
	local lugar = lugarNaEspiral(angulo, raio, y)

	if degrau % cfg.DegrausPorCheckpoint == 0 or degrau == totalDegraus then
		local final = degrau == totalDegraus
		local indice = math.ceil(degrau / cfg.DegrausPorCheckpoint)
		-- A dica já fala do que vem depois deste checkpoint.
		local regiao = regiaoDoDegrau(math.min(degrau + 1, totalDegraus))
		local tamanho = final and Vector3.new(16, 1.5, 16) or Vector3.new(10, 1.5, 10)
		local dica = final and "Você chegou ao topo! Olhe a vista." or cfg.Regioes[regiao].Dica
		chegada = Construtor.criarCheckpoint(mundo, lugar, tamanho, MUNDO, indice, dica)
	else
		criarDegrau(degrau, lugar)
	end
end

Construtor.criarPortal(mundo, chegada.CFrame * CFrame.new(0, 5.75, -6), "Hub", Config.Mundos[MUNDO].Cor, "Voltar ao hub")

-- ENFEITES ---------------------------------------------------------------------
local function bola(posicao, diametro, cor, material, transparencia)
	return Construtor.criarEnfeite(mundo, {
		Name = "Enfeite",
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * diametro,
		Position = posicao,
		Color = cor,
		Material = material,
		Transparency = transparencia or 0,
	})
end

local function pontoEmVolta(raioMin, raioMax, y)
	local a = sorte:NextNumber(0, 2 * math.pi)
	local r = sorte:NextNumber(raioMin, raioMax)
	return origem + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
end

-- Vale com árvores. Fica abaixo da altura em que a queda devolve o jogador.
Construtor.criarPeca(mundo, {
	Name = "Vale",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(8, 440, 440),
	CFrame = CFrame.new(origem + Vector3.new(0, -48, 0)) * deitado,
	Material = Enum.Material.Grass,
	Color = Color3.fromRGB(75, 135, 65),
})
for _ = 1, 45 do
	local tronco = sorte:NextNumber(10, 18)
	local base = pontoEmVolta(85, 205, -44)
	Construtor.criarEnfeite(mundo, {
		Name = "Tronco",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(tronco, 2.5, 2.5),
		CFrame = CFrame.new(base + Vector3.new(0, tronco / 2, 0)) * deitado,
		Material = Enum.Material.Wood,
		Color = Color3.fromRGB(105, 75, 50),
	})
	local verde = Color3.fromRGB(sorte:NextInteger(50, 90), sorte:NextInteger(125, 170), 60)
	bola(base + Vector3.new(0, tronco + 3, 0), sorte:NextNumber(11, 16), verde, Enum.Material.Grass)
end

-- Rios de lava na rocha e nuvens em volta do topo.
for i, regiao in ipairs(cfg.Regioes) do
	local base = (i - 1) * alturaRegiao
	if regiao.Ambiente == "Vulcao" then
		for n = 0, 9 do
			local a = n / 10 * 2 * math.pi
			for y = base, base + alturaRegiao - CAMADA, CAMADA do
				local raio = raioNaAltura(y + CAMADA) - 5
				local fora = Vector3.new(math.cos(a), 0, math.sin(a))
				local posicao = origem + fora * raio + Vector3.new(0, y + CAMADA / 2, 0)
				Construtor.criarEnfeite(mundo, {
					Name = "RioDeLava",
					Size = Vector3.new(2.5, CAMADA, 0.6),
					CFrame = CFrame.lookAt(posicao, posicao + fora),
					Material = Enum.Material.Neon,
					Color = Color3.fromRGB(255, 110, 30),
				})
			end
		end
	elseif regiao.Ambiente == "Nuvens" then
		for _ = 1, 18 do
			local centro = pontoEmVolta(75, 130, base + sorte:NextNumber(0, alturaRegiao))
			for _ = 1, 4 do
				local desvio = Vector3.new(sorte:NextNumber(-9, 9), sorte:NextNumber(-2, 2), sorte:NextNumber(-9, 9))
				bola(centro + desvio, sorte:NextNumber(9, 16), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, 0.25)
			end
		end
	end
end
