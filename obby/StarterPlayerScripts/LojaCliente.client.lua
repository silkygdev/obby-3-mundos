-- LojaCliente (LocalScript em StarterPlayerScripts)
-- O menu da loja e a vitrine da barraca. Só mostra e pede: quem confere o
-- preço e entrega o power-up é o servidor (Loja).

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Interface = require(ReplicatedStorage:WaitForChild("Interface"))

local player = Players.LocalPlayer
local Tema, novo, canto = Interface.Tema, Interface.novo, Interface.canto
local contorno, texto = Interface.contorno, Interface.texto

local ALTURA_CARTAO = 178
local ALTURA_ROBUX = 46 -- linha extra dos botões de Robux nos itens da rotação
local ESPACO = 10

-- JANELA -----------------------------------------------------------------------
local tela = novo("ScreenGui", {
	Name = "ObbyLoja",
	ResetOnSpawn = false,
	DisplayOrder = 10, -- por cima do HUD
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	Enabled = false,
})

-- Escurece o jogo. Clicar fora da janela também fecha.
local fundo = novo("TextButton", {
	Name = "Fundo",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 400, 1, 400),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	AutoButtonColor = false,
	Selectable = false,
	Modal = true, -- solta o mouse para quem joga em primeira pessoa
	Text = "",
	Parent = tela,
})

local janela = novo("Frame", {
	Name = "Janela",
	Active = true, -- o clique na janela não passa para o fundo
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.94, 0.92),
	BackgroundColor3 = Tema.Painel,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = tela,
}, {
	canto(16),
	contorno(Tema.Atencao, 2),
	novo("UISizeConstraint", { MaxSize = Vector2.new(760, 600) }),
})

texto("Titulo", 24, true, {
	Position = UDim2.fromOffset(18, 10),
	Size = UDim2.new(1, -220, 0, 40),
	TextTruncate = Enum.TextTruncate.AtEnd,
	Text = "Loja de Power-ups",
	Parent = janela,
})

local saldo = texto("Saldo", 18, true, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -66, 0, 10),
	Size = UDim2.fromOffset(140, 40),
	TextColor3 = Tema.Atencao,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = janela,
})

local botaoFechar = novo("TextButton", {
	Name = "Fechar",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 10),
	Size = UDim2.fromOffset(40, 40),
	BackgroundColor3 = Tema.Botao,
	BorderSizePixel = 0,
	FontFace = Tema.FonteForte,
	TextColor3 = Tema.Texto,
	TextSize = 20,
	Text = "X",
	Parent = janela,
}, { canto(10) })

local lista = novo("ScrollingFrame", {
	Name = "Lista",
	Position = UDim2.fromOffset(16, 60),
	Size = UDim2.new(1, -24, 1, -100),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 6,
	Parent = janela,
}, {
	novo("UIListLayout", { Padding = UDim.new(0, ESPACO), SortOrder = Enum.SortOrder.LayoutOrder }),
	novo("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 12), -- espaço da barra de rolagem
	}),
})

local mensagem = texto("Mensagem", 16, true, {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 18, 1, -6),
	Size = UDim2.new(1, -36, 0, 28),
	TextTruncate = Enum.TextTruncate.AtEnd,
	Parent = janela,
})

