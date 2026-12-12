-- AmbienteCliente (LocalScript em StarterPlayerScripts)
-- HUD, mensagens e o clima (luz, cor do ar, música) de cada lugar.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local player = Players.LocalPlayer

-- HUD --------------------------------------------------------------------------
local tela = Instance.new("ScreenGui")
tela.Name = "ObbyHud"
tela.ResetOnSpawn = false
tela.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
tela.Parent = player:WaitForChild("PlayerGui")

local function criarTexto(classe, posicaoY, tamanhoY, maximo)
	local rotulo = Instance.new(classe)
	rotulo.AnchorPoint = Vector2.new(0.5, 0)
	rotulo.Position = UDim2.fromScale(0.5, posicaoY)
	rotulo.Size = UDim2.fromScale(0.6, tamanhoY)
	rotulo.BackgroundTransparency = 1
	rotulo.Font = Enum.Font.GothamBold
	rotulo.TextScaled = true
	rotulo.TextColor3 = Color3.new(1, 1, 1)
	rotulo.TextStrokeTransparency = 0.4
	rotulo.Text = ""
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = maximo
	limite.Parent = rotulo
	rotulo.Parent = tela
	return rotulo
end

local function painel(rotulo, larguraMaxima)
	rotulo.BackgroundColor3 = Color3.fromRGB(19, 32, 50)
	rotulo.BackgroundTransparency = 0.14
	rotulo.TextStrokeTransparency = 1
	rotulo.TextWrapped = true
	local limite = Instance.new("UISizeConstraint")
	limite.MaxSize = Vector2.new(larguraMaxima, 54)
	limite.Parent = rotulo
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 14)
	canto.Parent = rotulo
	local margem = Instance.new("UIPadding")
	margem.PaddingLeft = UDim.new(0, 12)
	margem.PaddingRight = UDim.new(0, 12)
	margem.PaddingTop = UDim.new(0, 5)
	margem.PaddingBottom = UDim.new(0, 5)
	margem.Parent = rotulo
end

local titulo = criarTexto("TextLabel", 0, 0, 21)
painel(titulo, 240)
local dica = criarTexto("TextLabel", 0, 0, 16)
dica.AnchorPoint = Vector2.new(0.5, 1)
dica.Position = UDim2.new(0.5, 0, 1, -16)
dica.Size = UDim2.new(0.54, 0, 0, 48)
painel(dica, 560)
local alerta = criarTexto("TextLabel", 0.17, 0.06, 32)
alerta.TextColor3 = Color3.fromRGB(255, 220, 110)
local mensagem = criarTexto("TextLabel", 0.3, 0.09, 48)
mensagem.TextTransparency = 1
mensagem.TextStrokeTransparency = 1

local botaoHub = criarTexto("TextButton", 0, 0, 16)
botaoHub.AnchorPoint = Vector2.new(1, 0)
botaoHub.Position = UDim2.new(1, -14, 0, 14)
botaoHub.Size = UDim2.new(0.22, 0, 0, 42)
botaoHub.Text = "Voltar ao hub"
painel(botaoHub, 148)

local function ajustarTitulo()
	-- Reserva a esquerda da barra superior para os controles do Roblox.
	local estreita = tela.AbsoluteSize.X < 560
	titulo.Position = UDim2.new(0.5, 0, 0, estreita and 64 or 14)
	titulo.Size = UDim2.new(estreita and 0.62 or 0.36, 0, 0, 42)
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustarTitulo)
ajustarTitulo()

local function atualizarHud()
	local mundo = player:GetAttribute("Mundo")
	local info = mundo and Config.Mundos[mundo]
	botaoHub.Visible = info ~= nil
	if info then
		local feito = player:GetAttribute("Checkpoint") or 0
		local total = player:GetAttribute("TotalCheckpoints") or 0
		titulo.Text = string.format("%s  %d/%d", info.Nome, feito, total)
		titulo.TextColor3 = info.Cor
		dica.Text = player:GetAttribute("Dica") or ""
	else
		titulo.Text = "Obby 3 Mundos"
		titulo.TextColor3 = Color3.new(1, 1, 1)
		dica.Text = "Entre em um portal para começar."
	end
end

for _, nome in ipairs({ "Mundo", "Checkpoint", "TotalCheckpoints", "Dica" }) do
	player:GetAttributeChangedSignal(nome):Connect(atualizarHud)
end
player:GetAttributeChangedSignal("Alerta"):Connect(function()
	alerta.Text = player:GetAttribute("Alerta") or ""
end)
atualizarHud()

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

task.spawn(function()
	local voltarHub = ReplicatedStorage:WaitForChild("VoltarHub")
	botaoHub.Activated:Connect(function()
		voltarHub:FireServer()
	end)
end)

task.spawn(function()
	local aviso = ReplicatedStorage:WaitForChild("Aviso")
	local anterior
	aviso.OnClientEvent:Connect(function(texto)
		if anterior then
			anterior:Cancel()
		end
		mensagem.Text = texto
		mensagem.TextTransparency = 0
		mensagem.TextStrokeTransparency = 0.4
		local info = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.2)
		anterior = TweenService:Create(mensagem, info, { TextTransparency = 1, TextStrokeTransparency = 1 })
		anterior:Play()
	end)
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
