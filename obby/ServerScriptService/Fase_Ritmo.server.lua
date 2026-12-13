-- Fase_Ritmo (Script em ServerScriptService)
-- Constrói o mundo 2. Quem liga e desliga as plataformas é o RitmoCliente,
-- para a batida sair igual ao som que o jogador está ouvindo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Construtor = require(script.Parent:WaitForChild("Construtor"))

local MUNDO = "Ritmo"
local origem = Config.Mundos[MUNDO].Origem
local mundo = Construtor.criarMundo("Mundo_" .. MUNDO)

local CORES = {
	Color3.fromRGB(255, 70, 160),
	Color3.fromRGB(60, 200, 255),
	Color3.fromRGB(255, 210, 60),
	Color3.fromRGB(140, 255, 110),
}

local VAO = 6
local frente = 0 -- Z onde termina a última peça
local altura = 0

local function proximoLugar(vao, comprimento)
	local centroZ = frente - vao - comprimento / 2
	frente = centroZ - comprimento / 2
	return origem + Vector3.new(0, altura, centroZ)
end

local pontos = {} -- [indice] = checkpoint, para marcar os trechos no fim
local function checkpoint(indice, dica)
	local lugar = proximoLugar(indice == 0 and 0 or VAO, 12)
	pontos[indice] = Construtor.criarCheckpoint(mundo, CFrame.new(lugar), Vector3.new(16, 1, 12), MUNDO, indice, dica)
	return pontos[indice]
end

for numero, fase in ipairs(Config.Ritmo.Fases) do
	checkpoint(numero - 1, fase.Dica)
	for i = 1, fase.Quantidade do
		local grupo = (i - 1) % #fase.Padroes + 1
		altura += 1
		local peca = Construtor.criarPeca(mundo, {
			Name = "Batida",
			Size = Vector3.new(8, 1, 8),
			Position = proximoLugar(VAO, 8),
			Material = Enum.Material.Neon,
			Color = CORES[(grupo - 1) % #CORES + 1],
		}, "Batida")
		peca:SetAttribute("Padrao", fase.Padroes[grupo])
	end
end

local chegada = checkpoint(#Config.Ritmo.Fases, "Você tem ritmo!")
Construtor.criarPortal(mundo, chegada.CFrame * CFrame.new(0, 5.5, -4), "Hub", Config.Mundos[MUNDO].Cor, "Voltar ao hub")

Construtor.marcarTrechosPorZ(mundo, pontos)
