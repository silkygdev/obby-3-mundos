-- Hazards (Script em ServerScriptService)
-- Qualquer peça com a tag "Kill" mata quem encostar. Serve também para as
-- peças que você criar à mão: adicione a tag em Propriedades > Tags.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Poderes = require(script.Parent:WaitForChild("Poderes"))

local function preparar(peca)
	if not peca:IsA("BasePart") then
		return
	end
	peca.Touched:Connect(function(outra)
		local modelo = outra:FindFirstAncestorOfClass("Model")
		local humanoide = modelo and modelo:FindFirstChildOfClass("Humanoid")
		if not humanoide or humanoide.Health <= 0 then
			return
		end
		local player = Players:GetPlayerFromCharacter(modelo)
		if not (player and Poderes.protege(player)) then
			humanoide.Health = 0
		end
	end)
end

CollectionService:GetInstanceAddedSignal("Kill"):Connect(preparar)
for _, peca in ipairs(CollectionService:GetTagged("Kill")) do
	preparar(peca)
end
