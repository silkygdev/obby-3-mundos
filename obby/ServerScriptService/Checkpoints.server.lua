-- Checkpoints (Script em ServerScriptService)
-- Entrada e saída de jogadores, renascimento e quedas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Poderes = require(script.Parent:WaitForChild("Poderes"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))

Players.RespawnTime = 1

-- Jogadores atravessam uns aos outros: ninguém empurra ninguém das plataformas
-- estreitas. O grupo é criado só aqui, antes de qualquer peça entrar nele.
local GRUPO_JOGADORES = "Jogadores"
if not workspace:IsCollisionGroupRegistered(GRUPO_JOGADORES) then
	workspace:RegisterCollisionGroup(GRUPO_JOGADORES)
end
workspace:CollisionGroupSetCollidable(GRUPO_JOGADORES, GRUPO_JOGADORES, false)

local function entrarNoGrupo(parte)
	if parte:IsA("BasePart") then
		parte.CollisionGroup = GRUPO_JOGADORES
	end
end

local function renasceu(player, personagem)
	-- Acessórios chegam depois do corpo, por isso também o DescendantAdded.
	-- A conexão some junto com o personagem quando ele é destruído.
	for _, parte in ipairs(personagem:GetDescendants()) do
		entrarNoGrupo(parte)
	end
	personagem.DescendantAdded:Connect(entrarNoGrupo)

	if personagem:WaitForChild("HumanoidRootPart", 10) then
		task.wait(0.1) -- deixa o Roblox terminar de posicionar o personagem
		-- Depois de esperar, confere se este ainda é o personagem atual.
		if player.Character == personagem then
			Progresso.voltarAoCheckpoint(player)
		end
	end
end

local function entrou(player)
	player.CharacterAdded:Connect(function(personagem)
		renasceu(player, personagem)
	end)
	if player.Character then
		task.spawn(renasceu, player, player.Character)
	end
	Progresso.entrou(player)
end

Players.PlayerAdded:Connect(entrou)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(entrou, player)
end
Players.PlayerRemoving:Connect(Progresso.saiu)

game:BindToClose(function()
	local faltam = 0
	for _, player in ipairs(Players:GetPlayers()) do
		faltam += 1
		task.spawn(function()
			Progresso.salvar(player)
			faltam -= 1
		end)
	end
	local limite = os.clock() + 20
	while faltam > 0 and os.clock() < limite do
		task.wait()
	end
end)

-- Caiu? Volta para o checkpoint sem precisar morrer.
while true do
	task.wait(0.2)
	for _, player in ipairs(Players:GetPlayers()) do
		local personagem = player.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		if raiz and humanoide and humanoide.Health > 0 then
			-- Quem foi sabotado cai até pousar (o Poderes vê onde).
			local caiu = raiz.Position.Y < Progresso.alturaAtual(player) - Config.QuedaMaxima
			if caiu and not Poderes.deixarCair(player, raiz) then
				Poderes.aoCair(player)
				-- Pode esperar a área carregar: não trava o laço dos outros.
				task.spawn(Progresso.voltarAoCheckpoint, player)
			end
		end
	end
end
