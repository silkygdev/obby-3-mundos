-- Construtor (ModuleScript em ServerScriptService)
-- Funções que os três mundos usam para criar peças.

local CollectionService = game:GetService("CollectionService")

local Progresso = require(script.Parent:WaitForChild("Progresso"))

local Construtor = {}

-- Cada mundo é um Model "Persistent": com StreamingEnabled ligado, o mundo
-- chega inteiro ao cliente e ninguém atravessa o chão ao ser teleportado.
function Construtor.criarMundo(nome)
	local modelo = Instance.new("Model")
	modelo.Name = nome
	modelo.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	modelo.Parent = workspace
	return modelo
end

-- props: qualquer propriedade de Part. Anchored já vem ligado.
function Construtor.criarPeca(pai, props, tag)
	local peca = Instance.new("Part")
	peca.Anchored = true
	for nome, valor in pairs(props) do
		peca[nome] = valor
	end
	if tag then
		CollectionService:AddTag(peca, tag)
	end
	peca.Parent = pai
	return peca
end

-- Peça só de enfeite: não colide, não toca, não aparece em raycast.
function Construtor.criarEnfeite(pai, props)
	local peca = Construtor.criarPeca(pai, props)
	peca.CanCollide = false
	peca.CanTouch = false
	peca.CanQuery = false
	return peca
end

-- Placa flutuante com o mesmo visual do HUD. cor é opcional: pinta o contorno.
function Construtor.criarPlaca(peca, texto, altura, cor)
	local placa = Instance.new("BillboardGui")
	placa.Name = "Placa"
	placa.Size = UDim2.fromScale(14, 3) -- em studs: cresce e diminui com a distância
	placa.StudsOffsetWorldSpace = Vector3.new(0, altura, 0)
	placa.MaxDistance = 150
	placa.LightInfluence = 0 -- legível também nos mundos escuros

	local fundo = Instance.new("Frame")
	fundo.Name = "Fundo"
	fundo.Size = UDim2.fromScale(1, 1)
	fundo.BackgroundColor3 = Color3.fromRGB(18, 20, 32)
	fundo.BackgroundTransparency = 0.15
	fundo.BorderSizePixel = 0
	fundo.Parent = placa

	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0.25, 0)
	canto.Parent = fundo

	local contorno = Instance.new("UIStroke")
	contorno.Color = cor or Color3.fromRGB(58, 62, 84)
	contorno.Thickness = 2
	contorno.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	contorno.Parent = fundo

	local rotulo = Instance.new("TextLabel")
	rotulo.Name = "Texto"
	rotulo.AnchorPoint = Vector2.new(0.5, 0.5)
	rotulo.Position = UDim2.fromScale(0.5, 0.5)
	rotulo.Size = UDim2.fromScale(0.9, 0.7)
	rotulo.BackgroundTransparency = 1
	rotulo.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
	rotulo.TextScaled = true
	rotulo.TextColor3 = Color3.new(1, 1, 1)
	rotulo.Text = texto
	rotulo.Parent = fundo

	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = 64
	limite.Parent = rotulo

	placa.Parent = peca
end

-- O jogador renasce olhando para a frente (-Z) do checkpoint.
function Construtor.criarCheckpoint(pai, cframe, tamanho, mundo, indice, dica)
	local peca = Construtor.criarPeca(pai, {
		Name = "Checkpoint_" .. indice,
		Size = tamanho,
		CFrame = cframe,
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(70, 220, 130),
	}, "Checkpoint")
	peca:SetAttribute("Dica", dica)
	Progresso.registrarCheckpoint(peca, mundo, indice)
	return peca
end

-- destino: "Hub" ou a chave de um mundo em Config.Mundos.
function Construtor.criarPortal(pai, cframe, destino, cor, texto)
	local portal = Construtor.criarPeca(pai, {
		Name = "Portal_" .. destino,
		Size = Vector3.new(8, 10, 1),
		CFrame = cframe,
		Material = Enum.Material.Neon,
		Color = cor,
		Transparency = 0.35,
		CanCollide = false,
	}, "Portal")
	portal:SetAttribute("Destino", destino)
	for _, lado in ipairs({ -1, 1 }) do
		Construtor.criarPeca(pai, {
			Name = "Coluna",
			Size = Vector3.new(1, 11, 2),
			CFrame = cframe * CFrame.new(lado * 4.5, 0.5, 0),
			Material = Enum.Material.Slate,
			Color = Color3.fromRGB(60, 60, 70),
		})
	end
	Construtor.criarPlaca(portal, texto, 8, cor)
	return portal
end

return Construtor
