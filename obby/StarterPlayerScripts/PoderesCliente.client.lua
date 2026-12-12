-- PoderesCliente (LocalScript em StarterPlayerScripts)
-- A barra de power-ups, que aparece dentro dos mundos, e os efeitos que mexem
-- com o movimento. O Passo Firme fica no FisicaCliente, junto do gelo e do
-- vento. Escudo, moedas em dobro e pular trecho são do servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Interface = require(ReplicatedStorage:WaitForChild("Interface"))

local player = Players.LocalPlayer
local Tema, novo, canto = Interface.Tema, Interface.novo, Interface.canto
local contorno, texto = Interface.contorno, Interface.texto

local TECLAS = {
	Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
	Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine,
}

-- BARRA ------------------------------------------------------------------------
local tela = novo("ScreenGui", {
	Name = "ObbyPoderes",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	Enabled = false,
})

local coluna = novo("Frame", {
	Name = "Coluna",
	AnchorPoint = Vector2.new(0.5, 1),
	Size = UDim2.new(1, -24, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Parent = tela,
}, {
	novo("UISizeConstraint", { MaxSize = Vector2.new(520, math.huge) }),
	novo("UIListLayout", {
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

local recado = texto("Recado", 18, true, {
	LayoutOrder = 1,
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Tema.Painel,
	BackgroundTransparency = 0.12,
	Visible = false,
	Parent = coluna,
})
canto(8).Parent = recado
novo("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = recado })

local barra = novo("Frame", {
	Name = "Barra",
	LayoutOrder = 2,
	Size = UDim2.fromScale(1, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Parent = coluna,
}, {
	novo("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Wraps = true,
	}),
})

local recadoAtual = 0
local function dizer(frase)
	recadoAtual += 1
	local este = recadoAtual
	recado.Text = frase
	recado.Visible = true
	task.delay(2.2, function()
		if este == recadoAtual then
			recado.Visible = false
		end
	end)
end

local usarPoder = nil
task.spawn(function()
	usarPoder = ReplicatedStorage:WaitForChild("UsarPoder")
end)

local usando = false
local function usar(item)
	if usando or not usarPoder or not player:GetAttribute("Mundo") then
		return
	end
	usando = true
	local chegou, deuCerto, motivo = pcall(function()
		return usarPoder:InvokeServer(item.Id)
	end)
	usando = false
	if not chegou then
		dizer("Sem resposta do servidor. Tente de novo.")
	elseif deuCerto then
		dizer(item.Nome .. "!")
	else
		dizer(motivo)
	end
end

local botoes = {} -- [posição] = { Item, Botao, Quantos, Tempo, Contorno, Tecla }
for i, item in ipairs(Config.Loja.Itens) do
	local quantos = texto("Quantos", 14, true, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -5, 0, 2),
		Size = UDim2.fromOffset(24, 16),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local tecla = texto("Tecla", 13, true, {
		Position = UDim2.fromOffset(5, 2),
		Size = UDim2.fromOffset(16, 16),
		TextColor3 = Tema.TextoSuave,
		Text = tostring(i),
	})
	local tempo = texto("Tempo", 14, true, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 16),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local borda = contorno(item.Cor, 2)
	local botao = novo("TextButton", {
		Name = "Poder_" .. item.Id,
		LayoutOrder = i,
		Size = UDim2.fromOffset(56, 60),
		BackgroundColor3 = Tema.Painel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Text = "",
		Visible = false,
		Parent = barra,
	}, {
		canto(12),
		borda,
		novo("TextLabel", {
			Name = "Icone",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(34, 30),
			BackgroundTransparency = 1,
			FontFace = Tema.Fonte,
			TextColor3 = Tema.Texto,
			TextSize = 24,
			Text = item.Icone,
		}),
		quantos,
		tecla,
		tempo,
	})
	botao.Activated:Connect(function()
		usar(item)
	end)
	botoes[i] = { Item = item, Botao = botao, Quantos = quantos, Tempo = tempo, Contorno = borda, Tecla = tecla }
end

local function atualizarBarra()
	tela.Enabled = player:GetAttribute("Mundo") ~= nil
	if not tela.Enabled then
		return
	end
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	for _, b in ipairs(botoes) do
		local tem = player:GetAttribute("Item_" .. b.Item.Id) or 0
		local restante = Catalogo.restante(player, b.Item.Id)
		b.Botao.Visible = tem > 0 or restante > 0
		b.Quantos.Text = "x" .. tem
		b.Tecla.Visible = teclado
		b.Contorno.Transparency = restante > 0 and 0 or 0.7
		if restante <= 0 then
			b.Tempo.Text = ""
		elseif b.Item.Duracao then
			b.Tempo.Text = math.ceil(restante) .. "s"
		else
			b.Tempo.Text = "Ligado"
		end
	end
end

-- Em tela em pé, sobe a barra para não cobrir o analógico e o pulo do celular.
local function aplicarComposicao()
	local tamanho = tela.AbsoluteSize
	coluna.Position = UDim2.new(0.5, 0, 1, tamanho.X < tamanho.Y and -190 or -12)
end
tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(aplicarComposicao)
aplicarComposicao()

UserInputService.InputBegan:Connect(function(entrada, jaUsada)
	if jaUsada then
		return -- por exemplo, digitando no chat
	end
	local posicao = table.find(TECLAS, entrada.KeyCode)
	local b = posicao and botoes[posicao]
	if b and b.Botao.Visible then
		usar(b.Item)
	end
end)

player.AttributeChanged:Connect(function(nome)
	if nome == "Mundo" or string.sub(nome, 1, 5) == "Item_" or string.sub(nome, 1, 7) == "Efeito_" then
		atualizarBarra()
	end
end)
tela.Parent = player:WaitForChild("PlayerGui")

-- EFEITOS ----------------------------------------------------------------------
local humanoide, raiz = nil, nil
local original = nil -- velocidade e pulo do personagem, antes dos power-ups
local velocidadeLigada, puloLigado = false, false
local pulouNoAr, seguravaPulo = false, false

local preparado = nil

local function prepararPersonagem(personagem)
	-- Uma vez por personagem: na segunda, o "original" já viria alterado.
	if personagem == preparado then
		return
	end
	preparado = personagem
	humanoide, raiz = nil, nil
	local novoHumanoide = personagem:WaitForChild("Humanoid", 10)
	local novaRaiz = personagem:WaitForChild("HumanoidRootPart", 10)
	-- Se o jogador renasceu durante a espera, este personagem já é velho.
	if not novoHumanoide or not novaRaiz or personagem ~= player.Character then
		return
	end
	original = {
		Velocidade = novoHumanoide.WalkSpeed,
		Forca = novoHumanoide.JumpPower,
		Altura = novoHumanoide.JumpHeight,
	}
	velocidadeLigada, puloLigado = false, false
	pulouNoAr, seguravaPulo = false, false
	humanoide, raiz = novoHumanoide, novaRaiz
end

RunService.PreSimulation:Connect(function()
	if not humanoide or humanoide.Health <= 0 then
		return
	end

	local rapido = Catalogo.ativo(player, "Velocidade")
	if rapido ~= velocidadeLigada then
		velocidadeLigada = rapido
		humanoide.WalkSpeed = original.Velocidade * (rapido and Catalogo.item("Velocidade").Forca or 1)
	end

	local alto = Catalogo.ativo(player, "SuperPulo")
	if alto ~= puloLigado then
		puloLigado = alto
		-- O Roblox usa a altura ou a força, conforme o jogo. A altura cresce
		-- com o quadrado da força, daí a raiz.
		local vezes = alto and Catalogo.item("SuperPulo").Forca or 1
		humanoide.JumpHeight = original.Altura * vezes
		humanoide.JumpPower = original.Forca * math.sqrt(vezes)
	end

	if humanoide.Jump and Catalogo.ativo(player, "QuedaLenta") then
		local v = raiz.AssemblyLinearVelocity
		local limite = -Catalogo.item("QuedaLenta").Forca
		if v.Y < limite then
			raiz.AssemblyLinearVelocity = Vector3.new(v.X, limite, v.Z)
		end
	end
end)

-- Logo depois dos controles padrão, que escrevem Humanoid.Jump a cada quadro.
-- Só vale apertar de novo: continuar segurando o primeiro pulo não conta.
RunService:BindToRenderStep("ObbyPuloDuplo", Enum.RenderPriority.Input.Value + 11, function()
	if not humanoide or humanoide.Health <= 0 then
		return
	end
	local segura = humanoide.Jump
	local apertou = segura and not seguravaPulo
	seguravaPulo = segura
	if humanoide.FloorMaterial ~= Enum.Material.Air then
		pulouNoAr = false
	elseif apertou and not pulouNoAr and Catalogo.ativo(player, "PuloDuplo") then
		pulouNoAr = true
		humanoide:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

player.CharacterAdded:Connect(prepararPersonagem)
if player.Character then
	task.spawn(prepararPersonagem, player.Character)
end

while true do
	atualizarBarra()
	task.wait(0.25)
end
