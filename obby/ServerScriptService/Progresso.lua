-- Progresso (ModuleScript em ServerScriptService)
-- Guarda em que mundo e checkpoint cada jogador está, as moedas e os power-ups
-- comprados. Também teleporta e salva.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RegrasSave = require(script.Parent:WaitForChild("RegrasSave"))
local RegrasSabotagem = require(script.Parent:WaitForChild("RegrasSabotagem"))

local Progresso = {}

-- [player] = { podeSalvar, mundo, melhor = {}, concluidos = {}, marcos = {}, moedas, itens = {} }
local dados = {}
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
	-- Avisa o cliente (câmera) que o jogador chegou a um checkpoint.
	player:SetAttribute("Chegada", (player:GetAttribute("Chegada") or 0) + 1)
	if Progresso.aoTeleportar then
		Progresso.aoTeleportar(player) -- o Poderes dá uns segundos de proteção
	end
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
	player:SetAttribute("Recorde_Escalada", (d.marcos.Escalada or 0) * 100) -- em metros
	player:SetAttribute("Moedas", d.moedas)
	for _, item in ipairs(Config.Loja.Itens) do
		player:SetAttribute("Item_" .. item.Id, d.itens[item.Id] or 0)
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

-- [player] = true enquanto um teleporte espera a área carregar.
local teleportando = {}

-- Com StreamingEnabled, um checkpoint alto pode ainda não ter chegado ao
-- aparelho do jogador: pede para carregar a área antes de levar ele até lá.
-- Pedidos durante a espera (o laço de queda roda a cada 0,2 s, o renascer
-- também chama) viram um só. Só carrega de novo se o destino mudou na espera,
-- por exemplo por um portal ou um "Pular Trecho".
function Progresso.voltarAoCheckpoint(player)
	if teleportando[player] then
		return
	end
	teleportando[player] = true
	local ok, erro = pcall(function()
		local pronto
		repeat
			local destino = pontoAtual(player)
			pcall(player.RequestStreamAroundAsync, player, destino.Position, 5)
			pronto = pontoAtual(player) == destino
			if pronto and player.Parent then
				teleportar(player, destino)
			end
		until pronto
	end)
	teleportando[player] = nil
	if not ok then
		warn("[Obby] Não consegui levar " .. player.Name .. " ao checkpoint:", erro)
	end
end

function Progresso.alturaAtual(player)
	return pontoAtual(player).Position.Y
end

-- Altura do checkpoint 0 do mundo atual (ou do hub).
function Progresso.alturaDoInicio(player)
	local d = dados[player]
	local parte = d and d.mundo and checkpoints[d.mundo][0]
	return parte and parte.Position.Y or Config.Hub.Origem.Y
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
		d.pagoAte[mundo] = 0
	end
	d.mundo = mundo
	atualizarHud(player)
	Progresso.voltarAoCheckpoint(player)
end

function Progresso.salvar(player)
	local d = dados[player]
	if not d or not d.podeSalvar then
		return false
	end
	local ok, erro = pcall(function()
		loja:SetAsync(chave(player), RegrasSave.empacotar(d))
	end)
	if not ok then
		warn("[Obby] Não consegui salvar " .. player.Name .. ":", erro)
	end
	return ok
end

-- Para as compras por Robux: o save já carregou? Dá para salvar?
function Progresso.estadoDoSave(player)
	local d = dados[player]
	return {
		carregado = d ~= nil,
		podeSalvar = d ~= nil and d.podeSalvar == true,
		studio = RunService:IsStudio(),
	}
end

-- Se o checkpoint é a linha de um marco (100 m, 200 m...), guarda o recorde e
-- devolve o marco novo e as moedas dele. Marco já alcançado não dá nada.
local function alcancouMarco(player, mundo, indice)
	local d = dados[player]
	local parte = checkpoints[mundo] and checkpoints[mundo][indice]
	local marco = parte and parte:GetAttribute("Marco")
	local recorde, ganho = RegrasSave.premioDeMarco(d.marcos[mundo] or 0, marco, Config.Loja.PorMarco, false)
	if recorde == (d.marcos[mundo] or 0) then
		return nil, 0
	end
	d.marcos[mundo] = recorde
	return recorde, ganho
end

