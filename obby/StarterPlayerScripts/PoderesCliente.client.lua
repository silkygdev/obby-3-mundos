-- PoderesCliente (LocalScript em StarterPlayerScripts)
-- A barra de power-ups, que aparece dentro dos mundos, e os efeitos de
-- sabotagem no próprio personagem. Quem decide se o golpe pegou é o servidor
-- (Poderes); aqui só se aplica o que ele mandou pelo evento Sabotado.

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
		dizer(motivo or (item.Nome .. "!"))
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

-- Fixos aparecem para quem tem o passe; os outros, para quem tem usos.
local visiveis = {} -- botões na ordem da barra, para as teclas 1 a 9
local function atualizarBarra()
	tela.Enabled = player:GetAttribute("Mundo") ~= nil
	if not tela.Enabled then
		return
	end
	local teclado = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	table.clear(visiveis)
	for _, b in ipairs(botoes) do
		local item = b.Item
		local tem = player:GetAttribute("Item_" .. item.Id) or 0
		local fixo = item.Tipo == "Fixo"
		b.Botao.Visible = (fixo and player:GetAttribute("Passe_" .. item.Id) == true) or (not fixo and tem > 0)
		if b.Botao.Visible then
			table.insert(visiveis, b)
		end
		b.Tecla.Text = tostring(#visiveis)
		b.Tecla.Visible = teclado and #visiveis <= #TECLAS
		b.Quantos.Text = fixo and "" or ("x" .. tem)
		local espera = fixo and Catalogo.faltam(player, "Espera_" .. item.Id) or 0
		local ligado = (item.Id == "Aura" and Catalogo.faltam(player, "AuraAte") > 0)
			or (item.Id == "Escudo" and player:GetAttribute("Escudo") == true)
		b.Contorno.Transparency = ligado and 0 or 0.7
		b.Botao.BackgroundTransparency = espera > 0 and 0.45 or 0.12
		if ligado then
			b.Tempo.Text = "Ligado"
		elseif espera > 0 then
			b.Tempo.Text = math.ceil(espera) .. "s"
		else
			b.Tempo.Text = ""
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
	local b = posicao and visiveis[posicao]
	if b and b.Botao.Visible then
		usar(b.Item)
	end
end)

player.AttributeChanged:Connect(function(nome)
	if nome == "Mundo" or nome == "Escudo" or string.sub(nome, 1, 5) == "Item_" or string.sub(nome, 1, 6) == "Passe_" then
		atualizarBarra()
	end
end)
tela.Parent = player:WaitForChild("PlayerGui")

-- EFEITOS ----------------------------------------------------------------------
local humanoide, raiz = nil, nil
local original = nil -- velocidade e pulo do personagem, sem efeitos
local ate = { Congelar = 0, Peso = 0, Inverter = 0 } -- os.clock() do fim
local forcaPeso = 0.6
local aplicado = nil -- "velocidade|pulo" já aplicados, para não repetir

-- Tela vermelha do tomate.
local sujeira = novo("Frame", {
	Name = "Tomate",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.85, 0.85),
	BackgroundColor3 = Color3.fromRGB(200, 30, 25),
	BackgroundTransparency = 1,
	ZIndex = 0,
}, { canto(120) })
local telaSujeira = novo("ScreenGui", {
	Name = "ObbySujeira",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 5,
})
sujeira.Parent = telaSujeira
telaSujeira.Parent = player:WaitForChild("PlayerGui")

local function sujar(duracao)
	sujeira.BackgroundTransparency = 0.05
	local inicio = os.clock()
	task.spawn(function()
		while os.clock() - inicio < duracao do
			-- Fica quase opaca e clareia no último segundo.
			local resta = duracao - (os.clock() - inicio)
			sujeira.BackgroundTransparency = resta > 1 and 0.05 or 1 - resta * 0.95
			task.wait()
		end
		sujeira.BackgroundTransparency = 1
	end)
end

