-- HudCliente (LocalScript em StarterPlayerScripts)
-- A interface na tela: nome e progresso do mundo, dica do checkpoint, avisos,
-- vento, batida do Ritmo e o botão de voltar ao hub.
-- Só mostra o estado. Quem decide é o servidor (Progresso), que publica tudo
-- em atributos do jogador.
--
-- Tudo fica num bloco no alto da tela, longe do analógico e do botão de pulo
-- do celular. Durante o jogo, abra PlayerGui > ObbyHud no Explorer para ver
-- as peças com nome.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Metas = require(ReplicatedStorage:WaitForChild("MetasEscalada"))
local player = Players.LocalPlayer

local ORDEM_MUNDOS = { "Fisica", "Ritmo", "Escalada" }

-- TEMA -------------------------------------------------------------------------
-- Mude aqui para trocar a aparência de tudo de uma vez.
local Tema = {
	Painel = Color3.fromRGB(18, 20, 32),
	Transparencia = 0.12, -- do fundo dos painéis: 0 = opaco
	Trilho = Color3.fromRGB(58, 62, 84),
	Botao = Color3.fromRGB(58, 62, 84),
	BotaoHover = Color3.fromRGB(80, 86, 114),
	BotaoPressionado = Color3.fromRGB(40, 43, 60),
	Texto = Color3.fromRGB(255, 255, 255),
	TextoSuave = Color3.fromRGB(196, 202, 220),
	Sucesso = Color3.fromRGB(90, 220, 140),
	Atencao = Color3.fromRGB(255, 200, 90),
	Perigo = Color3.fromRGB(255, 120, 90),
	Margem = 12,
	LarguraMaxima = 480,
	Fonte = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular),
	FonteForte = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
	-- Tamanhos de texto em pixels. "Compacto" vale para telas pequenas, como
	-- celular deitado.
	Tamanhos = {
		Normal = { Titulo = 24, Corpo = 18, Pequeno = 16, Aviso = 36, Sub = 22, Botao = 40 },
		Compacto = { Titulo = 20, Corpo = 16, Pequeno = 14, Aviso = 28, Sub = 18, Botao = 36 },
	},
}

local CORES_ALERTA = { Rajada = Tema.Perigo, Aviso = Tema.Atencao, Calmo = Tema.Sucesso }

-- PEÇAS ------------------------------------------------------------------------
local textos = {} -- [rótulo] = papel em Tema.Tamanhos

-- Cria a peça com as propriedades e os filhos. Se props tiver Parent, ele é
-- aplicado por último, com a peça já pronta.
local function novo(classe, props, filhos)
	local objeto = Instance.new(classe)
	for nome, valor in pairs(props) do
		if nome ~= "Parent" then
			objeto[nome] = valor
		end
	end
	for _, filho in ipairs(filhos or {}) do
		filho.Parent = objeto
	end
	if props.Parent then
		objeto.Parent = props.Parent
	end
	return objeto
end

local function canto(raio)
	return novo("UICorner", { CornerRadius = raio })
end

local function espaco(vertical, horizontal)
	return novo("UIPadding", {
		PaddingTop = UDim.new(0, vertical),
		PaddingBottom = UDim.new(0, vertical),
		PaddingLeft = UDim.new(0, horizontal),
		PaddingRight = UDim.new(0, horizontal),
	})
end

