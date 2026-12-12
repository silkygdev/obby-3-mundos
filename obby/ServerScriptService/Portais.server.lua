-- Portais (Script em ServerScriptService)
-- Constrói o hub e liga todos os portais (peças com a tag "Portal").

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Construtor = require(script.Parent:WaitForChild("Construtor"))
local Progresso = require(script.Parent:WaitForChild("Progresso"))

-- HUB ------------------------------------------------------------------------
local centro = Config.Hub.Origem
local hub = Construtor.criarMundo("Hub")

-- Cilindros do Roblox ficam deitados no eixo X, por isso o giro de 90 graus.
Construtor.criarPeca(hub, {
	Name = "Chao",
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(2, 90, 90),
	CFrame = CFrame.new(centro - Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Slate,
	Color = Color3.fromRGB(95, 100, 120),
})

local nascer = Instance.new("SpawnLocation")
nascer.Name = "SpawnHub"
nascer.Anchored = true
nascer.Size = Vector3.new(10, 0.4, 10)
nascer.Position = centro + Vector3.new(0, 0.2, 0)
nascer.Material = Enum.Material.Neon
nascer.Color = Color3.fromRGB(255, 230, 120)
nascer.Duration = 0
nascer.Parent = hub
Construtor.criarPlaca(nascer, "Escolha um mundo", 12)

for i, mundo in ipairs({ "Fisica", "Ritmo", "Escalada" }) do
	local info = Config.Mundos[mundo]
	-- Três portais em leque, virados para o centro.
	local giro = CFrame.Angles(0, math.rad((2 - i) * 40), 0)
	local lugar = CFrame.new(centro) * giro * CFrame.new(0, 5, -32)
	Construtor.criarPortal(hub, lugar, mundo, info.Cor, info.Nome)
end

-- FUNCIONAMENTO --------------------------------------------------------------
local ultimoUso = {}
Players.PlayerRemoving:Connect(function(player)
	ultimoUso[player] = nil
end)

local function usar(player, destino)
	local agora = os.clock()
	if agora - (ultimoUso[player] or 0) < 1 then
		return
	end
	ultimoUso[player] = agora
	if destino == "Hub" then
		Progresso.irParaHub(player)
	else
		Progresso.irParaMundo(player, destino)
	end
end

local function ligar(portal)
	portal.Touched:Connect(function(outra)
		local player = Progresso.jogadorDe(outra)
		if player then
			usar(player, portal:GetAttribute("Destino"))
		end
	end)
end

CollectionService:GetInstanceAddedSignal("Portal"):Connect(ligar)
for _, portal in ipairs(CollectionService:GetTagged("Portal")) do
	ligar(portal)
end

-- Botão "Voltar ao hub" do HUD.
local voltarHub = Instance.new("RemoteEvent")
voltarHub.Name = "VoltarHub"
voltarHub.Parent = ReplicatedStorage
voltarHub.OnServerEvent:Connect(function(player)
	usar(player, "Hub")
end)
