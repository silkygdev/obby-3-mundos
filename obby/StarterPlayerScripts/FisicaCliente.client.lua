-- FisicaCliente (LocalScript em StarterPlayerScripts)
-- Aplica gravidade baixa, gelo, vento e plataformas móveis ao jogador local.
-- O movimento das plataformas sai do relógio do servidor, então todos os
-- jogadores veem a mesma posição.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local fisica = Config.Fisica

local player = Players.LocalPlayer
local controles = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()

local humanoide, raiz, antiGravidade
local filtro = RaycastParams.new()
filtro.FilterType = Enum.RaycastFilterType.Exclude

local noGelo = false
local deslize = Vector3.zero -- direção e intensidade (0 a 1) do movimento no gelo

local personagemPreparado = nil

local function prepararPersonagem(personagem)
	-- CharacterAdded e a checagem inicial podem chegar com o mesmo personagem:
	-- prepara uma vez só, senão ficam duas forças de gravidade nele.
	if personagem == personagemPreparado then
		return
	end
	personagemPreparado = personagem
	humanoide, raiz, antiGravidade = nil, nil, nil
	noGelo = false

	local novoHumanoide = personagem:WaitForChild("Humanoid", 10)
	local novaRaiz = personagem:WaitForChild("HumanoidRootPart", 10)
	-- Se o jogador renasceu durante a espera, este personagem já é velho.
	if not novoHumanoide or not novaRaiz or personagem ~= player.Character then
		return
	end

	local ponto = Instance.new("Attachment")
	ponto.Parent = novaRaiz
	local forca = Instance.new("VectorForce")
	forca.Attachment0 = ponto
	forca.RelativeTo = Enum.ActuatorRelativeTo.World
	forca.ApplyAtCenterOfMass = true
	forca.Force = Vector3.zero
	forca.Parent = novaRaiz

	filtro.FilterDescendantsInstances = { personagem }
	humanoide, raiz, antiGravidade = novoHumanoide, novaRaiz, forca
end

player.CharacterAdded:Connect(prepararPersonagem)
if player.Character then
	task.spawn(prepararPersonagem, player.Character)
end

-- Peça em que o jogador está pisando, ou nil se estiver no ar.
local function acharChao()
	if humanoide.FloorMaterial == Enum.Material.Air then
		return nil
	end
	local resultado = workspace:Blockcast(CFrame.new(raiz.Position), Vector3.new(2, 1, 1), Vector3.new(0, -7, 0), filtro)
	return resultado and resultado.Instance
end

-- Soma as regras de todas as zonas em que o jogador está.
local function lerZonas()
	local gravidade, vento = 1, 0
	for _, zona in ipairs(CollectionService:GetTagged("ZonaFisica")) do
		local p = zona.CFrame:PointToObjectSpace(raiz.Position)
		local meio = zona.Size / 2
		if math.abs(p.X) <= meio.X and math.abs(p.Y) <= meio.Y and math.abs(p.Z) <= meio.Z then
			gravidade = zona:GetAttribute("Gravidade") or gravidade
			vento = zona:GetAttribute("Vento") or vento
		end
	end
	return gravidade, vento
end

-- PLATAFORMAS MÓVEIS -----------------------------------------------------------
local bases = {} -- posição original de cada peça
-- Na Escalada as peças entram e saem com o carregamento por partes: esquece
-- as que saíram, para não guardar peça destruída.
for _, tag in ipairs({ "Gira", "Flutua" }) do
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(peca)
		bases[peca] = nil
	end)
end

local function mover(peca, deslocamento, chao)
	local base = bases[peca]
	if not base then
		base = peca.CFrame
		bases[peca] = base
	end
	local antes = peca.CFrame
	local depois = base * deslocamento
	peca.CFrame = depois
	-- Uma peça ancorada não carrega ninguém sozinha: levamos o jogador junto.
	if peca == chao then
		raiz.CFrame = depois * antes:Inverse() * raiz.CFrame
	end
end

