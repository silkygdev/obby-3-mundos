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
		Degrau = { Enum.Material.Grass, Color3.fromRGB(145, 201, 80) },
		Rocha = { Enum.Material.Ground, Color3.fromRGB(110, 90, 65) },
	},
	Vulcao = {
		Degrau = { Enum.Material.Basalt, Color3.fromRGB(128, 116, 134) },
		Rocha = { Enum.Material.Basalt, Color3.fromRGB(48, 40, 44) },
	},
	Nuvens = {
		Degrau = { Enum.Material.SmoothPlastic, Color3.fromRGB(83, 161, 226) },
		Rocha = { Enum.Material.Snow, Color3.fromRGB(225, 235, 245) },
	},
}

-- MIOLO DA MONTANHA ------------------------------------------------------------
-- Camadas que afinam junto com a espiral, sempre por dentro dos degraus.
local CAMADA = 12
for y = -48, alturaTotal - CAMADA, CAMADA do
	local regiao = math.clamp(math.floor(y / alturaRegiao) + 1, 1, #cfg.Regioes)
	local ambiente = cfg.Regioes[regiao].Ambiente
	local rocha = VISUAL[ambiente].Rocha
	local raio = raioNaAltura(y + CAMADA) - 5
	local camada = Construtor.criarPeca(mundo, {
		Name = "Rocha",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(CAMADA, raio * 2, raio * 2),
		CFrame = CFrame.new(origem + Vector3.new(0, y + CAMADA / 2, 0)) * deitado,
		Material = rocha[1],
		Color = rocha[2],
	})
	camada:SetAttribute("Ambiente", ambiente)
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

-- Base do vale, abaixo da altura em que a queda devolve o jogador.
Construtor.criarPeca(mundo, {
	Name = "Vale",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(8, 440, 440),
	CFrame = CFrame.new(origem + Vector3.new(0, -48, 0)) * deitado,
	Material = Enum.Material.Grass,
	Color = Color3.fromRGB(79, 146, 92),
})

Construtor.criarPortal(mundo, chegada.CFrame * CFrame.new(0, 5.75, -6), "Hub", Config.Mundos[MUNDO].Cor, "Voltar ao hub")
