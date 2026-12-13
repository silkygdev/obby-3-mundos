-- Poderes (ModuleScript em ServerScriptService)
-- Os power-ups de sabotagem. O servidor decide tudo: posse, espera, alvo,
-- hub e proteções (RegrasSabotagem). Ao cliente do alvo vai só o efeito, pelo
-- evento Sabotado, porque o personagem é movido pelo aparelho de cada jogador.
--
-- Atributos do jogador que o cliente lê:
--   MarcadoAte, ProtegidoAte, AuraAte  hora (relógio do servidor) do fim
--   Escudo                             true enquanto o escudo estiver ligado
--   Espera_<Id>                        hora em que o item fixo libera
--   Passe_<Id>                         true se comprou o passe

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))
local Regras = require(script.Parent:WaitForChild("RegrasSabotagem"))

local Poderes = {}

local INTERVALO_PEDIDOS = 0.3 -- segundos entre dois usos do mesmo jogador
local ANGULO_TACO = 80 -- graus para cada lado, à frente
local ANGULO_LONGE = 60
local PROTECAO_AO_CHEGAR = 3

local sabotado = Instance.new("RemoteEvent")
sabotado.Name = "Sabotado"
sabotado.Parent = ReplicatedStorage

local passes = {} -- [player] = { [id] = boolean }
local ultimoPedido = {}

local function agora()
	return workspace:GetServerTimeNow()
end

local function raizDe(player)
	local personagem = player.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if humanoide and raiz and humanoide.Health > 0 then
		return raiz
	end
	return nil
end

local function horizontal(v)
	local h = Vector3.new(v.X, 0, v.Z)
	return h.Magnitude > 0.01 and h.Unit or Vector3.new(0, 0, -1)
end

-- PASSES -----------------------------------------------------------------------
function Poderes.temPasse(player, id)
	local numero = Config.Loja.Robux.Passes[id]
	if not numero or numero == 0 then
		return false
	end
	passes[player] = passes[player] or {}
	if passes[player][id] == nil then
		local ok, tem = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, numero)
		if not ok then
			return false -- tenta de novo na próxima vez
		end
		passes[player][id] = tem
		player:SetAttribute("Passe_" .. id, tem)
	end
	return passes[player][id]
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, numero, comprou)
	if not comprou then
		return
	end
	for id, n in pairs(Config.Loja.Robux.Passes) do
		if n == numero then
			passes[player] = passes[player] or {}
			passes[player][id] = true
			player:SetAttribute("Passe_" .. id, true)
		end
	end
end)

local function entrou(player)
	for id in pairs(Config.Loja.Robux.Passes) do
		Poderes.temPasse(player, id)
	end
end
Players.PlayerAdded:Connect(entrou)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(entrou, player)
end
Players.PlayerRemoving:Connect(function(player)
	passes[player] = nil
	ultimoPedido[player] = nil
end)

-- ACERTO -----------------------------------------------------------------------
local function estado(player)
	return {
		noHub = Progresso.mundoAtual(player) == nil,
		protegidoAte = player:GetAttribute("ProtegidoAte") or 0,
		escudo = player:GetAttribute("Escudo") == true,
		auraAte = player:GetAttribute("AuraAte") or 0,
	}
end

-- Tenta aplicar o efeito no alvo. Devolve se o golpe contou (o escudo também
-- conta: ele se gasta) e, se não contou, o motivo.
local function sabotar(atacante, alvo, item, dados)
	if alvo == atacante then
		return false
	end
	local pode, motivo = Regras.podeSabotar(estado(alvo), agora())
	if not pode then
		if motivo == "escudo" then
			alvo:SetAttribute("Escudo", nil)
			Progresso.avisar(alvo, "Bloqueado", atacante.Name, item.Nome)
			Progresso.avisar(atacante, "Bloqueou", alvo.Name)
			return true
		end
		return false, motivo
	end
	alvo:SetAttribute("MarcadoAte", Regras.marcadoAte(agora(), item.Duracao or 0))
	dados = dados or {}
	dados.De = atacante.Name
	dados.Item = item.Nome
	dados.Duracao = item.Duracao
	dados.Forca = item.Forca
	sabotado:FireClient(alvo, item.Id, dados)
	return true
