-- RitmoCliente (LocalScript em StarterPlayerScripts)
-- Toca a música e liga/desliga as plataformas na batida.
-- O relógio do servidor define em que ponto da música todos estão.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ritmo = Config.Ritmo
local player = Players.LocalPlayer

local temMusica = ritmo.MusicaId ~= ""

local musica = Instance.new("Sound")
musica.Name = "MusicaRitmo"
musica.SoundId = ritmo.MusicaId
musica.Looped = true
musica.Volume = ritmo.Volume
musica.Parent = SoundService

-- Som que já vem com o Roblox. Marca a batida quando não há música.
local metronomo = Instance.new("Sound")
metronomo.Name = "Metronomo"
metronomo.SoundId = "rbxasset://sounds/electronicpingshort.wav"
metronomo.Volume = ritmo.Volume
metronomo.Parent = SoundService

-- Segundos desde o começo da música, iguais para todos os jogadores.
local function posicaoNaMusica()
	local agora = workspace:GetServerTimeNow()
	if temMusica and musica.IsLoaded and musica.TimeLength > 0 then
		return agora % musica.TimeLength
	end
	return agora
end

local function sincronizarMusica(posicao, dentro)
	if not temMusica or not musica.IsLoaded then
		return
	end
	if not dentro then
		if musica.IsPlaying then
			musica:Stop()
		end
		return
	end
	if not musica.IsPlaying then
		musica:Play()
		musica.TimePosition = posicao
	end
	-- Corrige só desvios audíveis. Perto da emenda do loop, a diferença
	-- aparente é a duração inteira, e não um atraso de verdade.
	local desvio = math.abs(musica.TimePosition - posicao)
	if desvio > 0.12 and desvio < musica.TimeLength - 0.5 then
		musica.TimePosition = posicao
	end
end

local function aplicar(peca, batida, fracao)
	local padrao = peca:GetAttribute("Padrao")
	local tamanho = #padrao
	local i = batida % tamanho + 1
	local solida = padrao:sub(i, i) == "1"
	local proxima = batida % tamanho + 1
	local solidaDepois = padrao:sub(proxima % tamanho + 1, proxima % tamanho + 1) == "1"

	if peca.CanCollide ~= solida then
		peca.CanCollide = solida
	end

	local transparencia
	if solida and not solidaDepois then
		-- Vai sumir: pisca duas vezes durante a última batida.
		transparencia = (fracao * 4) % 2 < 1 and 0 or 0.5
	elseif solida then
		transparencia = 0
	elseif solidaDepois then
		transparencia = 0.6 -- vai aparecer na próxima batida
	else
		transparencia = 0.9
	end
	if peca.Transparency ~= transparencia then
		peca.Transparency = transparencia
	end
end

local ultimaBatida
local duracaoPulso = TweenInfo.new(0.8 * 60 / ritmo.BPM, Enum.EasingStyle.Quad)

RunService.PreSimulation:Connect(function()
	local dentro = player:GetAttribute("Mundo") == "Ritmo"
	local posicao = posicaoNaMusica()
	sincronizarMusica(posicao, dentro)
	if not dentro then
		return
	end

	local tempo = (posicao - ritmo.AtrasoInicial) * ritmo.BPM / 60
	local batida = math.floor(tempo)
	for _, peca in ipairs(CollectionService:GetTagged("Batida")) do
		aplicar(peca, batida, tempo - batida)
	end

	if batida ~= ultimaBatida then
		ultimaBatida = batida
		-- Só as bordas dos cogumelos pulsam. As plataformas mantêm o aviso de salto.
		for _, borda in ipairs(CollectionService:GetTagged("Pulso")) do
			borda.Transparency = 0
			TweenService:Create(borda, duracaoPulso, { Transparency = 0.72 }):Play()
		end
		-- Atributo local: o HudCliente acende o ponto da batida.
		player:SetAttribute("Batida", batida)
		if not temMusica then
			metronomo.PlaybackSpeed = batida % 2 == 0 and 1.3 or 1
			metronomo:Play()
		end
	end
end)
