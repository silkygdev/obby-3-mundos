-- Interface (ModuleScript em ReplicatedStorage)
-- Cores e peças de tela usadas pela loja e pela barra de power-ups.
-- As cores seguem a tabela Tema do HudCliente: se mudar lá, mude aqui.

local Interface = {}

Interface.Tema = {
	Painel = Color3.fromRGB(18, 20, 32),
	Cartao = Color3.fromRGB(36, 40, 58),
	Botao = Color3.fromRGB(58, 62, 84),
	Texto = Color3.fromRGB(255, 255, 255),
	TextoSuave = Color3.fromRGB(196, 202, 220),
	Sucesso = Color3.fromRGB(90, 220, 140),
	Atencao = Color3.fromRGB(255, 200, 90),
	Perigo = Color3.fromRGB(255, 120, 90),
	Fonte = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular),
	FonteForte = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}

-- Cria a peça com as propriedades e os filhos. O Parent é aplicado por último.
function Interface.novo(classe, props, filhos)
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

function Interface.canto(pixels)
	return Interface.novo("UICorner", { CornerRadius = UDim.new(0, pixels) })
end

function Interface.contorno(cor, espessura)
	return Interface.novo("UIStroke", {
		Name = "Contorno",
		Color = cor,
		Thickness = espessura,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function Interface.texto(nome, tamanho, forte, props)
	local rotulo = Interface.novo("TextLabel", {
		Name = nome,
		BackgroundTransparency = 1,
		FontFace = forte and Interface.Tema.FonteForte or Interface.Tema.Fonte,
		TextColor3 = Interface.Tema.Texto,
		TextSize = tamanho,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	})
	for chave, valor in pairs(props) do
		rotulo[chave] = valor
	end
	return rotulo
end

return Interface
