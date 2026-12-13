-- Fase_FisicaMaluca (Script em ServerScriptService)
-- Constrói o mundo 1. O efeito de cada regra roda em FisicaCliente, porque é
-- o computador do jogador que simula o próprio personagem.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Construtor = require(script.Parent:WaitForChild("Construtor"))

local MUNDO = "Fisica"
local origem = Config.Mundos[MUNDO].Origem
local mundo = Construtor.criarMundo("Mundo_" .. MUNDO)

-- O percurso segue em -Z. "frente" é onde termina a última peça colocada.
local altura = 0
local frente = 0

-- Coloca uma peça depois de um vão e devolve a posição do centro dela.
local function proximoLugar(vao, comprimento, lado, subida)
	altura += subida or 0
	local centroZ = frente - vao - comprimento / 2
	frente = centroZ - comprimento / 2
	return origem + Vector3.new(lado or 0, altura, centroZ)
end

local pontos = {} -- [indice] = checkpoint, para marcar os trechos no fim
local function checkpoint(indice, dica)
	local lugar = proximoLugar(indice == 0 and 0 or 5, 12)
	pontos[indice] = Construtor.criarCheckpoint(mundo, CFrame.new(lugar), Vector3.new(16, 1, 12), MUNDO, indice, dica)
	return pontos[indice]
end

-- Área invisível entre duas posições Z, onde uma regra vale.
local function criarZona(zInicio, zFim, atributos)
	local zona = Construtor.criarEnfeite(mundo, {
		Name = "Zona",
		Size = Vector3.new(120, 240, zInicio - zFim),
		Position = origem + Vector3.new(0, altura, (zInicio + zFim) / 2),
		Transparency = 1,
	})
	for nome, valor in pairs(atributos) do
		zona:SetAttribute(nome, valor)
	end
	CollectionService:AddTag(zona, "ZonaFisica")
	return zona
end

-- FASE 1: GRAVIDADE BAIXA ------------------------------------------------------
checkpoint(0, "Gravidade baixa: você pula mais alto e fica mais tempo no ar.")
local inicioLua = frente + 6
for i = 1, 6 do
	Construtor.criarPeca(mundo, {
		Name = "Lua",
		Size = Vector3.new(8, 1, 8),
		Position = proximoLugar(14, 8, i % 2 == 0 and 4 or -4, 6),
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(170, 175, 200),
	})
end

-- FASE 2: CHÃO DE GELO ---------------------------------------------------------
checkpoint(1, "Gelo: você demora para ganhar velocidade e para frear.")
criarZona(inicioLua, frente + 6, { Gravidade = Config.Fisica.Gravidade })

for i, lado in ipairs({ 0, 5, -5, 0 }) do
	local lugar = proximoLugar(6, 26, lado)
	Construtor.criarPeca(mundo, {
		Name = "Gelo",
		Size = Vector3.new(14, 1, 26),
		Position = lugar,
		Material = Enum.Material.Ice,
		Color = Color3.fromRGB(170, 230, 255),
	}, "Gelo")
	if i % 2 == 0 then
		Construtor.criarPeca(mundo, {
			Name = "Espinho",
			Size = Vector3.new(4, 5, 4),
			Position = lugar + Vector3.new(0, 3, 0),
			Material = Enum.Material.Neon,
			Color = Color3.fromRGB(255, 60, 60),
		}, "Kill")
	end
end

-- FASE 3: VENTO FORTE ----------------------------------------------------------
checkpoint(2, "Vento: espere a calmaria ou mire contra a rajada.")

local function trechoDeVento(direcao, quantidade)
	local inicio = frente
	for _ = 1, quantidade do
		Construtor.criarPeca(mundo, {
			Name = "Vento",
			Size = Vector3.new(10, 1, 10),
			Position = proximoLugar(5, 10),
			Material = Enum.Material.Fabric,
			Color = direcao > 0 and Color3.fromRGB(255, 210, 120) or Color3.fromRGB(190, 160, 255),
		})
	end
	criarZona(inicio, frente, { Vento = direcao * Config.Fisica.VentoForca })

	-- Riscos de vento. FisicaCliente liga e desliga junto com a rajada.
	local ar = Construtor.criarEnfeite(mundo, {
		Name = "Ar",
		Size = Vector3.new(1, 14, inicio - frente),
		Position = origem + Vector3.new(-direcao * 22, altura + 6, (inicio + frente) / 2),
		Transparency = 1,
	})
	local particulas = Instance.new("ParticleEmitter")
	particulas.Enabled = false
	particulas.EmissionDirection = direcao > 0 and Enum.NormalId.Right or Enum.NormalId.Left
	particulas.Rate = 90
	particulas.Speed = NumberRange.new(40)
	particulas.Lifetime = NumberRange.new(1.1)
	particulas.Size = NumberSequence.new(0.5)
	particulas.Parent = ar
	CollectionService:AddTag(particulas, "ParticulasVento")
end

trechoDeVento(1, 4)
trechoDeVento(-1, 4)

-- FASE 4: PLATAFORMAS QUE GIRAM ------------------------------------------------
checkpoint(3, "Giro: suba quando a barra apontar para você e deixe ela te levar.")
for i = 1, 4 do
	-- O centro da barra fica a 12 studs das bordas vizinhas. Com 9 de alcance,
	-- sobra um vão de 3 quando ela está alinhada e de quase 10 quando não está.
	local barra = Construtor.criarPeca(mundo, {
		Name = "Barra",
		Size = Vector3.new(18, 1, 5),
		Position = proximoLugar(12, 0),
		Material = Enum.Material.Metal,
		Color = Color3.fromRGB(255, 150, 60),
	}, "Gira")
	barra:SetAttribute("Velocidade", (i % 2 == 0 and -1 or 1) * Config.Fisica.GiroVelocidade)

	if i < 4 then
		Construtor.criarPeca(mundo, {
			Name = "Parada",
			Size = Vector3.new(8, 1, 6),
			Position = proximoLugar(12, 6),
			Material = Enum.Material.Metal,
			Color = Color3.fromRGB(120, 125, 140),
		})
	end
end
frente -= 7 -- com os 5 do checkpoint, completa os mesmos 12 studs de vão

-- CHEGADA ----------------------------------------------------------------------
local chegada = checkpoint(4, "Você dominou a Física Maluca!")
Construtor.criarPortal(mundo, chegada.CFrame * CFrame.new(0, 5.5, -4), "Hub", Config.Mundos[MUNDO].Cor, "Voltar ao hub")

Construtor.marcarTrechosPorZ(mundo, pontos)
