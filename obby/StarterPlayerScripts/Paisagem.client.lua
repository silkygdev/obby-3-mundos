-- Paisagem (LocalScript em StarterPlayerScripts)
-- Cenário local. Só o mundo visitado ocupa memória e nenhuma peça participa
-- da física, dos portais ou das consultas de chão do personagem.

local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))

local paisagem
local sorte
local cor = Color3.fromHex
local material = Enum.Material
local vertical = CFrame.Angles(0, 0, math.pi / 2)
local branco = cor("fff6d6")
local ouro = cor("f6b957")
local pedra = cor("455570")
local grama = cor("76bb60")
local verde = cor("32a66a")
local turquesa = cor("47e7ed")
local rosa = cor("f778ae")
local neve = cor("deefff")
local violeta = cor("8744c7")

local function parte(nome, cf, tamanho, tinta, textura, forma)
	local peca = Instance.new("Part")
	peca.Name = nome
	peca.Anchored = true
	peca.CanCollide = false
	peca.CanTouch = false
	peca.CanQuery = false
	peca.CastShadow = textura ~= material.Neon and tamanho.Magnitude > 3
	peca.Shape = forma or Enum.PartType.Block
	peca.Size = tamanho
	peca.CFrame = cf
	peca.Material = textura
	peca.Color = tinta
	peca.Parent = paisagem
	return peca
end

local function disco(nome, cf, diametro, altura, tinta, textura)
	return parte(nome, cf * vertical, Vector3.new(altura, diametro, diametro), tinta, textura, Enum.PartType.Cylinder)
end

-- Uma malha de esfera permite achatar as copas, as folhas e as nuvens.
local function oval(nome, cf, tamanho, tinta, textura)
	local peca = parte(nome, cf, tamanho, tinta, textura or material.SmoothPlastic)
	local malha = Instance.new("SpecialMesh")
	malha.MeshType = Enum.MeshType.Sphere
	malha.Parent = peca
	return peca
end

local function radial(centro, graus, raio, y)
	return centro * CFrame.Angles(0, math.rad(graus), 0) * CFrame.new(0, y, -raio)
end

local function faiscas(base, tinta, taxa, tamanho)
	local brilho = Instance.new("ParticleEmitter")
	brilho.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	brilho.Color = ColorSequence.new(tinta)
	brilho.Size = NumberSequence.new(tamanho)
	brilho.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.12),
		NumberSequenceKeypoint.new(1, 1),
	})
	brilho.LightEmission = 0.85
	brilho.Rate = taxa
	brilho.Lifetime = NumberRange.new(2, 4)
	brilho.Speed = NumberRange.new(1, 3)
	brilho.SpreadAngle = Vector2.new(35, 35)
	brilho.Parent = base
end

local function nuvem(cf, escala)
	for i = -1, 1 do
		local centro = cf * CFrame.new(9 * i * escala, (1 - math.abs(i)) * escala * 2, 0)
		local altura = i == 0 and 13 or 8
		local peca = oval("Nuvem", centro, Vector3.new(18, altura, 14) * escala, neve)
		peca.CastShadow = false
	end
end

local function arvore(base, escala, folhagem)
	local madeira = cor("704136")
	local giro = sorte:NextNumber(-0.22, 0.22)
	local tronco = base * CFrame.Angles(0, 0, giro)
	parte("Tronco", tronco * CFrame.new(0, 3 * escala, 0) * vertical,
		Vector3.new(6.5, 1.45, 1.45) * escala, madeira, material.Wood, Enum.PartType.Cylinder)
	for i = 1, 3 do
		local ramo = tronco * CFrame.new(0, 3.6 * escala, 0) * CFrame.Angles(0, i * 2.1, 0)
		parte("Galho", ramo * CFrame.new(1.25 * escala, 1.2 * escala, 0) * CFrame.Angles(0, 0, 0.77),
			Vector3.new(4, 0.69, 0.69) * escala, madeira, material.Wood, Enum.PartType.Cylinder)
		local tom = folhagem:Lerp(cor("153461"), 0.08 * i)
		oval("Copa", ramo * CFrame.new(2.5 * escala, (1.85 + i * 0.42) * escala, 0),
			Vector3.new(7, 4.6, 6) * escala, tom)
	end
	oval("Copa", tronco * CFrame.new(0, 8.6 * escala, 0), Vector3.new(8, 5, 7.5) * escala, folhagem:Lerp(branco, 0.15))
