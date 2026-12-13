-- MetasEscalada (ModuleScript em ReplicatedStorage)
-- Contas da Escalada que não dependem do Roblox: metros, marcos, alcance do
-- pulo e se um salto entre duas peças é possível. Por não usar nada do Roblox,
-- roda também nos testes (lune run testes/rodar).
--
-- Uma peça aqui é uma tabela de números:
-- { tipo, x, y, z, sx, sy, sz, giro, caminho?, tags?, atributos? }
-- y é o centro (o topo fica em y + sy/2) e giro é o ângulo em volta do eixo Y.

local Metas = {}

Metas.METROS_POR_STUD = 0.28
Metas.ALTURA_MARCO = 100 / 0.28 -- 100 metros
Metas.TOTAL_MARCOS = 10

-- Valores padrão do personagem do Roblox (o jogo não muda, só os power-ups).
local GRAVIDADE = 196.2
local VELOCIDADE = 16
local ALTURA_PULO = 7.2
-- Todo salto precisa caber em 90% do alcance, para sobrar folga.
local FOLGA = 0.9
-- Na treliça o jogador escala, então ela precisa encostar na peça vizinha.
local CONTATO_TRELICA = 0.5
-- No gelo o personagem demora para pegar velocidade: precisa de pista.
local PISTA_GELO = 12

function Metas.metros(alturaStuds)
	return math.max(0, math.floor(alturaStuds * Metas.METROS_POR_STUD + 1e-9))
end

-- Em qual marco (1 a 10) uma altura acima da origem está.
function Metas.faixaDaAltura(alturaStuds)
	return math.clamp(math.floor(alturaStuds / Metas.ALTURA_MARCO) + 1, 1, Metas.TOTAL_MARCOS)
end

-- Distância horizontal que um pulo cobre até pousar `subida` studs acima.
function Metas.alcance(subida, velocidade, alturaPulo)
	velocidade = velocidade or VELOCIDADE
	alturaPulo = alturaPulo or ALTURA_PULO
	if subida > alturaPulo or velocidade <= 0 then
		return 0
	end
	local v0 = math.sqrt(2 * GRAVIDADE * alturaPulo)
	local tempo = (v0 + math.sqrt(v0 * v0 - 2 * GRAVIDADE * subida)) / GRAVIDADE
	return velocidade * tempo
end

local function topo(p)
	return p.y + p.sy / 2
end

local function temTag(p, tag)
	return p.tags ~= nil and table.find(p.tags, tag) ~= nil
end

local function atributo(p, nome)
	return p.atributos and p.atributos[nome]
end

-- Metade do tamanho da peça medida na direção (ux, uz).
local function meiaExtensao(p, ux, uz)
	local c, s = math.cos(p.giro or 0), math.sin(p.giro or 0)
	-- Eixos X e Z da peça depois do giro em volta de Y.
	local ax, az = c, -s
	local bx, bz = s, c
	return p.sx / 2 * math.abs(ux * ax + uz * az) + p.sz / 2 * math.abs(ux * bx + uz * bz)
end

local function direcao(a, b)
	local dx, dz = b.x - a.x, b.z - a.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d < 1e-9 then
		return 0, 0, 0
	end
	return dx / d, dz / d, d
end

-- Distância entre as bordas das duas peças, na linha entre os centros.
function Metas.vaoEntre(a, b)
	local ux, uz, d = direcao(a, b)
	if d == 0 then
		return 0
	end
	return d - meiaExtensao(a, ux, uz) - meiaExtensao(b, ux, uz)
end

function Metas.saltoValido(a, b)
	local vao = Metas.vaoEntre(a, b)
	if a.tipo == "Trelica" or b.tipo == "Trelica" then
		if vao > CONTATO_TRELICA then
			return false, string.format("treliça a %.2f da peça vizinha", vao)
		end
		return true
	end

	local velocidade = VELOCIDADE - math.abs(atributo(a, "Vento") or 0)
	if temTag(a, "Esteira") then
		velocidade -= math.abs(atributo(a, "Velocidade") or 0)
	end
	local alturaPulo = temTag(a, "Trampolim") and atributo(a, "Altura") or ALTURA_PULO

	if temTag(a, "Gelo") then
		local ux, uz = direcao(a, b)
		local pista = 2 * meiaExtensao(a, ux, uz)
		if pista < PISTA_GELO then
			return false, string.format("gelo com só %.1f de pista", pista)
		end
	end

	local subida = topo(b) - topo(a)
	local limite = FOLGA * Metas.alcance(subida, velocidade, alturaPulo)
	if vao > limite then
		return false, string.format("vão %.2f subindo %.2f passa do limite %.2f", vao, subida, limite)
	end
	return true
end

-- BARRAS QUE GIRAM -------------------------------------------------------------
-- Todas giram pelo relógio do servidor (workspace:GetServerTimeNow()), então
-- servidor e jogadores sabem onde cada barra está a cada instante.

-- Ângulo da barra, em radianos, somado ao giro com que ela foi colocada.
function Metas.anguloBarra(tempo, velocidadeGraus, faseGraus)
	return math.rad((tempo * velocidadeGraus + faseGraus) % 360)
end

-- O ponto (dx, dz), medido a partir do centro da barra, está a até `tolerancia`
-- dela? `angulo` é o giro total em volta de Y, como em CFrame.Angles(0, angulo, 0),
-- que leva o eixo X da barra para (cos, -sen).
function Metas.pertoDaBarra(dx, dz, angulo, comprimento, tolerancia)
	local ux, uz = math.cos(angulo), -math.sin(angulo)
	local ao_longo = dx * ux + dz * uz
	local metade = comprimento / 2
	local px = ao_longo - math.clamp(ao_longo, -metade, metade)
	local lado = -dx * uz + dz * ux
	return px * px + lado * lado <= tolerancia * tolerancia
end

-- Sorteio com semente, igual no Roblox e nos testes (o Random do Roblox não
-- existe no Lune). Gerador congruencial de 32 bits.
function Metas.sorteador(semente)
	local estado = math.floor(semente) % 4294967296
	return function(minimo, maximo)
		estado = (1664525 * estado + 1013904223) % 4294967296
		return minimo + (maximo - minimo) * (estado / 4294967296)
	end
end

return Metas