-- Título de seção e a grade de cartões logo abaixo dele.
local function secao(nome, ordem)
	local titulo = texto("Titulo_" .. nome, 18, true, {
		LayoutOrder = ordem,
		Size = UDim2.new(1, 0, 0, 24),
		Parent = lista,
	})
	local layout = novo("UIGridLayout", {
		CellPadding = UDim2.fromOffset(ESPACO, ESPACO),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local grade = novo("Frame", {
		Name = "Grade_" .. nome,
		LayoutOrder = ordem + 1,
		BackgroundTransparency = 1,
		Parent = lista,
	}, { layout })
	return titulo, grade, layout
end

local tituloFixos, gradeFixos, layoutFixos = secao("Fixos", 1)
local tituloOfertas, gradeOfertas, layoutOfertas = secao("Ofertas", 3)
local tituloSempre, gradeSempre, layoutSempre = secao("Sempre", 5)
tituloFixos.Text = "Fixos: seus para sempre"
tituloOfertas.TextColor3 = Tema.Atencao
tituloSempre.Text = "Sempre à venda"

local robux = Config.Loja.Robux

-- CARTÕES ----------------------------------------------------------------------
local cartoes = {} -- [Id] = { Quadro, Estoque, Selo, Botao, Contorno, Um, Tres }

local function criarCartao(ordem, item)
	local estoque = texto("Estoque", 14, false, {
		Position = UDim2.fromOffset(64, 33),
		Size = UDim2.new(1, -74, 0, 18),
		TextColor3 = Tema.TextoSuave,
	})
	local selo = texto("Selo", 14, true, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 33),
		Size = UDim2.fromOffset(48, 20),
		BackgroundColor3 = Tema.Perigo,
		BackgroundTransparency = 0,
		TextColor3 = Tema.Painel,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	canto(6).Parent = selo
	local botao = novo("TextButton", {
		Name = "Comprar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(1, -20, 0, 40),
		BorderSizePixel = 0,
		FontFace = Tema.FonteForte,
		TextSize = 17,
		RichText = true,
		Text = "",
	}, { canto(10) })
	local borda = contorno(item.Cor, 2)

	-- Itens da rotação também saem por Robux: 1 uso ou 3 usos.
	local um, tres
	if item.Tipo == "Rotacao" then
		local function botaoRobux(nome, x, textoBotao)
			return novo("TextButton", {
				Name = nome,
				AnchorPoint = Vector2.new(x, 1),
				Position = UDim2.new(x, x == 0 and 10 or -10, 1, -56),
				Size = UDim2.new(0.5, -15, 0, 36),
				BackgroundColor3 = Tema.Botao,
				BorderSizePixel = 0,
				FontFace = Tema.FonteForte,
				TextColor3 = Tema.Texto,
				TextSize = 15,
				Text = textoBotao,
			}, { canto(10) })
		end
		um = botaoRobux("Um", 0, robux.PrecoUm .. " R$ · 1 uso")
		tres = botaoRobux("Tres", 1, robux.PrecoTres .. " R$ · 3 usos")
	end

	local quadro = novo("Frame", {
		Name = "Cartao_" .. item.Id,
		LayoutOrder = ordem,
		BackgroundColor3 = Tema.Cartao,
		BorderSizePixel = 0,
	}, {
		canto(12),
		borda,
		novo("TextLabel", {
			Name = "Icone",
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(44, 44),
			BackgroundColor3 = item.Cor,
			BorderSizePixel = 0,
			FontFace = Tema.Fonte,
			TextColor3 = Tema.Painel,
			TextSize = 26,
			Text = item.Icone,
		}, { canto(22) }),
		texto("Nome", 18, true, {
			Position = UDim2.fromOffset(64, 10),
			Size = UDim2.new(1, -74, 0, 22),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = item.Nome,
		}),
		estoque,
		selo,
		texto("Descricao", 15, false, {
			Position = UDim2.fromOffset(10, 62),
			Size = UDim2.new(1, -20, 0, 60),
			TextColor3 = Tema.TextoSuave,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Text = item.Descricao,
		}),
		botao,
	})
	if um then
		um.Parent = quadro
		tres.Parent = quadro
	end
	cartoes[item.Id] = { Quadro = quadro, Estoque = estoque, Selo = selo, Botao = botao, Contorno = borda, Um = um, Tres = tres }
end

for ordem, item in ipairs(Config.Loja.Itens) do
	criarCartao(ordem, item)
end

-- TAMANHO DA TELA --------------------------------------------------------------
local function aplicarComposicao()
	local largura = janela.AbsoluteSize.X
	local colunas = largura >= 680 and 3 or largura >= 440 and 2 or 1
	local function celula(altura)
		return UDim2.new(1 / colunas, -math.ceil(ESPACO * (colunas - 1) / colunas), 0, altura)
	end

	local ofertas = math.min(Config.Loja.OfertasPorVez, #Catalogo.doTipo("Rotacao"))
	for _, grupo in ipairs({
		{ gradeFixos, layoutFixos, #Catalogo.doTipo("Fixo"), ALTURA_CARTAO },
		{ gradeOfertas, layoutOfertas, ofertas, ALTURA_CARTAO + ALTURA_ROBUX },
		{ gradeSempre, layoutSempre, #Catalogo.doTipo("Sempre"), ALTURA_CARTAO },
	}) do
		local linhas = math.ceil(grupo[3] / colunas)
		grupo[2].CellSize = celula(grupo[4])
		grupo[1].Size = UDim2.new(1, 0, 0, linhas * (grupo[4] + ESPACO))
	end
end
janela:GetPropertyChangedSignal("AbsoluteSize"):Connect(aplicarComposicao)

-- PREÇOS -----------------------------------------------------------------------
local precos = {} -- [Id] = preço em moedas que está na tela

local function pintar(botao, pode)
	botao.BackgroundColor3 = pode and Tema.Sucesso or Tema.Botao
	botao.TextColor3 = pode and Tema.Painel or Tema.TextoSuave
end

local function atualizar()
	local moedas = player:GetAttribute("Moedas") or 0
	saldo.Text = moedas .. (moedas == 1 and " moeda" or " moedas")
	local temProdutos = robux.Produtos.Um ~= 0 and robux.Produtos.Tres ~= 0

	for id, cartao in pairs(cartoes) do
		local item = Catalogo.item(id)
		local botao = cartao.Botao
		cartao.Selo.Visible = false

		if item.Tipo == "Fixo" then
			cartao.Quadro.Parent = gradeFixos
			local seu = player:GetAttribute("Passe_" .. id) == true
			local aVenda = (robux.Passes[id] or 0) ~= 0
			cartao.Estoque.Text = seu and "Seu para sempre" or ("Espera de " .. item.Espera .. " s entre usos")
			cartao.Contorno.Transparency = seu and 0 or 0.65
			pintar(botao, not seu and aVenda)
			botao.Text = seu and "Seu" or (aVenda and (item.Robux .. " R$") or "Em breve")
		else
			local preco, desconto = Catalogo.preco(id)
			local tem = player:GetAttribute("Item_" .. id) or 0
			precos[id] = preco
			if item.Tipo == "Rotacao" then
				-- Fora da vitrine, o cartão some até a próxima troca.
				cartao.Quadro.Parent = Catalogo.aVenda(id) and gradeOfertas or nil
				cartao.Um.Visible = temProdutos
				cartao.Tres.Visible = temProdutos
			else
				cartao.Quadro.Parent = gradeSempre
			end
			cartao.Selo.Visible = desconto > 0
			cartao.Selo.Text = "-" .. desconto .. "%"
			cartao.Contorno.Transparency = desconto > 0 and 0 or 0.65
			cartao.Estoque.Text = "Você tem " .. tem

			local cheio = tem >= Config.Loja.MaximoPorItem
			pintar(botao, not cheio and moedas >= preco)
			if cheio then
				botao.Text = "Estoque cheio"
			elseif desconto > 0 then
				botao.Text = string.format("<s>%d</s>  %d moedas", item.Preco, preco)
			else
				botao.Text = preco .. " moedas"
			end
		end
	end
end

-- VITRINE DA BARRACA -----------------------------------------------------------
local barraca = workspace:WaitForChild("Hub"):WaitForChild("Loja")
local etiquetas = {}

for i = 1, math.min(Config.Loja.OfertasPorVez, #Config.Loja.Itens) do
	local esfera = barraca:WaitForChild("Oferta_" .. i)
	local rotulo = texto("Etiqueta", 18, true, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Tema.Painel,
		BackgroundTransparency = 0.1,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	canto(8).Parent = rotulo
	novo("BillboardGui", {
		Name = "Etiqueta",
		Size = UDim2.fromOffset(92, 28),
		StudsOffsetWorldSpace = Vector3.new(0, 1.6, 0),
		MaxDistance = 45,
		LightInfluence = 0,
		Parent = esfera,
	}, { rotulo })
	etiquetas[i] = { Esfera = esfera, Rotulo = rotulo }
end

local function atualizarVitrine()
	for i, oferta in ipairs(Catalogo.ofertas()) do
		etiquetas[i].Esfera.Color = oferta.Item.Cor
		etiquetas[i].Rotulo.Text = oferta.Item.Icone .. " -" .. oferta.Desconto .. "%"
	end
end

-- ABRIR E FECHAR ---------------------------------------------------------------
local function dizer(frase, cor)
	mensagem.Text = frase
	mensagem.TextColor3 = cor
end

local function fechar()
	if not tela.Enabled then
		return
	end
	tela.Enabled = false
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(tela) then
		GuiService.SelectedObject = nil
	end
end

local function abrir()
	if tela.Enabled or player:GetAttribute("Mundo") then
		return
	end
	dizer("Ganhe moedas nos checkpoints e ao terminar cada mundo. No hub ninguém sabota ninguém.", Tema.TextoSuave)
	atualizar()
	lista.CanvasPosition = Vector2.zero
	tela.Enabled = true
	aplicarComposicao()
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = cartoes[Catalogo.ofertas()[1].Item.Id].Botao
	end
end

botaoFechar.Activated:Connect(fechar)
fundo.Activated:Connect(fechar)
UserInputService.InputBegan:Connect(function(entrada)
	if entrada.KeyCode == Enum.KeyCode.ButtonB then
		fechar()
	end
end)
barraca:WaitForChild("Clique").MouseClick:Connect(abrir)
barraca:WaitForChild("Tampo"):WaitForChild("Convite").Triggered:Connect(abrir)

-- COMPRAR ----------------------------------------------------------------------
local comprarPoder = ReplicatedStorage:WaitForChild("ComprarPoder")
local comprando = false

local function comprar(id)
	if comprando then
		return
	end
	comprando = true
	local chegou, deuCerto, frase = pcall(function()
		return comprarPoder:InvokeServer(id, precos[id])
	end)
	comprando = false
	if not chegou then
		dizer("Sem resposta do servidor. Tente de novo.", Tema.Perigo)
	elseif deuCerto then
		dizer(Catalogo.item(id).Nome .. ": " .. frase, Tema.Sucesso)
	else
		dizer(frase, Tema.Perigo)
	end
	atualizar()
end

-- Robux: o servidor abre a janela de compra do Roblox.
local pedirRobux = ReplicatedStorage:WaitForChild("PedirCompraRobux")
local function comprarComRobux(id, usos)
	if comprando then
		return
	end
	comprando = true
	local chegou, deuCerto, frase = pcall(function()
		return pedirRobux:InvokeServer(id, usos)
	end)
	comprando = false
	if not chegou then
		dizer("Sem resposta do servidor. Tente de novo.", Tema.Perigo)
	elseif deuCerto then
		dizer("Confirme a compra na janela do Roblox.", Tema.TextoSuave)
	else
		dizer(frase, Tema.Perigo)
	end
end

for id, cartao in pairs(cartoes) do
	local item = Catalogo.item(id)
	cartao.Botao.Activated:Connect(function()
		if item.Tipo == "Fixo" then
			comprarComRobux(id)
		else
			comprar(id)
		end
	end)
	if cartao.Um then
		cartao.Um.Activated:Connect(function()
			comprarComRobux(id, 1)
		end)
		cartao.Tres.Activated:Connect(function()
			comprarComRobux(id, 3)
		end)
	end
end

player.AttributeChanged:Connect(function(nome)
	if nome == "Mundo" then
		fechar()
	elseif tela.Enabled and (nome == "Moedas" or string.sub(nome, 1, 5) == "Item_" or string.sub(nome, 1, 6) == "Passe_") then
		atualizar()
	end
end)

tela.Parent = player:WaitForChild("PlayerGui")

-- TROCA DAS OFERTAS ------------------------------------------------------------
local rotacaoNaTela = nil
while true do
	local rotacao = Catalogo.rotacao()
	if rotacao ~= rotacaoNaTela then
		rotacaoNaTela = rotacao
		atualizar()
		atualizarVitrine()
	end
	local falta = Catalogo.segundosParaTrocar()
	tituloOfertas.Text = string.format("Ofertas da vez: trocam em %d:%02d:%02d", falta // 3600, falta // 60 % 60, falta % 60)
	task.wait(0.5)
end