local brilho = nil -- contorno azul enquanto congelado
local preparado = nil
local function prepararPersonagem(personagem)
	-- Uma vez por personagem: na segunda, o "original" já viria alterado.
	if personagem == preparado then
		return
	end
	preparado = personagem
	humanoide, raiz, aplicado = nil, nil, nil
	local novoHumanoide = personagem:WaitForChild("Humanoid", 10)
	local novaRaiz = personagem:WaitForChild("HumanoidRootPart", 10)
	if not novoHumanoide or not novaRaiz or personagem ~= player.Character then
		return
	end
	original = {
		Velocidade = novoHumanoide.WalkSpeed,
		Forca = novoHumanoide.JumpPower,
		Altura = novoHumanoide.JumpHeight,
	}
	for nome in pairs(ate) do
		ate[nome] = 0
	end
	brilho = Instance.new("Highlight")
	brilho.FillColor = Color3.fromRGB(150, 220, 255)
	brilho.OutlineColor = Color3.fromRGB(220, 245, 255)
	brilho.Enabled = false
	brilho.Parent = personagem
	humanoide, raiz = novoHumanoide, novaRaiz
end

-- Velocidade e pulo conforme os efeitos ligados agora.
RunService.PreSimulation:Connect(function()
	if not humanoide or humanoide.Health <= 0 then
		return
	end
	local agora = os.clock()
	local congelado = agora < ate.Congelar
	local pesado = agora < ate.Peso
	local velocidade = congelado and 0 or 1
	local pulo = congelado and 0 or (pesado and forcaPeso or 1)
	local chave = velocidade .. "|" .. pulo
	if chave ~= aplicado then
		aplicado = chave
		humanoide.WalkSpeed = original.Velocidade * velocidade
		-- O Roblox usa a altura ou a força, conforme o jogo. A altura cresce
		-- com o quadrado da força, daí a raiz.
		humanoide.JumpHeight = original.Altura * pulo
		humanoide.JumpPower = original.Forca * math.sqrt(pulo)
		brilho.Enabled = congelado
	end
end)

-- Controles invertidos: logo depois dos controles padrão, anda ao contrário.
RunService:BindToRenderStep("ObbyInverter", Enum.RenderPriority.Input.Value + 12, function()
	if humanoide and humanoide.Health > 0 and os.clock() < ate.Inverter then
		local direcao = humanoide.MoveDirection
		if direcao.Magnitude > 0 then
			humanoide:Move(-direcao, false)
		end
	end
end)

-- O controle do Humanoid freia o corpo na hora. Por isso, durante o
-- empurrão, o personagem fica solto (PlatformStand) e voa de verdade.
local VOO = 0.8 -- segundos soltos depois de tacada, bomba, gancho ou aura
local soltoAte = 0
local function empurrar(impulso, escorrega, duracao)
	if not raiz then
		return
	end
	local fim = os.clock() + (escorrega and (duracao or 1) or VOO)
	soltoAte = math.max(soltoAte, fim)
	humanoide.PlatformStand = true
	raiz.AssemblyLinearVelocity += impulso
	local este = humanoide
	task.delay(soltoAte - os.clock(), function()
		if este == humanoide and os.clock() >= soltoAte - 0.01 then
			este.PlatformStand = false
		end
	end)
end

task.spawn(function()
	local evento = ReplicatedStorage:WaitForChild("Sabotado")
	evento.OnClientEvent:Connect(function(tipo, dados)
		dados = dados or {}
		if not humanoide or humanoide.Health <= 0 then
			return
		end
		dizer(string.format("%s te acertou com %s!", tostring(dados.De), tostring(dados.Item)))
		if dados.Impulso then
			empurrar(dados.Impulso, dados.Escorrega, dados.Duracao)
		end
		local duracao = dados.Duracao or 0
		if tipo == "Congelar" or tipo == "Inverter" then
			ate[tipo] = os.clock() + duracao
		elseif tipo == "Peso" then
			ate.Peso = os.clock() + duracao
			forcaPeso = dados.Forca or 0.6
		elseif tipo == "Tomate" then
			sujar(duracao)
		end
	end)
end)

player.CharacterAdded:Connect(prepararPersonagem)
if player.Character then
	task.spawn(prepararPersonagem, player.Character)
end

while true do
	atualizarBarra()
	task.wait(0.25)
end