end

local function canteiro(base, escala, flor)
	for i = 1, 5 do
		local folha = radial(base, i * 137, 0.85 * escala, 0.65 * escala)
		oval("Folha", folha * CFrame.Angles(0.4 + 0.13 * i, 0, 0), Vector3.new(1.1, 0.45, 2.8) * escala,
			i % 2 == 0 and verde or cor("9dd34d"))
	end
	for i = 1, 3 do
		local botao = radial(base, i * 120, 0.67 * escala, (1.3 + 0.12 * i) * escala)
		oval("Flor", botao, Vector3.new(0.86, 0.62, 0.86) * escala, flor)
		oval("Miolo", botao + Vector3.yAxis * 0.28 * escala, Vector3.one * 0.32 * escala, ouro, material.Neon)
	end
end

local function cristais(base, escala, tinta)
	for i = -1, 1 do
		local altura = (i == 0 and 7 or 4.5) * escala
		local eixo = base * CFrame.new(i * escala, 0, 0) * CFrame.Angles(0, 0.6, -i * 0.43)
		local corpo = eixo * CFrame.new(0, altura / 2, 0)
		parte("Cristal", corpo, Vector3.new(1.7 * escala, altura, 1.7 * escala), tinta, material.Ice)
		parte("Ponta", eixo * CFrame.new(0, altura, 0) * CFrame.Angles(0.78, 0, 0.6),
			Vector3.one * 1.35 * escala, tinta:Lerp(branco, 0.35), material.Neon)
	end
end

-- O topo da ilha fica em cf. Abaixo da grama, blocos inclinados quebram
-- o contorno e formam uma ponta de rocha suspensa.
local function ilha(cf, raio, cobertura)
	disco("Ilha", cf * CFrame.new(0, -raio * 0.13, 0), raio * 2, raio * 0.26, cobertura,
		cobertura == neve and material.Snow or material.Grass)
	for i = 1, 5 do
		local rocha = radial(cf, 72 * i, raio * 0.42, -raio * 0.78) * CFrame.Angles(-0.38, 0.25, 0.1)
		parte("Penhasco", rocha, Vector3.new(0.96, 1.05, 0.72) * raio, pedra:Lerp(cor("806674"), i / 7), material.Slate)
	end
	parte("Raiz", cf * CFrame.new(0, -raio, 0) * CFrame.Angles(0.4, 0, 0.55),
		Vector3.one * raio, pedra, material.Rock)
end

local function cachoeira(borda, largura, altura)
	local agua = cor("50cde4")
	local nascente = oval("Nascente", borda * CFrame.new(0, 0.08, -largura * 0.42),
		Vector3.new(largura * 1.3, 0.55, largura * 1.6), agua)
	local espuma = Instance.new("ParticleEmitter")
	espuma.Texture = "rbxasset://textures/particles/smoke_main.dds"
	espuma.EmissionDirection = Enum.NormalId.Bottom
	espuma.Speed = NumberRange.new(24, 28)
	espuma.Lifetime = NumberRange.new(altura / 28)
	espuma.Size = NumberSequence.new(0.6, 2.5)
	espuma.Transparency = NumberSequence.new(0.25, 0.88)
	espuma.Rate = 12
	espuma.Parent = nascente
	for i = -2, 2 do
		local queda = altura * sorte:NextNumber(0.88, 1.05)
		local cf = borda * CFrame.new(i * largura / 5, -queda / 2 + 0.2, sorte:NextNumber(0, 0.4))
		local faixa = parte("Cascata", cf, Vector3.new(largura * 0.21, queda, 1.25),
			agua:Lerp(neve, sorte:NextNumber(0, 0.55)), material.SmoothPlastic)
		faixa.Transparency = 0.12
	end
	nuvem(borda * CFrame.new(0, -altura * 0.95, 0), largura / 15)
end

