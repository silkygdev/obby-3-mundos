-- Hazards (Script em ServerScriptService)
-- Qualquer peça com a tag "Kill" mata quem encostar. Serve também para as
-- peças que você criar à mão: adicione a tag em Propriedades > Tags.

local CollectionService = game:GetService("CollectionService")

local function preparar(peca)
	if not peca:IsA("BasePart") then
		return
	end
	peca.Touched:Connect(function(outra)
		local modelo = outra:FindFirstAncestorOfClass("Model")
		local humanoide = modelo and modelo:FindFirstChildOfClass("Humanoid")
		if humanoide then
			humanoide.Health = 0
		end
	end)
end

CollectionService:GetInstanceAddedSignal("Kill"):Connect(preparar)
for _, peca in ipairs(CollectionService:GetTagged("Kill")) do
	preparar(peca)
end