end

-- Outros jogadores vivos no mesmo mundo: { id = player, pos = Vector3 }.
local function vizinhos(player)
	local lista = {}
	local mundo = Progresso.mundoAtual(player)
	for _, outro in ipairs(Players:GetPlayers()) do
		local raiz = outro ~= player and Progresso.mundoAtual(outro) == mundo and raizDe(outro)
		if raiz then
			table.insert(lista, { id = outro, pos = raiz.Position })
		end
	end
	return lista
end

local function alvoAFrente(player, raiz, alcance, angulo)
	return Regras.alvoMaisProximo(raiz.Position, raiz.CFrame.LookVector, vizinhos(player), alcance, angulo)
end

local MOTIVOS = {
	hub = "Não dá para sabotar no hub.",
	protegido = "Ele acabou de chegar. Espere um pouco.",
	aura = "A aura dele bloqueou.",
}

local function resposta(acertou, motivo)
	if acertou then
		return true
	end
	return false, MOTIVOS[motivo] or "Não deu."
end

-- EFEITOS ----------------------------------------------------------------------
local efeitos = {}

function efeitos.Taco(player, raiz, item)
	local alvo = alvoAFrente(player, raiz, item.Alcance, ANGULO_TACO)
	if not alvo then
		return false, "Chegue mais perto de alguém."
	end
	local dir = horizontal(raizDe(alvo).Position - raiz.Position)
	return resposta(sabotar(player, alvo, item, { Impulso = dir * 70 + Vector3.new(0, 40, 0) }))
end

function efeitos.Bomba(player, raiz, item)
	local alvo = alvoAFrente(player, raiz, item.Alcance, ANGULO_LONGE)
	if not alvo then
		return false, "Ninguém à sua frente."
	end
	local centro = raizDe(alvo).Position
	local explosao = Instance.new("Explosion")
	explosao.Position = centro
	explosao.BlastPressure = 0
	explosao.DestroyJointRadiusPercent = 0
	explosao.BlastRadius = item.Raio
	explosao.Parent = workspace
	local algum, motivo = false, nil
	for _, c in ipairs(vizinhos(player)) do
		if (c.pos - centro).Magnitude <= item.Raio then
			local dir = horizontal(c.pos - centro)
			local acertou, porque = sabotar(player, c.id, item, { Impulso = dir * 60 + Vector3.new(0, 35, 0) })
			algum = algum or acertou
			motivo = motivo or porque
		end
	end
	-- A bomba explodiu: gasta a vez mesmo que todos estivessem protegidos.
	return true, not algum and MOTIVOS[motivo] or nil
end

function efeitos.Gancho(player, raiz, item)
	local alvo = alvoAFrente(player, raiz, item.Alcance, ANGULO_LONGE)
	if not alvo then
		return false, "Ninguém à sua frente."
	end
	-- Voo em arco que termina 6 studs atrás de quem puxou.
	local daqui = raizDe(alvo).Position
	local distancia = Vector3.new(raiz.Position.X - daqui.X, 0, raiz.Position.Z - daqui.Z).Magnitude + 6
	local subida = 35
	local tempo = 2 * subida / workspace.Gravity
	local dir = horizontal(raiz.Position - daqui)
	return resposta(sabotar(player, alvo, item, { Impulso = dir * (distancia / tempo) + Vector3.new(0, subida, 0) }))
end