local function picos(centro, raio, quantidade, tinta, corredor)
	for i = 1, quantidade do
		local base = radial(centro, i * 360 / quantidade, raio * sorte:NextNumber(0.87, 1.15), 0)
		if corredor and math.abs(base.X - centro.X) < corredor then
			continue
		end
		-- Duas cunhas por encosta, com uma camada de neve no topo.
		local altura = sorte:NextNumber(88, 184)
		local eixo = base * CFrame.Angles(0, math.pi / 2 + sorte:NextNumber(-0.32, 0.32), 0)
		for _, lado in ipairs({ -1, 1 }) do
			local face = eixo * CFrame.Angles(0, lado == 1 and math.pi or 0, 0)
			parte("Encosta", face * CFrame.new(0, altura / 2, -31), Vector3.new(48, altura, 62),
				tinta, material.Rock, Enum.PartType.Wedge)
			parte("Cume", face * CFrame.new(0, altura * 0.87, -8.4), Vector3.new(48.2, altura * 0.27, 16.8),
				neve, material.Snow, Enum.PartType.Wedge)
		end
		nuvem(base, 4.7)
	end
end

local function emblema(portal, mundo)
	local centro = portal.CFrame * CFrame.new(0, -0.9, 0.65)
	local function traco(x, y, largura, altura, angulo)
		local eixo = centro * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, math.rad(angulo))
		parte("Emblema", eixo, Vector3.new(largura, altura, 0.16), branco, material.Neon)
	end

	if mundo == "Fisica" then
		-- Planeta com anel inclinado.
		oval("Planeta", centro, Vector3.new(2.6, 2.6, 0.56), branco, material.Neon)
		traco(0, 0, 5.3, 0.17, 23)
		oval("Lua", centro * CFrame.new(1.64, 1.68, 0), Vector3.one * 0.6, branco, material.Neon)
	elseif mundo == "Ritmo" then
		for _, lado in ipairs({ -1, 1 }) do
			local nota = centro * CFrame.new(lado - 0.45, -1.1 + 0.22 * lado, 0)
			oval("Nota", nota * CFrame.Angles(0, 0, 0.35), Vector3.new(1.26, 0.95, 0.2), branco, material.Neon)
			traco(lado, 0.26 + lado * 0.22, 0.27, 2.65, 0)
		end
		traco(0, 1.5, 2.3, 0.58, 12)
	else
		traco(-1.5, 0, 0.32, 3.9, -34)
		traco(0.53, 0.08, 0.32, 3.6, 34)
		traco(1.05, 0.35, 0.29, 1.3, -34)
		traco(2.1, -0.44, 0.29, 3, 34)
	end
	for i = 1, 12 do
		local ponto = centro * CFrame.Angles(0, 0, i * math.pi / 6) * CFrame.new(0, 3.05, 0)
		parte("Orbita", ponto, Vector3.new(i % 3 == 0 and 0.78 or 0.26, 0.12, 0.1), branco, material.Neon)
	end
	local campo = parte("Brilho", centro, portal.Size, branco, material.SmoothPlastic)
	campo.Transparency = 1
	faiscas(campo, portal.Color:Lerp(branco, 0.65), 5, 0.65)
end