local function tocouCheckpoint(player, mundo, indice)
	local d = dados[player]
	-- Só vale o próximo da fila: evita pular fases.
	if not d or d.mundo ~= mundo or indice ~= (d.melhor[mundo] or 0) + 1 then
		return
	end
	d.melhor[mundo] = indice
	local final = indice == totais[mundo]
	-- Quem foi derrubado por sabotagem e refaz o caminho não ganha de novo.
	local paga = RegrasSabotagem.pagaCheckpoint(indice, d.pagoAte[mundo])
	d.pagoAte[mundo] = math.max(d.pagoAte[mundo] or 0, indice)
	local ganho = paga and Config.Loja.PorCheckpoint or 0
	if final and paga then
		ganho += d.concluidos[mundo] and Config.Loja.PorMundoRepetido or Config.Loja.PorMundo
		d.concluidos[mundo] = true
	end
	local marco, premio = alcancouMarco(player, mundo, indice)
	d.moedas += ganho + premio
	-- O HudCliente monta o texto: (tipo, mundo, índice ou marco, moedas).
	if final then
		aviso:FireClient(player, "Concluido", mundo, indice, ganho + premio)
	elseif marco then
		aviso:FireClient(player, "Marco", mundo, marco, ganho + premio)
	else
		aviso:FireClient(player, "Checkpoint", mundo, indice, ganho)
	end
	atualizarHud(player)
	-- Salva logo ao terminar ou bater um recorde, para não perder se o servidor cair.
	if final or marco then
		task.spawn(Progresso.salvar, player)
	end
end

-- LOJA E POWER-UPS -------------------------------------------------------------
function Progresso.avisar(player, tipo, ...)
	aviso:FireClient(player, tipo, ...)
end

-- Chave do mundo em que o jogador está, ou nil no hub.
function Progresso.mundoAtual(player)
	local d = dados[player]
	return d and d.mundo
end

-- Devolve se deu certo e o texto que aparece na loja. Só compras por moedas.
function Progresso.comprar(player, id, preco)
	local d = dados[player]
	if not d then
		return false, "Seu progresso ainda está carregando."
	elseif not Catalogo.aVenda(id) or not preco then
		return false, "Este item não está à venda agora."
	elseif (d.itens[id] or 0) >= Config.Loja.MaximoPorItem then
		return false, "Você já tem o máximo deste power-up."
	elseif d.moedas < preco then
		return false, "Faltam " .. (preco - d.moedas) .. " moedas."
	end
	d.moedas -= preco
	d.itens[id] = (d.itens[id] or 0) + 1
	atualizarHud(player)
	return true, "Compra feita! Use dentro de um mundo."
end

-- Põe usos no estoque (compra por Robux). Devolve quantos couberam.
function Progresso.darItem(player, id, usos)
	local d = dados[player]
	if not d then
		return 0
	end
	local cabe = math.max(Config.Loja.MaximoPorItem - (d.itens[id] or 0), 0)
	local entra = math.min(usos, cabe)
	d.itens[id] = (d.itens[id] or 0) + entra
	atualizarHud(player)
	return entra
end

function Progresso.darMoedas(player, valor)
	local d = dados[player]
	if not d then
		return false
	end
	d.moedas += valor
	atualizarHud(player)
	return true
end

-- Tira um power-up do estoque. Devolve false se não houver nenhum.
function Progresso.gastarItem(player, id)
	local d = dados[player]
	if not d or (d.itens[id] or 0) < 1 then
		return false
	end
	d.itens[id] -= 1
	atualizarHud(player)
	return true
end

-- Índice do checkpoint em que o jogador está no mundo atual, ou nil no hub.
function Progresso.checkpointAtual(player)
	local d = dados[player]
	if not d or not d.mundo then
		return nil
	end
	return d.melhor[d.mundo] or 0
end

-- Sabotagem: baixa o checkpoint do mundo atual. Nunca sobe e não mexe no
-- recorde de metros nem nos mundos concluídos.
function Progresso.penalizar(player, novoIndice)
	local d = dados[player]
	if not d or not d.mundo then
		return
	end
	local atual = d.melhor[d.mundo] or 0
	if novoIndice >= atual then
		return
	end
	d.pagoAte[d.mundo] = math.max(d.pagoAte[d.mundo] or 0, atual)
	d.melhor[d.mundo] = math.max(novoIndice, 0)
	atualizarHud(player)
	aviso:FireClient(player, "Voltou", d.mundo, d.melhor[d.mundo], 0)
	task.spawn(Progresso.salvar, player)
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

	-- Saves de antes da Escalada de 1 km recomeçam a Escalada (RegrasSave).
	salvo = RegrasSave.converter(salvo or {})
	dados[player] = {
		-- Se a leitura falhou, não salva, para não apagar o progresso antigo.
		podeSalvar = carregou,
		pagoAte = {}, -- [mundo] = maior checkpoint já pago nesta sessão
		mundo = nil,
		melhor = salvo.melhor or {},
		concluidos = salvo.concluidos or {},
		marcos = salvo.marcos or {},
		versaoEscalada = salvo.versaoEscalada,
		versaoPoderes = salvo.versaoPoderes,
		moedas = salvo.moedas or Config.Loja.MoedasIniciais,
		itens = salvo.itens or {},
	}
	atualizarHud(player)
end

function Progresso.saiu(player)
	Progresso.salvar(player)
	dados[player] = nil
	teleportando[player] = nil
end

return Progresso