function efeitos.Aura(player, raiz, item)
	local fim = agora() + item.Duracao
	player:SetAttribute("AuraAte", fim)

	local anel = Instance.new("Part")
	anel.Name = "Aura"
	anel.Shape = Enum.PartType.Cylinder
	anel.Size = Vector3.new(0.3, item.Raio * 2, item.Raio * 2)
	anel.CFrame = raiz.CFrame * CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.rad(90))
	anel.Material = Enum.Material.Neon
	anel.Color = item.Cor
	anel.Transparency = 0.55
	anel.CanCollide = false
	anel.CanQuery = false
	anel.CanTouch = false
	anel.Massless = true
	anel.CastShadow = false
	local solda = Instance.new("WeldConstraint")
	solda.Part0 = raiz
	solda.Part1 = anel
	solda.Parent = anel
	anel.Parent = raiz.Parent
	local luz = Instance.new("PointLight")
	luz.Color = item.Cor
	luz.Range = item.Raio * 1.5
	luz.Parent = anel

	task.spawn(function()
		local ultimo = {} -- [player] = hora do último empurrão
		while agora() < fim and anel.Parent and raizDe(player) do
			local centro = raizDe(player).Position
			for _, c in ipairs(vizinhos(player)) do
				if (c.pos - centro).Magnitude <= item.Raio and agora() - (ultimo[c.id] or 0) > 1 then
					ultimo[c.id] = agora()
					local dir = horizontal(c.pos - centro)
					sabotar(player, c.id, item, { Impulso = dir * 50 + Vector3.new(0, 25, 0) })
				end
			end
			task.wait(0.2)
		end
		anel:Destroy()
	end)
	return true
end