local function hub(centro, modelo)
	-- Rosa dos ventos de pedra com três caminhos de lajes.
	ilha(centro * CFrame.new(0, -0.25, 0), 44.9, grama)
	disco("Praca", centro * CFrame.new(0, 0.06, 0), 23, 0.16, pedra, material.Slate)
	disco("Aro", centro * CFrame.new(0, 0.15, 0), 21.8, 0.1, ouro, material.Metal)
	disco("Mosaico", centro * CFrame.new(0, 0.22, 0), 21, 0.1, cor("e4d4b5"), material.Sandstone)
	disco("RosaDosVentos", centro * CFrame.new(0, 0.29, 0), 13, 0.1, cor("226d77"), material.SmoothPlastic)
	for i = 1, 8 do
		local raio = radial(centro, i * 45, 4.1, 0.35) * CFrame.Angles(0, math.pi / 4, 0)
		local lado = i % 2 == 0 and 2.65 or 1.4
		parte("PontaDaRosa", raio, Vector3.new(lado, 0.04, lado), i % 2 == 0 and branco or ouro, material.Metal)
	end
	disco("Centro", centro * CFrame.new(0, 0.385, 0), 5, 0.04, ouro, material.Metal)

	for _, nome in ipairs({ "Fisica", "Ritmo", "Escalada" }) do
		local info = Config.Mundos[nome]
		local portal = modelo["Portal_" .. nome]
		emblema(portal, nome)
		local caminho = CFrame.new(centro.Position) * portal.CFrame.Rotation
		for i = 1, 7 do
			local laje = caminho * CFrame.new(0, 0.04, -10 - i * 3.15)
			parte("Laje", laje, Vector3.new(7.8, 0.17, 3), i % 2 == 0 and cor("d4c8aa") or cor("e5d7ba"), material.Sandstone)
			for _, lado in ipairs({ -1, 1 }) do
				parte("Guia", laje * CFrame.new(lado * 3.42, 0.1, 0), Vector3.new(0.16, 0.05, 2.78), info.Cor, material.Neon)
			end
		end
		for _, lado in ipairs({ -1, 1 }) do
			local base = caminho * CFrame.new(lado * 5.2, 0, -20)
			disco("Baliza", base * CFrame.new(0, 1, 0), 1.38, 2.1, pedra, material.Slate)
			disco("Aro", base * CFrame.new(0, 2.12, 0), 1.58, 0.23, ouro, material.Metal)
			parte("Luz", base * CFrame.new(0, 2.92, 0) * CFrame.Angles(0.7, 0, 0.6), Vector3.one, info.Cor, material.Neon)
			canteiro(caminho * CFrame.new(lado * 6.6, 0, -27), 1.05, info.Cor)
		end
	end

	-- Caminho até a loja, do lado oposto aos portais.
	for i = 1, 3 do
		local laje = centro * CFrame.new(0, 0.04, 10 + i * 3.15)
		parte("Laje", laje, Vector3.new(7.8, 0.17, 3), i % 2 == 0 and cor("d4c8aa") or cor("e5d7ba"), material.Sandstone)
		for _, lado in ipairs({ -1, 1 }) do
			parte("Guia", laje * CFrame.new(lado * 3.42, 0.1, 0), Vector3.new(0.16, 0.05, 2.78), ouro, material.Neon)
		end
	end

	-- Deixa abertos os três eixos de visão a partir do ponto de partida e o
	-- lugar da loja, atrás da praça.
	for _, lado in ipairs({ -1, 1 }) do
		for i, angulo in ipairs({ 20, 62, 88, 114, 138 }) do
			local base = radial(centro, lado * angulo, sorte:NextNumber(33, 40), 0)
			local tom = i == 4 and rosa or verde:Lerp(grama, sorte:NextNumber())
			arvore(base, sorte:NextNumber(1.05, 1.85), tom)
			oval("Moita", base * CFrame.new(2, 0.7, 1.5), Vector3.new(6, 4, 5), verde)
			canteiro(base * CFrame.new(-2, 0, 3), 1.2, i % 2 == 0 and branco or rosa)
		end
		for i = 1, 5 do
			local base = radial(centro, lado * (41 + i * 19), sorte:NextNumber(15, 23), 0)
			canteiro(base, sorte:NextNumber(0.6, 1.3), i % 2 == 0 and branco or ouro)
			oval("Seixo", base * CFrame.new(2, 0.4, 0), Vector3.new(3.5, 2.2, 3.2), pedra)
		end
		canteiro(radial(centro, lado * 20, 15.5, 0), 0.78, branco)
	end

	for i = 0, 8 do
		local base = radial(centro, i * 40, sorte:NextNumber(81, 107), sorte:NextNumber(0, 16))
		local raio = sorte:NextNumber(13, 20)
		ilha(base, raio, i == 1 and neve or grama)
		if i == 1 then
			cristais(base, 4.3, turquesa)
		else
			arvore(base, i == 0 and 3.8 or 2.3, i % 3 == 0 and rosa or verde)
		end
		cachoeira(base * CFrame.new(0, 0, raio), raio * 0.48, 55)
		nuvem(radial(centro, i * 40 + 17, 117, sorte:NextNumber(-33, 28)), 1.8)
	end
	picos(centro * CFrame.new(0, -79, 0), 245, 14, cor("7897b4"))
end

local function planeta(base, raio)
	oval("Planeta", base, Vector3.one * (raio * 2), cor("8275ce"))
	local orbita = base * CFrame.Angles(0.32, 0, 0.35)
	for i = 1, 24 do
		local arco = radial(orbita, 15 * i, raio * 1.55, 0)
		parte("Anel", arco, Vector3.new(0.44, 0.028, 0.19) * raio, ouro, material.Neon)
	end
	oval("Satelite", radial(orbita, 55, raio * 1.95, 0), Vector3.one * raio * 0.42, neve)
end