local function lista(direcao, distancia, props)
	local layout = novo("UIListLayout", {
		FillDirection = direcao,
		Padding = UDim.new(0, distancia),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for nome, valor in pairs(props or {}) do
		layout[nome] = valor
	end
	return layout
end

local function contorno(cor)
	return novo("UIStroke", {
		Name = "Contorno",
		Color = cor,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function texto(nome, papel, props)
	local rotulo = novo("TextLabel", {
		Name = nome,
		BackgroundTransparency = 1,
		FontFace = Tema.Fonte,
		TextColor3 = Tema.Texto,
		TextSize = Tema.Tamanhos.Normal[papel],
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
	})
	for chave, valor in pairs(props or {}) do
		rotulo[chave] = valor
	end
	textos[rotulo] = papel
	return rotulo
end

local function painel(classe, nome, props, filhos)
	local quadro = novo(classe, {
		Name = nome,
		BackgroundColor3 = Tema.Painel,
		BackgroundTransparency = Tema.Transparencia,
		BorderSizePixel = 0,
	}, filhos)
	for chave, valor in pairs(props) do
		quadro[chave] = valor
	end
	return quadro
end

local LINHA_INTEIRA = UDim2.fromScale(1, 0)
local ALTURA_AUTO = Enum.AutomaticSize.Y

-- TELA -------------------------------------------------------------------------
local tela = novo("ScreenGui", {
	Name = "ObbyHud",
	ResetOnSpawn = false, -- o HUD continua igual quando o personagem renasce
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	-- Mantém tudo fora da barra do Roblox e do entalhe dos celulares.
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
})

-- Coluna no alto, no centro: cartão do mundo, alerta de vento e batida.
local topo = novo("Frame", {
	Name = "Topo",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, Tema.Margem),
	Size = UDim2.new(1, -2 * Tema.Margem, 0, 0),
	AutomaticSize = ALTURA_AUTO,
	BackgroundTransparency = 1,
}, {
	novo("UISizeConstraint", { MaxSize = Vector2.new(Tema.LarguraMaxima, math.huge) }),
	lista(Enum.FillDirection.Vertical, 8, { HorizontalAlignment = Enum.HorizontalAlignment.Center }),
})
topo.Parent = tela

-- Cartão: cabeçalho, barra de progresso, dica e, no hub, os três mundos.
local contornoCartao = contorno(Tema.Trilho)
contornoCartao.Thickness = 1.5
local cartao = painel("Frame", "Cartao", {
	LayoutOrder = 1,
	Size = LINHA_INTEIRA,
	AutomaticSize = ALTURA_AUTO,
}, {
	canto(UDim.new(0, 12)),
	contornoCartao,
	espaco(10, 14),
	lista(Enum.FillDirection.Vertical, 8),
})
cartao.Parent = topo

-- Cabeçalho: nome do mundo, contagem e botão de voltar ao hub.
local nomeMundo = texto("NomeMundo", "Titulo", {
	LayoutOrder = 1,
	FontFace = Tema.FonteForte,
	AutomaticSize = ALTURA_AUTO,
	TextWrapped = true,
}, nil)
novo("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }).Parent = nomeMundo

local contagem = texto("Contagem", "Corpo", {
	LayoutOrder = 2,
	FontFace = Tema.FonteForte,
	TextColor3 = Tema.TextoSuave,
})

local teclaTexto = texto("Tecla", "Pequeno", { FontFace = Tema.FonteForte })
local atalho = novo("Frame", {
	Name = "Atalho",
	LayoutOrder = 2,
	Size = UDim2.fromScale(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundColor3 = Tema.Painel,
	BorderSizePixel = 0,
}, { canto(UDim.new(0, 6)), espaco(1, 7), teclaTexto })

local botaoHub = novo("TextButton", {
	Name = "BotaoHub",
	LayoutOrder = 3,
	Size = UDim2.fromOffset(0, Tema.Tamanhos.Normal.Botao),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Tema.Botao,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Text = "",
	Visible = false,
}, {
	canto(UDim.new(0, 10)),
	espaco(0, 12),
	lista(Enum.FillDirection.Horizontal, 8, { VerticalAlignment = Enum.VerticalAlignment.Center }),
	texto("Rotulo", "Corpo", { LayoutOrder = 1, FontFace = Tema.FonteForte, Text = "Voltar ao hub" }),
	atalho,
})

local cabecalho = novo("Frame", {
	Name = "Cabecalho",
	LayoutOrder = 1,
	Size = LINHA_INTEIRA,
	AutomaticSize = ALTURA_AUTO,
	BackgroundTransparency = 1,
}, {
	lista(Enum.FillDirection.Horizontal, 10, { VerticalAlignment = Enum.VerticalAlignment.Center }),
	nomeMundo,
	contagem,
	botaoHub,
})
cabecalho.Parent = cartao

local preenchimento = novo("Frame", {
	Name = "Preenchimento",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = Tema.Texto,
	BorderSizePixel = 0,
}, { canto(UDim.new(1, 0)) })

local barra = novo("Frame", {
	Name = "Barra",
	LayoutOrder = 2,
	Size = UDim2.new(1, 0, 0, 8),
	BackgroundColor3 = Tema.Trilho,
	BorderSizePixel = 0,
}, { canto(UDim.new(1, 0)), preenchimento })
barra.Parent = cartao

-- Só na Escalada: altura atual e recorde, em metros.
local altura = texto("Altura", "Corpo", {
	LayoutOrder = 3,
	FontFace = Tema.FonteForte,
	Size = LINHA_INTEIRA,
	AutomaticSize = ALTURA_AUTO,
	Visible = false,
})
altura.Parent = cartao

local dica = texto("Dica", "Corpo", {
	LayoutOrder = 4,
	TextColor3 = Tema.TextoSuave,
	Size = LINHA_INTEIRA,
	AutomaticSize = ALTURA_AUTO,
	TextWrapped = true,
})
dica.Parent = cartao

-- No hub: um cartãozinho por mundo, com o progresso salvo.
local mundosHub = novo("Frame", {
	Name = "Mundos",
	LayoutOrder = 5,
	Size = LINHA_INTEIRA,
	AutomaticSize = ALTURA_AUTO,
	BackgroundTransparency = 1,
}, {
	lista(Enum.FillDirection.Horizontal, 8, {
		HorizontalFlex = Enum.UIFlexAlignment.Fill,
		ItemLineAlignment = Enum.ItemLineAlignment.Stretch,
	}),
})
mundosHub.Parent = cartao

local estadosMundo = {} -- [chave do mundo] = rótulo do estado
for ordem, chave in ipairs(ORDEM_MUNDOS) do
	local info = Config.Mundos[chave]
	local estado = texto("Estado", "Pequeno", {
		LayoutOrder = 3,
		TextColor3 = Tema.TextoSuave,
		Size = LINHA_INTEIRA,
		AutomaticSize = ALTURA_AUTO,
	})
	novo("Frame", {
		Name = "Mundo_" .. chave,
		LayoutOrder = ordem,
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = ALTURA_AUTO,
		BackgroundColor3 = Tema.Trilho,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = mundosHub,
	}, {
		canto(UDim.new(0, 8)),
		espaco(8, 10),
		lista(Enum.FillDirection.Vertical, 4),
		novo("Frame", {
			Name = "Faixa",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 4),
			BackgroundColor3 = info.Cor,
			BorderSizePixel = 0,
		}, { canto(UDim.new(1, 0)) }),
		texto("Nome", "Pequeno", {
			LayoutOrder = 2,
			FontFace = Tema.FonteForte,
			Text = info.Nome,
			Size = LINHA_INTEIRA,
			AutomaticSize = ALTURA_AUTO,
			TextWrapped = true,
		}),
		estado,
	})
	estadosMundo[chave] = estado
end

-- Moedas, para gastar na loja do hub.
local moedasTexto = texto("Texto", "Pequeno", { FontFace = Tema.FonteForte, TextColor3 = Tema.Atencao })
local moedas = painel("Frame", "Moedas", {
	LayoutOrder = 2,
	Size = UDim2.fromScale(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
}, { canto(UDim.new(0, 10)), espaco(4, 12), moedasTexto })
moedas.Parent = topo

-- Alerta do vento (o FisicaCliente escreve o texto).
local alertaTexto = texto("Texto", "Corpo", { FontFace = Tema.FonteForte })
local contornoAlerta = contorno(Tema.Atencao)
local alerta = painel("Frame", "Alerta", {
	LayoutOrder = 3,
	Size = UDim2.fromScale(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	Visible = false,
}, { canto(UDim.new(0, 10)), contornoAlerta, espaco(6, 14), alertaTexto })
alerta.Parent = topo

-- Batida do Ritmo: quatro pontos que acendem no tempo da música.
local batidas = painel("Frame", "Batidas", {
	LayoutOrder = 4,
	Size = UDim2.fromScale(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	Visible = false,
}, {
	canto(UDim.new(0, 10)),
	espaco(8, 12),
	lista(Enum.FillDirection.Horizontal, 10, { VerticalAlignment = Enum.VerticalAlignment.Center }),
})
batidas.Parent = topo

local pontos = {}
for i = 1, 4 do
	local escala = novo("UIScale", {})
	novo("Frame", {
		Name = "Batida_" .. i,
		LayoutOrder = i,
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Tema.Trilho,
		BorderSizePixel = 0,
		Parent = batidas,
	}, { canto(UDim.new(1, 0)), escala })
	pontos[i] = escala
end

-- Aviso no meio da tela: checkpoint e mundo concluído.
-- O CanvasGroup some de uma vez só; a folga de 3 px deixa o contorno aparecer.
local avisoTitulo = texto("Titulo", "Aviso", { LayoutOrder = 1, FontFace = Tema.FonteForte })
local avisoSub = texto("Sub", "Sub", { LayoutOrder = 2, FontFace = Tema.FonteForte, TextColor3 = Tema.TextoSuave })
local avisoEscala = novo("UIScale", {})
local contornoAviso = contorno(Tema.Sucesso)
local avisoTela = novo("CanvasGroup", {
	Name = "Aviso",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromScale(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	GroupTransparency = 1,
	Visible = false,
}, {
	espaco(3, 3),
	avisoEscala,
	painel("Frame", "Fundo", {
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
	}, {
		canto(UDim.new(0, 14)),
		contornoAviso,
		espaco(12, 28),
		lista(Enum.FillDirection.Vertical, 2, { HorizontalAlignment = Enum.HorizontalAlignment.Center }),
		avisoTitulo,
		avisoSub,
	}),
})
avisoTela.Parent = tela

tela.Parent = player:WaitForChild("PlayerGui")

-- TAMANHO DA TELA --------------------------------------------------------------
local function aplicarComposicao()
	local tamanho = tela.AbsoluteSize
	local compacto = tamanho.Y < 500 or tamanho.X < 640
	local medidas = compacto and Tema.Tamanhos.Compacto or Tema.Tamanhos.Normal
	for rotulo, papel in pairs(textos) do
		rotulo.TextSize = medidas[papel]
	end
	botaoHub.Size = UDim2.fromOffset(0, medidas.Botao)
	-- Em tela baixa, o aviso desce para não cobrir o cartão do topo.
	avisoTela.Position = UDim2.fromScale(0.5, compacto and 0.56 or 0.4)
end

tela:GetPropertyChangedSignal("AbsoluteSize"):Connect(aplicarComposicao)
aplicarComposicao()

-- ANIMAÇÃO ---------------------------------------------------------------------
-- Respeita a opção "reduzir movimento" do Roblox: aplica o valor final direto.
local function animar(objeto, info, props)
	if GuiService.ReducedMotionEnabled then
		for nome, valor in pairs(props) do
			objeto[nome] = valor
		end
		return nil
	end
	local tween = TweenService:Create(objeto, info, props)
	tween:Play()
	return tween
end

-- VOLTAR AO HUB ----------------------------------------------------------------
local voltarHub = nil
local ultimoPedido = 0

local function pedirHub()
	if not voltarHub or os.clock() - ultimoPedido < 1 then
		return
	end
	ultimoPedido = os.clock()
	voltarHub:FireServer()
end

botaoHub.Activated:Connect(pedirHub)

botaoHub:GetPropertyChangedSignal("GuiState"):Connect(function()
	local estado = botaoHub.GuiState
	if estado == Enum.GuiState.Press then
		botaoHub.BackgroundColor3 = Tema.BotaoPressionado
	elseif estado == Enum.GuiState.Hover then
		botaoHub.BackgroundColor3 = Tema.BotaoHover
	else
		botaoHub.BackgroundColor3 = Tema.Botao
	end
end)

-- Atalho de teclado e controle, ligado só dentro de um mundo.
local ACAO_HUB = "ObbyVoltarHub"
local acaoLigada = false

local function ligarAtalho(ligar)
	if ligar == acaoLigada then
		return
	end
	acaoLigada = ligar
	if not ligar then
		ContextActionService:UnbindAction(ACAO_HUB)
		return
	end
	ContextActionService:BindAction(ACAO_HUB, function(_, estado)
		if estado == Enum.UserInputState.Begin then
			pedirHub()
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.H, Enum.KeyCode.ButtonY)
end

-- Mostra a tecla certa para o aparelho que a pessoa está usando.
local function atualizarAtalho()
	local preferido = UserInputService.PreferredInput
	if preferido == Enum.PreferredInput.KeyboardAndMouse then
		teclaTexto.Text = "H"
		atalho.Visible = true
	elseif preferido == Enum.PreferredInput.Gamepad or preferido == Enum.PreferredInput.MicroGamepad then
		teclaTexto.Text = "Y"
		atalho.Visible = true
	else
		atalho.Visible = false
	end
end

UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(atualizarAtalho)
atualizarAtalho()

-- ESTADO -----------------------------------------------------------------------
local mundoAnterior = false
local tweenBarra = nil

local function desenharHub()
	local concluidos = 0
	for _, chave in ipairs(ORDEM_MUNDOS) do
		local feito = player:GetAttribute("Progresso_" .. chave) or 0
		local total = player:GetAttribute("Total_" .. chave) or 0
		local estado = estadosMundo[chave]
		if player:GetAttribute("Concluido_" .. chave) then
			concluidos += 1
			estado.Text = "Concluído"
			estado.TextColor3 = Tema.Sucesso
		elseif feito > 0 and total > 0 then
			estado.Text = string.format("%d de %d", feito, total)
			estado.TextColor3 = Tema.TextoSuave
		else
			estado.Text = "Novo"
			estado.TextColor3 = Tema.TextoSuave
		end
	end
	nomeMundo.Text = "Obby 3 Mundos"
	contagem.Text = string.format("%d/%d mundos", concluidos, #ORDEM_MUNDOS)
	dica.Text = "Entre em um portal, ou visite a loja atrás da praça."
	contornoCartao.Color = Tema.Trilho
end

local function desenharMundo(mundo, info)
	local feito = player:GetAttribute("Checkpoint") or 0
	local total = player:GetAttribute("TotalCheckpoints") or 0
	nomeMundo.Text = info.Nome
	contagem.Text = string.format("%d/%d", feito, total)
	dica.Text = player:GetAttribute("Dica") or ""
	contornoCartao.Color = info.Cor
	preenchimento.BackgroundColor3 = info.Cor

	local alvo = UDim2.fromScale(total > 0 and math.clamp(feito / total, 0, 1) or 0, 1)
	if tweenBarra then
		tweenBarra:Cancel()
		tweenBarra = nil
	end
	if mundo == mundoAnterior then
		tweenBarra = animar(preenchimento, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = alvo })
	else
		preenchimento.Size = alvo -- mundo novo: a barra não desliza a partir do anterior
	end
end

local function desenhar()
	local mundo = player:GetAttribute("Mundo")
	local info = mundo and Config.Mundos[mundo]
	local noHub = info == nil

	botaoHub.Visible = not noHub
	barra.Visible = not noHub
	mundosHub.Visible = noHub
	batidas.Visible = mundo == "Ritmo"
	altura.Visible = mundo == "Escalada"

	if noHub then
		desenharHub()
	else
		desenharMundo(mundo, info)
	end
	dica.Visible = dica.Text ~= ""
	local saldo = player:GetAttribute("Moedas") or 0
	moedasTexto.Text = saldo .. (saldo == 1 and " moeda" or " moedas")
	ligarAtalho(not noHub)
	mundoAnterior = mundo
end

-- Vários atributos mudam juntos: redesenha uma vez só, no fim do quadro.
local desenhoPendente = false
local function pedirDesenho()
	if desenhoPendente then
		return
	end
	desenhoPendente = true
	task.defer(function()
		desenhoPendente = false
		desenhar()
	end)
end

local function atualizarAlerta()
	local textoAlerta = player:GetAttribute("Alerta")
	alerta.Visible = textoAlerta ~= nil and textoAlerta ~= ""
	alertaTexto.Text = textoAlerta or ""
	contornoAlerta.Color = CORES_ALERTA[player:GetAttribute("AlertaTipo")] or Tema.Atencao
end

local function marcarBatida()
	local batida = player:GetAttribute("Batida")
	if type(batida) ~= "number" then
		return
	end
	local atual = batida % #pontos + 1
	local cor = Config.Mundos.Ritmo.Cor
	for i, escala in ipairs(pontos) do
		escala.Parent.BackgroundColor3 = i == atual and cor or Tema.Trilho
	end
	if not GuiService.ReducedMotionEnabled then
		pontos[atual].Scale = 1.4
		TweenService:Create(pontos[atual], TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
end

player.AttributeChanged:Connect(function(nome)
	if nome == "Alerta" or nome == "AlertaTipo" then
		atualizarAlerta()
	elseif nome == "Batida" then
		marcarBatida()
	else
		pedirDesenho()
	end
end)
desenhar()
atualizarAlerta()

-- AVISOS -----------------------------------------------------------------------
local avisoAtual = 0
local tweenAviso = nil

local function mostrarAviso(titulo, sub, cor, duracao)
	avisoAtual += 1
	local este = avisoAtual
	if tweenAviso then
		tweenAviso:Cancel()
		tweenAviso = nil
	end
	avisoTitulo.Text = titulo
	avisoSub.Text = sub or ""
	avisoSub.Visible = sub ~= nil
	contornoAviso.Color = cor
	avisoTela.Visible = true

	if GuiService.ReducedMotionEnabled then
		avisoTela.GroupTransparency = 0
		avisoEscala.Scale = 1
	else
		avisoTela.GroupTransparency = 1
		avisoEscala.Scale = 0.85
		TweenService:Create(avisoEscala, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		tweenAviso = TweenService:Create(avisoTela, TweenInfo.new(0.15), { GroupTransparency = 0 })
		tweenAviso:Play()
	end

	task.delay(duracao, function()
		if este ~= avisoAtual then
			return -- outro aviso já tomou o lugar
		end
		if GuiService.ReducedMotionEnabled then
			avisoTela.Visible = false
			return
		end
		tweenAviso = TweenService:Create(avisoTela, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			GroupTransparency = 1,
		})
		tweenAviso.Completed:Once(function(estado)
			if estado == Enum.PlaybackState.Completed and este == avisoAtual then
				avisoTela.Visible = false
			end
		end)
		tweenAviso:Play()
	end)
end

task.spawn(function()
	voltarHub = ReplicatedStorage:WaitForChild("VoltarHub")
end)

task.spawn(function()
	local eventoAviso = ReplicatedStorage:WaitForChild("Aviso")
	eventoAviso.OnClientEvent:Connect(function(tipo, mundo, indice, ganho)
		-- Sabotagem e compras por Robux: (tipo, nomes ou valores).
		if tipo == "Voltou" then
			mostrarAviso("Você caiu!", string.format("Voltou ao checkpoint %d", indice or 0), Tema.Perigo, 2.2)
			return
		elseif tipo == "Bloqueado" then
			-- Aqui `mundo` é quem atacou e `indice` é o item.
			mostrarAviso("Seu escudo bloqueou!", string.format("%s tentou usar %s", tostring(mundo), tostring(indice)), Tema.Atencao, 1.8)
			return
		elseif tipo == "Bloqueou" then
			mostrarAviso("Bloqueado!", string.format("%s estava com escudo", tostring(mundo)), Tema.Atencao, 1.4)
			return
		elseif tipo == "Comprou" then
			mostrarAviso("Compra feita!", string.format("%s  +%d", tostring(mundo), indice or 0), Tema.Sucesso, 1.8)
			return
		elseif tipo == "CompraEmMoedas" then
			mostrarAviso("Compra feita!", string.format("+%d moedas", mundo or 0), Tema.Sucesso, 1.8)
			return
		end
		local info = Config.Mundos[mundo]
		local premio = string.format("+%d moedas", ganho or 0)
		if tipo == "Marco" and info then
			-- Aqui `indice` é o marco: 1 = 100 metros.
			local sub = (ganho or 0) > 0 and premio or "Recorde salvo"
			mostrarAviso(string.format("Chegou a %d metros!", indice * 100), sub, info.Cor, 2.4)
		elseif tipo == "Concluido" and info then
			mostrarAviso("Mundo concluído!", info.Nome .. "  " .. premio, info.Cor, 2.8)
		elseif tipo == "Checkpoint" then
			local total = player:GetAttribute("TotalCheckpoints") or 0
			local sub = (total > 0 and indice) and string.format("%d de %d  %s", indice, total, premio) or premio
			mostrarAviso("Checkpoint!", sub, Tema.Sucesso, 1.2)
		end
	end)
end)

-- ALTURA NA ESCALADA ------------------------------------------------------------
-- Atualiza 4 vezes por segundo, pela posição do personagem.
task.spawn(function()
	local origem = Config.Mundos.Escalada.Origem
	while true do
		task.wait(0.25)
		if player:GetAttribute("Mundo") == "Escalada" then
			local personagem = player.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			if raiz then
				-- O centro do corpo fica uns 3 studs acima do chão.
				local metros = Metas.metros(raiz.Position.Y - origem.Y - 3)
				altura.Text = string.format("%d m  ·  Recorde %d m", metros, player:GetAttribute("Recorde_Escalada") or 0)
			end
		end
	end
end)