function efeitos.Banana(player, raiz, item)
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = { player.Character }
	filtro.CollisionGroup = "Jogadores"
	filtro.RespectCanCollide = true
	local chao = workspace:Raycast(raiz.Position, Vector3.new(0, -8, 0), filtro)
	if not chao then
		return false, "Pise no chão para soltar a banana."
	end
	local casca = Instance.new("Part")
	casca.Name = "Banana"
	casca.Size = Vector3.new(2, 0.4, 1.2)
	casca.CFrame = CFrame.new(chao.Position + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
	casca.Anchored = true
	casca.CanCollide = false
	casca.Material = Enum.Material.SmoothPlastic
	casca.Color = item.Cor
	casca.Parent = workspace
	local usada = false
	casca.Touched:Connect(function(outra)
		local vitima = not usada and Progresso.jogadorDe(outra)
		if not vitima or vitima == player then
			return
		end
		local raizVitima = raizDe(vitima)
		if raizVitima and sabotar(player, vitima, item, {
			Impulso = raizVitima.CFrame.LookVector * 40 + Vector3.new(0, 10, 0),
			Escorrega = true,
		}) then
			usada = true
			casca:Destroy()
		end
	end)
	task.delay(item.Fica, function()
		if casca.Parent then
			casca:Destroy()
		end
	end)
	return true
end

local function efeitoNoAlvo(player, raiz, item)
	local alvo = alvoAFrente(player, raiz, item.Alcance, ANGULO_LONGE)
	if not alvo then
		return false, "Ninguém à sua frente."
	end
	return resposta(sabotar(player, alvo, item))
end
efeitos.Congelar = efeitoNoAlvo
efeitos.Inverter = efeitoNoAlvo
efeitos.Tomate = efeitoNoAlvo
efeitos.Peso = efeitoNoAlvo

function efeitos.Escudo(player)
	if player:GetAttribute("Escudo") then
		return false, "Seu escudo já está ligado."
	end
	player:SetAttribute("Escudo", true)
	return true
end

-- USO --------------------------------------------------------------------------
-- Devolve se deu certo e, se não deu, o motivo para mostrar na tela. Um
-- segundo texto com o sucesso é um recado (por exemplo, todos protegidos).
function Poderes.usar(player, id)
	local item = Catalogo.item(id)
	local raiz = raizDe(player)
	local momento = os.clock()
	if os.clock() - (ultimoPedido[player] or 0) < INTERVALO_PEDIDOS then
		return false, "Calma!"
	end
	ultimoPedido[player] = momento
	if not item or not raiz or not efeitos[id] then
		return false, "Não dá para usar agora."
	elseif not Progresso.mundoAtual(player) then
		return false, "Entre em um mundo para usar."
	end

	if item.Tipo == "Fixo" then
		if not Poderes.temPasse(player, id) then
			return false, "Compre na loja para usar."
		end
		local falta = Catalogo.faltam(player, "Espera_" .. id)
		if falta > 0 then
			return false, "Espere " .. math.ceil(falta) .. " s."
		end
	elseif (player:GetAttribute("Item_" .. id) or 0) < 1 then
		return false, "Você não tem este power-up."
	end

	local ok, recado = efeitos[id](player, raiz, item)
	if not ok then
		return false, recado
	end
	if item.Tipo == "Fixo" then
		player:SetAttribute("Espera_" .. id, agora() + item.Espera)
	else
		Progresso.gastarItem(player, id)
	end
	return true, recado
end

-- QUEDA MARCADA ----------------------------------------------------------------
local function marcado(player)
	return (player:GetAttribute("MarcadoAte") or 0) > agora()
end

local function tirarMarca(player)
	player:SetAttribute("MarcadoAte", nil)
end

-- Queda no vazio ou morte enquanto marcado: volta 1 checkpoint.
function Poderes.aoCair(player)
	if not marcado(player) then
		return
	end
	tirarMarca(player)
	local atual = Progresso.checkpointAtual(player)
	if atual then
		Progresso.penalizar(player, Regras.checkpointDepoisDaQueda(atual, nil))
	end
end

-- O laço de queda do Checkpoints pergunta antes de levar o jogador de volta:
-- quem está marcado cai até pousar, a não ser que já esteja abaixo do começo
-- do mundo (aí não há plataforma nenhuma embaixo).
function Poderes.deixarCair(player, raiz)
	return marcado(player) and raiz.Position.Y > Progresso.alturaDoInicio(player) - Config.QuedaMaxima
end

function Poderes.proteger(player, segundos)
	player:SetAttribute("ProtegidoAte", agora() + segundos)
end
Progresso.aoTeleportar = function(player)
	Poderes.proteger(player, PROTECAO_AO_CHEGAR)
end

-- Onde o jogador marcado pousa. Uma peça do percurso de um trecho anterior
-- vira o checkpoint dele; uma peça sem trecho (o chão do vale) conta como
-- queda no vazio.
local filtroPouso = RaycastParams.new()
filtroPouso.FilterType = Enum.RaycastFilterType.Exclude
-- O grupo dos jogadores não colide com ele mesmo: assim o raio atravessa o
-- corpo dos outros. Peças sem colisão (casca de banana) também não contam.
filtroPouso.CollisionGroup = "Jogadores"
filtroPouso.RespectCanCollide = true
task.spawn(function()
	while true do
		task.wait(0.2)
		for _, player in ipairs(Players:GetPlayers()) do
			local raiz = marcado(player) and raizDe(player)
			if raiz and math.abs(raiz.AssemblyLinearVelocity.Y) < 2 then
				filtroPouso.FilterDescendantsInstances = { player.Character }
				local chao = workspace:Raycast(raiz.Position, Vector3.new(0, -3.6, 0), filtroPouso)
				local atual = Progresso.checkpointAtual(player)
				if chao and atual then
					local trecho = chao.Instance:GetAttribute("Trecho")
					if trecho == nil then
						Poderes.aoCair(player)
						task.spawn(Progresso.voltarAoCheckpoint, player)
					elseif trecho < atual then
						tirarMarca(player)
						Progresso.penalizar(player, Regras.checkpointDepoisDaQueda(atual, trecho))
					end
				end
			end
		end
	end
end)

return Poderes
