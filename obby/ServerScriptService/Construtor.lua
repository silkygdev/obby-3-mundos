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

function Construtor.criarPlaca(peca, texto, altura)
	local placa = Instance.new("BillboardGui")
	placa.Size = UDim2.fromScale(14, 3)
	placa.StudsOffsetWorldSpace = Vector3.new(0, altura, 0)
	placa.MaxDistance = 150

	local rotulo = Instance.new("TextLabel")
	rotulo.Size = UDim2.fromScale(1, 1)
	rotulo.BackgroundTransparency = 1
	rotulo.Font = Enum.Font.GothamBold
	rotulo.TextScaled = true
	rotulo.TextColor3 = Color3.new(1, 1, 1)
	rotulo.TextStrokeTransparency = 0.3
	rotulo.Text = texto
	rotulo.Parent = placa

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
	Construtor.criarPlaca(portal, texto, 8)
	return portal
end

return Construtor