local function balao(base, tinta)
	oval("Balao", base * CFrame.new(0, 15, 0), Vector3.new(15, 18, 15), tinta)
	disco("Faixa", base * CFrame.new(0, 15, 0), 15.1, 2, branco, material.Fabric)
	disco("Bocal", base * CFrame.new(0, 6.4, 0), 5, 1.5, ouro, material.Metal)
	parte("Cesto", base, Vector3.new(4, 3, 4), cor("975936"), material.WoodPlanks)
	for i = 1, 4 do
		parte("Corda", radial(base, 45 + 90 * i, 2.2, 3.5), Vector3.new(0.14, 5, 0.14), pedra, material.Fabric)
	end
end

local function fisica(centro, modelo)
	local gelo = modelo.Checkpoint_1.Position
	local vento = modelo.Checkpoint_2.Position
	local final = modelo.Checkpoint_4.Position
	planeta(centro * CFrame.new(-54, 44, -167), 25)
	for _, lado in ipairs({ -1, 1 }) do
		for i = 1, 15 do
			local t = (i - 1) / 14
			local z = centro.Z + t * (final.Z - centro.Z)
			local y = centro.Y + math.min(t * 4, 1) * (gelo.Y - centro.Y)
			local base = CFrame.new(centro.X + lado * sorte:NextNumber(42, 66), y + sorte:NextNumber(-21, 4), z)
			if z > gelo.Z then
				local eixo = base * CFrame.Angles(0.5, i, 0.62)
				parte("Asteroide", eixo, Vector3.one * sorte:NextNumber(10, 18), pedra, material.Slate)
				cristais(eixo * CFrame.new(0, 5, 0), 1.6, turquesa)
			elseif z > vento.Z then
				ilha(base, 15, neve)
				cristais(base, sorte:NextNumber(2.5, 5), turquesa)
			elseif i % 2 == 0 then
				balao(base, lado == 1 and rosa or ouro)
			else
				ilha(base, 13, grama)
				arvore(base, 1.9, verde)
			end
			nuvem(CFrame.new(centro.X + lado * sorte:NextNumber(30, 85), y - 49, z), sorte:NextNumber(1, 2.1))
		end
	end
	picos(CFrame.new(gelo) * CFrame.new(0, -105, -64), 198, 14, cor("7699be"), 115)

	for _, peca in ipairs(modelo:GetChildren()) do
		if peca.Name == "Lua" then
			parte("Meteorito", peca.CFrame * CFrame.new(0, -2.9, 0) * CFrame.Angles(0.25, 0.2, 0.3),
				Vector3.new(6, 3.8, 6), pedra, material.Rock)
			disco("Propulsor", peca.CFrame * CFrame.new(0, -0.75, 0), 6.9, 0.48, turquesa, material.Neon)
		elseif peca.Name == "Gelo" then
			for _, lado in ipairs({ -1, 1 }) do
				parte("Geada", peca.CFrame * CFrame.new(6.75 * lado, 0.49, 0), Vector3.new(0.45, 0.08, 26), neve, material.Snow)
				for i = 1, 6 do
					local h = sorte:NextNumber(2, 7)
					local base = peca.CFrame * CFrame.new(lado * 6, -h / 2 - 0.5, 3.7 * (i - 3.5))
					parte("GeloPendente", base * CFrame.Angles(0, 0.7, 0), Vector3.new(1.25, h, 1.25), turquesa, material.Ice)
				end
			end
		end
	end
end

local function cogumelo(base, escala, tinta)
	local chapeu = base * CFrame.new(0, 7 * escala, 0)
	disco("Haste", base * CFrame.new(0, 3.5 * escala, 0), 2.5 * escala, 7 * escala, cor("a589d0"), material.SmoothPlastic)
	local borda = disco("Pulso", chapeu, 10.4 * escala, 0.55 * escala, tinta, material.Neon)
	borda:AddTag("Pulso")
	oval("Chapeu", chapeu * CFrame.new(0, 0.7 * escala, 0), Vector3.new(10, 5, 10) * escala, tinta:Lerp(violeta, 0.55))
	for i = 1, 5 do
		oval("Pinta", radial(chapeu, i * 72, 3.15 * escala, 2.5 * escala), Vector3.new(1.45, 0.65, 1.2) * escala, tinta, material.Neon)
	end
	faiscas(borda, tinta, 2, 1)
end

