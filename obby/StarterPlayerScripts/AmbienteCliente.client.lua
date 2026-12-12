-- AmbienteCliente (LocalScript em StarterPlayerScripts)
-- O clima (luz, cor do ar, música) de cada lugar e a vista ao trocar de mundo.
-- A interface fica no HudCliente.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local player = Players.LocalPlayer

-- CÂMERA -----------------------------------------------------------------------
-- Orienta a vista uma vez por viagem. A espiral começa no sentido oposto
-- ao dos percursos retos e muda de direção a cada checkpoint salvo.
player:GetAttributeChangedSignal("Mundo"):Connect(function()
	local mundo = player:GetAttribute("Mundo")
	local direcao = -Vector3.zAxis
	if mundo == "Escalada" then
		local montanha = workspace:WaitForChild("Mundo_Escalada")
		local indice = player:GetAttribute("Checkpoint") or 0
		local checkpoint = montanha:WaitForChild("Checkpoint_" .. indice)
		if player:GetAttribute("Mundo") ~= mundo then
			return
		end
		direcao = checkpoint.CFrame.LookVector
	end
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Custom then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, direcao - Vector3.yAxis * 0.26)
	end
end)

-- CLIMA ------------------------------------------------------------------------
local atmosfera = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosfera then
	atmosfera = Instance.new("Atmosphere")
	atmosfera.Parent = Lighting
end

Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.32
Lighting.EnvironmentDiffuseScale = 0.4
Lighting.EnvironmentSpecularScale = 0.55

local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
bloom.Intensity = 0.22
bloom.Size = 26
bloom.Threshold = 1.18
bloom.Parent = Lighting

local raios = Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
raios.Spread = 0.72
raios.Parent = Lighting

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
	local info = TweenInfo.new(1.1)
	TweenService:Create(Lighting, info, {
		ClockTime = a.Hora,
		Brightness = a.Brilho,
		Ambient = a.Luz:Lerp(Color3.fromRGB(44, 42, 72), 0.46),
		OutdoorAmbient = a.Luz,
	}):Play()
	TweenService:Create(atmosfera, info, {
		Color = a.Ar,
		Decay = a.Ar:Lerp(Color3.fromRGB(77, 75, 117), 0.48),
		Density = a.Densidade,
		Haze = nome == "Vulcao" and 2.2 or 1.1,
		Glare = nome == "Ritmo" and 0 or 0.12,
	}):Play()
	TweenService:Create(raios, info, { Intensity = nome == "Ritmo" and 0 or 0.055 }):Play()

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