local function moverPlataformas(agora, chao)
	for _, peca in ipairs(CollectionService:GetTagged("Gira")) do
		local graus = (agora * peca:GetAttribute("Velocidade")) % 360
		mover(peca, CFrame.Angles(0, math.rad(graus), 0), chao)
	end
	for _, peca in ipairs(CollectionService:GetTagged("Flutua")) do
		local fase = (agora / peca:GetAttribute("Periodo") + peca:GetAttribute("Fase")) % 1
		mover(peca, CFrame.new(0, math.sin(fase * 2 * math.pi) * peca:GetAttribute("Altura"), 0), chao)
	end
end

-- VENTO ------------------------------------------------------------------------
local rajadaAntes

local function atualizarVento(agora, vento, chao, dt, firme)
	local ciclo = agora % (fisica.VentoCalmo + fisica.VentoLigado)
	local rajada = ciclo >= fisica.VentoCalmo

	if rajada ~= rajadaAntes then
		rajadaAntes = rajada
		for _, particulas in ipairs(CollectionService:GetTagged("ParticulasVento")) do
			particulas.Enabled = rajada
		end
	end

	local texto, tipo = nil, nil
	if vento ~= 0 then
		local seta = vento > 0 and "»»»" or "«««"
		if rajada then
			texto, tipo = seta .. " VENTO " .. seta, "Rajada"
		elseif fisica.VentoCalmo - ciclo < 0.7 then
			texto, tipo = "Vem rajada! " .. seta, "Aviso"
		else
			texto, tipo = "Calmaria: pule!", "Calmo"
		end
		if rajada and not firme then
			local intensidade = chao and fisica.VentoNoChao or 1
			raiz.CFrame += Vector3.new(vento * intensidade * dt, 0, 0)
		end
	end
	-- Atributos locais: o HudCliente mostra na tela. O tipo escolhe a cor.
	player:SetAttribute("AlertaTipo", tipo)
	player:SetAttribute("Alerta", texto)
end

RunService.PreSimulation:Connect(function(dt)
	local agora = workspace:GetServerTimeNow()
	local vivo = raiz and raiz.Parent and humanoide.Health > 0
	if not vivo then
		moverPlataformas(agora, nil)
		-- Morto ou renascendo: o aviso de vento do corpo antigo sai da tela.
		player:SetAttribute("Alerta", nil)
		return
	end

	local chao = acharChao()
	local gravidade, vento = lerZonas()

	antiGravidade.Force = Vector3.new(0, raiz.AssemblyMass * workspace.Gravity * (1 - gravidade), 0)
	moverPlataformas(agora, chao)
	local firme = Catalogo.ativo(player, "PassoFirme") -- power-up da loja
	atualizarVento(agora, vento, chao, dt, firme)

	-- No ar, mantém o estado: quem pula do gelo continua deslizando.
	if firme then
		noGelo = false
	elseif chao then
		local gelo = CollectionService:HasTag(chao, "Gelo")
		if gelo and not noGelo then
			local v = raiz.AssemblyLinearVelocity
			deslize = Vector3.new(v.X, 0, v.Z) / math.max(humanoide.WalkSpeed, 1)
			if deslize.Magnitude > 1 then
				deslize = deslize.Unit
			end
		end
		noGelo = gelo
	end
end)

-- GELO -------------------------------------------------------------------------
-- Roda logo depois dos controles padrão e troca a direção pedida por uma que
-- muda devagar. Funciona igual em teclado, celular e controle.
RunService:BindToRenderStep("ObbyGelo", Enum.RenderPriority.Input.Value + 10, function(dt)
	if not noGelo or not humanoide or humanoide.Health <= 0 then
		return
	end
	local _, giro = workspace.CurrentCamera.CFrame:ToOrientation()
	local pedido = CFrame.Angles(0, giro, 0):VectorToWorldSpace(controles:GetMoveVector())
	if pedido.Magnitude > 1 then
		pedido = pedido.Unit
	end
	deslize = deslize:Lerp(pedido, 1 - math.exp(-fisica.Aderencia * dt))
	humanoide:Move(deslize, false)
end)
