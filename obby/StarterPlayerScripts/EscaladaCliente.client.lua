-- EscaladaCliente (LocalScript em StarterPlayerScripts)
-- Mecânicas dos marcos da Escalada que acontecem no aparelho do jogador:
--   Cai        cai (some) um pouco depois de pisar e volta depois
--   Ciclo      aparece e some no ritmo do relógio do servidor (portas, nuvens)
--   Invisivel  só aparece de perto, mas está sempre lá
--   Trampolim  lança para cima
--   PerigoMovel barra que gira; o toque é confirmado pelo servidor (Hazards)
-- Com StreamingEnabled as peças chegam e saem: tudo é acompanhado pelas tags.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Metas = require(ReplicatedStorage:WaitForChild("MetasEscalada"))

local player = Players.LocalPlayer
local tocouPerigo = ReplicatedStorage:WaitForChild("TocouPerigo")

local TRANSPARENTE = 0.85 -- quanto some uma plataforma desligada

local function raizDoJogador()
	local personagem = player.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not humanoide or humanoide.Health <= 0 then
		return nil
	end
	return personagem:FindFirstChild("HumanoidRootPart")
end

local function ehDoJogador(parte)
	local personagem = player.Character
	return personagem ~= nil and parte:IsDescendantOf(personagem)
end

-- Chama `preparar` para cada peça com a tag, inclusive as que chegam depois.
local function acompanhar(tag, preparar)
	CollectionService:GetInstanceAddedSignal(tag):Connect(preparar)
	for _, peca in ipairs(CollectionService:GetTagged(tag)) do
		task.spawn(preparar, peca)
	end
end

local function ligar(peca, ligada)
	peca.CanCollide = ligada
	peca.Transparency = ligada and 0 or TRANSPARENTE
end

-- CAI ------------------------------------------------------------------------------
acompanhar("Cai", function(peca)
	local caindo = false
	peca.Touched:Connect(function(outra)
		if caindo or not ehDoJogador(outra) then
			return
		end
		caindo = true
		task.wait(peca:GetAttribute("Atraso") or 0.6)
		if peca.Parent then
			ligar(peca, false)
		end
		task.wait(peca:GetAttribute("Volta") or 3)
		if peca.Parent then
			ligar(peca, true)
		end
		caindo = false
	end)
end)

-- TRAMPOLIM ------------------------------------------------------------------------
acompanhar("Trampolim", function(peca)
	local ultimo = 0
	peca.Touched:Connect(function(outra)
		local raiz = raizDoJogador()
		if not raiz or not ehDoJogador(outra) or os.clock() - ultimo < 0.3 then
			return
		end
		-- Só lança quem cai em cima, não quem encosta de lado.
		if raiz.Position.Y < peca.Position.Y + peca.Size.Y / 2 then
			return
		end
		ultimo = os.clock()
		local altura = peca:GetAttribute("Altura") or 14
		local v = raiz.AssemblyLinearVelocity
		raiz.AssemblyLinearVelocity = Vector3.new(v.X, math.sqrt(2 * workspace.Gravity * altura), v.Z)
	end)
end)

-- CICLO, INVISÍVEL E BARRAS (a cada quadro) ---------------------------------------
local ciclos, invisiveis, barras = {}, {}, {}

local function lista(tag, tabela, aoEntrar)
	acompanhar(tag, function(peca)
		tabela[peca] = aoEntrar and aoEntrar(peca) or true
	end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(peca)
		tabela[peca] = nil
	end)
end

lista("Ciclo", ciclos)
lista("Invisivel", invisiveis)
-- A barra gira em volta da posição em que foi colocada.
lista("PerigoMovel", barras, function(peca)
	return peca.CFrame
end)

local ultimoAviso = 0

RunService.Heartbeat:Connect(function()
	local agora = workspace:GetServerTimeNow()
	local raiz = raizDoJogador()

	for peca in pairs(ciclos) do
		local periodo = peca:GetAttribute("Periodo") or 4
		local fase = peca:GetAttribute("Fase") or 0
		local ligada = ((agora / periodo + fase) % 1) < (peca:GetAttribute("Ligada") or 0.5)
		if peca.CanCollide ~= ligada then
			ligar(peca, ligada)
		end
	end

	for peca in pairs(invisiveis) do
		local alcance = peca:GetAttribute("Distancia") or 14
		local distancia = raiz and (raiz.Position - peca.Position).Magnitude or math.huge
		peca.LocalTransparencyModifier = math.clamp((distancia - alcance) / 10, 0, 1)
	end

	for peca, base in pairs(barras) do
		local velocidade = peca:GetAttribute("Velocidade") or 90
		local fase = peca:GetAttribute("Fase") or 0
		local angulo = Metas.anguloBarra(agora, velocidade, fase)
		peca.CFrame = base * CFrame.Angles(0, angulo, 0)

		if raiz and os.clock() - ultimoAviso > 0.5 then
			local delta = raiz.Position - base.Position
			-- Os pés ficam uns 3 studs abaixo do centro: quem pula por cima escapa.
			if delta.Y > -3 and delta.Y < 3.4 then
				local _, giro = base:ToEulerAnglesYXZ()
				local comprimento = peca:GetAttribute("Comprimento") or peca.Size.X
				if Metas.pertoDaBarra(delta.X, delta.Z, giro + angulo, comprimento, 1.5) then
					ultimoAviso = os.clock()
					tocouPerigo:FireServer(peca)
				end
			end
		end
	end
end)
