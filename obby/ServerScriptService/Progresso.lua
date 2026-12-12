-- Progresso (ModuleScript em ServerScriptService)
-- Guarda em que mundo e checkpoint cada jogador está, teleporta e salva.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local Progresso = {}

local dados = {} -- [player] = { podeSalvar, mundo, melhor = {}, concluidos = {} }
local checkpoints = {} -- [mundo][indice] = Part
local totais = {} -- [mundo] = índice do último checkpoint

local aviso = Instance.new("RemoteEvent")
aviso.Name = "Aviso"
aviso.Parent = ReplicatedStorage

-- O DataStore só funciona em jogo publicado e com acesso à API liberado.
-- Sem ele o jogo roda normalmente, só não salva entre sessões.
local temLoja, loja = pcall(function()
	return DataStoreService:GetDataStore("Obby3Mundos_v1")
end)
if not temLoja then
	warn("[Obby] DataStore indisponível, o progresso não será salvo:", loja)
end

local function chave(player)
	return "jogador_" .. player.UserId
end

local function teleportar(player, destino)
	local personagem = player.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if not raiz then
		return
	end
	raiz.AssemblyLinearVelocity = Vector3.zero
	raiz.AssemblyAngularVelocity = Vector3.zero
	personagem:PivotTo(destino * CFrame.new(0, 4, 0))
end

local function contarConcluidos(d)
	local total = 0
	for _ in pairs(d.concluidos) do
		total += 1
	end
	return total
end

-- Publica o estado em atributos, que o HUD do cliente lê.
local function atualizarHud(player)
	local d = dados[player]
	local indice = d.mundo and (d.melhor[d.mundo] or 0) or 0
	local parte = d.mundo and checkpoints[d.mundo] and checkpoints[d.mundo][indice]

	player:SetAttribute("Checkpoint", indice)
	player:SetAttribute("TotalCheckpoints", d.mundo and totais[d.mundo] or 0)
	player:SetAttribute("Dica", parte and parte:GetAttribute("Dica") or "")
	-- Progresso salvo de cada mundo, para os cartões do hub.
	for mundo in pairs(Config.Mundos) do
		player:SetAttribute("Progresso_" .. mundo, d.melhor[mundo] or 0)
		player:SetAttribute("Total_" .. mundo, totais[mundo] or 0)
		player:SetAttribute("Concluido_" .. mundo, d.concluidos[mundo] == true)
	end
	player:SetAttribute("Mundo", d.mundo)

	local placar = player:FindFirstChild("leaderstats")
	if placar then
		placar.Fase.Value = indice
		placar.Mundos.Value = contarConcluidos(d)
	end
end

local function pontoAtual(player)
	local d = dados[player]
	local parte = d and d.mundo and checkpoints[d.mundo][d.melhor[d.mundo] or 0]
	if parte then
		return parte.CFrame
	end
	return CFrame.new(Config.Hub.Origem)
end

function Progresso.voltarAoCheckpoint(player)
	teleportar(player, pontoAtual(player))
end

function Progresso.alturaAtual(player)
	return pontoAtual(player).Position.Y
end

function Progresso.irParaHub(player)
	local d = dados[player]
	if not d then
		return
	end
	d.mundo = nil
	atualizarHud(player)
	Progresso.voltarAoCheckpoint(player)
end

function Progresso.irParaMundo(player, mundo)
	local d = dados[player]
	if not d or not checkpoints[mundo] then
		return
	end
	-- Quem já terminou o mundo recomeça do início.
	if (d.melhor[mundo] or 0) >= totais[mundo] then
		d.melhor[mundo] = 0
	end
	d.mundo = mundo
	atualizarHud(player)
	Progresso.voltarAoCheckpoint(player)
end

function Progresso.salvar(player)
	local d = dados[player]
	if not d or not d.podeSalvar then
		return
	end
	local ok, erro = pcall(function()
		loja:SetAsync(chave(player), { melhor = d.melhor, concluidos = d.concluidos })
	end)
	if not ok then
		warn("[Obby] Não consegui salvar " .. player.Name .. ":", erro)
	end
end

local function tocouCheckpoint(player, mundo, indice)
	local d = dados[player]
	-- Só vale o próximo da fila: evita pular fases.
	if not d or d.mundo ~= mundo or indice ~= (d.melhor[mundo] or 0) + 1 then
		return
	end
	d.melhor[mundo] = indice
	if indice == totais[mundo] then
		d.concluidos[mundo] = true
		-- O HudCliente monta o texto: (tipo, mundo, índice do checkpoint).
		aviso:FireClient(player, "Concluido", mundo)
		task.spawn(Progresso.salvar, player)
	else
		aviso:FireClient(player, "Checkpoint", mundo, indice)
	end
	atualizarHud(player)
end

-- Dono da peça, se ela for do personagem atual e vivo de um jogador.
-- Partes de um corpo que já morreu não pegam checkpoint nem entram em portal.
function Progresso.jogadorDe(parte)
	local modelo = parte:FindFirstAncestorOfClass("Model")
	local player = modelo and Players:GetPlayerFromCharacter(modelo)
	local humanoide = player and modelo:FindFirstChildOfClass("Humanoid")
	if humanoide and humanoide.Health > 0 then
		return player
	end
	return nil
end

function Progresso.registrarCheckpoint(parte, mundo, indice)
	checkpoints[mundo] = checkpoints[mundo] or {}
	checkpoints[mundo][indice] = parte
	totais[mundo] = math.max(totais[mundo] or 0, indice)

	parte.Touched:Connect(function(outra)
		local player = Progresso.jogadorDe(outra)
		if player then
			tocouCheckpoint(player, mundo, indice)
		end
	end)
end

function Progresso.entrou(player)
	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for _, nome in ipairs({ "Fase", "Mundos" }) do
		local valor = Instance.new("IntValue")
		valor.Name = nome
		valor.Parent = placar
	end
	placar.Parent = player

	local salvo
	local carregou = false
	if temLoja then
		local ok, resultado = pcall(function()
			return loja:GetAsync(chave(player))
		end)
		carregou = ok
		if ok then
			salvo = resultado
		else
			warn("[Obby] Não consegui carregar " .. player.Name .. ":", resultado)
		end
	end
	if not player.Parent then
		return -- saiu enquanto carregava
	end

	salvo = salvo or {}
	dados[player] = {
		-- Se a leitura falhou, não salva, para não apagar o progresso antigo.
		podeSalvar = carregou,
		mundo = nil,
		melhor = salvo.melhor or {},
		concluidos = salvo.concluidos or {},
	}
	atualizarHud(player)
end

function Progresso.saiu(player)
	Progresso.salvar(player)
	dados[player] = nil
end

return Progresso
