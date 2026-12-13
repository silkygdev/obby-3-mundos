-- Loja (Script em ServerScriptService)
-- Constrói a barraca no hub, atrás da praça, e atende as compras. O menu fica
-- no LojaCliente. Aqui o preço, o saldo e o estoque são sempre conferidos.

local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Construtor = require(script.Parent:WaitForChild("Construtor"))
local Poderes = require(script.Parent:WaitForChild("Poderes"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))
local Regras = require(script.Parent:WaitForChild("RegrasSabotagem"))

-- BARRACA ----------------------------------------------------------------------
local MADEIRA = Color3.fromRGB(134, 84, 56)
local MADEIRA_CLARA = Color3.fromRGB(196, 140, 92)
local PEDRA = Color3.fromRGB(45, 62, 83)
local OURO = Color3.fromRGB(243, 183, 84)
local CREME = Color3.fromRGB(255, 247, 209)
local ROXO = Color3.fromRGB(128, 72, 214)

local barraca = Instance.new("Model")
barraca.Name = "Loja"
barraca.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

-- Do lado oposto aos portais. O +Z da barraca aponta para a praça.
local base = CFrame.new(Config.Hub.Origem) * CFrame.Angles(0, math.rad(180), 0) * CFrame.new(0, 0, -27)

local function peca(nome, x, y, z, tamanho, cor, material)
	return Construtor.criarPeca(barraca, {
		Name = nome,
		Size = tamanho,
		CFrame = base * CFrame.new(x, y, z),
		Color = cor,
		Material = material,
	})
end

local function enfeite(nome, cframe, tamanho, cor, material, forma)
	return Construtor.criarEnfeite(barraca, {
		Name = nome,
		Shape = forma or Enum.PartType.Block,
		Size = tamanho,
		CFrame = base * cframe,
		Color = cor,
		Material = material,
	})
end

peca("Piso", 0, 0.2, 0, Vector3.new(18, 0.4, 11), MADEIRA_CLARA, Enum.Material.WoodPlanks)
peca("Balcao", 0, 1.8, 3, Vector3.new(14, 2.8, 2.2), MADEIRA, Enum.Material.WoodPlanks)
local tampo = peca("Tampo", 0, 3.4, 3, Vector3.new(14.8, 0.4, 2.8), MADEIRA_CLARA, Enum.Material.Wood)
peca("Fundo", 0, 4.8, -4.5, Vector3.new(15.6, 8.8, 0.6), PEDRA, Enum.Material.Slate)
for _, lado in ipairs({ -1, 1 }) do
	peca("Poste", lado * 7.9, 4.6, 4.2, Vector3.new(0.8, 8.4, 0.8), MADEIRA, Enum.Material.Wood)
	peca("Poste", lado * 7.9, 5.2, -4.5, Vector3.new(0.8, 9.6, 0.8), MADEIRA, Enum.Material.Wood)
end

