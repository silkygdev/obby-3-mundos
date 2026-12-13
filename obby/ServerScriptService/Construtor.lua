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

-- Um pedaço grande de um mundo que carrega por partes: chega inteiro ao
-- aparelho do jogador quando ele está perto e sai da memória quando fica longe.
-- Usado pelos marcos da Escalada, que juntos têm 1 km de altura.
function Construtor.criarBloco(pasta, nome)
	local modelo = Instance.new("Model")
	modelo.Name = nome
	modelo.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	modelo.Parent = pasta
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

-- Mundos que seguem em -Z: cada peça recebe o atributo Trecho,
-- o índice do último checkpoint antes dela. A sabotagem usa isso para saber
-- em que trecho o jogador caiu. pontos = { [indice] = Part do checkpoint }.
function Construtor.marcarTrechosPorZ(mundo, pontos)
	for _, peca in ipairs(mundo:GetDescendants()) do
		if peca:IsA("BasePart") then
			local trecho = 0
			for indice, ponto in pairs(pontos) do
				if indice > trecho and peca.Position.Z <= ponto.Position.Z + 0.01 then
					trecho = indice
				end
			end
			peca:SetAttribute("Trecho", trecho)
		end
	end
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
	placa.Size = UDim2.fromScale(10, 1.95)
	placa.StudsOffsetWorldSpace = Vector3.new(0, altura, 0)
	placa.StudsOffset = Vector3.new(0, 0, 2.2)
	-- No hub, os arcos laterais podem cortar o texto quando vistos de lado.
	placa.AlwaysOnTop = peca:GetAttribute("Destino") ~= "Hub"
	placa.MaxDistance = 95
	placa.LightInfluence = 0

	local rotulo = Instance.new("TextLabel")
	rotulo.Size = UDim2.fromScale(1, 1)
	rotulo.BackgroundTransparency = 0.08
	rotulo.BackgroundColor3 = Color3.fromRGB(25, 42, 62)
	rotulo.Font = Enum.Font.GothamBold
	rotulo.TextScaled = true
	rotulo.TextColor3 = Color3.new(1, 1, 1)
	rotulo.Text = texto
	rotulo.Parent = placa
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0.28, 0)
	canto.Parent = rotulo
	local margem = Instance.new("UIPadding")
	margem.PaddingTop = UDim.new(0.1, 0)
	margem.PaddingBottom = UDim.new(0.1, 0)
	margem.PaddingLeft = UDim.new(0.06, 0)
	margem.PaddingRight = UDim.new(0.06, 0)
	margem.Parent = rotulo

	placa.Parent = peca
end

local pedra = Color3.fromRGB(45, 62, 83)
local ouro = Color3.fromRGB(243, 183, 84)
local marfim = Color3.fromRGB(255, 247, 209)

-- Acabamentos acompanham a orientação da peça, inclusive na espiral.
local function detalhe(base, nome, localCF, tamanho, cor, material)
	return Construtor.criarEnfeite(base, {
		Name = nome,
		CFrame = base.CFrame * localCF,
		Size = tamanho,
		Color = cor,
		Material = material,
		CastShadow = false,
	})
end

-- O jogador renasce olhando para a frente (-Z) do checkpoint.
function Construtor.criarCheckpoint(pai, cframe, tamanho, mundo, indice, dica)
	local peca = Construtor.criarPeca(pai, {
		Name = "Checkpoint_" .. indice,
		Size = tamanho,
		CFrame = cframe,
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(51, 222, 151),
	}, "Checkpoint")
	local topo = tamanho.Y / 2
	detalhe(peca, "Base", CFrame.new(0, -topo - 0.65, 0),
		Vector3.new(tamanho.X - 0.65, 1.3, tamanho.Z - 0.65), pedra, Enum.Material.Slate)
	detalhe(peca, "Piso", CFrame.new(0, topo, 0),
		Vector3.new(tamanho.X - 0.95, 0.08, tamanho.Z - 0.95), Color3.fromRGB(33, 137, 113), Enum.Material.SmoothPlastic)
	for _, lado in ipairs({ -1, 1 }) do
		local seta = CFrame.new(lado * 0.85, topo + 0.06, 0) * CFrame.Angles(0, -lado * 0.62, 0)
		detalhe(peca, "Direcao", seta, Vector3.new(2.5, 0.06, 0.6), marfim, Enum.Material.Neon)
	end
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
		Color = cor:Lerp(Color3.fromRGB(22, 34, 87), 0.22),
		Transparency = 0.48,
		CanCollide = false,
	}, "Portal")
	portal:SetAttribute("Destino", destino)
	for _, lado in ipairs({ -1, 1 }) do
		Construtor.criarPeca(pai, {
			Name = "Coluna",
			Size = Vector3.new(1, 11, 2),
			CFrame = cframe * CFrame.new(lado * 4.5, 0.5, 0),
			Material = Enum.Material.Slate,
			Color = pedra,
		})
		local eixo = CFrame.new(lado * 4.5, 0, 0)
		detalhe(portal, "Pedestal", eixo * CFrame.new(0, -4.2, 0), Vector3.new(2, 1.6, 3), pedra, Enum.Material.Slate)
		for _, y in ipairs({ -3.35, 4.55 }) do
			detalhe(portal, "Friso", eixo * CFrame.new(0, y, 0), Vector3.new(1.65, 0.28, 2.55), ouro, Enum.Material.Metal)
		end
		detalhe(portal, "Filete", eixo * CFrame.new(0, 0.55, 1), Vector3.new(0.19, 7, 0.12), cor, Enum.Material.Neon)
		local canto = CFrame.new(lado * 3.32, 4.17, 0) * CFrame.Angles(0, 0, lado * math.pi / 4)
		detalhe(portal, "Arco", canto, Vector3.new(0.65, 3.4, 1.8), pedra, Enum.Material.Slate)
	end
	detalhe(portal, "Verga", CFrame.new(0, 5.5, 0), Vector3.new(11.8, 1.15, 2.7), pedra, Enum.Material.Slate)
	detalhe(portal, "Coroa", CFrame.new(0, 6.12, 0), Vector3.new(12.1, 0.22, 2.9), ouro, Enum.Material.Metal)
	local joia = CFrame.new(0, 5.6, 1.5) * CFrame.Angles(0, 0, math.pi / 4)
	detalhe(portal, "Engaste", joia, Vector3.new(2, 2, 0.5), ouro, Enum.Material.Metal)
	detalhe(portal, "Gema", joia * CFrame.new(0, 0, 0.3), Vector3.new(1.45, 1.45, 0.35), cor, Enum.Material.Neon)

	local luz = Instance.new("PointLight")
	luz.Color = cor
	luz.Range = 13
	luz.Brightness = 1.5
	luz.Parent = portal
	Construtor.criarPlaca(portal, texto, 3.25)
	return portal
end

return Construtor
