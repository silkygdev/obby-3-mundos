-- Fase_Escalada (Script em ServerScriptService)
-- Constrói o mundo 3: uma subida de 1 km com 10 marcos, um a cada 100 m.
-- O desenho vem do TrechosEscalada (só números); aqui ele vira peças.
-- A base (vale e checkpoint 0) fica sempre carregada; cada marco é um bloco
-- que carrega por partes, para não pesar no celular.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Metas = require(ReplicatedStorage:WaitForChild("MetasEscalada"))
local Construtor = require(script.Parent:WaitForChild("Construtor"))
local Trechos = require(script.Parent:WaitForChild("TrechosEscalada"))

local MUNDO = "Escalada"
local cfg = Config.Escalada
local origem = Config.Mundos[MUNDO].Origem -- eixo da montanha
local mundo = Construtor.criarMundo("Mundo_" .. MUNDO)
local pasta = Instance.new("Folder")
pasta.Name = "Escalada_Marcos"
pasta.Parent = workspace

local subida = Trechos.gerar(cfg, Metas)

local material = Enum.Material
local rgb = Color3.fromRGB

-- Chão de cada ambiente: { material, cor }.
local CHAO = {
	Floresta = { material.Grass, rgb(145, 201, 80) },
	FlorestaAlta = { material.Grass, rgb(104, 170, 92) },
	Canion = { material.Sandstone, rgb(204, 142, 96) },
	Vulcao = { material.Basalt, rgb(128, 116, 134) },
	Templo = { material.Limestone, rgb(222, 205, 160) },
	Geleira = { material.Glacier, rgb(190, 228, 245) },
	Tempestade = { material.Slate, rgb(112, 120, 138) },
	Nuvens = { material.SmoothPlastic, rgb(232, 240, 255) },
	Aurora = { material.Glass, rgb(120, 230, 210) },
	Cume = { material.Marble, rgb(214, 196, 240) },
}

-- Aparência de cada tipo de peça que não segue o chão do ambiente.
local APARENCIA = {
	Tronco = { material.Wood, rgb(120, 84, 52) },
	Parede = { material.Rock, rgb(150, 102, 70) },
	Lava = { material.Neon, rgb(255, 95, 20) },
	Barra = { material.Neon, rgb(255, 60, 60) },
	Porta = { material.Neon, rgb(255, 196, 70) },
	Gelo = { material.Ice, rgb(170, 230, 255) },
	Viga = { material.Metal, rgb(160, 170, 185) },
	Trampolim = { material.Neon, rgb(255, 120, 210) },
	Nuvem = { material.SmoothPlastic, rgb(245, 248, 255) },
	Cristal = { material.Glass, rgb(150, 255, 235) },
	Esteira = { material.DiamondPlate, rgb(70, 74, 86) },
}

-- Peças que só atrapalham ou só marcam uma área: não colidem.
local SEM_COLISAO = { Zona = true, Barra = true }

local function lugar(p)
	return CFrame.new(origem + Vector3.new(p.x, p.y, p.z)) * CFrame.Angles(0, p.giro, 0)
end

local function aplicarExtras(peca, p)
	for _, tag in ipairs(p.tags or {}) do
		CollectionService:AddTag(peca, tag)
	end
	for nome, valor in pairs(p.atributos or {}) do
		peca:SetAttribute(nome, valor)
	end
end

local function criarTrelica(pai, p)
	local trelica = Instance.new("TrussPart")
	trelica.Name = "Trelica"
	trelica.Anchored = true
	trelica.Size = Vector3.new(p.sx, p.sy, p.sz)
	trelica.CFrame = lugar(p)
	trelica.Material = material.Metal
	trelica.Color = rgb(196, 170, 120)
	trelica.Parent = pai
	return trelica
end

local function criarPeca(pai, p, ambiente)
	if p.tipo == "Trelica" then
		return criarTrelica(pai, p)
	end
	local visual = APARENCIA[p.tipo] or CHAO[ambiente]
	local peca = Construtor.criarPeca(pai, {
		Name = p.tipo,
		Size = Vector3.new(p.sx, p.sy, p.sz),
		CFrame = lugar(p),
		Material = visual[1],
		Color = visual[2],
	})
	if p.tipo == "Zona" then
		peca.Transparency = 1
		peca.CastShadow = false
	end
	if SEM_COLISAO[p.tipo] then
		peca.CanCollide = false
		peca.CanQuery = false
		peca.CanTouch = p.tipo == "Barra" -- o cliente percebe o toque na barra
	end
	aplicarExtras(peca, p)
	if p.tipo == "Esteira" then
		-- Peça ancorada com velocidade carrega quem pisa: puxa para trás.
		peca.AssemblyLinearVelocity = -peca.CFrame.LookVector * p.atributos.Velocidade
	end
	return peca
end

-- CHECKPOINT 0 E VALE ------------------------------------------------------------
local indice = 0
for _, p in ipairs(subida.base) do
	if p.tipo == "Checkpoint" then
		local inicio = Construtor.criarCheckpoint(mundo, lugar(p), Vector3.new(p.sx, p.sy, p.sz), MUNDO, 0, cfg.Marcos[1].Dica)
		inicio:SetAttribute("Trecho", 0)
	end
end

-- Base do vale, abaixo da altura em que a queda devolve o jogador.
Construtor.criarPeca(mundo, {
	Name = "Vale",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(8, 440, 440),
	CFrame = CFrame.new(origem + Vector3.new(0, -48, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	Material = material.Grass,
	Color = rgb(79, 146, 92),
})

-- OS 10 MARCOS ------------------------------------------------------------------
local chegada
for m, marco in ipairs(subida.marcos) do
	local bloco = Construtor.criarBloco(pasta, "Marco_" .. m)
	bloco:SetAttribute("Marco", m)
	bloco:SetAttribute("Ambiente", cfg.Marcos[m].Ambiente)
	for _, p in ipairs(marco.pecas) do
		if p.tipo == "Checkpoint" then
			indice += 1
			local marcoDaLinha = p.atributos and p.atributos.Marco
			-- A dica fala do que vem depois deste checkpoint.
			local dica = cfg.Marcos[m].Dica
			if marcoDaLinha then
				dica = cfg.Marcos[m + 1] and cfg.Marcos[m + 1].Dica or "Você chegou a 1 km! Olhe a vista."
			end
			local checkpoint = Construtor.criarCheckpoint(bloco, lugar(p), Vector3.new(p.sx, p.sy, p.sz), MUNDO, indice, dica)
			if marcoDaLinha then
				checkpoint:SetAttribute("Marco", marcoDaLinha)
				Construtor.criarPlaca(checkpoint, string.format("%d m", marcoDaLinha * 100), 6)
			end
			checkpoint:SetAttribute("Trecho", indice)
			chegada = checkpoint
		else
			-- O trecho é o do último checkpoint antes da peça (sabotagem).
			local peca = criarPeca(bloco, p, cfg.Marcos[m].Ambiente)
			if peca.CanCollide then
				peca:SetAttribute("Trecho", indice)
			end
		end
	end
end

local ultimoBloco = pasta:FindFirstChild("Marco_" .. #subida.marcos)
Construtor.criarPortal(ultimoBloco, chegada.CFrame * CFrame.new(0, 5.75, -6), "Hub", Config.Mundos[MUNDO].Cor, "Voltar ao hub")