-- Prateleiras com um frasco da cor de cada power-up.
local itens = Config.Loja.Itens
local porPrateleira = math.ceil(#itens / 2)
for i, item in ipairs(itens) do
	local andar = i <= porPrateleira and 0 or 1
	local coluna = (i - 1) % porPrateleira
	local x = porPrateleira > 1 and -5 + 10 * coluna / (porPrateleira - 1) or 0
	local y = 4.9 + andar * 2.3
	enfeite("Frasco", CFrame.new(x, y + 0.65, -3.5), Vector3.one * 1.1, item.Cor, Enum.Material.Neon, Enum.PartType.Ball)
	enfeite("Rolha", CFrame.new(x, y + 1.3, -3.5), Vector3.new(0.4, 0.4, 0.4), MADEIRA_CLARA, Enum.Material.Wood)
end
for andar = 0, 1 do
	enfeite("Prateleira", CFrame.new(0, 4.8 + andar * 2.3, -3.5), Vector3.new(13, 0.25, 1.5), MADEIRA, Enum.Material.Wood)
end

-- Toldo listrado, inclinado para a frente.
local inclinado = CFrame.new(0, 9.6, 0.3) * CFrame.Angles(math.rad(11), 0, 0)
for i = 1, 8 do
	local x = (i - 4.5) * 2.25
	local cor = i % 2 == 0 and CREME or ROXO
	enfeite("Toldo", inclinado * CFrame.new(x, 0, 0), Vector3.new(2.25, 0.3, 12), cor, Enum.Material.Fabric)
	enfeite("Franja", inclinado * CFrame.new(x, -0.5, 6), Vector3.new(2.25, 1.1, 0.2), cor, Enum.Material.Fabric)
end

-- Letreiro. A face Back é a que olha para a praça.
enfeite("Moldura", CFrame.new(0, 11.9, 2.6), Vector3.new(14.6, 3.2, 0.5), OURO, Enum.Material.Metal)
local letreiro = enfeite("Letreiro", CFrame.new(0, 11.9, 2.75), Vector3.new(14, 2.6, 0.5), PEDRA, Enum.Material.SmoothPlastic)
local tela = Instance.new("SurfaceGui")
tela.Face = Enum.NormalId.Back
tela.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
tela.PixelsPerStud = 40
tela.LightInfluence = 0
tela.Parent = letreiro
local rotulo = Instance.new("TextLabel")
rotulo.Size = UDim2.fromScale(0.94, 0.76)
rotulo.Position = UDim2.fromScale(0.03, 0.12)
rotulo.BackgroundTransparency = 1
rotulo.Font = Enum.Font.GothamBold
rotulo.TextScaled = true
rotulo.TextColor3 = CREME
rotulo.Text = "LOJA DE POWER-UPS"
rotulo.Parent = tela

local luz = Instance.new("PointLight")
luz.Color = Color3.fromRGB(255, 214, 150)
luz.Range = 18
luz.Brightness = 1.4
luz.Parent = tampo

-- Vitrine: o LojaCliente pinta cada esfera com a cor da oferta da vez.
local vitrines = Config.Loja.OfertasPorVez
for i = 1, vitrines do
	local x = vitrines > 1 and -5 + 10 * (i - 1) / (vitrines - 1) or 0
	enfeite("Pedestal", CFrame.new(x, 3.8, 3), Vector3.new(1.5, 0.4, 1.5), OURO, Enum.Material.Metal)
	enfeite("Oferta_" .. i, CFrame.new(x, 5, 3), Vector3.one * 1.4, CREME, Enum.Material.Neon, Enum.PartType.Ball)
end

-- Clique em qualquer lugar da barraca, ou a tecla E (toque, no celular).
Construtor.criarPeca(barraca, {
	Name = "AreaClique",
	Size = Vector3.new(18, 13, 11),
	CFrame = base * CFrame.new(0, 6.5, 0.5),
	Transparency = 1,
	CanCollide = false,
	CanTouch = false,
})
local clique = Instance.new("ClickDetector")
clique.Name = "Clique"
clique.MaxActivationDistance = 45
clique.Parent = barraca

local convite = Instance.new("ProximityPrompt")
convite.Name = "Convite"
convite.ActionText = "Abrir loja"
convite.ObjectText = "Power-ups"
convite.MaxActivationDistance = 12
convite.RequiresLineOfSight = false
convite.Parent = tampo

-- Entra no hub já completa, para o cliente nunca ver a barraca pela metade.
barraca.Parent = workspace:WaitForChild("Hub")

-- COMPRA E USO -----------------------------------------------------------------
local function criarRemoto(nome, atender)
	local remoto = Instance.new("RemoteFunction")
	remoto.Name = nome
	remoto.OnServerInvoke = atender
	remoto.Parent = ReplicatedStorage
end

criarRemoto("ComprarPoder", function(player, id, precoVisto)
	if type(id) ~= "string" or not Catalogo.item(id) then
		return false, "Esse power-up não existe."
	elseif Catalogo.item(id).Tipo == "Fixo" then
		return false, "Este é comprado com Robux."
	elseif Progresso.mundoAtual(player) then
		return false, "Volte ao hub para comprar."
	end
	local preco = Catalogo.preco(id)
	-- As ofertas podem trocar com o menu aberto: nunca cobra outro valor.
	if preco ~= precoVisto then
		return false, "As ofertas mudaram. Confira o preço novo."
	end
	return Progresso.comprar(player, id, preco)
end)

criarRemoto("UsarPoder", function(player, id)
	if type(id) ~= "string" then
		return false, "Esse power-up não existe."
	end
	return Poderes.usar(player, id)
end)

-- ROBUX ------------------------------------------------------------------------
local robux = Config.Loja.Robux
local MOEDAS_POR_USO = 40 -- usos que não cabem no estoque (máximo 9) viram moedas

local rotacao = {} -- [id] = item, para a entrega da compra
for _, item in ipairs(Catalogo.doTipo("Rotacao")) do
	rotacao[item.Id] = item
end

-- Os dois produtos servem para qualquer item da vitrine: antes de abrir a
-- compra, guarda qual item o jogador escolheu.
local pedidos = {} -- [player] = { id, usos }
Players.PlayerRemoving:Connect(function(player)
	pedidos[player] = nil
end)

criarRemoto("PedirCompraRobux", function(player, id, usos)
	local item = type(id) == "string" and Catalogo.item(id)
	if not item then
		return false, "Esse power-up não existe."
	elseif item.Tipo == "Fixo" then
		local numero = robux.Passes[id] or 0
		if numero == 0 then
			return false, "Ainda não está à venda por Robux."
		elseif Poderes.temPasse(player, id) then
			return false, "Você já tem este power-up."
		end
		MarketplaceService:PromptGamePassPurchase(player, numero)
		return true
	elseif item.Tipo ~= "Rotacao" then
		return false, "Este é comprado com moedas."
	elseif usos ~= 1 and usos ~= 3 then
		return false, "Escolha 1 ou 3 usos."
	elseif not Catalogo.aVenda(id) then
		return false, "Este item saiu da vitrine."
	end
	local produto = usos == 1 and robux.Produtos.Um or robux.Produtos.Tres
	if produto == 0 then
		return false, "Ainda não está à venda por Robux."
	end
	pedidos[player] = { id = id, usos = usos }
	MarketplaceService:PromptProductPurchase(player, produto)
	return true
end)

-- Guarda cada compra entregue, para o mesmo recibo nunca entregar duas vezes.
local temRecibos, recibos = pcall(function()
	return DataStoreService:GetDataStore("Obby3Mundos_recibos")
end)

MarketplaceService.ProcessReceipt = function(recibo)
	local usos = (recibo.ProductId == robux.Produtos.Um and 1) or (recibo.ProductId == robux.Produtos.Tres and 3) or nil
	local player = Players:GetPlayerByUserId(recibo.PlayerId)
	if not usos or not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- Save ainda carregando (o Roblox reenvia o recibo assim que o jogador
	-- entra) ou sem DataStore: espera, para não entregar só na memória.
	if Regras.respostaDoRecibo(Progresso.estadoDoSave(player)) ~= "entregar" then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local chave = "recibo_" .. recibo.PurchaseId
	if temRecibos then
		local ok, jaEntregue = pcall(function()
			return recibos:GetAsync(chave)
		end)
		if not ok then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		elseif jaEntregue then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
	end

	local pedido = pedidos[player]
	pedidos[player] = nil
	local escolhido = pedido and pedido.usos == usos and pedido.id or nil
	local tipo, a, b = Regras.entregaDeCompra(escolhido, usos, rotacao)
	if tipo == "item" then
		local entrou = Progresso.darItem(player, a, b)
		if entrou < b then
			Progresso.darMoedas(player, (b - entrou) * MOEDAS_POR_USO)
		end
		Progresso.avisar(player, "Comprou", Catalogo.item(a).Nome, entrou)
	else
		Progresso.darMoedas(player, a)
		Progresso.avisar(player, "CompraEmMoedas", a)
	end
	Progresso.salvar(player)

	if temRecibos then
		pcall(function()
			recibos:SetAsync(chave, true)
		end)
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
