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

local titulo = criarTexto("TextLabel", 0.02, 0.05, 28)
local dica = criarTexto("TextLabel", 0.075, 0.045, 20)
local alerta = criarTexto("TextLabel", 0.15, 0.06, 32)
alerta.TextColor3 = Color3.fromRGB(255, 220, 110)
local mensagem = criarTexto("TextLabel", 0.3, 0.09, 48)
mensagem.TextTransparency = 1
mensagem.TextStrokeTransparency = 1

local botaoHub = criarTexto("TextButton", 0.92, 0.055, 20)
botaoHub.AnchorPoint = Vector2.new(0, 0)
botaoHub.Position = UDim2.fromScale(0.02, 0.92)
botaoHub.Size = UDim2.fromScale(0.16, 0.055)
botaoHub.BackgroundTransparency = 0.3
botaoHub.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
botaoHub.Text = "Voltar ao hub"
local canto = Instance.new("UICorner")
canto.Parent = botaoHub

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
