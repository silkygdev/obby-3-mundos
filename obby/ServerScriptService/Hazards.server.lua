-- Hazards (Script em ServerScriptService)
-- Qualquer peça com a tag "Kill" mata quem encostar. Serve também para as
-- peças que você criar à mão: adicione a tag em Propriedades > Tags.
--
-- As barras que giram (tag "PerigoMovel") se mexem só no aparelho de cada
-- jogador, então o servidor não vê o toque. O cliente avisa pelo evento
-- TocouPerigo e o servidor confere pelo relógio se a barra estava mesmo ali.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Metas = require(ReplicatedStorage:WaitForChild("MetasEscalada"))
local Poderes = require(script.Parent:WaitForChild("Poderes"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))

local function matar(humanoide, player)
	if humanoide.Health <= 0 then
		return
	end
	-- Quem estava marcado por uma sabotagem perde um checkpoint.
	if player then
		Poderes.aoCair(player)
	end
	humanoide.Health = 0
end

local function preparar(peca)
	if not peca:IsA("BasePart") then
		return
	end
	peca.Touched:Connect(function(outra)
		local modelo = outra:FindFirstAncestorOfClass("Model")
		local humanoide = modelo and modelo:FindFirstChildOfClass("Humanoid")
		if humanoide then
			matar(humanoide, Players:GetPlayerFromCharacter(modelo))
		end
	end)
end

CollectionService:GetInstanceAddedSignal("Kill"):Connect(preparar)
for _, peca in ipairs(CollectionService:GetTagged("Kill")) do
	preparar(peca)
end

-- BARRAS QUE GIRAM ---------------------------------------------------------------
local tocouPerigo = Instance.new("RemoteEvent")
tocouPerigo.Name = "TocouPerigo"
tocouPerigo.Parent = ReplicatedStorage

local ATRASO_MAXIMO = 0.3 -- segundos de atraso de rede aceitos
local TOLERANCIA = 3 -- studs entre o jogador e a barra
local ultimoAviso = {}

Players.PlayerRemoving:Connect(function(player)
	ultimoAviso[player] = nil
end)

-- A barra estava perto do jogador em algum instante do último ATRASO_MAXIMO?
local function barraPassouPor(barra, posicao)
	local delta = posicao - barra.Position
	local comprimento = barra:GetAttribute("Comprimento") or barra.Size.X
	if math.abs(delta.Y) > 4 or Vector3.new(delta.X, 0, delta.Z).Magnitude > comprimento / 2 + 4 then
		return false
	end
	local _, giro = barra.CFrame:ToEulerAnglesYXZ()
	local velocidade = barra:GetAttribute("Velocidade") or 0
	local fase = barra:GetAttribute("Fase") or 0
	local agora = workspace:GetServerTimeNow()
	for atraso = 0, ATRASO_MAXIMO, 0.05 do
		local angulo = giro + Metas.anguloBarra(agora - atraso, velocidade, fase)
		if Metas.pertoDaBarra(delta.X, delta.Z, angulo, comprimento, TOLERANCIA) then
			return true
		end
	end
	return false
end

tocouPerigo.OnServerEvent:Connect(function(player, barra)
	local agora = os.clock()
	if agora - (ultimoAviso[player] or 0) < 0.5 then
		return
	end
	ultimoAviso[player] = agora
	if typeof(barra) ~= "Instance" or not barra:IsA("BasePart") or not barra:HasTag("PerigoMovel") then
		return
	end
	if Progresso.mundoAtual(player) ~= "Escalada" then
		return
	end
	local personagem = player.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if raiz and humanoide and barraPassouPor(barra, raiz.Position) then
		matar(humanoide, player)
	end
end)
