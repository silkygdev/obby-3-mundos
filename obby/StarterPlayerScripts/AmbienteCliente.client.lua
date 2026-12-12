-- AmbienteCliente (LocalScript em StarterPlayerScripts)
-- O clima (luz, cor do ar, música) de cada lugar. A interface fica no HudCliente.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local player = Players.LocalPlayer

-- CLIMA ------------------------------------------------------------------------
local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosfera then
	atmosfera = Instance.new("Atmosphere")
	atmosfera.Parent = Lighting
end

local musica = Instance.new("Sound")
musica.Name = "MusicaAmbiente"
musica.Looped = true
musica.Volume = 0.4
musica.Parent = SoundService

local function ambienteAtual()
	local mundo = player:GetAttribute("Mundo")
	if mundo ~= "Escalada" then
		return mundo or "Hub"
	end
	local personagem = player.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if not raiz then
		return nil -- renascendo: mantém o clima atual
	end
	local cfg = Config.Escalada
	local altura = raiz.Position.Y - Config.Mundos.Escalada.Origem.Y
	local regiao = math.floor(altura / (cfg.DegrausPorRegiao * cfg.Subida)) + 1
	return cfg.Regioes[math.clamp(regiao, 1, #cfg.Regioes)].Ambiente
end

local function trocarAmbiente(nome)
	local a = Config.Ambientes[nome]
	local info = TweenInfo.new(2)
	TweenService:Create(Lighting, info, {
		ClockTime = a.Hora,
		Brightness = a.Brilho,
		Ambient = a.Luz,
		OutdoorAmbient = a.Luz,
	}):Play()
	TweenService:Create(atmosfera, info, { Color = a.Ar, Decay = a.Ar, Density = a.Densidade }):Play()

	musica:Stop()
	if a.Musica ~= "" then
		musica.SoundId = a.Musica
		musica:Play()
	end
end

local atual
while true do
	local nome = ambienteAtual()
	if nome and nome ~= atual then
		atual = nome
		trocarAmbiente(nome)
	end
	task.wait(0.5)
end
