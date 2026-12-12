-- Poderes (ModuleScript em ServerScriptService)
-- Liga os power-ups. O fim de cada efeito fica no atributo "Efeito_<Id>" do
-- jogador, e o PoderesCliente aplica o que mexe com o movimento.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalogo = require(ReplicatedStorage:WaitForChild("Catalogo"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))

local Poderes = {}

local SEM_FIM = 1e9 -- segundos: o escudo dura até ser gasto
local IMUNE = 2 -- segundos para sair do perigo depois que o escudo quebra

local imuneAte = {}
Players.PlayerRemoving:Connect(function(player)
	imuneAte[player] = nil
end)

-- Devolve se deu certo e, se não deu, o motivo para mostrar na tela.
function Poderes.usar(player, id)
	local item = Catalogo.item(id)
	local personagem = player.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if not item or not humanoide or humanoide.Health <= 0 then
		return false, "Não dá para usar agora."
	elseif not Progresso.mundoAtual(player) then
		return false, "Entre em um mundo para usar."
	elseif id == "Escudo" and Catalogo.ativo(player, id) then
		return false, "Seu escudo já está ligado."
	elseif id == "PularFase" and not Progresso.podePular(player) then
		return false, "O último trecho é com você!"
	elseif not Progresso.gastarItem(player, id) then
		return false, "Você não tem este power-up."
	end

	if id == "PularFase" then
		Progresso.pularTrecho(player)
	else
		-- Usar de novo antes de acabar soma o tempo.
		local inicio = workspace:GetServerTimeNow() + Catalogo.restante(player, id)
		player:SetAttribute("Efeito_" .. id, inicio + (item.Duracao or SEM_FIM))
	end
	return true
end

-- O Hazards pergunta antes de matar. Gasta o escudo, se houver.
function Poderes.protege(player)
	if os.clock() < (imuneAte[player] or 0) then
		return true
	end
	if not Catalogo.ativo(player, "Escudo") then
		return false
	end
	player:SetAttribute("Efeito_Escudo", nil)
	imuneAte[player] = os.clock() + IMUNE
	Progresso.avisar(player, "Escudo")
	return true
end

return Poderes
