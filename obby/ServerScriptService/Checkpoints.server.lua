-- Checkpoints (Script em ServerScriptService)
-- Entrada e saída de jogadores, renascimento e quedas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))

Players.RespawnTime = 1

local function renasceu(player, personagem)
	if personagem:WaitForChild("HumanoidRootPart", 10) then
		task.wait(0.1) -- deixa o Roblox terminar de posicionar o personagem
		Progresso.voltarAoCheckpoint(player)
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
			if raiz.Position.Y < Progresso.alturaAtual(player) - Config.QuedaMaxima then
				Progresso.voltarAoCheckpoint(player)
			end
		end
	end
end