local function ritmo(centro, modelo)
	local chegada = modelo["Checkpoint_" .. #Config.Ritmo.Fases].Position
	local comprimento = centro.Z - chegada.Z
	local lua = CFrame.new(chegada) * CFrame.new(-20, 65, -100)
	oval("LuaCheia", lua, Vector3.one * 49, cor("ffd5a9"), material.Neon)
	local lago = centro * CFrame.new(0, -42, -comprimento / 2)
	parte("Lago", lago, Vector3.new(400, 3, comprimento + 300), cor("234082"), material.Glass).Reflectance = 0.18
	for _, lado in ipairs({ -1, 1 }) do
		local grupos = math.ceil(comprimento / 36)
		for i = 0, grupos do
			local trecho = centro.Position:Lerp(chegada, i / grupos)
			local base = CFrame.new(trecho + Vector3.new(lado * sorte:NextNumber(28, 40), sorte:NextNumber(-18, -8), 0))
			local tinta = (i + lado) % 3 == 0 and turquesa or rosa
			ilha(base, 12, cor("343675"))
			cogumelo(base, sorte:NextNumber(1.25, 2.4), tinta)
			cogumelo(base * CFrame.new(-lado * 7, 0, 4), 0.68, turquesa)
			local fundo = CFrame.new(trecho.X + lado * sorte:NextNumber(95, 130), lago.Y, trecho.Z)
			arvore(fundo, sorte:NextNumber(7, 10), violeta:Lerp(cor("20578e"), sorte:NextNumber()))
		end
	end
end

-- ESCALADA ---------------------------------------------------------------------
-- A subida tem 1 km e carrega por partes: a paisagem de cada marco é montada
-- quando o bloco dele chega ao aparelho e desmontada quando ele sai.
local Metas = require(game:GetService("ReplicatedStorage"):WaitForChild("MetasEscalada"))

-- Coluna no meio de cada marco e enfeites em volta: { material, cor, enfeite }.
local ESTILO_MARCO = {
	Floresta = { material.Ground, cor("6e5a41"), cor("32a66a") },
	FlorestaAlta = { material.Wood, cor("5f4630"), cor("76bb60") },
	Canion = { material.Sandstone, cor("b07a52"), cor("e0a36c") },
	Vulcao = { material.Basalt, cor("30282c"), cor("fa541c") },
	Templo = { material.Limestone, cor("cdb98a"), cor("f6b957") },
	Geleira = { material.Glacier, cor("a9d6ee"), cor("deefff") },
	Tempestade = { material.Slate, cor("4a5064"), cor("9aa6c4") },
	Nuvens = { material.SmoothPlastic, cor("dfe9f7"), cor("ffffff") },
	Aurora = { material.Glass, cor("27406b"), cor("47e7ed") },
	Cume = { material.Marble, cor("b9a6d9"), cor("f778ae") },
}
local CINTILA = { Vulcao = true, Aurora = true, Cume = true }
-- Peças que somem, caem ou se mexem não ganham apoio por baixo.
local SEM_APOIO = { "Cai", "Ciclo", "Flutua", "Invisivel" }

local function decorarMarco(centro, bloco)
	local m = bloco:GetAttribute("Marco")
	local estilo = ESTILO_MARCO[bloco:GetAttribute("Ambiente")] or ESTILO_MARCO.Floresta
	local base = (m - 1) * Metas.ALTURA_MARCO
	local altura = Metas.ALTURA_MARCO
	parte("Coluna", centro * CFrame.new(0, base + altura / 2, 0) * vertical,
		Vector3.new(altura, 30, 30), estilo[2], estilo[1], Enum.PartType.Cylinder)
	for i = 1, 14 do
		local lugar = radial(centro, i * 137, 15.5, base + altura * (i - 0.5) / 14)
		local enfeite = oval("Enfeite", lugar, Vector3.new(9, sorte:NextNumber(6, 14), 3), estilo[3],
			CINTILA[bloco:GetAttribute("Ambiente")] and material.Neon or material.SmoothPlastic)
		enfeite.CastShadow = false
	end
	for _, peca in ipairs(bloco:GetChildren()) do
		local apoia = peca:IsA("BasePart") and (peca.Name == "Degrau" or peca.Name == "Tronco" or peca.Name == "Gelo")
		for _, tag in ipairs(SEM_APOIO) do
			apoia = apoia and not peca:HasTag(tag)
		end
		if apoia then
			parte("Sustentacao", peca.CFrame * CFrame.new(0, -1.6, 0),
				Vector3.new(peca.Size.X * 0.8, 1.8, peca.Size.Z * 0.8), pedra, material.Rock)
		end
	end
end

local conexoes = {}

local function escalada(centro, modelo)
	local topo = Metas.ALTURA_MARCO * Metas.TOTAL_MARCOS
	local vale = modelo.Vale
	local piso = vale.Position.Y + vale.Size.X / 2 - centro.Position.Y
	local lago = centro * CFrame.new(0, piso, 0)
	disco("LagoAlpino", lago, 210, 0.45, cor("3ebac5"), material.Glass)
	for i = 1, 38 do
		local base = radial(lago, i * 137, sorte:NextNumber(110, 202), 0)
		arvore(base, sorte:NextNumber(1.8, 4.2), verde:Lerp(grama, sorte:NextNumber()))
	end
	for i = 1, 10 do
		local ilhaAlta = radial(centro, 36 * i, sorte:NextNumber(103, 150), sorte:NextNumber(-14, 22))
		ilha(ilhaAlta, 16, grama)
		arvore(ilhaAlta, 2.2, i % 3 == 0 and rosa or verde)
		cachoeira(ilhaAlta * CFrame.new(0, 0, 16), 7, ilhaAlta.Position.Y - vale.Position.Y)
	end
	-- Nuvens ao longe por toda a altura e cristais no cume.
	for i = 1, 30 do
		local posicao = radial(centro, i * 137, sorte:NextNumber(130, 190), topo * i / 30 - sorte:NextNumber(0, 60))
		nuvem(posicao, sorte:NextNumber(1.2, 2.4))
	end
	picos(lago, 315, 18, cor("87afc6"))
	cristais(centro * CFrame.new(0, topo, 0), 2.8, turquesa)

	-- Cada marco ganha a própria pasta de paisagem.
	local raizPaisagem = paisagem
	local porMarco = {}
	local function chegou(bloco)
		if porMarco[bloco] or not bloco:GetAttribute("Marco") then
			return
		end
		local pasta = Instance.new("Folder")
		pasta.Name = bloco.Name
		porMarco[bloco] = pasta
		local sorteAntes = sorte
		paisagem, sorte = pasta, Random.new(100 + bloco:GetAttribute("Marco"))
		decorarMarco(centro, bloco)
		paisagem, sorte = raizPaisagem, sorteAntes
		pasta.Parent = raizPaisagem
	end
	local marcos = workspace:WaitForChild("Escalada_Marcos")
	table.insert(conexoes, marcos.ChildAdded:Connect(function(bloco)
		-- O bloco chega inteiro (Atomic), mas espera um quadro por garantia.
		task.defer(chegou, bloco)
	end))
	table.insert(conexoes, marcos.ChildRemoved:Connect(function(bloco)
		if porMarco[bloco] then
			porMarco[bloco]:Destroy()
			porMarco[bloco] = nil
		end
	end))
	for _, bloco in ipairs(marcos:GetChildren()) do
		chegou(bloco)
	end
end

local cenarios = { Hub = hub, Fisica = fisica, Ritmo = ritmo, Escalada = escalada }
local player = game:GetService("Players").LocalPlayer
local atual

local function trocar()
	local mundo = player:GetAttribute("Mundo") or "Hub"
	if atual == mundo then
		return
	end
	local modelo = workspace:WaitForChild(mundo == "Hub" and "Hub" or "Mundo_" .. mundo)
	-- O servidor cria o portal de saída depois da última plataforma.
	-- Na Escalada o portal fica no topo, que carrega por partes: espera o vale.
	local espera = mundo == "Hub" and "Portal_Escalada" or mundo == "Escalada" and "Vale" or "Portal_Hub"
	modelo:WaitForChild(espera)
	if mundo ~= (player:GetAttribute("Mundo") or "Hub") or atual == mundo then
		return
	end
	for _, conexao in ipairs(conexoes) do
		conexao:Disconnect()
	end
	table.clear(conexoes)
	if paisagem then
		paisagem:Destroy()
	end
	paisagem = Instance.new("Folder")
	paisagem.Name = "Paisagem"
	sorte = Random.new(37)
	local origem = mundo == "Hub" and Config.Hub.Origem or Config.Mundos[mundo].Origem
	cenarios[mundo](CFrame.new(origem), modelo)
	paisagem.Parent = workspace
	atual = mundo
end

player:GetAttributeChangedSignal("Mundo"):Connect(trocar)
trocar()
